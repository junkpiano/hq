#!/usr/bin/env python3
"""Apple side of TestFlight uploads from CI, through the App Store Connect API. Safe to run again.

usage: asc-setup.py <bundle id> <app name> <profile name> --out FILE

1. App ID: registered if missing (App Store Connect API).
2. App Store profile for it with the team's distribution certificate: created if missing, saved to --out.
3. App record: checked only. Apple's API cannot create one; the script prints where to.

The six CI secrets the testflight job reads are set separately (see SKILL.md).

Environment (paths and ids, never the secrets themselves on the command line):
  ASC_KEY_ID, ASC_ISSUER, ASC_KEY_PATH    App Store Connect API key (role Admin, or App Manager with
                                          access to certificates)
  ASC_CERT_SERIAL                         optional: which distribution certificate, when the team has several
"""
import base64, json, os, subprocess, sys, time, urllib.error, urllib.parse, urllib.request

API = "https://api.appstoreconnect.apple.com/v1"


def env(name):
    v = os.environ.get(name)
    if not v:
        sys.exit(f"set {name} (see the header of this script)")
    return v


def b64url(b):
    return base64.urlsafe_b64encode(b).rstrip(b"=").decode()


def der_to_raw(der):
    """openssl's ES256 signature is DER; a JWT wants r || s, 32 bytes each."""
    def int_at(i):
        assert der[i] == 2
        n = der[i + 1]
        return der[i + 2:i + 2 + n].lstrip(b"\0").rjust(32, b"\0"), i + 2 + n
    i = 2 if der[1] < 0x80 else 3
    r, i = int_at(i)
    s, _ = int_at(i)
    return r + s


def token():
    head = b64url(json.dumps({"alg": "ES256", "kid": env("ASC_KEY_ID"), "typ": "JWT"}).encode())
    now = int(time.time())
    body = b64url(json.dumps({"iss": env("ASC_ISSUER"), "iat": now, "exp": now + 600,
                              "aud": "appstoreconnect-v1"}).encode())
    sig = subprocess.run(["openssl", "dgst", "-sha256", "-sign", env("ASC_KEY_PATH")],
                         input=f"{head}.{body}".encode(), capture_output=True, check=True).stdout
    return f"{head}.{body}.{b64url(der_to_raw(sig))}"


def call(method, url, body=None, auth=None):
    req = urllib.request.Request(url, method=method, data=json.dumps(body).encode() if body else None,
                                 headers={"Authorization": auth, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req) as r:
            data = r.read()
            return json.loads(data) if data else None
    except urllib.error.HTTPError as e:
        sys.exit(f"{method} {url.split('?')[0]}: HTTP {e.code}\n{e.read().decode()[:800]}")


def asc(method, path, body=None, **query):
    q = "?" + urllib.parse.urlencode(query) if query else ""
    return call(method, f"{API}/{path}{q}", body, "Bearer " + token())


def main():
    args = sys.argv[1:]
    if "--out" not in args:
        sys.exit(__doc__)
    i = args.index("--out")
    out = args[i + 1]
    del args[i:i + 2]
    if len(args) != 3:
        sys.exit(__doc__)
    bundle, name, profile_name = args

    # 1. App ID. The filter matches prefixes too, so compare exactly.
    ids = [b for b in asc("GET", "bundleIds", **{"filter[identifier]": bundle})["data"]
           if b["attributes"]["identifier"] == bundle]
    if ids:
        bundle_rid = ids[0]["id"]
        print(f"App ID {bundle}: exists")
    else:
        bundle_rid = asc("POST", "bundleIds", {"data": {"type": "bundleIds", "attributes": {
            "identifier": bundle, "name": name, "platform": "IOS"}}})["data"]["id"]
        print(f"App ID {bundle}: registered")

    # 2. Profile. An existing one is reused only while active and still on this App ID.
    found = asc("GET", "profiles", **{"filter[name]": profile_name, "include": "bundleId"})
    profile = next((p for p in found["data"] if p["attributes"]["profileState"] == "ACTIVE"
                    and p["relationships"]["bundleId"]["data"]["id"] == bundle_rid), None)
    if profile:
        print(f"Profile {profile_name}: exists, expires {profile['attributes']['expirationDate'][:10]}")
    else:
        certs = [c for c in asc("GET", "certificates", **{"filter[certificateType]": "DISTRIBUTION,IOS_DISTRIBUTION"})["data"]
                 if c["attributes"]["expirationDate"] > time.strftime("%Y-%m-%dT%H:%M:%S")]
        serial = os.environ.get("ASC_CERT_SERIAL")
        if serial:
            certs = [c for c in certs if c["attributes"]["serialNumber"].lower() == serial.lower()]
        if len(certs) != 1:
            listed = ", ".join(f"{c['attributes']['serialNumber']} (until {c['attributes']['expirationDate'][:10]})" for c in certs)
            sys.exit(f"need exactly one valid distribution certificate, found {len(certs)}: {listed or 'none'}; "
                     "set ASC_CERT_SERIAL")
        profile = asc("POST", "profiles", {"data": {"type": "profiles",
            "attributes": {"name": profile_name, "profileType": "IOS_APP_STORE"},
            "relationships": {"bundleId": {"data": {"type": "bundleIds", "id": bundle_rid}},
                              "certificates": {"data": [{"type": "certificates", "id": certs[0]["id"]}]}}}})["data"]
        print(f"Profile {profile_name}: created, expires {profile['attributes']['expirationDate'][:10]}")
    with open(out, "wb") as f:
        f.write(base64.b64decode(profile["attributes"]["profileContent"]))
    print(f"  saved to {out}")

    # 3. App record.
    apps = asc("GET", "apps", **{"filter[bundleId]": bundle})["data"]
    apps = [a for a in apps if a["attributes"]["bundleId"] == bundle]
    if apps:
        print(f"App record: exists ({apps[0]['attributes']['name']})")
    else:
        print("App record: MISSING. Create it by hand (the API cannot): https://appstoreconnect.apple.com/apps"
              f" → + → New App, bundle ID {bundle}")


if __name__ == "__main__":
    main()

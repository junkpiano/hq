---
name: testflight
description: "Set up an iOS app to upload to TestFlight from CI: register the App ID and the App Store provisioning profile through the App Store Connect API, check the app record, set the repository's signing secrets, and add a manually signed build configuration and the upload job. Use when a new iOS app is to go to TestFlight or the App Store, when its profile or certificate expires, or when asked to set up iOS release signing (\"TestFlight に出したい\", \"App Store に登録\", \"証明書\", \"プロファイル\")."
---

# testflight

Part of the mstack line: this is how an iOS app gets the `deploy` target that TestFlight is. Everything
goes through APIs, except the app record, which Apple's API cannot create.

## What it needs (once per team, not per app)

- An Apple Distribution certificate with its private key, as a `.p12` (base64) and its password.
  One per team, shared by every app; renew it before it expires.
- An App Store Connect API key (`.p8`, key ID, issuer ID) with role Admin, or App Manager with access
  to certificates. Apple lets you download the `.p8` once.
- The user's notes say where these live and their ids. Read them; never copy a secret into the repo,
  a commit, a thread or a log.

## Steps

1. **Apple side**, with `scripts/asc-setup.py` (stdlib Python and openssl; run it again any time, it
   only creates what is missing):

   ```sh
   ASC_KEY_ID=… ASC_ISSUER=… ASC_KEY_PATH=… \
     python3 -I scripts/asc-setup.py <bundle id> <app name> "<App> App Store" --out <profile file>
   ```

   It registers the App ID, creates the App Store profile with the distribution certificate, saves
   it, and says whether the app record exists. If it does not, the user creates it in App Store
   Connect (Apps → + → New App: platform, name, primary language, the bundle ID, a SKU). Give them
   those values; it is one form.

2. **CI secrets**: the six the job reads. Setting them writes to the forge: do it with the user's OK.

   | Secret | Value |
   |--------|-------|
   | `IOS_DIST_CERTIFICATE` / `IOS_DIST_CERTIFICATE_PASSWORD` | the `.p12` in base64, its password |
   | `IOS_PROVISIONING_PROFILE` | the profile file from step 1, in base64 |
   | `APPLE_API_KEY_CONTENT` / `APPLE_API_KEY_ID` / `APPLE_API_ISSUER` | the `.p8`, its key ID, the issuer ID |

   On GitHub: `gh secret set <NAME> < <file>`. On another forge, the user's notes say how. Read values
   from files or pipes, never put them on a command line or in the conversation.

3. **Project**: a build configuration `AppStore`, copied from Release, whose app target signs by hand
   (`CODE_SIGN_STYLE = Manual`, `CODE_SIGN_IDENTITY = "Apple Distribution"`,
   `PROVISIONING_PROFILE_SPECIFIER = "<profile name>"`). Release stays automatic, so installing at
   the Mac keeps working. Set these in the project, not on the xcodebuild command line, where they
   also reach local Swift packages and fail. The app also needs a 1024 px icon without alpha and
   `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption` (or every build asks about encryption).

4. **CI**: add `references/testflight-job.yml` next to the test job and fill in its `<...>`. It
   signs in a throwaway keychain, uploads on push to the default branch, and uses the run number as
   the build number. A self-hosted macOS runner needs `SessionCreate` and `launchctl asuser` for
   codesign to work; the job's errors say which is missing.

5. Record it as a decision (the `design` skill) and in the spec's Development section: where the
   build is signed, what the secrets are, when the certificate and profile expire.

The first real check is the first push after the secrets are in: watch it with the mstack gate.

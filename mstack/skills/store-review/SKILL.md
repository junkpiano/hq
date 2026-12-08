---
name: store-review
description: "Check an app against the store's review rules before release: Apple's App Store Review Guidelines (iOS, iPadOS, macOS, watchOS, tvOS, visionOS) or Google Play's Developer Program Policies and requirements (Android). Finds what would get it rejected or suspended (incomplete build, no reviewer login, privacy policy, permissions, account deletion, data sent to third-party AI, in-app payments, AI and user content reporting, target API level, metadata), cites the rule, and fixes it or declares it in the store console. Use before submitting to the App Store, Google Play or a reviewed test track (external TestFlight, closed or open testing), when an app is rejected or gets a policy email, or when asked about store review (\"審査に出す前に見て\", \"リジェクトされた\", \"ガイドライン大丈夫？\")."
---

# store-review

Part of the mstack line (see the `mstack` skill): a review aspect for apps that a store reviews, run
before a release like any other review pass. The rules for each store are in a reference file; read
the one for the store the app ships to, or both:

- Apple (App Store, external TestFlight): `references/app-store.md`
- Google Play (production, closed and open testing): `references/google-play.md`

Not reviewed, so out of scope: internal TestFlight, Google Play internal testing, and apps shipped
outside the stores (Developer ID and notarized Mac apps, APKs).

## Keep the rules current

Both stores change their rules several times a year. Before a release, read the store's live pages
named at the top of its reference file and compare them with the date there. When something is newer,
follow the live page and fix the reference file in the same change (or a follow-up), with the new date.

## Look at the app, then the code and the console

Install the release build on a device, clean and signed out, the way the reviewer gets it. Then read
the code, the manifest or `Info.plist`, the build config and what the store console declares, against
the reference file. A finding is the rule (Apple's guideline number, Google's policy name), where in
the app, code or console, and the fix.

## Review notes and declarations

- What the reviewer needs goes with the change: a working demo account and how to get past OTP or
  MFA, how to reach each new feature and each in-app purchase, hardware or region the app needs. The
  answers for the store console (App Store Connect's privacy details and review notes; Play Console's
  App content: privacy policy, ads, app access, target audience, Data safety, permission declarations)
  too. Keep them in the repo next to the release metadata if the repo keeps one, so the next release
  starts from them.
- The backend stays up during review.

## Results

- A rejection or policy email is a bug that got past the line: fix it as a change, answer in the
  console (or appeal) with what changed, note any deadline, and run the `retro` skill so the same rule
  is checked next time (a test, a lint rule, a manifest check, or a line in the reference file).
- A finding that needs a business or legal decision (pricing and payment programs, countries, target
  audience, who submits the app) goes to the user; say which rule and what the choices are.

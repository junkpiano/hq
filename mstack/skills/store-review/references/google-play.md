# Google Play policies and requirements

Live pages: the Policy Center https://play.google/developer-content-policy/, the latest policy
announcement and the Policy Deadlines table in the Play Console Help, and
https://developer.android.com/google/play/requirements/target-sdk. The facts below were read on
**2026-12-08**. Cite the policy by name ("User Data: account deletion"). Every track except internal
testing is reviewed; policy also applies to apps already live, enforced by email with a deadline.

Read the merged `AndroidManifest.xml` (so permissions added by SDKs show) and the Gradle config.

- **Target API level.** From 2026-08-31, new apps and updates target Android 16 (API 36) or higher
  (Wear OS and Automotive: 35; TV and XR: 34). Existing apps below API 35 stop reaching new users on
  newer Android versions.
- **16 KB page size.** Apps targeting API 35+ with native code (their own or an SDK's) must run on
  16 KB-page devices; from 2027-02-01 updates that do not are blocked. AGP 8.5.1+ and NDK r28+ align by
  default; check prebuilt `.so` files from SDKs.
- **Sensitive permissions.** Each needs a core-feature reason and a Play Console declaration, and the
  narrower API comes first: SMS and Call Log only for the default SMS, phone or assistant app;
  background location; `MANAGE_EXTERNAL_STORAGE` only when storage intents cannot do it;
  `QUERY_ALL_PACKAGES` only for apps that launch or work with other apps (prefer `<queries>`);
  photos and videos through the Photo Picker before `READ_MEDIA_*`; `REQUEST_INSTALL_PACKAGES`;
  AccessibilityService; Health Connect and body sensors; exact alarms; full-screen intents. Remove a
  permission the app does not use, including one an SDK merges in.
- **Prominent disclosure and consent (User Data).** Before asking for a permission or collecting data
  the user would not expect (in the background, or not needed for the feature in view), show an
  in-app notice saying what and why, and ask for an affirmative action. Backing out or a notice that
  disappears is not consent; the privacy policy alone is not disclosure.
- **Privacy policy.** Linked in Play Console and inside the app; a public web page (not a PDF) naming
  the developer, covering every kind of data, retention and deletion. Needed even if nothing is collected.
- **Account deletion.** An app that creates accounts lets users delete the account and its data from
  inside the app and from a web page whose URL is in Play Console. Deactivating is not deleting; data
  kept by law is named in the privacy policy.
- **Data safety form.** Filled in for every app and kept true, including what SDKs collect and
  share and data sent to third-party AI services.
- **AI-generated content and user content.** Apps that generate content with AI (chatbots, image and
  video from prompts) prevent restricted content and let users report or flag offensive output
  without leaving the app. Apps with user content need terms users accept, moderation, in-app
  reporting and blocking.
- **Payments.** Digital goods, features, subscriptions and ad removal go through Google Play Billing;
  physical goods and services do not. Alternative billing or external offers only in the countries
  where the app is enrolled in those programs. Subscription offers state price, period, renewal and
  any eligibility conditions (a student discount says how it is checked and what it costs after).
- **App access.** Anything behind a login has working credentials and instructions in Play Console
  (App content → App access), including how to get past OTP or MFA.
- **Store listing.** Title, descriptions, icon and screenshots show what the app does; no misleading
  claims, keyword stuffing, other apps' names or trademarks, rankings or prices in the title or icon.
- **Spam and minimum functionality.** Not a wrapped website, a list of links or a copy of another
  app; no near-identical apps; it works without crashing.
- **Families and target audience.** Declare the target audience honestly. Apps for children use only
  Families self-certified ad SDKs, no personalized ads and no device identifiers; apps for children
  and adults show a neutral age screen.
- **New personal developer accounts.** Before production, a closed test with at least 12 testers
  opted in for 14 days in a row; internal testing does not count. Plan the release date around it.

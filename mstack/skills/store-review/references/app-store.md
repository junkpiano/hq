# App Store Review Guidelines

Live page: https://developer.apple.com/app-store/review/guidelines/. The numbers below are from the
version of **October 16, 2026** (its Last Updated date). Cite them by number ("5.1.1(v)"). Beta App
Review for external TestFlight uses the same guidelines.

- **Complete and testable (2.1).** No placeholder text, no empty or broken screens, no dead links,
  no crash. Every login has a demo account in the review notes. Every In-App Purchase is visible and
  works; an item the reviewer cannot reach is explained in the notes.
- **Contact (1.5).** A way to contact the developer, in the app and at the Support URL.
- **User content and AI output (1.2, 4.7).** Apps where users post content, AI content creation and
  chatbots need: filtering before it appears, reporting with a timely response, blocking users, and
  published contact information.
- **Software (2.5).** Public APIs only. No downloading code that adds or changes features (2.5.2).
  Works on an IPv6-only network (2.5.5). Background modes only for what they are for (2.5.4). Recording
  user activity needs consent and a visible or audible sign (2.5.14). No hidden features (2.5.19).
- **Privacy policy (5.1.1(i)).** Linked in App Store Connect and inside the app; says what is
  collected, how, why, which third parties get it, how long it is kept and how to delete it.
- **Permissions (5.1.1(ii)–(iv)).** Ask only for what a feature needs; each purpose string
  (`NS…UsageDescription`) says exactly what the data is used for. Declining must leave a way forward
  (typing an address when location is refused). No paid or rewarded feature may depend on granting access.
- **Account deletion (5.1.1(v)).** If the app can create an account, it can delete it, from inside
  the app. No forced login for features that do not need an account.
- **Third-party AI and sharing (5.1.2(i)).** Say where personal data goes, naming third-party AI, and
  get explicit permission before sending it. Tracking only through App Tracking Transparency; no
  feature or reward may depend on allowing tracking, push or location.
- **Privacy details.** The App Store privacy labels and the privacy manifest
  (`PrivacyInfo.xcprivacy`, with reasons for required-reason APIs, for the app and its SDKs) match
  what the code and its SDKs really collect. (An App Store Connect requirement, not a numbered guideline.)
- **Login (4.8).** A third-party or social login as the main sign-in needs an equivalent option that
  collects only name and email, lets the user hide their email and does not track for ads without
  consent (Sign in with Apple meets it). Company, education and enterprise logins are exempt.
- **Payments (3.1).** Digital features, content and subscriptions are sold through In-App Purchase
  (3.1.1), with a restore button for restorable purchases. Subscriptions last at least seven days and
  give ongoing value; say what the price buys before asking (3.1.2). Links or buttons to other ways to
  pay are allowed only in the US storefront or with an entitlement (3.1.1(a), 3.1.3); physical goods
  and services used outside the app do not use In-App Purchase (3.1.3(e)).
- **Enough of an app (4.2, 4.3).** Not a wrapped website, a list of links or marketing. Not one of
  many near-identical apps; variants for cities or teams are one app.
- **Metadata (2.3).** Screenshots show the app in use, not a splash or login screen (2.3.3). Name at
  most 30 characters; no trademarks, competitors or prices in name, subtitle or keywords (2.3.7).
  Icons and screenshots fit a 4+ rating (2.3.8). No other platforms in the app or metadata (2.3.10).
  Age rating answered honestly (2.3.6). New features described in the review notes (2.3.1).
- **Review prompts (5.6.1).** Only through `SKStoreReviewController` / `requestReview`; no custom prompt.
- **Regulated fields (5.1.1(ix)).** Banking, health, gambling, crypto exchanges and the like are
  submitted by an organization, not an individual account.

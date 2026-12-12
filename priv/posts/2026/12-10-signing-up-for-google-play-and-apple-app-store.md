%{
  title: "Signing Up an App for Google Play and the Apple App Store: The Solo Dev Checklist",
  tags: ~w(projects android ios mobile),
  description: "The real hoops of registering personal developer accounts on Google Play and the Apple App Store while preparing Restaurant Journal for launch, plus a practical pre-submission checklist.",
  canonical_url: "https://zacharydarland.com/blog/signing-up-for-google-play-and-apple-app-store"
}
---

Getting [Restaurant Journal](/blog/building-a-restaurant-journal-android-app) to work on a phone turned out to be only half the job. Once nearby restaurant imports and dish notes started feeling solid, getting both the **Google Play Console** and the **Apple Developer Program** lined up to actually ship the app became a second project made entirely of identity checks, web and email plumbing, privacy disclosures, and waiting clocks.

Even for a private, local-first dining journal with zero ads and zero tracking SDKs, signing up as a solo developer using **Personal / Individual** accounts on both stores comes with real hoops you have to clear before anyone else can install your build. Here is what the setup actually demands, and the checklist I wish I had on day one.

## At a Glance: Google Play vs. Apple App Store

| Requirement | Google Play (Personal) | Apple App Store (Individual) |
| :--- | :--- | :--- |
| **Fee** | **$25** one-time | **$99/year** recurring |
| **Identity verification** | Government photo ID, matching payment card, and verified contact email/phone | Apple Account with 2FA and government ID via the Apple Developer app |
| **Public seller name** | Your personal legal name | Your personal legal name |
| **Pre-launch testing gate** | Mandatory closed test with **12+ testers for 14 consecutive days** (accounts created after Nov 13, 2023) | TestFlight optional; you can submit straight to App Review |
| **Biggest time sink** | Waiting on ID verification + running the 14-day closed test | App Review compliance, permission copy, and privacy labels |

If you register as an **Organization** instead of Personal/Individual, your business name appears on the store and Google waives the 12-tester closed testing gate. The tradeoff is that both stores require official business registration documents plus a **D-U-N-S number** from Dun & Bradstreet, which adds its own multi-day or multi-week verification delay.

## Phase 1: Developer Accounts & Verification

- **Choose Personal vs. Organization early:** Decide up front whether you want your legal name on the store listings (faster to start, no LLC or D-U-N-S number needed) or a business entity (hides your personal name and bypasses Google's closed testing rule, at the cost of D-U-N-S lookup and corporate paperwork).
- **Google Play Console ($25 one-time):** Turn on two-factor authentication on your Google account, pay the $25 fee, upload a valid government photo ID, and verify both your developer contact email and phone number. Do not wait until launch week, because ID vetting can take several business days.
- **Apple Developer Program ($99/year):** Enable 2FA on your Apple Account on a trusted Apple device, enroll through the Apple Developer app, complete identity verification, and budget 24–48 hours (sometimes longer) for Apple to activate the account.

## Phase 2: Web & Email Plumbing

Both stores assume you already run basic web and email infrastructure before you submit a binary:

- **Public Privacy Policy URL:** Required by both Google and Apple even when your journal data stays on-device in SQLite. Host a permanent, no-login page on your own domain (for example, `/privacy/your-app`) spelling out what stays local, which device permissions are requested, what hits external APIs (like Google Places lookups or optional OAuth sign-in), and how users delete their data.
- **Dedicated Support Email:** Set up an address on your own domain (such as `support@yourdomain.com`) with proper SPF, DKIM, and DMARC records so your personal email does not end up scraped off public store listings.
- **Live Support URL:** Apple requires a working Support URL on every App Store product page.
- **Account & Data Deletion Path:** If your app offers optional login (like Sign in with Apple or Google Sign-In), Apple requires an in-app **Delete Account** action and Google Play asks for your deletion flow in Data Safety, even if users can use the app offline without signing in.

## Phase 3: Google Play's 12-Tester / 14-Day Closed Testing Gate

For newer Personal Google Play accounts, the **Production** track stays locked until you complete a closed test:

- **12+ opted-in testers for 14 consecutive days:** Your app must sit in a closed testing track with at least 12 real testers opted in on Android devices continuously for two full weeks.
- **Watch when the clock actually starts:** The 14-day timer does **not** start when you upload your `.aab`. It starts only *after* Google reviews and approves your closed-testing release and at least 12 testers accept the opt-in link.
- **Recruit 15–20 testers, not 12:** If you stop at exactly 12 and one friend opts out or uninstalls on day 9, your streak stalls. Give yourself a buffer.
- **Keep real notes for the Production application:** Have testers genuinely click around and report bugs. When the 14 days end, Google asks questions about how you recruited testers, what feedback came back, and what you changed before approving Production access.
- **iOS comparison:** Apple has no equivalent tester-count or 14-day gate. **TestFlight** is great for catching device bugs before launch, though you can submit directly to App Review as soon as your build is ready.

## Phase 4: Store Forms, Privacy Disclosures, & Listing Assets

Once accounts, URLs, and test tracks are in place, you still have a stack of console questionnaires to align before hitting submit:

- **Data Safety (Google Play) & App Privacy Labels (Apple):** Audit every network call and SDK in the app and make sure your console answers match your privacy policy word-for-word (for Restaurant Journal, that means foreground location coordinates sent during Google Places queries, optional sign-in profile fields, and no ads or cross-app tracking).
- **Clear Permission Strings:** Write specific, user-facing reasons for foreground Location, Camera, and Photo Library access. Apple routinely rejects vague strings like "Needed for app functionality."
- **Ratings & Compliance Forms:** Fill out Google Play's IARC content rating, target-audience/children declaration, and ads declaration, alongside Apple's age rating and export compliance (`ITSAppUsesNonExemptEncryption` if your app only uses standard HTTPS).
- **Icons, Graphics, & Screenshots:** Prepare a 1024×1024 PNG app icon with no alpha transparency for Apple, a 512×512 icon plus a 1024×500 feature graphic for Google Play, and real device screenshots across the required phone screen sizes.
- **App Review Notes:** Leave a brief note telling reviewers how to exercise location and photo features (and explicitly point out if sign-in is optional).

## The Order That Saves the Most Waiting

If you want to avoid watching progress bars sit idle for weeks, run the steps in this order:

1. **Open both developer accounts first** so identity checks run in the background while you finish coding.
2. **Stand up your privacy policy page and custom-domain support email** while waiting on account approval.
3. **Start Google Play's 14-day closed test** the moment your core user flow works cleanly end-to-end.
4. **Finish Data Safety forms, App Privacy labels, screenshots, and listing copy** during those two weeks so both stores are ready to submit together.

# Sweep Bots! — App Store Submission Readiness

> Researched January 2027. Design record: `design/sweep-bots-handoff.md`.
> Project stage is **Concept** (no build exists yet). This document lists everything Apple will
> require, so the game is built to pass review from the start. Items marked ⚠️ come from
> secondary sources or have conflicting dates: **check them on Apple's own page before relying
> on them.** This isn't legal advice. Have the privacy policy and age-law items reviewed by a
> lawyer before launch.

---

## 1. The short version — what it takes

| Need | What | Cost |
|---|---|---|
| Apple Developer Program | Enroll as an individual (fast) or an organization (needs a D-U-N-S number) | **$99 USD / year** |
| A Mac | Godot can only export iOS builds on **macOS with Xcode**. You're on Windows. | Used Mac mini ~$500–700, or a cloud Mac ~$25–50/mo, or macOS CI (GitHub Actions macOS minutes / Codemagic free tier) |
| Xcode 26+ (likely **27** by launch) | Required SDK for uploads | Free |
| A test iPhone/iPad | For on-device testing + TestFlight | Existing device is fine |
| Google AdMob account | Rewarded ads; payouts need tax + bank info on Google's side | Free |
| Privacy policy + support page | Must be at public URLs | Free (GitHub Pages, Notion, etc.) |
| Store assets | Icon, screenshots, description, age rating, privacy labels | Your time |

**Realistic timeline:** submission is the *last* step of milestone M4. The game (M0–M3, ~18–22
weeks) has to exist first. The account, the Mac plan and the compliance design should be sorted
out **now** so none of it blocks you later.

---

## 2. Requirements in detail

### 2.1 Build toolchain
- Since **April 28, 2026**, uploads must be built with **Xcode 26+ and the iOS 26 SDK**. [Apple — SDK minimum requirements]
- ⚠️ The next bump to the **iOS 27 SDK / Xcode 27** is reported for **around April 2027**, with a deployment-target floor possibly rising to iOS 15. [visualinnovate] Sweep Bots will almost certainly ship after that, so **plan on Xcode 27**, and set the Godot export's minimum iOS version to whatever Apple requires at submission time.
- Godot exports an **Xcode project**. You then archive it in Xcode and upload with Xcode Organizer or Transporter. The **App Store Team ID** and **Bundle Identifier** are required in the iOS export preset. [Godot docs — Exporting for iOS]
- ⚠️ Community reports show Godot 4.6.x + Xcode 26.4 device-launch failures and a Godot 4.7.2 + Xcode 27.1 "Invalid Signature" upload issue. [Godot forum] **Do an end-to-end device + TestFlight test at the vertical slice**, not in launch week.

### 2.2 Apple Developer account
- **Individual:** enrollment is quick, and your *legal name* appears as the seller on the store.
- **Organization:** the store shows a company name, but it needs a legal entity and a free **D-U-N-S number**, which can take days to weeks. Decide before enrolling.
- In App Store Connect: accept the agreements, create the app record, pick the Bundle ID (e.g. `com.<yourstudio>.sweepbots`, placeholder), and add TestFlight testers.

### 2.3 Age rating (new system)
- Tiers are now **4+, 9+, 13+, 16+, 18+**. The 13+/16+/18+ tiers were added in 2025. Apple **calculates** the rating from your answers to the updated questionnaire in App Store Connect › App Information. [Apple — Updated age ratings]
- The questionnaire must be answered before an update or a new app can be submitted. ⚠️ It includes questions on in-app controls, capabilities, ads and social features (a social-media "yes" sets a 13+ floor). [asoagency; appsubmit]
- Sweep Bots is expected to land at **4+** (cartoon content, no UGC or chat, no gambling). The draft answers are in `app-store-metadata-draft.md`.

### 2.4 Age-assurance laws (Texas, Utah, others)
- **Texas SB 2420** and **Utah's** App Store Accountability Act require developers to honor the age category and parental-consent signals the store provides. Categories: **under 13, 13–15, 16–17, 18+**. Apple provides these through the **Declared Age Range API**. [Apple — Next steps for apps distributed in Texas; FPF comparison chart]
- ⚠️ Dates conflict across sources. Texas is reported in force from 2026 after court rulings, Utah age signals started for new accounts May 6, 2026, and Utah's developer obligations are reported as 2027. [privacyworld; techtimes; asoworld]
- **Plan for Sweep Bots:**
  - Use the **Declared Age Range API** as the primary age signal.
  - Fall back to the neutral birth-year gate already in the design when the API returns nothing (e.g. a region where it doesn't apply, or the user declines).
  - Store only the age *bucket*, never a birthdate, and let it be deleted.
  - Godot has no built-in binding, so a **small native iOS plugin (Swift → GDExtension / iOS plugin)** is needed. That's a scoped engineering task for the Architecture phase.

### 2.5 Kids Category vs. general listing (key decision)
- Apps in the **Kids Category** must follow Guideline **1.3** and **5.1.4**:
  - third-party ads and analytics are only allowed in limited cases (contextual ads from networks with publicly documented kids policies and **human-reviewed creatives**, no IDFA)
  - **parental gates** are required before link-outs and purchases
  - no personal or device data may go to third parties without parental consent [Apple — Kids; App Review Guidelines]
- **Recommendation: don't opt into the Kids Category.** List it under **Games › Family / Casual** with a 4+ rating.
  - Still apply the kid-safe rules to everyone under 13: child-directed ads, no tracking, parental gate.
  - This keeps your ad options open while staying within COPPA, which applies to any app that knowingly serves under-13s, whatever the store category.

### 2.6 Ads (AdMob)
- Google now uses **`ageRestrictedTreatment`** (values: Unspecified / Child / Teen) in place of the old `tagForChildDirectedTreatment` / `tagForUnderAgeOfConsent`. Child-directed wins when both are set. [Google AdMob iOS — Targeting; GADRequestConfiguration]
- Settings for Sweep Bots:
  - **Under 13:** treatment = Child, max ad content rating = **G**, non-personalized ads, **no ATT prompt**, no IDFA.
  - **13+:** may show the ATT prompt, then serve personalized ads only if the player allows it.
  - Only **rewarded ads, started by the player**, behind a clear "Watch a video for 2× coins?" button. Cap them per day.
- ⚠️ The Godot AdMob plugin is **community-maintained** (`godot-mobile-plugins/godot-admob`). An open issue tracks migrating it to the Google Mobile Ads 13 APIs. [GitHub issue #143] Confirm it supports `ageRestrictedTreatment` before committing, or budget for a thin native bridge.
- Fill in the **App Privacy** label to match what the AdMob SDK collects (see the metadata draft).

### 2.7 Privacy
- **Privacy manifest (`PrivacyInfo.xcprivacy`)** is required at the app bundle root, and each SDK carries its own. [Apple — privacy manifest docs] Godot's export generates one for the engine's required-reason APIs, and the Google Mobile Ads SDK ships its own. **Check Xcode's archive Privacy Report** before upload.
- **App Privacy nutrition label**, answered in App Store Connect.
- **Privacy policy URL** (draft: `privacy-policy-draft.md`) and **support URL**. Both must be public.
- **ATT** (App Tracking Transparency) only if tracking happens, i.e. for 13+ players who opt in. Add `NSUserTrackingUsageDescription` then.
- **Export compliance:** the game uses only standard OS encryption (HTTPS), so answer "exempt" and set `ITSAppUsesNonExemptEncryption = NO` in Info.plist.

### 2.8 Store listing assets
- App icon 1024×1024 PNG, no transparency.
- Screenshots: iPhone **6.9"** set and iPad **13"** set (smaller sizes are derived). Up to 10 each, plus an optional app preview video.
- Name (30 chars), subtitle (30), promotional text (170), description (4000), keywords (100), category, copyright, review contact info, and **review notes**. Review notes should explain the age check, the rewarded ads and how to reach each screen.

---

## 3. Checklist by phase

### Now (Concept)
- [ ] Decide **individual vs. organization** enrollment. If organization, request a D-U-N-S number now.
- [ ] Enroll in the Apple Developer Program ($99).
- [ ] Decide the **Mac route** (used Mac mini / cloud Mac / macOS CI).
- [ ] Reserve the app name in App Store Connect (create the app record early; names are first-come).
- [ ] Create an AdMob account. Don't create real ad units until the Alpha.
- [ ] Register a domain or free page for the privacy policy + support URL.
- [ ] Carry the compliance decisions into `/brainstorm` and `/map-systems` (Age Signal system, Ads system, Parental Gate).

### Before the vertical slice (M1)
- [ ] `/setup-engine` with Godot 4.7+, iOS target, portrait, and the minimum iOS version per Apple's current floor.
- [ ] ADRs: ads abstraction (mock + AdMob), age-signal service (Declared Age Range + fallback gate), save format.
- [ ] Spike: build → sign → run on a real iPhone → upload to **TestFlight**, with an empty scene. This proves the pipeline works.

### Before beta (M2–M3)
- [ ] AdMob with **test ad units**, `ageRestrictedTreatment` wired to the age bucket, G-rated cap.
- [ ] Declared Age Range native plugin working, plus the fallback gate and parental gate.
- [ ] Privacy manifest verified in Xcode's Privacy Report.
- [ ] External TestFlight beta with families (needs Beta App Review).
- [ ] Privacy policy finalized and **legally reviewed**, then hosted.

### Submission week (M4)
- [ ] Switch to production ad unit IDs, and confirm no test IDs remain.
- [ ] Age-rating questionnaire, App Privacy label and export compliance completed.
- [ ] Screenshots, icon, description, keywords and review notes uploaded.
- [ ] `/release-checklist` and `/gate-check` pass.
- [ ] Submit for review. Typical turnaround is roughly 24–48 h, and a first-time rejection is common, so budget a week.

---

## 4. Open decisions for you
1. **Individual or organization** Apple account? This decides the seller name shown on the store.
2. **Mac route:** buy, rent or CI?
3. **Kids Category:** the recommendation above is *not* to opt in. Confirm.
4. Final **app name** (check availability in App Store Connect; "Sweep Bots!" is a working title).

---

## Sources
- [Apple — SDK minimum requirements](https://developer.apple.com/news/upcoming-requirements/?id=04282026a)
- [visualinnovate — Xcode 26 now, iOS 27 SDK from April 2027](https://visualinnovate.com/en/updates/apple/app-store-sdk-minimum-requirement/) ⚠️ secondary
- [DEV Community — Xcode 26 and iOS 13 deployment target](https://dev.to/davekurian/before-ios-uploads-verify-xcode-26-and-the-ios-13-deployment-target-2m11) ⚠️ secondary
- [Apple — Updated age ratings in App Store Connect](https://developer.apple.com/news/?id=ks775ehf)
- [asoagency — App Store age ratings in 2026](https://asoagency.io/blogs/app-store-age-ratings) ⚠️ secondary
- [AppSubmit — Age ratings and the 2026 questionnaire](https://appsubmit.io/guides/app-store-age-ratings) ⚠️ secondary
- [Apple — Next steps for apps distributed in Texas](https://developer.apple.com/news/?id=2ezb6jhj)
- [FPF — TX, UT, LA App Store Accountability Act comparison](https://fpf.org/wp-content/uploads/2026/06/FPF-Legislation-TX-UT-LA-App-Store-Accountability-Act-Comparison-Chart.pdf)
- [PrivacyWorld — App store age verification laws Q&A](https://www.privacyworld.blog/2026/11/app-store-age-verification-laws-your-questions-answered-updated/)
- [TechTimes — Texas SB 2420 active](https://www.techtimes.com/articles/318041/20260609/texas-app-store-age-verification-active-sb-2420-ends-anonymous-access-developers-face-10k-penalty.htm)
- [ASO World — Utah age verification developer guide](https://marketingtrending.asoworld.com/en/news/utah-app-store-age-verification-the-may-6-deadline-just-changed-what-developers-need-to-know-right-now/)
- [Apple — App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Apple — Design safe and age-appropriate experiences (Kids)](https://developer.apple.com/kids/)
- [Google AdMob iOS — Targeting](https://developers.google.com/admob/ios/targeting)
- [Google — GADRequestConfiguration reference](https://developers.google.com/admob/ios/api/reference/Classes/GADRequestConfiguration)
- [godot-admob issue #143 — Google Mobile Ads 13 APIs](https://github.com/godot-mobile-plugins/godot-admob/issues/143)
- [Apple — Adding a privacy manifest](https://developer.apple.com/documentation/bundleresources/adding-a-privacy-manifest-to-your-app-or-third-party-sdk)
- [Godot docs — Exporting for iOS (4.7)](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_ios.html)
- [Godot forum — Godot 4.6.2 + Xcode 26.4 device launch fails](https://forum.godotengine.org/t/godot-4-6-2-xcode-26-4-physical-ios-device-launch-fails/138380)

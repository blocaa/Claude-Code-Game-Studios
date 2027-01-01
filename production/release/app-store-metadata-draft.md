# Sweep Bots! — App Store Connect Metadata (Draft)

> A draft to finalize in submission week (M4). Values in `<angle brackets>` are placeholders.
> Character limits are Apple's. Requirements and sources: `app-store-readiness.md`.

## Listing text

| Field | Limit | Draft |
|---|---|---|
| App name | 30 | `Sweep Bots! Robot Cleaner` (check availability; fallback `Sweep Bots: Clean Up Rush`) |
| Subtitle | 30 | `Build a bot. Clean the house!` |
| Primary category | — | Games › Family (secondary: Games › Casual) |
| Kids Category | — | **Not opted in** (see readiness §2.5) |
| Keywords | 100 | `robot,vacuum,cleaning,maze,kids,family,puzzle,arcade,dust,customize,cute,bot,room,tidy,combo` |
| Promotional text | 170 | `New bots, new rooms! Build your own robot vacuum, slurp up every crumb, dodge the cat and chain sparkly combos.` |
| Copyright | — | `2027 <Legal name or company>` |
| Support URL | — | `<https://… support page>` |
| Privacy policy URL | — | `<https://… privacy policy>` |
| Marketing URL | — | optional |

### Description (≤ 4000)
```
Build your very own robot vacuum and clean up the messiest house ever!

SWEEP, SLURP, SPARKLE
Steer your bot through room-mazes full of crumbs, dust bunnies and glitter. Chain pickups together for big sparkly combos and earn up to three stars on every level.

MAKE IT YOURS
Pick a round, D-shaped or square bot. Paint it, add a bumper, a side brush, a sensor turret, eyes and a colorful trail. Every level earns coins for new parts.

WATCH OUT!
Curious cats, rolling socks, tangly cables and sneaky spills. Grab power-ups like Turbo Suction and Mop Mode, and head back to the dock when your battery runs low.

MADE FOR FAMILIES
• One-finger controls, no reading needed
• No accounts, no chat, no personal info collected
• Free to play. Optional videos give bonus coins, and you always choose to watch them.
• Parent-protected settings and links

<Worlds and level count at launch>
```

## Screenshot shot list (iPhone 6.9" and iPad 13")
1. Hero: a colorful bot mid-combo in the Kitchen, with caption "Slurp up every crumb!"
2. Garage customization screen: "Build your own robot!"
3. Cat chase / hazard moment: "Dodge the cat!"
4. Power-up in action (Turbo Suction): "Super-suction power-ups"
5. World map: "Clean house after house"
6. 3-star results screen: "Earn stars & new parts"

Each screenshot needs a retained copy in `production/qa/evidence/` per the studio's UI standard.

## Age-rating questionnaire — draft answers (expected result: 4+)
| Topic | Answer |
|---|---|
| Cartoon or fantasy violence | None (hazards bump the bot; nothing is hurt) |
| Realistic violence, horror, mature themes, sexual content, profanity, drugs/alcohol/tobacco | None |
| Simulated gambling / loot boxes with paid currency | None (the daily mystery part box is free, earned or ad-rewarded, and has no purchase option) ⚠️ re-check if IAP is added |
| User-generated content | No |
| Social media / messaging / chat | No |
| Unrestricted web access | No |
| Advertising | Yes: rewarded video ads only, child-directed for under-13 players |
| In-app purchases | No (v1) |
| Age assurance / parental controls | Uses Apple's Declared Age Range; parental gate protects settings and link-outs |

⚠️ The live questionnaire wording changes. Answer the questions Apple actually shows.

## App Privacy label — draft
Based on no accounts, local saves only, and the AdMob SDK. **Confirm against Google's current "Data disclosure for Apple's App Privacy" page for the Mobile Ads SDK.**

| Data type | Collected? | Linked to user? | Used for tracking? | Purpose |
|---|---|---|---|---|
| Device ID (IDFA) | Only for 13+ who allow ATT | No | Yes (13+ opt-in only) | Third-party advertising |
| Product interaction | Yes (by AdMob) | No | No | Third-party advertising, analytics |
| Advertising data | Yes (by AdMob) | No | No | Third-party advertising |
| Crash / performance data | Yes (by AdMob) | No | No | App functionality |
| Coarse location | Yes (IP-derived, by AdMob) | No | No | Third-party advertising |
| Contact info, health, financial, photos, contacts, messages, precise location, identifiers for accounts | **Not collected** | — | — | — |

## Review notes for Apple (draft)
```
Sweep Bots! is a family game. There is no login and no account.

Age: On first launch, the app requests the user's age range via Apple's Declared Age Range API.
If unavailable, a neutral birth-year picker is shown. Only the age bucket is stored, on device.
Players under 13 receive child-directed, G-rated, non-personalized ads and never see the ATT prompt.

Ads: Only opt-in rewarded videos ("Watch a video for 2x coins?") after a level or from the daily box.
No ads appear during gameplay or without the player tapping.

Parental gate: Settings, the privacy policy link and any external links are behind a math-question gate.
Answer: <shown on screen>.

To test ads: finish Level 1-1, then tap "2x Coins".
```

## Export compliance
- Uses encryption? **Only standard OS-provided encryption (HTTPS)** → exempt.
- Info.plist: `ITSAppUsesNonExemptEncryption = NO`.

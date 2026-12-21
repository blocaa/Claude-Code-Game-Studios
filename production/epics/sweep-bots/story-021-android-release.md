# Story 021: Android release for Google Play

> **Epic**: Sweep Bots! MVP
> **Status**: In Progress
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: N/A (minimal — no control manifest)
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/game-brief.md`
**Requirement**: Owner decision 2026-12-21: release Sweep Bots! on Google Play as an Android app. Android only, no iPhone for now. New work after the brief's build order.

**ADR Governing Implementation**: N/A (minimal — no ADRs)
**ADR Decision Summary**: N/A (minimal — no ADRs)
**ADR Version**: N/A (minimal — no ADRs)

**Engine**: Godot 4.7 | **Risk**: HIGH
**Engine Notes**: none (no ADR engine-compatibility analysis at minimal). Check `docs/engine-reference/godot/` before using Android export or lifecycle APIs; the 4.7 Android docs are the source for tool versions.

**Control Manifest Rules (this layer)**: N/A (minimal — no control manifest)

---

## Acceptance Criteria

- [ ] **Tools.** The JDK (OpenJDK 17), the Android SDK parts and the Godot 4.7.2 Android export templates are installed only after the owner says yes. The templates are checked against Godot's published checksums. The Android build template is installed and `android/build/` stays out of git.
- [ ] **Preset.** An "Android" export preset: Android App Bundle (.aab), Use Gradle Build on, arm64-v8a and armeabi-v7a, package `com.bmangat.sweepbots`, name "Sweep Bots!", version code 1, version name 1.0.0, target SDK 36 or higher (Godot 4.7.2 confirmed to build with it), portrait only, immersive mode on, app-data backup off.
- [ ] **No permissions.** The final manifest in the built AAB has no INTERNET permission or any other permission. Keystore passwords are stored in `.godot/export_credentials.cfg` (confirmed git-ignored), never in `export_presets.cfg`.
- [ ] **Signing.** The owner gets the exact `keytool` command for an upload keystore outside the project (for example `C:\Users\Blal\keys\sweepbots-upload.jks`) and a reminder to back it up. No password is ever printed, committed or copied.
- [ ] **Icons.** Launcher icons made from the game's own default bot: 192 × 192 main icon, 432 × 432 adaptive foreground and background layers, and a monochrome layer.
- [ ] **Store images.** A 512 × 512 Play icon, a 1024 × 500 feature graphic and 4 to 6 phone screenshots in `production/marketing/play/`; any screenshot showing something no longer in the game is remade.
- [ ] **Phone behaviour.** The Android back button goes from a level to the level list, and on the room screen asks before quitting. Music and sounds pause when the app goes to the background and return with it. Nothing important sits under a camera cutout or the gesture bar. The steering pad and menus work with a finger.
- [ ] **Store text.** `production/store/privacy-policy.md` and `production/store/play-listing.md` exist and match the build as shipped.
- [ ] **Builds.** A debug APK the owner can install on a Samsung over USB, with steps for turning on USB debugging and installing it. A signed release AAB once the owner's keystore is set, with its path and size reported.
- [ ] **Checks.** The existing level checks and the 005, 006 and 007 regressions still pass; the release AAB targets API 36 and supports 16 KB memory pages; the final report says plainly what was tested on a real phone and what was not.

---

## Implementation Notes

- Nothing is uploaded and nothing is pushed. No ads, analytics, accounts or internet use. Ask the owner before each install (JDK, SDK, templates) and before any download.
- Keystore file stays outside the project. The owner types every password; never read or log `.godot/export_credentials.cfg`.
- `export_presets.cfg` is committed on purpose (Web preset); the Android preset added to it must hold no passwords.
- Phone behaviour belongs in the audio router and the game flow (screen changes through `GameFlow` signals), not in gameplay code. Values (fade times and similar) come from config.
- Tool versions come from Godot's 4.7 "Exporting for Android" page: OpenJDK 17, platform-tools 35+, build-tools 35.0.1, platforms android-35 (plus android-36 for the target), CMake 3.10.2.4988404, NDK 28.1.13356709.
- Google Play requires new apps to target API 36 from 2026-08-31. 16 KB memory-page support is required for apps targeting API 35 or higher (updates blocked from 2027-02-01).

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- iPhone and the App Store
- Ads, analytics, accounts, in-app purchases, any internet use
- Uploading anything to Google Play Console (the owner does this)
- Pushing to GitHub or opening pull requests
- Committing without the owner saying so

---

## Files

- `export_presets.cfg` (new presets "Android" release AAB and "Android Debug APK"; no passwords)
- `project.godot` (quit_on_go_back=false; ETC2/ASTC texture import on, required for Android)
- `.gitignore` (android/build/, signing keys and credentials)
- `src/audio/audio_router.gd` (pause and resume sounds when the app goes to the background)
- `src/gameplay/level/game_flow.gd`, `src/gameplay/level/level.gd` (back-button routing, quit confirm, safe-area refresh)
- `src/gameplay/level/back_input.gd` (new: Android back / Escape to one signal)
- `src/config/phone_config.gd`, `src/config/phone_config.tres` (new: safe-area margins)
- `src/ui/common/safe_area.gd`, `src/ui/common/quit_confirm.gd` (new)
- `src/ui/level_select/level_select.gd`, `src/ui/garage/garage.gd`, `src/ui/hud/hud.gd` (safe-area margins)
- `tools/make_android_icons.gd` (new: launcher icons, Play icon, feature graphic)
- `tools/build_release_aab.ps1` (new: builds the signed AAB; asks for the password, never stores it)
- `assets/icons/` (new: main, adaptive foreground, background and monochrome icons)
- `production/marketing/play/` (new: Play icon, feature graphic, 6 screenshots)
- `production/store/` (new: privacy-policy.md, play-listing.md, android-release-steps.md)
- `production/qa/evidence/story-021-android-release/` (check logs, screenshots, stamp)

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: tests waived at `qa.level: minimal`; a run result, plus the manifest and 16 KB check logs and retained screenshots of the store images and the phone-behaviour screens
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sweep-bots/story-020-lobby-music.md`
- Unlocks: none

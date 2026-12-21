# Sweep Bots! on Google Play: your steps

Everything here is yours to run. Nothing is uploaded or pushed for you. Passwords are typed by you and never saved in the project.

## 1. Try it on your Samsung (debug APK)

The debug build is `build\android\sweep-bots-debug.apk` in the project folder.

1. On the phone: Settings > About phone > Software information, then tap **Build number** 7 times. Enter your PIN if asked.
2. Settings > Developer options > turn on **USB debugging**.
3. Plug the phone into the PC with a USB cable that carries data. On the phone, set USB mode to **File transfer** if it asks. Tap **Allow** on "Allow USB debugging?" (tick "Always allow from this computer").
4. In PowerShell, check the phone shows up:

```powershell
& "C:\Users\Blal\Android\Sdk\platform-tools\adb.exe" devices
```

5. Install the game (it replaces an earlier debug install and keeps its save):

```powershell
& "C:\Users\Blal\Android\Sdk\platform-tools\adb.exe" install -r "C:\Users\Blal\Projects\SweepBots\.claude\worktrees\robot-vacuum-maze-game-a09722\build\android\sweep-bots-debug.apk"
```

6. Open **Sweep Bots!** from the app drawer. Things worth checking: the first tap starts the music, the Android back button on a level / the level list / the room screen (it should ask before quitting), pressing Home and coming back (sound pauses and returns), and nothing hidden behind the camera hole or gesture bar.

The debug build is signed with a debug key. Before you install the Play Store version, uninstall this one, because Google Play signs with a different key.

## 2. Make your upload keystore (once)

This is the key that proves uploads to Google Play are yours. **Back it up** (a USB stick and a cloud drive you trust). If you lose it you have to ask Google to reset the upload key, which takes days. Never put it inside the project folder.

Use letters and numbers only for the password (Godot can fail on other characters) and write it in your password manager.

```powershell
New-Item -ItemType Directory -Force "C:\Users\Blal\keys"
```

```powershell
& "C:\Users\Blal\Android\jdk-17.0.21.1+2\bin\keytool.exe" -genkeypair -v -keystore "C:\Users\Blal\keys\sweepbots-upload.jks" -alias sweepbots-upload -keyalg RSA -keysize 2048 -validity 10000
```

keytool asks for a password (twice), then your name and organisation details (any values are fine; they are not shown to players), then asks `Is ... correct?` (type `yes`). If it asks for a separate key password, press Enter to reuse the keystore password. Godot needs the two to be the same.

## 3. Build the signed release AAB

Run the build script I wrote. It asks for the keystore password in your window, signs the bundle and leaves nothing behind:

```powershell
cd "C:\Users\Blal\Projects\SweepBots\.claude\worktrees\robot-vacuum-maze-game-a09722"
.\tools\build_release_aab.ps1
```

The bundle is `build\android\sweep-bots.aab`. (Instead of the script you can also fill in Project > Export > Android > Keystore > Release with the path, `sweepbots-upload` as the user, and the password. Godot keeps the password in `.godot\export_credentials.cfg`, which git ignores.)

Tell me when it has built and I will check its manifest, target API level and 16 KB page alignment.

## 4. Still yours in Google Play Console

- Create the app: name Sweep Bots!, Game, Free.
- Fill in the Store listing from `production/store/play-listing.md`, with the images in `production/marketing/play/`.
- Publish `production/store/privacy-policy.md` on a public web page and paste the address in Play Console (fill in your name, date and support email first).
- Answer App content: ads (No), content rating questionnaire, target audience (choosing any age under 13 applies Google's Families policy), Data safety (no data collected, none shared), and the other declarations listed in the listing draft.
- Turn on **Play App Signing** when you create the first release, then upload `sweep-bots.aab` to a testing track first. New personal developer accounts must usually run a closed test with a minimum number of testers for a minimum number of days before production; check the current rule in Play Console.
- Version code 1 can only be used once. The next upload needs version code 2 (Project > Export > Android > Version > Code).

---
name: run-on-emulator
description: Launch Math City on the Android emulator and drive it (tap, screenshot, look) to visually verify a change. Use when asked to run the app, screenshot it, place buildings, or confirm a UI/Flame-canvas change works on a real device — not just `flutter test`. Android-emulator-specific; the steps below are verified for this repo.
---

# Run Math City on the Android emulator

The recipe below is verified for this machine. Follow it instead of a bare
`flutter run` — several non-obvious steps bite otherwise.

## 0. Pre-flight: clear the iCloud `* N.*` duplicate-file pollution

This repo lives under `~/Documents`, which is iCloud-synced. Finder/iCloud
periodically creates duplicate files with a ` N` suffix — and it keeps
counting, so you get `kernel_blob 2.bin` … `kernel_blob 8.bin`, plus
extensionless ones like `.dart_tool/flutter_build 3`. Two distinct
failures:

- A stray `… 2.so` under `build/` makes the Android Gradle build fail at
  `:app:packJniLibsflutterBuildDebug` ("Could not add file … to ZIP").
- Duplicate `flutter_assets` get packaged **into the APK**, bloating it
  (274 MB instead of 90 MB — six copies of the 67 MB `kernel_blob.bin`)
  until installs die with `INSTALL_FAILED_INSUFFICIENT_STORAGE`.

If you've just pulled/synced, or a build fails with `packJniLibs` / ZIP /
insufficient-storage, clean it first:

```sh
flutter clean
find . -path ./.git -prune -o \( -name '* [0-9].*' -o -name '* [0-9]' \) -delete
```

(`flutter clean` alone is not enough — it misses `.dart_tool/`. Verify the
APK is ~90 MB, not ~270 MB; if it's still fat, re-run the `find`. Nothing
tracked by git ever matches these patterns, so the delete is safe.)

(`flutter clean` wipes `build/`; the `find` sweeps `.dart_tool/` and any
tracked tree. Both are safe — only generated/duplicate files match.)

## 1. Confirm the emulator is up, find `adb`

```sh
flutter devices            # expect: sdk gphone64 arm64 • emulator-5554
ADB="$HOME/Library/Android/sdk/platform-tools/adb"   # adb is NOT on PATH
"$ADB" devices
```

If no emulator is listed, start one with `flutter emulators --launch <id>`
(`flutter emulators` lists them) and wait for `"$ADB" wait-for-device`.

## 2. Launch in the background, poll the log

`flutter run` is long-lived — run it detached and tail its log; don't block
on it.

```sh
flutter run -d emulator-5554 > /tmp/mathcity_run.log 2>&1 &
```

Poll until ready (first Android build ~1–3 min; warm rebuilds ~1 min):

```sh
for i in $(seq 1 90); do
  grep -qiE "Dart VM Service|Flutter run key commands|Syncing files" /tmp/mathcity_run.log && { echo READY; break; }
  grep -qiE "BUILD FAILED|assembleDebug failed|^Error:" /tmp/mathcity_run.log && { echo FAILED; break; }
  sleep 10
done
tail -15 /tmp/mathcity_run.log
```

`FAILED` with a `packJniLibs` line → go back to step 0 and relaunch.

## 3. Screenshot — file + pull, not `exec-out`

`adb exec-out screencap -p > file.png` returns **0 bytes** on this setup.
Use the file-then-pull form:

```sh
"$ADB" -s emulator-5554 shell screencap -p /sdcard/mc.png
"$ADB" -s emulator-5554 pull /sdcard/mc.png /tmp/mc.png
```

Then **Read `/tmp/mc.png`** — actually look at it. A blank/garbled frame
means the app didn't render; don't proceed on faith.

The screen is **1080×2400** and screenshots are 1:1, so a feature's pixel
coordinates in the screenshot are the exact `input tap` coordinates.

## 4. Drive it

```sh
"$ADB" -s emulator-5554 shell input tap <x> <y>   # tap
"$ADB" -s emulator-5554 shell input swipe <x1> <y1> <x2> <y2> 300   # drag/pan
```

Tap → screenshot → look → repeat. Coordinates from the screenshot you just
read.

### Getting to the city (the usual target)

1. **Player picker** (first screen): tap a player **card body** (e.g. avatar
   face ~`380,770` for the left card) — not the green edit pencil at the
   card's top-right. Prefer a player that already has a coin balance so you
   can place buildings without grinding questions first.
2. **"My City" screen** opens with the isometric board. The bottom strip is
   the build catalog (Mayor's office, Single home, Apartment, School, …).
3. **Place a building:** tap a catalog card (it gets a teal border) → tap an
   empty grass tile. Cost is deducted from the coin balance shown top-right
   (the city debug sheet's `+600 coins` / `+3600 coins` buttons fund this).
   Buildings with sprite art render the PNG; the rest show the colored
   box + emoji placeholder.
4. Different tiles of the same building type show different sprite variants
   (variant is picked deterministically per tile), useful for eyeballing the
   art pipeline.

## 5. Clean up

```sh
"$ADB" -s emulator-5554 shell rm -f /sdcard/mc.png
```

Leave the app running (cheap hot-reload target) or quit with `q` in the
`flutter run` session. The emulator itself can stay up between runs.

## iOS simulator (verified 2026-10-01, Xcode 27 / Flutter 3.41.7)

The Android recipe above does not apply; this does.

```sh
xcrun simctl list devices available | grep -E "iPhone|iPad"   # pick a udid
xcrun simctl boot <udid>; open -a Simulator
caffeinate -dims flutter run -d <udid> --debug   # background it, poll the log
xcrun simctl io <udid> screenshot shot.png        # no adb involved
```

- **Use `flutter run -d <udid>`, not `flutter build ios --simulator`.** The
  two-architecture simulator build fails in Flutter's own packaging step:
  Xcode 27's `lipo` rejects `-verify_arch arm64 x86_64` ("requires exactly
  one input file"). A run targeted at a booted device builds only the
  active arch and passes.
- **The harness needs no `adb forward`** — the simulator shares the Mac's
  loopback, so `curl http://127.0.0.1:8081/ping` works directly. But a
  leftover Android forward holds that port on the Mac and the app logs
  `could not bind 8081`; run `adb forward --remove tcp:8081` first, then
  `xcrun simctl terminate <udid> com.quarup.mathCity && xcrun simctl launch
  <udid> com.quarup.mathCity`. Only one app at a time can own the port, so
  close the iPhone app before probing the iPad one.
- **`build/` must live outside iCloud.** iCloud stamps `com.apple.FinderInfo`
  and `com.apple.fileprovider.*` xattrs on files under the synced repo and
  codesign fails with "resource fork, Finder information, or similar
  detritus not allowed". On this machine `build/` is a symlink to
  `~/Library/Caches/math_city/build`; if it is ever a real directory again,
  recreate the symlink (`xattr -cr` does not remove the fileprovider
  attribute).
- **Switching between a real device and the simulator needs a cache
  clear.** After `flutter build ios --release` for a device, the next
  simulator run reuses the device build of `objective_c.framework` and the
  home screen shows "Couldn't resolve native function … incompatible
  platform (have 'iOS', need 'iOS-simulator')". The same applies in the
  other direction. Clear the stamps and rebuild (not `flutter clean`,
  which would remove the `build` symlink):
  `rm -rf .dart_tool/flutter_build build/native_assets/ios build/ios/Debug-iphonesimulator build/ios/iphonesimulator`
  (for a device build, also `build/ios/Release-iphoneos build/ios/iphoneos`).
- **Deployment floor is iOS 15** (Xcode 27 rejects lower). The Podfile's
  `post_install` lifts every plugin pod to 15 too; keep it in step with
  `IPHONEOS_DEPLOYMENT_TARGET` in `Runner.xcodeproj`.
- There is no `simctl` tap. AppleScript taps need Accessibility permission
  for the terminal, which is not granted; drive screens through the harness
  and leave the city for a manual look.

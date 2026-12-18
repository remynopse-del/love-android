# Starlink integration notes: LÖVE Android

## Role

This repository is the native Android packaging/runtime path for LÖVE games. It is not an on-device authoring IDE; Starlink uses Love2Droid for phone-first editing and this repository for reproducible Android APK/AAB builds.

## Verified current upstream build configuration

Checked against the fork's `main` branch on 2026-12-18:

- Gradle wrapper: 9.6.0.
- Android Gradle Plugin: 9.5.0.
- Java: 17 (also used by upstream CI).
- Android compile SDK and target SDK: 37.
- Minimum SDK: 24.
- Android NDK: 30.0.16248370 (pinned in `app/build.gradle`).
- CMake: 3.21.0 or later.
- ABI filters: `armeabi-v7a`, `arm64-v8a`, and `x86_64`.
- Upstream CI checks out recursive submodules before building; this is mandatory for native libraries.

**Documentation discrepancy:** the current upstream README quick-start still mentions SDK API 34 and NDK 26.1.10909125, but the checked-in Gradle configuration now pins compile SDK 37 and NDK 30.0.16248370. Treat the build files and CI workflow as authoritative until upstream README is reconciled.

## Game embedding

The current upstream README supports either:

1. Loose game files in `app/src/embed/assets/`, with `main.lua` at that directory's root (preferred); or
2. A `.love` archive named exactly `game.love` in that directory.

Starlink uses loose source files for the first APK build so CI can package the exact tested Lua source without a binary transfer step.

## Build variants and CI

- APK: `./gradlew assembleEmbedNoRecordRelease`.
- AAB: `./gradlew bundleEmbedNoRecordRelease`.
- Upstream CI uses Java 17, initializes submodules, builds normal debug/release, and creates embed AAB variants.
- Release APK output is unsigned; signing must be performed separately with a protected keystore. Never commit keystores or signing credentials.
- The main manifest declares INTERNET, VIBRATE, BLUETOOTH and RECORD_AUDIO.

## Starlink application settings

For the isolated prototype build branch:

- Display name: `Starlink Touch Runner`.
- Application ID: `org.starlink.touchrunner`.
- Orientation: `portrait`.
- Version: `0.1.0`, code `1`.

These are prototype identifiers and must be checked for uniqueness before any public release.

## Permission hardening

The `noRecord` product flavor now has an overlay manifest at `app/src/noRecord/AndroidManifest.xml` that removes `android.permission.RECORD_AUDIO` from the merged manifest. This is intentional: the Starlink prototype has no microphone feature and should not prompt for microphone access.

The Release CI path includes a manifest assertion after `assembleEmbedNoRecordRelease`. It locates the merged manifest and fails the build if `RECORD_AUDIO` remains. This assertion has been committed but is **not yet executed** because the fork currently reports zero Actions runs. Other inherited permissions (including INTERNET, VIBRATE and BLUETOOTH) still require review against the final merged manifest and actual runtime needs.

## Validation gates

1. Pin the upstream commit and every submodule SHA before building.
2. Build the no-record embed variant first.
3. Inspect APK metadata, merged manifest, permissions, package ID, version, ABI/native libraries, zip alignment and signing state.
4. Install and run on physical Android hardware; verify touch input, lifecycle pause/resume, save persistence and portrait layout.
5. Keep release signing keys outside the repository and CI logs.

## Starlink APK implementation branch

This branch embeds the tested demo directly:

- `app/src/embed/assets/main.lua`
- `app/src/embed/assets/conf.lua`
- Regression suite: `tests/starlink/test_game.lua`
- Gradle properties set app name Starlink Touch Runner, ID org.starlink.touchrunner, portrait orientation, version 0.1.0, code 1.
- CI Release job includes `assembleEmbedNoRecordRelease` and uploads the expected unsigned APK path as `starlink-touch-runner-unsigned.apk`.
- The no-record flavor removes microphone permission and CI checks the merged manifest.

## Current status

The Love2Droid source has passed Lua 5.1 syntax validation, headless gameplay regression tests (including background/focus timer suspension with manual resume required after focus returns) and `.love` archive packaging. The same regression suite is mirrored under `tests/starlink` and wired to run before the Android Gradle build.

The Android embedding source, microphone-permission overlay, and CI checks are committed, but no Android APK has yet been built, signed or installed. The fork Actions API returned zero workflow runs for the Starlink branch; enable Actions for the fork before treating the build as verified.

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

Starlink will use loose source files for the first APK build so CI can package the exact tested Lua source without a binary transfer step.

## Build variants and CI

- APK: `./gradlew assembleEmbedNoRecordRelease`.
- AAB: `./gradlew bundleEmbedNoRecordRelease`.
- Upstream CI uses Java 17, initializes submodules, builds normal debug/release, and creates embed AAB variants.
- Release APK output is unsigned; signing must be performed separately with a protected keystore. Never commit keystores or signing credentials.
- The main manifest currently declares INTERNET, VIBRATE, BLUETOOTH and RECORD_AUDIO. The no-record flavor should be used for this game; inspect the merged manifest and final APK permissions before distribution.

## Starlink application settings

For the isolated prototype build branch, use:

- Display name: `Starlink Touch Runner`.
- Application ID: `org.starlink.touchrunner`.
- Orientation: `portrait`.
- Version: `0.1.0`, code `1`.

These are prototype identifiers and must be checked for uniqueness before any public release.

## Validation gates

1. Pin the upstream commit and every submodule SHA before building.
2. Build the no-record embed variant first.
3. Inspect APK metadata, merged manifest, permissions, package ID, version, ABI/native libraries, zip alignment and signing state.
4. Install and run on physical Android hardware; verify touch input, lifecycle pause/resume, save persistence and portrait layout.
5. Keep release signing keys outside the repository and CI logs.

## Starlink APK implementation branch

This branch now embeds the tested demo directly:

- app/src/embed/assets/main.lua
- app/src/embed/assets/conf.lua
- Gradle properties set app name Starlink Touch Runner, ID org.starlink.touchrunner, portrait orientation, version 0.1.0, code 1.
- CI Release job includes assembleEmbedNoRecordRelease and uploads the expected unsigned APK path as starlink-touch-runner-unsigned.apk.

The current fork Actions API returned no workflow runs for this branch. The workflow file and build task are committed, but a successful APK build is not confirmed. If Actions remain absent, enable GitHub Actions for this fork and run the workflow.

## Current status

The Love2Droid source has passed Lua 5.1 syntax validation, headless gameplay regression tests (including background/focus timer suspension with manual resume required after focus returns) and .love archive packaging. The same current regression suite is mirrored under tests/starlink and wired to run before the Android Gradle build. The Android embedding source and CI build path are committed, but no Android APK has yet been built, signed or installed.

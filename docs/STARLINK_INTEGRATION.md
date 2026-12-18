# Starlink integration notes: LÖVE Android

## Role

This repository is the lower-level Android packaging/runtime path for LÖVE games. It is not an on-device authoring IDE; Starlink uses Love2Droid for phone-first editing and this repository as a separately evaluated APK packaging option.

## Confirmed upstream workflow

- Clone with recursive submodules; missing native submodules can lead to missing `liblove.so`.
- Upstream README currently documents JDK 17, CMake 3.21+, Android SDK API 34 and NDK 26.1.10909125.
- For embedding a game, place the loose game files under `app/src/embed/assets/` with `main.lua` at the root, or place a `.love` archive there as `game.love`.
- The README documents `assembleEmbedNoRecordRelease` / `assembleEmbedRecordRelease` for APKs and corresponding `bundleEmbed...` tasks for AABs.

## Starlink validation gates

1. Pin the upstream commit and every submodule SHA before building.
2. Confirm current build task names against Gradle task listing; do not assume older wiki examples still apply.
3. Build a no-record debug/test variant first. Do not run store upload or release distribution tasks.
4. Verify manifest permissions, application ID, version metadata, ABIs, native libraries, zip alignment and signing certificate.
5. Install and run the same sample game on physical Android hardware.
6. Keep release keystores outside the repository and CI logs.

## Current limitation

This branch adds integration documentation only. No APK has been built and no device test is claimed.

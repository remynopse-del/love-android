# Starlink Android Build Status

## Target
- App: Starlink Touch Runner
- Application ID: org.starlink.touchrunner
- Version: 0.1.0 (version code 1)
- Orientation: portrait
- Variant: embedNoRecordRelease
- Expected output: unsigned APK at app/build/outputs/apk/embedNoRecord/release/app-embed-noRecord-release-unsigned.apk

## Build workflow
The GitHub Actions workflow is `.github/workflows/main.yml`.
It supports push, pull request, and manual workflow dispatch events.

The workflow runs the embedded Lua 5.1 regression tests, builds Android variants, checks that the no-record merged manifest does not contain RECORD_AUDIO, and uploads the unsigned Starlink APK as an artifact.

## Current verification
- Workflow YAML is present on `starlink/android-apk`.
- The no-record manifest overlay removes RECORD_AUDIO.
- The workflow contains a merged-manifest check for RECORD_AUDIO.
- The embedded game and regression test files are present.
- No workflow run has yet been returned by the GitHub Actions runs API for this branch.
- No APK has been produced or device-tested as part of this build.

## Manual build
1. Open the repository's Actions tab.
2. Select the `build` workflow.
3. Choose `Run workflow` and select `starlink/android-apk`.
4. Open the resulting run and wait for both matrix jobs to finish.
5. Download the `starlink-touch-runner-unsigned.apk` artifact from the successful Release job.

The APK is unsigned. Do not install it as a trusted release until it has been signed with a securely managed release key. Never commit a keystore or signing credentials to the repository.

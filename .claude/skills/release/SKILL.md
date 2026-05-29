---
name: release
description: Package a distributable Timebar.app and zip via script/package_release.sh. Use when asked to build a release, package the app, or produce a shippable artifact.
disable-model-invocation: true
---

# Package a Timebar release

Produces `dist/Timebar.app` and `dist/Timebar-macos.zip` from a release build. v1 uses ad-hoc signing for local inspection only — Developer ID signing and notarization are not wired up yet, so these artifacts are not yet for public distribution.

## Steps

1. **Always dry-run first** to build, stage, and verify the bundle without writing the zip:
   ```bash
   ./script/package_release.sh --dry-run
   ```
   This runs a release build (`swift build -c release`) and checks every required Info.plist key. If any check FAILs, report it and stop — do not produce a real package.
2. Show the user the dry-run result (the PASS/FAIL checks and intended artifact paths) and confirm they want the actual zip before continuing.
3. On confirmation, create the artifacts:
   ```bash
   ./script/package_release.sh
   ```
4. Report the final paths (`dist/Timebar.app`, `dist/Timebar-macos.zip`). Note that the bundle is ad-hoc signed only — flag this if the user intends to distribute it, since unsigned/un-notarized apps trip Gatekeeper on other machines.

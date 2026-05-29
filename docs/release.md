# Release Notes

Timebar is currently pre-release.

## Local Build And Verification

```bash
swift test
swift build
./script/build_and_run.sh --verify
./script/package_release.sh --dry-run
```

`script/build_and_run.sh` stages and launches `dist/Timebar.app`; it does not
launch the raw SwiftPM executable. Use `--telemetry` for bundle diagnostics and
`--logs` to stream unified logs for the running app process.

## Local Release Packaging

```bash
./script/package_release.sh --dry-run
./script/package_release.sh --verify-bundle
./script/package_release.sh
```

Expected local artifacts:

- `dist/Timebar.app`
- `dist/Timebar-macos.zip`

The dry-run validates bundle structure, required `Info.plist` keys, executable
bit, code-signing status, and intended artifact paths without writing the zip.
Build, staging, or bundle verification failures make the dry-run fail nonzero.
Developer ID signing and notarization are not implemented for v1 local
packaging; add them before publishing downloadable binaries.

## Screenshot And Visual QA Evidence

The app UI exists, but no manual screenshots have been recorded yet. Save visual
QA evidence under `docs/screenshots/` and record exact pass/fail notes here
before public binary release.

Keyboard notes for manual QA:

- `t`: jump to the current home hour.
- Left Arrow / Right Arrow: move the selected hour backward or forward.
- Return in the add-timezone search field: add the first visible result.
- Slash-to-focus search is intentionally deferred until the app has a first
  command/menu pass.

Planned screenshots:

- `docs/screenshots/grid-seeded-zones.png`
- `docs/screenshots/add-remove-reorder.png`
- `docs/screenshots/settings-date-navigation.png`
- `docs/screenshots/light-mode.png`
- `docs/screenshots/dark-mode.png`

## Naming And Publication Checks

Before public GitHub publication, run and record:

```bash
gh search repos timebar --limit 10 || true
brew search timebar || true
```

Also do a manual macOS app-name collision check before publishing binary
downloads. These checks are practical collision checks, not legal clearance. If
`Timebar` is confusingly occupied, keep the repo private/local and choose a new
public name before release.

## Public Release Target

The first public release should include a signed and notarized macOS app zip,
checksums, and source archive. Do not publish bundled assets that are not owned
by the project.

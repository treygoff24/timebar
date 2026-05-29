# Timebar

Timebar is an open-source native macOS menu bar app for quick visual timezone alignment. Your local timezone is auto-detected and pinned as the home row, and you add whichever other zones you care about.

Current status: pre-release implementation. The app is a SwiftPM macOS 13+ SwiftUI app with no third-party runtime dependencies.

## Screenshot

Screenshots will be added under `docs/screenshots/` after the first manual visual QA pass.

## Features

- Menu-bar-only macOS app using a popover-style SwiftUI window.
- Your local system timezone auto-detected and pinned as the non-removable home row.
- Seeded starter rows for San Francisco, New York, London, and Tokyo.
- DST-aware aligned hourly grid driven by Foundation `TimeZone` and `Calendar` APIs.
- Add, remove, reorder, and persist non-home timezones.
- Day navigation, current-hour reset, and left/right hour navigation.
- Local-first open-source distribution; no accounts, network service, ads, or sync in v1.

## Requirements

- macOS 13 or newer
- Xcode command-line tools with Swift 5.10-compatible SwiftPM

## Build, Run, And Test

```bash
swift test
swift build
./script/build_and_run.sh --verify
```

The run script builds the SwiftPM executable, stages it as `dist/Timebar.app`, ad-hoc signs the local bundle when possible, and launches the `.app` bundle. It intentionally does not launch the raw SwiftPM executable.

Useful diagnostics:

```bash
./script/build_and_run.sh --verify --telemetry
./script/build_and_run.sh --logs
```

## Release Packaging

Dry-run the release bundle checks without writing a zip:

```bash
./script/package_release.sh --dry-run
```

Create the local release zip:

```bash
./script/package_release.sh
```

The release script creates `dist/Timebar.app` and `dist/Timebar-macos.zip`. v1 packaging uses ad-hoc signing for local inspection; Developer ID signing and notarization are future release steps before publishing downloadable binaries.

## Non-Affiliation

Timebar is not affiliated with, endorsed by, or sponsored by WorldTimeBuddy. It may follow the general product pattern of timezone alignment, but the code, UI, text, and assets are original to this project.

## Contributing

Keep the project public-safe: do not add proprietary assets, scraped website code, private credentials, or non-redistributable data. Run the relevant Swift tests and packaging dry-run before proposing release changes.

## License

MIT. See `LICENSE`.

# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Timebar is a menu-bar-only macOS app (SwiftPM, SwiftUI, macOS 13+) that shows a DST-aware timezone alignment grid. No third-party runtime dependencies — Foundation + SwiftUI only.

## Build / test / run

- `swift build` / `swift test` — standard SwiftPM. Two targets: `TimebarCore` (pure logic, has the tests) and `Timebar` (the SwiftUI executable). Tests: `TimebarCoreTests`, `TimebarAppTests`. Run one with `swift test --filter <TestCaseName>`.
- **To launch the app, use `./script/build_and_run.sh --verify` — do not run the raw SwiftPM binary.** The raw executable has no bundle/Info.plist, so `LSUIElement` doesn't apply and it won't behave as a menu-bar app. The script builds, stages `dist/Timebar.app`, ad-hoc signs, and launches the `.app`. Add `--telemetry` for build/signing/plist diagnostics, `--logs` to stream unified logs.
- Release: `./script/package_release.sh --dry-run` (verify bundle, no zip) then `./script/package_release.sh` (writes `dist/Timebar.app` + `dist/Timebar-macos.zip`). These currently produce an **ad-hoc-signed** bundle for local inspection only. Public distribution is planned as a Developer ID-signed + notarized app via GitHub Releases plus a Homebrew cask — that signing/notarization pipeline is **not wired yet**.
- `Package.swift` declares `swift-tools-version: 5.10`; the local toolchain is newer (Swift 6.x). Keep new code 5.10-compatible unless we deliberately bump the tools version.
- **Lint:** `swiftlint lint --strict` (config in `.swiftlint.yml`). The ruleset is intentionally strict and is the quality gate — keep it clean before considering a change done. `swiftlint --fix` auto-corrects mechanical rules; the analyzer rules (dead code / unused imports) run separately and need a clean build — see the `/lint` skill. `swift format` owns layout, SwiftLint owns correctness/idiom, so they don't overlap.

## Gotchas (things that aren't in the source tree)

- **The Info.plist is synthesized, not checked in.** `script/timebar_bundle.sh` → `write_info_plist()` generates it at build-stage time. Bundle identity (id `com.treygoff.Timebar`, version `0.1.0`, build `1`, `LSUIElement=true`, min macOS 13) lives in that script. To change app version or any plist key, edit `timebar_bundle.sh` — there is no plist file to grep for.
- **The home timezone defaults to the user's current system timezone** (`TimeZone.current`) and is non-removable. Its *identity* is fixed — UUID `00000000-0000-0000-0000-000000000001` + `isHome=true` in `DefaultTimeZones.swift` (`homeID` / `makeHome(for:)`) — and the non-removability, repair-on-load, and "can't re-add home" rules in `TimeZoneListRules` and `TimebarStore` key on that identity, not on a specific city. Respect those rules, don't bypass them. Because home is `TimeZone.current`, tests must derive home-related fixtures from `DefaultTimeZones.home` (or `makeHome(for:)`) rather than hardcoding a city — hardcoding couples the test to whatever zone the machine/CI happens to run in.
- **Don't hand-roll hour math.** All timezone/DST conversion goes through `TimeConversionEngine` (Foundation `Calendar` + `TimeZone`, `en_US_POSIX`). Tests cover spring-forward (skipped hour) and fall-back (repeated hour) — keep them green when touching conversion logic.
- **Preferences persist to `UserDefaults` under key `timebar.userPreferences.v1`** (JSON, ISO8601 dates) via `TimeZonePersistence`. Changing the encoded shape needs a new key + migration, not an in-place edit.

## Conventions

- 2-space indentation. `TimebarCore` types that the app consumes are explicitly `public`.
- Repo is public/open-source-safe: no proprietary assets, scraped code, credentials, or non-redistributable data. Not affiliated with WorldTimeBuddy.
- Solo workflow: the repo is public at `github.com/treygoff24/timebar` (`origin`, default branch `main`). Work on a feature branch; don't push or open PRs unless asked.

---
name: lint
description: Run SwiftLint over Timebar to surface and fix code-quality violations. Use when asked to lint, check code quality, run SwiftLint, or before considering a change done. Covers both the standard lint and the analyzer rules (dead-code / unused-import detection).
---

# Lint Timebar

SwiftLint enforces correctness and idiom here (`.swiftlint.yml`); `swift format` owns layout. The config is intentionally strict — treat violations as a to-do list and prefer fixing the code over disabling a rule.

## Standard lint (fast)

```bash
swiftlint --fix --quiet      # auto-correct the mechanical rules first
swift format --in-place --recursive --configuration .swift-format Sources Tests Package.swift
swiftlint lint --strict      # report what's left; --strict makes any warning a non-zero exit
```

`--strict` is the gate: exit code 0 means clean. Without it, warnings don't fail the command.

To triage what remains, group by rule:

```bash
swiftlint lint --quiet | grep -oE '\(([a-z_]+)\)$' | tr -d '()' | sort | uniq -c | sort -rn
```

## Analyzer rules (dead code, unused imports)

The analyzer rules in `.swiftlint.yml` (`unused_declaration`, `unused_import`, `capture_variable`, `typesafe_array_init`) need a compiler invocation log, so they run separately and require a clean build:

```bash
rm -rf .build
swift build --build-tests -v 2>&1 | grep -E '(^|/)swiftc ' > .build/swiftc.log
swiftlint analyze --quiet --compiler-log-path .build/swiftc.log
```

A clean build is required — an up-to-date build emits no compile commands, so the log comes back empty and the analyzer finds nothing.

Treat analyzer findings as leads, not gospel: this grep-based log capture is approximate, and `unused_import` in particular false-positives on `CoreGraphics`/`Foundation` (it flagged `CoreGraphics` in `AppConstants.swift`, but removing it breaks the build — `CGFloat` needs it). Before acting on an `unused_import` hit, confirm by actually removing the import and running `swift build`.

## When fixing

- `force_unwrapping` in Sources is a real crash risk — replace with `guard let` / `if let` / `??`, not by disabling the rule.
- `no_magic_numbers` — extract to a named constant (see `Sources/TimebarApp/Support/AppConstants.swift` for the existing pattern).
- Always re-run `swift build && swift test` after a batch of fixes; formatting/lint fixes must never change behavior.

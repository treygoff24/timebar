---
name: run-timebar
description: Build, ad-hoc sign, and launch the Timebar menu-bar app for manual verification. Use whenever asked to run, launch, start, or see Timebar in action, or to confirm a change works in the real app (not just tests).
---

# Run Timebar

Timebar is a menu-bar-only app — it must run from a real `.app` bundle (so `LSUIElement` and the synthesized Info.plist apply), never as the raw SwiftPM binary. `script/build_and_run.sh` handles building, staging `dist/Timebar.app`, ad-hoc signing, and launching.

## Steps

1. From the repo root, run:
   ```bash
   ./script/build_and_run.sh --verify
   ```
   `--verify` waits for the `Timebar` process and prints its PID, so a silent failure to launch surfaces as a script error rather than a no-op.
2. If the build fails, report the compiler errors and stop — don't try to launch.
3. If you need to see what the running app logs (e.g., debugging a runtime issue), use `./script/build_and_run.sh --verify --logs` to stream unified logs, or `--telemetry` for build/bundle/signing/plist diagnostics.
4. Tell the user it launched. Since there's no Dock icon, remind them to look for the clock icon in the menu bar (top-right) and click it to open the popover. A second `--verify` run will kill the prior instance first, so re-running is safe.

Pass through any extra flags the user supplies in `$ARGUMENTS`.

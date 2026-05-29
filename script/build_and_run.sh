#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
# shellcheck source=script/timebar_bundle.sh
source "${SCRIPT_DIR}/timebar_bundle.sh"

VERIFY=0
STREAM_LOGS=0
TELEMETRY=0

usage() {
  cat <<'USAGE'
Usage: script/build_and_run.sh [--verify] [--logs] [--telemetry]

Builds the SwiftPM executable, stages it as dist/Timebar.app, ad-hoc signs the
bundle when possible, and launches the .app bundle with /usr/bin/open.

Options:
  --verify     Wait for a Timebar process and print its PID after launch.
  --logs       Stream unified logs for process == "Timebar" after launch.
  --telemetry  Print build, bundle, signing, plist, and process diagnostics.
  -h, --help   Show this help.
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --verify)
      VERIFY=1
      ;;
    --logs)
      STREAM_LOGS=1
      ;;
    --telemetry)
      TELEMETRY=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 64
      ;;
  esac
  shift
done

log() {
  printf '[timebar] %s\n' "$*"
}

warn() {
  printf '[timebar] warning: %s\n' "$*" >&2
}

fail() {
  printf '[timebar] error: %s\n' "$*" >&2
  exit 1
}

recent_logs_hint() {
  if command -v log >/dev/null 2>&1; then
    log "Recent unified logs for ${APP_NAME}:"
    /usr/bin/log show --last 2m --style compact --predicate "process == \"${APP_NAME}\"" 2>/dev/null | tail -n 80 || true
  else
    warn "Unified log tool is unavailable."
  fi
}

cleanup_on_verify_failure() {
  local exit_code=$?
  if [[ "${VERIFY}" -eq 1 && "${exit_code}" -ne 0 ]]; then
    warn "Verification failed; cleaning up any launched ${APP_NAME} process."
    /usr/bin/pkill -x "${APP_NAME}" 2>/dev/null || true
    log "Bundle path: ${BUNDLE_PATH}"
    log "Executable path: ${EXECUTABLE_PATH}"
    recent_logs_hint
  fi
  exit "${exit_code}"
}

if [[ "${VERIFY}" -eq 1 ]]; then
  trap cleanup_on_verify_failure EXIT
fi

stage_bundle() {
  local build_binary="$1"

  [[ -x "${build_binary}" ]] || fail "Built executable is missing or not executable: ${build_binary}"

  log "Restaging ${BUNDLE_PATH}"
  rm -rf "${BUNDLE_PATH}"
  mkdir -p "${MACOS_DIR}"
  cp "${build_binary}" "${EXECUTABLE_PATH}"
  chmod +x "${EXECUTABLE_PATH}"
  write_info_plist

  if command -v plutil >/dev/null 2>&1; then
    /usr/bin/plutil -lint "${INFO_PLIST}" >/dev/null
  fi
}

sign_bundle_for_local_debug() {
  if ! command -v codesign >/dev/null 2>&1; then
    warn "codesign is unavailable; local bundle remains unsigned."
    return 0
  fi

  if /usr/bin/codesign --force --deep --sign - "${BUNDLE_PATH}" >/dev/null 2>&1; then
    log "Ad-hoc signed ${BUNDLE_PATH}"
  else
    warn "Ad-hoc signing failed; continuing for local debug launch only."
  fi
}

print_telemetry() {
  log "Telemetry:"
  printf '  repo_root: %s\n' "${REPO_ROOT}"
  printf '  bundle: %s\n' "${BUNDLE_PATH}"
  printf '  executable: %s\n' "${EXECUTABLE_PATH}"
  printf '  swift: %s\n' "$(swift --version | head -n 1)"
  printf '  executable_bit: '
  if [[ -x "${EXECUTABLE_PATH}" ]]; then
    printf 'yes\n'
  else
    printf 'no\n'
  fi

  if [[ -f "${INFO_PLIST}" && -x /usr/libexec/PlistBuddy ]]; then
    printf '  bundle_id: %s\n' "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "${INFO_PLIST}" 2>/dev/null || printf 'unknown')"
    printf '  lsui_element: %s\n' "$(/usr/libexec/PlistBuddy -c 'Print :LSUIElement' "${INFO_PLIST}" 2>/dev/null || printf 'unknown')"
  fi

  if command -v codesign >/dev/null 2>&1; then
    printf '  codesign: '
    if /usr/bin/codesign --verify --deep --strict "${BUNDLE_PATH}" >/dev/null 2>&1; then
      printf 'valid\n'
    else
      printf 'not valid for strict verification\n'
    fi
  fi

  local pids
  pids="$(/usr/bin/pgrep -x "${APP_NAME}" 2>/dev/null | tr '\n' ' ' || true)"
  printf '  running_pids: %s\n' "${pids:-none}"
}

verify_running() {
  log "Waiting for ${APP_NAME} to start..."
  local pid=""
  for _ in {1..30}; do
    pid="$(/usr/bin/pgrep -x "${APP_NAME}" 2>/dev/null | head -n 1 || true)"
    if [[ -n "${pid}" ]]; then
      log "${APP_NAME} is running with PID ${pid}"
      return 0
    fi
    sleep 0.5
  done

  log "Bundle path: ${BUNDLE_PATH}"
  log "Executable path: ${EXECUTABLE_PATH}"
  recent_logs_hint
  fail "${APP_NAME} did not appear as a running process."
}

cd "${REPO_ROOT}"

if /usr/bin/pgrep -x "${APP_NAME}" >/dev/null 2>&1; then
  log "Stopping existing ${APP_NAME} process before launch."
  /usr/bin/pkill -x "${APP_NAME}" || true
  sleep 0.5
fi

log "Building SwiftPM executable."
swift build

BUILD_BINARY="$(swift build --show-bin-path)/${APP_NAME}"
stage_bundle "${BUILD_BINARY}"
sign_bundle_for_local_debug

if [[ "${TELEMETRY}" -eq 1 ]]; then
  print_telemetry
fi

log "Launching ${BUNDLE_PATH}"
/usr/bin/open -n "${BUNDLE_PATH}"

if [[ "${VERIFY}" -eq 1 ]]; then
  verify_running
fi

if [[ "${TELEMETRY}" -eq 1 ]]; then
  print_telemetry
fi

if [[ "${STREAM_LOGS}" -eq 1 ]]; then
  log "Streaming unified logs for process == \"${APP_NAME}\". Press Ctrl-C to stop."
  /usr/bin/log stream --style compact --predicate "process == \"${APP_NAME}\""
fi

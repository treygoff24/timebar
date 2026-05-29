#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
# shellcheck source=script/timebar_bundle.sh
source "${SCRIPT_DIR}/timebar_bundle.sh"

DRY_RUN=0
VERIFY_BUNDLE_ONLY=0

usage() {
  cat <<'USAGE'
Usage: script/package_release.sh [--dry-run] [--verify-bundle]

Builds and stages a release Timebar.app bundle under dist/. Default mode also
creates dist/Timebar-macos.zip.

Options:
  --dry-run        Build/stage/verify the bundle and print intended artifacts
                   without writing the zip. Build or bundle-staging failures
                   fail the dry run.
  --verify-bundle  Verify the already staged dist/Timebar.app without building
                   or publishing.
  -h, --help       Show this help.

Future release TODO:
  Add Developer ID signing and notarization variables before publishing binary
  downloads. Normal local packaging intentionally does not require private
  credentials; it uses ad-hoc signing when possible.
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      ;;
    --verify-bundle)
      VERIFY_BUNDLE_ONLY=1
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
  printf '[timebar-release] %s\n' "$*"
}

warn() {
  printf '[timebar-release] warning: %s\n' "$*" >&2
}

pass() {
  printf '[timebar-release] PASS: %s\n' "$*"
}

fail_check() {
  printf '[timebar-release] FAIL: %s\n' "$*" >&2
  CHECK_FAILURES=$((CHECK_FAILURES + 1))
}

die() {
  printf '[timebar-release] error: %s\n' "$*" >&2
  exit 1
}

stage_release_bundle() {
  log "Building SwiftPM release executable."
  swift build -c release || return 1

  local build_binary
  build_binary="$(swift build -c release --show-bin-path)/${APP_NAME}"
  if [[ ! -x "${build_binary}" ]]; then
    warn "Built release executable is missing or not executable: ${build_binary}"
    return 1
  fi

  log "Restaging ${BUNDLE_PATH}"
  rm -rf "${BUNDLE_PATH}"
  mkdir -p "${MACOS_DIR}"
  cp "${build_binary}" "${EXECUTABLE_PATH}"
  chmod +x "${EXECUTABLE_PATH}"
  write_info_plist

  if command -v plutil >/dev/null 2>&1; then
    /usr/bin/plutil -lint "${INFO_PLIST}" >/dev/null || return 1
  fi
}

sign_bundle_for_local_release() {
  if ! command -v codesign >/dev/null 2>&1; then
    warn "codesign is unavailable; bundle is unsigned and intended for local inspection only."
    return 0
  fi

  if /usr/bin/codesign --force --deep --sign - "${BUNDLE_PATH}" >/dev/null 2>&1; then
    log "Ad-hoc signed ${BUNDLE_PATH}"
  else
    warn "Ad-hoc signing failed; bundle is unsigned and intended for local inspection only."
  fi
}

CHECK_FAILURES=0

verify_required_plist_value() {
  local key="$1"
  local expected="$2"
  local actual
  actual="$(plist_value "${key}")"
  if [[ "${actual}" == "${expected}" ]]; then
    pass "Info.plist ${key}=${expected}"
  else
    fail_check "Info.plist ${key}: expected '${expected}', got '${actual:-<missing>}'"
  fi
}

verify_required_plist_bool() {
  local key="$1"
  local expected="$2"
  local actual
  actual="$(plist_value "${key}")"
  if [[ "${actual}" == "${expected}" ]]; then
    pass "Info.plist ${key}=${expected}"
  else
    fail_check "Info.plist ${key}: expected '${expected}', got '${actual:-<missing>}'"
  fi
}

verify_bundle() {
  CHECK_FAILURES=0

  if [[ -d "${BUNDLE_PATH}" ]]; then
    pass "Bundle path exists: ${BUNDLE_PATH}"
  else
    fail_check "Bundle path missing: ${BUNDLE_PATH}"
  fi

  if [[ -x "${EXECUTABLE_PATH}" ]]; then
    pass "Executable exists and is executable: ${EXECUTABLE_PATH}"
  else
    fail_check "Executable missing or not executable: ${EXECUTABLE_PATH}"
  fi

  if [[ -f "${INFO_PLIST}" ]]; then
    pass "Info.plist exists: ${INFO_PLIST}"
    verify_required_plist_value "CFBundleExecutable" "${APP_NAME}"
    verify_required_plist_value "CFBundleIdentifier" "${BUNDLE_ID}"
    verify_required_plist_value "CFBundleName" "${APP_NAME}"
    verify_required_plist_value "CFBundleDisplayName" "${APP_NAME}"
    verify_required_plist_value "CFBundlePackageType" "APPL"
    verify_required_plist_value "CFBundleShortVersionString" "${VERSION}"
    verify_required_plist_value "CFBundleVersion" "${BUILD_NUMBER}"
    verify_required_plist_value "LSMinimumSystemVersion" "13.0"
    verify_required_plist_bool "LSUIElement" "true"
    verify_required_plist_value "NSPrincipalClass" "NSApplication"
  else
    fail_check "Info.plist missing: ${INFO_PLIST}"
  fi

  if command -v codesign >/dev/null 2>&1; then
    if /usr/bin/codesign --verify --deep --strict "${BUNDLE_PATH}" >/dev/null 2>&1; then
      pass "Code signing verification passes"
    else
      warn "Code signing verification did not pass; this is acceptable only for unsigned local pre-release builds."
    fi
  else
    warn "codesign unavailable; signing status not checked."
  fi

  log "Intended bundle path: ${BUNDLE_PATH}"
  log "Intended zip path: ${ZIP_PATH}"

  if [[ "${CHECK_FAILURES}" -ne 0 ]]; then
    die "${CHECK_FAILURES} bundle verification check(s) failed."
  fi
}

create_zip() {
  rm -f "${ZIP_PATH}"
  (
    cd "${DIST_DIR}"
    /usr/bin/ditto -c -k --keepParent "${APP_NAME}.app" "${ZIP_PATH}"
  )
  pass "Created ${ZIP_PATH}"
}

cd "${REPO_ROOT}"
mkdir -p "${DIST_DIR}"

if [[ "${VERIFY_BUNDLE_ONLY}" -eq 1 ]]; then
  verify_bundle
  exit 0
fi

if ! stage_release_bundle; then
  die "SwiftPM release build failed; release package was not created."
fi
sign_bundle_for_local_release
verify_bundle

if [[ "${DRY_RUN}" -eq 1 ]]; then
  log "Dry run complete; zip not written."
else
  create_zip
fi

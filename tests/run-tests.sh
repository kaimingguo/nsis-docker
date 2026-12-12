#!/usr/bin/env bash
# Smoke tests for the image.
#
#   docker build -t nsisbi:test . && tests/run-tests.sh nsisbi:test
set -euo pipefail

IMAGE="${1:?usage: $0 <image>}"
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

passed=0
failed=0

pass() { echo "PASS  $1"; passed=$((passed + 1)); }
fail() { echo "FAIL  $1"; failed=$((failed + 1)); }

# Runs the image as the current user so the files it writes can be cleaned up.
nsis() { docker run --rm --user "$(id -u):$(id -g)" "$@"; }

# The file exists and starts with the "MZ" header of a Windows executable.
is_exe() { [ -s "$1" ] && [ "$(head -c 2 "$1")" = "MZ" ]; }

# Runs a test: name, then the command. The output is shown only if it fails.
check() {
    local name="$1"; shift
    local log="$WORK/log"
    if "$@" >"$log" 2>&1; then
        pass "$name"
    else
        fail "$name"
        sed 's/^/      | /' "$log" | tail -40
    fi
}

# --- fixtures -----------------------------------------------------------------
# Each test compiles in a fresh copy of the scripts. Reusing one folder breaks on
# Docker Desktop for Mac, which cannot recreate a file the host has just deleted.
new_app() {
    APP="$(mktemp -d "$WORK/app.XXXXXX")"
    cp "$REPO_DIR"/Examples/*.nsi "$REPO_DIR"/tests/fixtures/*.nsi "$APP/"
}

# Stand-in third-party plug-ins: a bundled DLL under names the image does not have.
EXT="$WORK/ext dir"   # the space checks the paths are quoted
mkdir -p "$EXT/plugins/x86-unicode" "$EXT/include"
cp "$REPO_DIR/Plugins/x86-unicode/nsProcess.dll" "$EXT/plugins/x86-unicode/ExtArch.dll"
cp "$REPO_DIR/Plugins/x86-unicode/nsProcess.dll" "$EXT/plugins/ExtFlat.dll"
echo '!define EXT_MESSAGE "hello from a mounted include"' >"$EXT/include/ext.nsh"

# --- tests --------------------------------------------------------------------
check "makensis runs" \
    nsis --entrypoint /opt/bin/makensis "$IMAGE" -VERSION

test_example() {
    new_app
    nsis -v "$APP:/app" "$IMAGE" example2.nsi && is_exe "$APP/example2.exe"
}
check "compiles Examples/example2.nsi" test_example

test_builtin_unicode() {
    new_app
    nsis -v "$APP:/app" "$IMAGE" builtin-plugins.nsi && is_exe "$APP/builtin-plugins-unicode.exe"
}
check "bundled plug-ins (x86-unicode)" test_builtin_unicode

test_builtin_ansi() {
    new_app
    nsis -v "$APP:/app" "$IMAGE" -DANSI builtin-plugins.nsi && is_exe "$APP/builtin-plugins-ansi.exe"
}
check "bundled plug-ins (x86-ansi)" test_builtin_ansi

test_without_mounts_fails() {
    new_app
    ! nsis -v "$APP:/app" "$IMAGE" runtime-plugins.nsi && [ ! -e "$APP/runtime-plugins.exe" ]
}
check "runtime plug-ins are missing without mounts" test_without_mounts_fails

test_mounts() {
    new_app
    nsis -v "$APP:/app" \
        -v "$EXT/plugins:/nsis/plugins:ro" \
        -v "$EXT/include:/nsis/include:ro" \
        "$IMAGE" runtime-plugins.nsi && is_exe "$APP/runtime-plugins.exe"
}
check "mounted plug-ins and includes" test_mounts

test_env_override() {
    new_app
    nsis -v "$APP:/app" \
        -v "$EXT:/custom dir:ro" \
        -e "NSIS_PLUGINS_DIR=/custom dir/plugins" \
        -e "NSIS_INCLUDE_DIR=/custom dir/include" \
        "$IMAGE" runtime-plugins.nsi && is_exe "$APP/runtime-plugins.exe"
}
check "NSIS_PLUGINS_DIR / NSIS_INCLUDE_DIR" test_env_override

echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]

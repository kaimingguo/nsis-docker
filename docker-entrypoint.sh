#!/bin/sh
# Wrapper for makensis that picks up extra plug-ins and include files
# mounted at runtime, without replacing the ones built into the image.
#
#   $NSIS_PLUGINS_DIR/<arch>/*.dll  -> !addplugindir /<arch>
#   $NSIS_PLUGINS_DIR/*.dll         -> !addplugindir (current target)
#   $NSIS_INCLUDE_DIR/*.nsh         -> !addincludedir
set -e

PLUGINS_DIR="${NSIS_PLUGINS_DIR:-/nsis/plugins}"
INCLUDE_DIR="${NSIS_INCLUDE_DIR:-/nsis/include}"

# Build the extra options in reverse so they end up in front of the user's arguments.
if [ -d "$INCLUDE_DIR" ]; then
    set -- "-X!addincludedir \"$INCLUDE_DIR\"" "$@"
fi

if [ -d "$PLUGINS_DIR" ]; then
    for arch in amd64-unicode x86-unicode x86-ansi; do
        if [ -d "$PLUGINS_DIR/$arch" ]; then
            set -- "-X!addplugindir /$arch \"$PLUGINS_DIR/$arch\"" "$@"
        fi
    done
    if ls "$PLUGINS_DIR"/*.dll >/dev/null 2>&1; then
        set -- "-X!addplugindir \"$PLUGINS_DIR\"" "$@"
    fi
fi

exec /opt/bin/makensis -V4 "$@"

#!/bin/sh
# Runs the belowboil command: the one inside the Below Boil app when it is installed, so its users get the app's
# readings and one set of notes, else the one this plugin carries. It never looks for belowboil on PATH.
# With neither, or off a Mac, it exits 0 and says nothing, so Claude Code is never held up.
PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PATH
# A Mac's sh already knows it is on a Mac, which saves a process on every tool call.
case "${OSTYPE:-}" in darwin*) ;; *) [ "$(uname)" = Darwin ] || exit 0 ;; esac
# BELOWBOIL_NO_APP skips the app, only with BELOWBOIL_DEBUG set, to test this plugin's own path on a Mac that has it.
if [ -z "${BELOWBOIL_DEBUG+set}" ] || [ -z "${BELOWBOIL_NO_APP+set}" ]; then
  for cli in "/Applications/Below Boil.app/Contents/Helpers/belowboil" "$HOME/Applications/Below Boil.app/Contents/Helpers/belowboil"; do
    [ -x "$cli" ] && exec "$cli" "$@"
  done
fi
# Through sh, so it does not matter whether the copy kept its executable bit. Never with exec: a hook that exits 2
# blocks the tool call, so the script's own status must not get out.
own="${CLAUDE_PLUGIN_ROOT:-$(dirname "$0")/..}/bin/belowboil"
[ -f "$own" ] && sh "$own" "$@" 2>/dev/null
exit 0

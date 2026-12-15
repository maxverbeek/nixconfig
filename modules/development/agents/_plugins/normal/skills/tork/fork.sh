#!/usr/bin/env bash
set -euo pipefail

cmd="claude --resume $1 --fork-session"

if [[ ${HERDR_ENV:-} == 1 ]]; then
  pane=$(herdr pane split --current --direction right --cwd "$PWD" --focus | jq -er .result.pane.pane_id)
  herdr pane run "$pane" "$cmd"
else
  # shellcheck disable=SC2086
  niri msg action spawn -- foot -D "$PWD" $cmd
fi
echo spawned

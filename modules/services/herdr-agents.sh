# After a boot, starts the Claude sessions that were running in Herdr panes again: each in
# its own pane, with its own arguments, resuming its own conversation. Then records every
# minute what is running. Herdr restores the panes but leaves them as empty shells.
# `herdr-agents save` and `herdr-agents restore` run one step, for trying it by hand.

state=${XDG_STATE_HOME:-$HOME/.local/state}/herdr-agents.json

# A stored launch must not carry the conversation of an earlier restore.
# shellcheck disable=SC2016
strip='reduce .[] as $x ({out: [], skip: false};
  if .skip then .skip = false
  elif $x == "--resume" or $x == "-r" then .skip = true
  elif $x == "--continue" or $x == "-c" then .
  else .out += [$x] end) | .out'

save() {
  # While the session shuts down the agents disappear one by one; keep the last full record.
  [ "$(systemctl --user is-system-running)" = stopping ] && return
  herdr agent list | jq -c '.result.agents[] | select(.agent == "claude")' | while read -r agent; do
    pane=$(jq -r .pane_id <<< "$agent")
    process=$(herdr pane process-info --pane "$pane" |
      jq -c '[.result.process_info.foreground_processes[] | select(.argv[0] | test("claude$"))][0] // empty') || true
    [ -n "$process" ] || continue
    # Claude keeps the conversation of a running process here; without it there is nothing to resume.
    session=$(jq -r '.sessionId // empty' "$HOME/.claude/sessions/$(jq -r .pid <<< "$process").json" 2> /dev/null) || true
    [ -n "$session" ] || continue
    jq -c --arg session "$session" --argjson process "$process" \
      "{pane: .pane_id, name: (.name // \"\"), working: (.agent_status == \"working\"), session: \$session, args: (\$process.argv[1:] | $strip)}" <<< "$agent"
  done | jq -s . > "$state.tmp" && mv "$state.tmp" "$state"
}

restore() {
  [ -s "$state" ] || return 0
  panes=$(herdr pane list | jq -r '.result.panes[].pane_id')
  jq -c '.[]' "$state" | while read -r agent; do
    pane=$(jq -r .pane <<< "$agent")
    name=$(jq -r .name <<< "$agent")
    grep -qx "$pane" <<< "$panes" || continue
    herdr agent get "$pane" > /dev/null 2>&1 && continue
    mapfile -t args < <(jq -r '.args[]' <<< "$agent")
    args+=(--resume "$(jq -r .session <<< "$agent")")
    if [ -n "$name" ]; then
      herdr agent start "$name" --kind claude --pane "$pane" --timeout 90000 -- "${args[@]}" > /dev/null || continue
    else
      herdr pane run "$pane" "claude ${args[*]@Q}" > /dev/null || continue
    fi
    if [ "$(jq -r .working <<< "$agent")" = true ]; then
      herdr agent wait "$pane" --until idle --timeout 90000 > /dev/null &&
        herdr agent prompt "$pane" "This machine was restarted while you were working, which ended your turn and anything you had running in the background. Check what state things are in and continue where you left off." > /dev/null
    fi
  done
}

case ${1:-} in
  save | restore) "$1" ;;
  *)
    until herdr workspace list > /dev/null 2>&1; do sleep 2; done
    restore
    while sleep 60; do save || true; done
    ;;
esac

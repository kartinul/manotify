#!/bin/bash
# No output means "no answer": Claude Code falls back to its own terminal prompt.
export LC_ALL=en_US.UTF-8
command -v manotify >/dev/null && command -v jq >/dev/null || exit 0
input=$(cat)
# Banners are plain text, so drop the markdown. Never use it on a command.
plain='def plain: gsub("```\\w*\n"; "") | gsub("\\*\\*(?<t>[^*\\s][^*]*)\\*\\*"; .t) | gsub("`"; "")
  | gsub("(^|\n)#+ "; "\n") | gsub("\\[(?<t>[^\\]]+)\\]\\([^)\\s]+\\)"; .t) | gsub("\\s+"; " ") | sub("^ "; "");'
get() { jq -r "$plain $1" <<<"$input"; }

# One file per open banner, so answering in the terminal can take the banner down.
session=$(get '.session_id // "none"')
open="${TMPDIR:-/tmp}/manotify-claude-$session"
key=$(jq -cS '[.tool_name, (if .tool_name == "ExitPlanMode" then null else .tool_input.questions? // .tool_input end)]' <<<"$input" | md5)

close() {
  [[ -e "$open/$1" ]] || return
  rm -f "$open/$1"
  pkill -KILL -f -- "-I claude-$session-$1 "
  manotify rm -n claude-code "claude-$session-$1" >/dev/null 2>&1
}
close_all() {
  local f
  for f in "$open"/*; do close "${f##*/}"; done
  rmdir "$open" 2>/dev/null
}

terminal_in_front() {
  case "$(lsappinfo info -only bundleid "$(lsappinfo front)" | grep -o 'bundleID="[^"]*"' | cut -d'"' -f2)" in
    com.apple.Terminal|com.googlecode.iterm2|com.mitchellh.ghostty|com.microsoft.VSCode|com.todesktop.230313mzl4w4u92|dev.warp.Warp-Stable) ;;
    *) return 1 ;;
  esac
}

send() { manotify -n claude-code -sf sparkle -c '#D97757' --subtitle="$(basename "$(get .cwd)")" "$@"; }

# Sets $answer to a button id or the typed text. Fails if there was neither.
ask() {
  mkdir -p "$open" && touch "$open/$key"
  answer=$(send -I "claude-$session-$key" "$@")
  local code=$?
  rm -f "$open/$key"
  ((code == 0)) || return 1
  case "$answer" in
    @CLICK) [[ -n "$__CFBundleIdentifier" ]] && open -b "$__CFBundleIdentifier"; return 1 ;;
    ''|@DISMISS|@TIMEOUT) return 1 ;;
  esac
}

decide() { jq -nc "$@" '{hookSpecificOutput: {hookEventName: "PermissionRequest", decision: $d}}'; }
allow() { decide --argjson d "$(jq -c "{behavior: \"allow\"} + $1" <<<"$input")"; }
deny() { decide --argjson d "$(jq -nc --arg m "$1" '{behavior: "deny", message: $m}')"; }

permission() {
  local body always change buttons=()
  body=$(get '.tool_input | .command // .file_path // .url // tojson')
  always=$(get '.permission_suggestions[0] // empty
    | if .type == "addRules" then "Always allow " + ([.rules[] | .toolName + (if .ruleContent then "(\(.ruleContent))" else "" end)] | join(", "))
      elif .type == "setMode" then "Allow, switch to \(.mode)"
      elif .type == "addDirectories" then "Always allow \(.directories | join(", "))"
      else empty end')
  # Never offer Allow on something the banner would cut off.
  if ((${#body} <= 200)); then
    buttons=(-A _allow:Allow)
    [[ -n "$always" ]] && ((${#always} <= 80)) && buttons+=(-A "_always:$always")
  else
    body="too long to approve from here, check the terminal: ${body:0:120}…"
  fi
  change=$(get '.tool_input | .new_string // .content // "" | if length > 120 then "\(.[:120])… (+\(length - 120) more characters)" else . end')
  ask --title="Claude wants to use $(get .tool_name)" --body="$body${change:+$'\n'$change}" "${buttons[@]}" \
    -A _deny:Deny --action-opt _deny:destructive -r "no, do this instead" -T 580 || exit 0
  case "$answer" in
    _allow) allow '{}' ;;
    _always) allow '{updatedPermissions: [.permission_suggestions[0]]}' ;;
    _deny) deny "The user denied this from a notification." ;;
    *) deny "The user denied this from a notification and said: $answer" ;;
  esac
}

plan() {
  ask --title="Claude has a plan" --body="$(get '.tool_input.plan // "" | plain | .[:200]')" \
    -A _allow:Approve -A _deny:"Keep planning" -r "change the plan" -T 580 || exit 0
  case "$answer" in
    _allow) allow '{updatedInput: .tool_input}' ;;
    _deny) deny "The user wants to keep planning." ;;
    *) deny "The user wants the plan changed: $answer" ;;
  esac
}

questions() {
  local i j count labels answers='{}' buttons
  # Buttons pick one option, so multi-select stays in the terminal.
  [[ $(get 'any(.tool_input.questions[]; .multiSelect)') == true ]] && return
  count=$(get '.tool_input.questions | length')
  for ((i = 0; i < count; i++)); do
    buttons=() j=0
    while IFS= read -r label; do buttons+=(-A "_$((j++)):$label"); done < <(get ".tool_input.questions[$i].options[].label")
    ask --title="Claude's asking" --body="$(get ".tool_input.questions[$i].question | plain")" "${buttons[@]}" -r "something else" -T 280 || exit 0
    [[ "$answer" =~ ^_[0-9]+$ ]] && answer=$(get ".tool_input.questions[$i].options[${answer#_}].label")
    answers=$(jq -c --arg q "$(get ".tool_input.questions[$i].question")" --arg a "$answer" '. + {($q): $a}' <<<"$answers")
  done
  allow "{updatedInput: (.tool_input + {answers: $answers})}"
}

case "$(get .hook_event_name)" in
  PermissionRequest)
    # The terminal prompt is open too, so wait for you to leave it.
    mkdir -p "$open" && touch "$open/$key"
    while terminal_in_front; do
      sleep 1
      [[ -e "$open/$key" ]] || exit 0
    done
    case "$(get .tool_name)" in
      ExitPlanMode) plan ;;
      AskUserQuestion) questions ;;
      *) permission ;;
    esac ;;
  PostToolUse|PostToolUseFailure) close "$key" ;;
  UserPromptSubmit|Interrupt|SessionEnd) close_all ;;
  Stop)
    close_all
    terminal_in_front && exit 0
    [[ $(get 'any(.background_tasks[]?; .type == "subagent")') == true ]] && exit 0
    ask --title="Claude's done" --body="$(get '.last_assistant_message // "" | plain | .[:180]')" -r "tell Claude what's next" -T 120 || exit 0
    printf 'The user replied from a notification: %s\n' "$answer" >&2
    exit 2 ;;
  StopFailure)
    terminal_in_front || send --title="Claude hit an error" --body="$(get '.last_assistant_message // .error | plain')" ;;
  Notification)
    terminal_in_front || send --title="$(get '.title // "Claude Code"')" --body="$(get .message)" ;;
esac
exit 0

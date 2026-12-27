#!/bin/bash
# Runs notify.sh against a fake manotify and a fake front app.
cd "$(dirname "$0")" || exit 1
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
printf '#!/bin/bash\nprintf "%%s\\n" "$@" >"%s/args"; printf %%s "$REPLY_WITH"; [[ $REPLY_WITH != @TIMEOUT ]]\n' "$tmp" >"$tmp/manotify"
printf '#!/bin/bash\n[[ $1 == front ]] || echo "bundleID=\\"$FRONT\\""\n' >"$tmp/lsappinfo"
chmod +x "$tmp"/*
fails=0
# check <name> <reply> <input> <expected exit> <expected text in output>
check() {
  : >"$tmp/args"
  out=$(printf %s "$3" | env -u __CFBundleIdentifier PATH="$tmp:$PATH" FRONT="${front:-com.apple.Safari}" REPLY_WITH="$2" ./notify.sh 2>&1); code=$?
  if [[ $code == "$4" && ( -n "$5" && "$out" == *"$5"* || -z "$5" && -z "$out" ) ]]; then echo "ok   $1"; else echo "FAIL $1: exit $code, $out"; fails=1; fi
}
sent() { if grep -qF -- "$2" "$tmp/args"; then echo "ok   $1"; else echo "FAIL $1"; fails=1; fi; }
unsent() { if grep -qF -- "$2" "$tmp/args"; then echo "FAIL $1"; fails=1; else echo "ok   $1"; fi; }

bash_req='{"hook_event_name":"PermissionRequest","cwd":"/x/app","tool_name":"Bash","tool_input":{"command":"npm test"},"permission_suggestions":[{"type":"addRules","rules":[{"toolName":"Bash","ruleContent":"npm test"}],"behavior":"allow","destination":"localSettings"}]}'
check "allow" _allow "$bash_req" 0 '"decision":{"behavior":"allow"}'
sent "always button names the rule" '_always:Always allow Bash(npm test)'
check "always" _always "$bash_req" 0 '"updatedPermissions":[{"type":"addRules"'
check "deny" _deny "$bash_req" 0 '"behavior":"deny"'
check "deny with a reason" 'use "pnpm" $(touch pwned)' "$bash_req" 0 'said: use \"pnpm\" $(touch pwned)'
check "timeout leaves it to the terminal" @TIMEOUT "$bash_req" 0 ''
check "click leaves it to the terminal" @CLICK "$bash_req" 0 ''
long=$(jq -nc --arg c "$(printf 'x%.0s' {1..300})" '{hook_event_name:"PermissionRequest",cwd:"/x",tool_name:"Bash",tool_input:{command:$c}}')
check "long command" _deny "$long" 0 '"behavior":"deny"'
unsent "long command has no Allow button" _allow
check "edit" _allow '{"hook_event_name":"PermissionRequest","cwd":"/x","tool_name":"Edit","tool_input":{"file_path":"/x/a.py","old_string":"1","new_string":"return 2"}}' 0 '"behavior":"allow"'
sent "edit shows the new text" "return 2"
check "long edit" _allow "$(jq -nc --arg c "$(printf 'x%.0s' {1..300})" '{hook_event_name:"PermissionRequest",cwd:"/x",tool_name:"Write",tool_input:{file_path:"/x/a.py",content:$c}}')" 0 '"behavior":"allow"'
sent "long edit says it was cut" "(+180 more characters)"
check "plan approved" _allow '{"hook_event_name":"PermissionRequest","cwd":"/x","tool_name":"ExitPlanMode","tool_input":{"plan":"# a\n- b"}}' 0 '"updatedInput":{"plan":"# a\n- b"}'
ask='{"hook_event_name":"PermissionRequest","cwd":"/x","tool_name":"AskUserQuestion","tool_input":{"questions":[{"question":"Which \"db\"?","header":"db","options":[{"label":"Postgres"},{"label":"SQLite"}],"multiSelect":false}]}}'
check "question button" _1 "$ask" 0 '"answers":{"Which \"db\"?":"SQLite"}'
check "question typed" 'duckdb' "$ask" 0 '"answers":{"Which \"db\"?":"duckdb"}'
check "multi-select stays in the terminal" _0 "${ask/false/true}" 0 ''
stop='{"hook_event_name":"Stop","cwd":"/x","last_assistant_message":"-done 🎉\nall good","background_tasks":[]}'
check "done reply wakes claude" '@calc.py now test it' "$stop" 2 'notification: @calc.py now test it'
check "done with markdown" @DISMISS "$(jq -nc --arg m $'## Result\n**Wrong**: `add` in [calc.py](/x/calc.py) returns 2 ** 3\n```python\nreturn a + b\n```\n- next' '{hook_event_name:"Stop",cwd:"/x",last_assistant_message:$m}')" 0 ''
sent "done shows plain text" '--body=Result Wrong: add in calc.py returns 2 ** 3 return a + b - next'
check "command with backticks" _deny '{"hook_event_name":"PermissionRequest","cwd":"/x","tool_name":"Bash","tool_input":{"command":"echo `whoami` **x**"}}' 0 '"behavior":"deny"'
sent "commands are shown exactly" 'echo `whoami` **x**'
check "done dismissed" @DISMISS "$stop" 0 ''
front=com.mitchellh.ghostty check "done is quiet in the terminal" hi "$stop" 0 ''
check "error alert" '' '{"hook_event_name":"StopFailure","cwd":"/x","error":"rate_limit"}' 0 ''
sent "error body" rate_limit
check "new prompt with nothing open" "" '{"hook_event_name":"UserPromptSubmit","session_id":"nothing"}' 0 ''

# Answering in the terminal closes the banner.
s='"session_id":"test-'$$'"'
printf '#!/bin/bash\n[[ $1 == rm ]] && { echo "$@" >"%s/removed"; exit; }\nsleep 20 >/dev/null\n' "$tmp" >"$tmp/manotify"
PATH="$tmp:$PATH" FRONT=com.apple.Safari ./notify.sh <<<"{$s,${bash_req#?}" >"$tmp/out" & pid=$!
sleep 1.5
PATH="$tmp:$PATH" ./notify.sh <<<"{$s,\"hook_event_name\":\"PostToolUse\",\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"ls\"}}"
kill -0 $pid 2>/dev/null && echo "ok   another tool leaves the banner up" || { echo "FAIL another tool closed the banner"; fails=1; }
PATH="$tmp:$PATH" ./notify.sh <<<"{$s,\"hook_event_name\":\"PostToolUse\",\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"npm test\"}}"
sleep 1
if kill -0 $pid 2>/dev/null || [[ -s "$tmp/out" || ! -s "$tmp/removed" ]]; then echo "FAIL stale banner stayed up"; kill $pid; fails=1; else echo "ok   stale banner closed"; fi
[[ -e pwned ]] && { echo "FAIL reply was executed"; fails=1; }
exit $fails

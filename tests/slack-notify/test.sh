#!/usr/bin/env bash
set -euo pipefail
event=$(mktemp)
trap 'rm -f "$event"' EXIT
export GITHUB_EVENT_PATH="$event" GITHUB_REPOSITORY=org/demo GITHUB_ACTOR=dev
export GITHUB_SERVER_URL=https://github.com GITHUB_RUN_ID=42 GITHUB_WORKFLOW=CI
export GITHUB_SHA=abcdef123456 GITHUB_REF_NAME=main CHANNEL=C123 TARGET=''

message() {
  python3 slack-notify/message.py | sed 's/^payload=//' | jq -er '
    select(.channel == "C123" and .unfurl_links == false and .unfurl_media == false)
    | .text'
}

printf '%s' '{"pull_request":{"number":7,"title":"fix \"a\" | <@all> &\nnext"}}' > "$event"
actual=$(STATUS=failure message)
[[ "$actual" == '❌ *demo* · CI · 실패
<https://github.com/org/demo/pull/7|#7 fix "a" ｜ &lt;@all&gt; &amp; next> · dev · <https://github.com/org/demo/actions/runs/42|실행 로그 ↗>' ]]

printf '%s' '{"head_commit":{"message":"one & two\nbody"}}' > "$event"
actual=$(STATUS=success TARGET=prod message)
[[ "$actual" == '✅ *demo* · prod · 성공
main · <https://github.com/org/demo/commit/abcdef123456|abcdef1> · one &amp; two · <https://github.com/org/demo/actions/runs/42|실행 로그 ↗>' ]]

printf '%s' '{}' > "$event"
[[ "$(STATUS=success message)" == *'abcdef1> · dev · '* ]]
jq -n '{head_commit:{message:("a" * 120 + "TRUNCATED")}}' > "$event"
[[ "$(STATUS=success message)" != *TRUNCATED* ]]

#!/bin/sh

get_token() {
  local t=""
  if command -v security >/dev/null 2>&1; then
    t=$(security find-generic-password -s slack-user-token -a slack-status -w 2>/dev/null || true)
  fi
  if [[ -z "${t}" ]]; then
    t="${SLACK_TOKEN:-}"
  fi
  if [[ -z "${t}" ]]; then
    echo "ERROR: Slack token not found. Set Keychain item (slack-user-token) or SLACK_TOKEN env." >&2
    exit 1
  fi
  echo "${t}"
}

# --- 設定 ---
TOKEN=$(get_token)
CHANNEL="xxx"                           # チャンネルID

# --- 定型文一覧 ---
case "$1" in
    -s)
        MESSAGE="勤務開始します。"
        ;;
    -e)
        MESSAGE="勤務終了します。"
        ;;
    -t)
        MESSAGE="This is the test msg."
        ;;        
    *)
        echo "Usage: $0 {-s|-e}"
        echo "  -1 : Let's start working."
        echo "  -2 : I'm home."
        exit 1
        ;;
esac

# --- Slack API 呼び出し ---
curl -s -X POST "https://slack.com/api/chat.postMessage" \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json; charset=utf-8" \
    --data "$(jq -n \
        --arg ch "$CHANNEL" \
        --arg text "$MESSAGE" \
        '{channel: $ch, text: $text}')"

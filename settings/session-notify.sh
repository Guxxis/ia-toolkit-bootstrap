#!/usr/bin/env bash
# Notifica sessões do Claude no Google Chat. Uso: stop|wait (hook, JSON no stdin) ou send "msg".
set -uo pipefail

[ "${CLAUDE_SESSION_NOTIFY:-1}" = "0" ] && exit 0
url_file="${GCHAT_SESSIONS_WEBHOOK_FILE:-$HOME/.config/gchat-webhook-sessions}"
[ -s "$url_file" ] || exit 0
min="${SESSION_NOTIFY_MIN:-10}"
mode="${1:-}"

post() {
  jq -n --arg t "$1" '{text: $t}' |
    curl -fsS -m 10 -X POST -H 'Content-Type: application/json; charset=UTF-8' \
      --data-binary @- "$(<"$url_file")" >/dev/null
}

if [ "$mode" = "send" ]; then
  shift
  post "📣 aviso · $(basename "$PWD")
$*"
  exit 0
fi

input=$(cat)
transcript=$(jq -r '.transcript_path // empty' <<<"$input")
[ -f "$transcript" ] || exit 0

# Duração desde a última mensagem digitada pelo usuário (ignora tool_result e meta).
start=$(jq -r 'select(.type=="user" and (.isMeta|not)
  and ((.message.content|type)=="string" or .message.content[0].type!="tool_result"))
  | .timestamp' "$transcript" | tail -1)
[ -n "$start" ] || exit 0
elapsed=$(( ($(date +%s) - $(date -d "$start" +%s)) / 60 ))
[ "$elapsed" -ge "$min" ] || exit 0

name=$(jq -r 'select(.type=="custom-title").customTitle' "$transcript" | tail -1)
[ -n "$name" ] || name=$(jq -r 'select(.type=="ai-title").aiTitle' "$transcript" | tail -1)
[ -n "$name" ] || name=$(basename "$(jq -r '.cwd // empty' <<<"$input")")

case "$mode" in
  stop)
    head="✅ concluído"
    body=$(jq -r '.last_assistant_message // empty' <<<"$input")
    [ -n "$body" ] || body=$(jq -rs 'map(select(.type=="assistant")
      | [.message.content[]? | select(.type=="text") | .text] | join(" ") | select(length>0)) | last // empty' "$transcript")
    ;;
  wait)
    head="⏸ aguardando você"
    body=$(jq -r '.message // empty' <<<"$input")
    ;;
  *) exit 0 ;;
esac

body=$(tr '\n' ' ' <<<"$body" | tr -s ' ' | sed 's/ *$//' | cut -c1-300)
post "$head · ${elapsed} min · $name
$body"
exit 0

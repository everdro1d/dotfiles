#!/usr/bin/env bash

MODE="BOTH"

while getopts "up" opt; do
  case $opt in
    u) MODE="USER_ONLY" ;;
    p) MODE="PASS_ONLY" ;;
    *) exit 1 ;;
  esac
done

shift $((OPTIND-1))

tmp_url="''${QUTE_URL#*://}"
CLEAN_URL="''${tmp_url%%/*}"

if [[ -z "$CLEAN_URL" ]]; then
  echo "message-error 'Could not parse domain from $QUTE_URL'" >> "$QUTE_FIFO"
  exit 1
fi

echo "message-info 'Fetching Proton Pass data...    Estimate: ~6 seconds'" >> "$QUTE_FIFO"

MATCHING_DATA=$(pass-cli item list --output json | jq -r --arg url "$CLEAN_URL" '
  first(
    .items[] |
    select(
      .state == "Active" and
      (.content?.content?.Login?.urls[]? | sub("https?://"; "") | rtrimstr("/") == $url)
    ) |
    .content.content.Login |
    [
      ((.username | select(. != null and . != "")) // (.email | select(. != null and . != "")) // "null"),
      (.password // "null")
    ] | @tsv
  )
')

if [[ -z "$MATCHING_DATA" ]]; then
  echo "message-warning 'No credentials found for $CLEAN_URL'" >> "$QUTE_FIFO"
  exit 1
fi

IFS=$'\t' read -r USER PASS <<< "$MATCHING_DATA"

send_keys() {
  echo "fake-key <Ctrl-a><Backspace>$1" >> "$QUTE_FIFO"
}

case "$MODE" in
  USER_ONLY)
    if [[ "$USER" != "null" && -n "$USER" ]]; then
      send_keys "$USER"
    else
      echo "message-error 'Username not found or empty.'" >> "$QUTE_FIFO"
    fi
    ;;
  PASS_ONLY)
    if [[ "$PASS" != "null" && -n "$PASS" ]]; then
      send_keys "$PASS"
    else
      echo "message-error 'Password not found or empty.'" >> "$QUTE_FIFO"
    fi
    ;;
  *)
    if [[ "$USER" != "null" && "$PASS" != "null" && -n "$PASS" ]]; then
      echo "fake-key <Ctrl-a><Backspace>$USER<Tab>$PASS" >> "$QUTE_FIFO"
    else
      echo "message-error 'Credentials found, but username or password was empty.'" >> "$QUTE_FIFO"
    fi
    ;;
esac

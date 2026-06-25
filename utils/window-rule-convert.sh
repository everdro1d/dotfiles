#!/usr/bin/env bash

config_name="$1"
input="$2"

matches=""
effects=""

IFS=',' read -ra CLAUSES <<< "$input"
for clause in "${CLAUSES[@]}"; do
    clause=$(echo "$clause" | xargs)

    if [[ "$clause" =~ match: ]]; then
        while read -r match_item; do
            [ -z "$match_item" ] && continue

            key=$(echo "$match_item" | awk '{print $1}')
            val=$(echo "$match_item" | cut -d' ' -f2-)

            if [[ "$val" =~ ^[0-9]+$ ]]; then
                matches+=$'\n'"    $key = $val,"
            else
                matches+=$'\n'"    $key = \"$val\","
            fi
        done < <(echo "$clause" | sed -e 's/match:/\n/g')
    else
        key=$(echo "$clause" | awk '{print $1}')
        val=$(echo "$clause" | cut -d' ' -f2-)

        if [[ "$val" =~ ^[0-9]+$ ]]; then
            effects+=$'\n'"  $key = $val,"
        else
            effects+=$'\n'"  $key = \"$val\","
        fi
    fi
done

wl-copy << EOF
hl.window_rule({
  name = "$config_name",
  match = {${matches}
  },${effects}
})
EOF

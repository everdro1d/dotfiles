#!/usr/bin/env bash

jq -r '
  .nodes | to_entries
  | map(select(.key != "root" and .value.locked != null))
  | group_by("\(.value.locked.owner)/\(.value.locked.repo)")
  | map(select(length > 1))
  | .[]

  | "\(.[0].value.locked.owner)/\(.[0].value.locked.repo): \([.[].key] | join(", "))"
' "$FLAKE/flake.lock"


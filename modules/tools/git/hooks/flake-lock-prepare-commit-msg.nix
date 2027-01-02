{ pkgs, ... }:
{
  programs.git.hooks.prepare-commit-msg = pkgs.writeShellScript "prepare-commit-msg" ''
    COMMIT_MSG_FILE="$1"
    COMMIT_SOURCE="$2"
    REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null)

    # dont override local
    if [ -n "$REPO_ROOT" ] && [ -x "$REPO_ROOT/.git/hooks/prepare-commit-msg" ]; then
      "$REPO_ROOT/.git/hooks/prepare-commit-msg" "$@" || exit $?
    fi

    # only run if flake.lock exists
    if [ -z "$REPO_ROOT" ] || [ ! -f "$REPO_ROOT/flake.lock" ]; then
      exit 0
    fi

    # dont override existing commit messages
    if [ -n "$COMMIT_SOURCE" ]; then
      exit 0
    fi

    STAGED_FILES=$(git diff --cached --name-only)

    # only write if the lockfile was the only thing changed
    if [ "$STAGED_FILES" = "flake.lock" ]; then
      LOCK_CHANGES=$(
        ${pkgs.jq}/bin/jq -n -r \
          --argjson old "$(git show HEAD:flake.lock 2>/dev/null || echo '{"nodes":{"root":{"inputs":{}}}}')" \
          --argjson new "$(git show :flake.lock 2>/dev/null || echo '{"nodes":{"root":{"inputs":{}}}}')" \
          '
          ($old.nodes.root.inputs // {}) as $old_in |
          ($new.nodes.root.inputs // {}) as $new_in |

          [ ($new_in | keys[]) as $k | select(($old_in | has($k)) | not) | $k ] as $added |
          [ ($old_in | keys[]) as $k | select(($new_in | has($k)) | not) | $k ] as $removed |
          [
            ($new_in | keys[]) as $k |
            select(($old_in | has($k)) and ($old.nodes[$old_in[$k]].locked != $new.nodes[$new_in[$k]].locked)) |
            $k
          ] as $updated |

          [
            (if ($added | length) > 0 then "chore(lock): add " + ($added | join(", ")) else empty end),
            (if ($removed | length) > 0 then "chore(lock): rm " + ($removed | join(", ")) else empty end),
            (if ($updated | length) > 0 then "chore(lock): update " + ($updated | join(", ")) else empty end)
          ] | join("\n")
          '
      )

      if [ -n "$LOCK_CHANGES" ]; then
        TEMP_FILE=$(mktemp)
        printf "%s\n\n" "$LOCK_CHANGES" > "$TEMP_FILE"
        cat "$COMMIT_MSG_FILE" >> "$TEMP_FILE"
        mv "$TEMP_FILE" "$COMMIT_MSG_FILE"
      fi
    fi
  '';
}

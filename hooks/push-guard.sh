#!/bin/sh
# Push guard — blocks `git push` so publishing stays a human decision.
#
# Reads a PreToolUse hook payload on stdin. Exits 2 to block, 0 to allow.
#
# Fails CLOSED: if we cannot read the command, we block rather than wave it
# through. A guard that silently disables itself is worse than no guard,
# because the README promises it is there.
#
# Recognises git's global options before the subcommand, so these are caught:
#     git push · git -C /repo push · git -c user.name=x push
#     git --git-dir=/r/.git push · git push origin main · x && git push
# Deliberately allowed:
#     git push --dry-run                (publishes nothing)
#     git commit -m "fix git push hook" (the phrase inside an argument)
#     echo 'remember to git push'       (prose, not an invocation)

if ! command -v jq >/dev/null 2>&1; then
  echo 'push guard: jq is not installed, so the guard cannot inspect this command. Blocking to stay safe — install jq (brew install jq) or remove the push-guard hook.' >&2
  exit 2
fi

command=$(jq -r '.tool_input.command // ""' 2>/dev/null)

if [ -z "$command" ]; then
  echo 'push guard: could not read the command from the hook payload. Blocking to stay safe.' >&2
  exit 2
fi

# A --dry-run push publishes nothing.
case "$command" in
  *--dry-run*) exit 0 ;;
esac

# Walk each shell-separated segment; a push is only a push at the start of one.
printf '%s\n' "$command" \
  | tr ';&|()' '\n' \
  | grep -qE '^[[:space:]]*(sudo[[:space:]]+)?git([[:space:]]+(-[cC][[:space:]]*[^[:space:]]+|--(git-dir|work-tree|namespace|exec-path)([[:space:]]*=[[:space:]]*|[[:space:]]+)[^[:space:]]+|--(no-pager|paginate|bare|literal-pathspecs|no-replace-objects)|-p))*[[:space:]]+push([[:space:]]|$)' \
  && {
    echo 'BLOCKED: git push is not allowed. Commit freely — then ask the user to push when they are ready. (This is the toru-claude-agents push guard; see the README to remove it.)' >&2
    exit 2
  }

exit 0

#!/bin/sh
# Regression tests for push-guard.sh. Run: ./hooks/push-guard.test.sh
# Cases live in push-guard.cases.txt, tab-separated, tagged BLOCK or ALLOW.
dir=$(dirname "$0")
GUARD="$dir/push-guard.sh"
CASES="${1:-$dir/push-guard.cases.txt}"

[ -x "$GUARD" ] || { echo "FAIL: $GUARD is not executable"; exit 1; }
[ -r "$CASES" ] || { echo "FAIL: cannot read $CASES"; exit 1; }

fail=0
count=0
tab=$(printf '\t')
while IFS="$tab" read -r want cmd; do
  [ -z "$want" ] && continue
  count=$((count + 1))
  printf '{"tool_input":{"command":%s}}' "$(printf '%s' "$cmd" | jq -Rs .)" | "$GUARD" >/dev/null 2>&1
  if [ $? -eq 2 ]; then got=BLOCK; else got=ALLOW; fi
  if [ "$got" = "$want" ]; then
    printf 'ok    %-6s %s\n' "$got" "$cmd"
  else
    printf 'FAIL  want=%s got=%s  %s\n' "$want" "$got" "$cmd"
    fail=1
  fi
done < "$CASES"

# The guard must fail CLOSED when jq is unavailable, never wave a command through.
count=$((count + 1))
tmpbin=$(mktemp -d)
printf '%s\n' '{"tool_input":{"command":"git status"}}' | PATH="$tmpbin" "$GUARD" >/dev/null 2>&1
if [ $? -eq 2 ]; then
  printf 'ok    BLOCK  [no jq on PATH -> fails closed]\n'
else
  printf 'FAIL  want=BLOCK got=ALLOW  [no jq on PATH]\n'
  fail=1
fi
rmdir "$tmpbin"

echo "---"
if [ "$fail" -eq 0 ]; then
  echo "ALL PASS ($count cases)"
else
  echo "SOME FAILED ($count cases run)"
fi
exit "$fail"

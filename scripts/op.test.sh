#!/bin/sh
set -eu
repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $1"; exit 1; }

printf '%s\n' '#!/bin/sh' 'echo "${OP_SERVICE_ACCOUNT_TOKEN:-none}|$#|$*"' > "$tmp/real-op"
printf '%s\n' '#!/bin/sh' '[ -z "${KEYCHAIN_FAILS:-}" ] || exit 44' 'echo agent' > "$tmp/security"
sed "s|/opt/homebrew/bin/op|$tmp/real-op|" "$repo/scripts/op" > "$tmp/op"
chmod +x "$tmp/real-op" "$tmp/security"
PATH="$tmp:$PATH"
unset CLAUDECODE OP_SERVICE_ACCOUNT_TOKEN KEYCHAIN_FAILS

[ "$(sh "$tmp/op" read 'a b')" = 'none|2|read a b' ] || fail "token added outside Claude Code"
[ "$(CLAUDECODE=1 sh "$tmp/op" read 'a b')" = 'agent|2|read a b' ] || fail "token not added inside Claude Code"
[ "$(CLAUDECODE=1 OP_SERVICE_ACCOUNT_TOKEN=other sh "$tmp/op" read)" = 'other|1|read' ] || fail "existing token overwritten"
out=$(CLAUDECODE=1 KEYCHAIN_FAILS=1 sh "$tmp/op" read 2>/dev/null) && fail "succeeded without a token"
[ -z "$out" ] || fail "real op ran without a token"
echo ok

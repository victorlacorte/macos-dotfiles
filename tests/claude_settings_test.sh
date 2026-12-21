#!/bin/sh

set -eu

test_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd) || exit 1
repo_root=$(CDPATH='' cd -- "$test_dir/.." && pwd) || exit 1
script=$repo_root/scripts/claude-settings

tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT

CLAUDE_SETTINGS=$tmpdir/settings.json
CLAUDE_PATCH=$tmpdir/patch.json
export CLAUDE_SETTINGS CLAUDE_PATCH

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

cat > "$CLAUDE_SETTINGS" <<'EOF'
{
  "model": "opus",
  "permissions": { "allow": ["Old"], "deny": ["X"], "defaultMode": "auto" },
  "obsolete": true
}
EOF
cat > "$CLAUDE_PATCH" <<'EOF'
{
  "permissions": { "allow": ["New"] },
  "statusLine": { "type": "command" },
  "obsolete": null
}
EOF

"$script" check > /dev/null && fail "check should report drift"
"$script" apply > /dev/null

expected='{"model":"opus","permissions":{"allow":["New"],"deny":["X"],"defaultMode":"auto"},"statusLine":{"type":"command"}}'
jq -e --argjson want "$expected" '. == $want' "$CLAUDE_SETTINGS" > /dev/null ||
  fail "unexpected merge result: $(jq -c . "$CLAUDE_SETTINGS")"
[ -f "$CLAUDE_SETTINGS.bak" ] || fail "apply should keep a backup"

"$script" check > /dev/null || fail "check should pass after apply"

rm "$CLAUDE_SETTINGS"
"$script" apply > /dev/null
jq -e '.permissions.allow == ["New"] and (has("obsolete") | not)' "$CLAUDE_SETTINGS" > /dev/null ||
  fail "apply should create a missing settings file"

echo "claude-settings tests passed"

#!/usr/bin/env zsh
set -euo pipefail

ROOT="${CODEX_PRO_HOME:-$HOME/.local/share/codex-pro}"
RUNNER="${CODEX_PRO_RUNNER:-$HOME/.local/bin/pro-cli}"

fail() {
  print -u2 -- "FAIL: $*"
  exit 1
}

[[ -x "$RUNNER" ]] || fail "$RUNNER must exist and be executable"
zsh -n "$RUNNER" || fail "$RUNNER must pass zsh syntax check"
[[ -r "$ROOT/prompts/default-cli.md" ]] || fail "default prompt must exist"

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

capture="$tmpdir/codex-argv.txt"
cat > "$tmpdir/codex" <<'STUB'
#!/usr/bin/env zsh
set -euo pipefail
for arg in "$@"; do
  print -r -- "<$arg>"
done > "$CODEX_PRO_TEST_CAPTURE"
print -- "stubbed codex"
STUB

cat > "$tmpdir/fakecli" <<'STUB'
#!/usr/bin/env zsh
print -- "fakecli help"
STUB

ln -s "$RUNNER" "$tmpdir/pro-fakecli"
chmod +x "$tmpdir/codex" "$tmpdir/fakecli"

PATH="$tmpdir:$PATH" \
CODEX_PRO_TEST_CAPTURE="$capture" \
CODEX_PRO_MODEL="test-spark" \
"$tmpdir/pro-fakecli" "How" "do" "I" "list" "things?" >/dev/null

grep -q "<--disable>" "$capture" || fail "must disable a context source"
grep -q "<plugins>" "$capture" || fail "must disable plugins"
grep -q "<project_doc_max_bytes=0>" "$capture" || fail "must suppress project docs"
grep -q "<skills.include_instructions=false>" "$capture" || fail "must suppress skills instructions"
grep -q "<include_apps_instructions=false>" "$capture" || fail "must suppress apps instructions"
grep -q "<memories.use_memories=false>" "$capture" || fail "must suppress memories"
grep -q "<test-spark>" "$capture" || fail "must pass selected model"
grep -q "<model_reasoning_effort=\"low\">" "$capture" || fail "must use low reasoning effort"
grep -q "<exec>" "$capture" || fail "must use non-interactive exec"
grep -q "<--skip-git-repo-check>" "$capture" || fail "must work outside git repos"
grep -q "<--ignore-rules>" "$capture" || fail "must suppress exec policy rules"
grep -q "fakecli" "$capture" || fail "must include target CLI name in prompt context"
grep -q "How do I list things" "$capture" || fail "must forward the user prompt"

print -- "pro-cli smoke test passed"

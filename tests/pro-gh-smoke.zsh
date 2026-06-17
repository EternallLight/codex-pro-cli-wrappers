#!/usr/bin/env zsh
set -euo pipefail

ROOT="${CODEX_PRO_HOME:-$HOME/.local/share/codex-pro}"
BIN="${PRO_GH_BIN:-$HOME/.local/bin/pro-gh}"
PROMPT_FILE="$ROOT/prompts/pro-gh.md"

fail() {
  print -u2 -- "FAIL: $*"
  exit 1
}

[[ -x "$BIN" ]] || fail "$BIN must exist and be executable"
zsh -n "$BIN" || fail "$BIN must pass zsh syntax check"
[[ -r "$PROMPT_FILE" ]] || fail "$PROMPT_FILE must be readable"
grep -q "GitHub CLI specialist" "$PROMPT_FILE" || fail "prompt should identify the GitHub role"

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
chmod +x "$tmpdir/codex"

PATH="$tmpdir:$PATH" \
CODEX_PRO_TEST_CAPTURE="$capture" \
CODEX_PRO_MODEL="test-spark" \
CODEX_PRO_DISABLE_PREFETCH="1" \
"$BIN" "What" "was" "I" "working" "on" "last" "week?" >/dev/null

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
grep -q "What was I working on last week" "$capture" || fail "must forward the user prompt"

print -- "pro-gh smoke test passed"

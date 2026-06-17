#!/usr/bin/env zsh
set -euo pipefail

repo_dir="${0:A:h}"
prefix="${PREFIX:-$HOME/.local}"
bin_dir="${BIN_DIR:-$prefix/bin}"
share_dir="${CODEX_PRO_HOME:-$prefix/share/codex-pro}"
prompt_dir="$share_dir/prompts"
test_dir="$share_dir/tests"

targets=(
  cmux
  docker
  gcloud
  git
  jq
  kubectl
  npm
  packx
  psql
  rg
  terraform
)

fail() {
  print -u2 -- "install.sh: $*"
  exit 1
}

[[ -r "$repo_dir/bin/pro-cli" ]] || fail "run this script from the cloned repository"

mkdir -p "$bin_dir" "$prompt_dir" "$test_dir"

cp "$repo_dir/bin/pro-cli" "$bin_dir/pro-cli"
cp "$repo_dir/bin/pro-gh" "$bin_dir/pro-gh"
chmod +x "$bin_dir/pro-cli" "$bin_dir/pro-gh"

cp "$repo_dir/prompts/"*.md "$prompt_dir/"
cp "$repo_dir/tests/"*.zsh "$test_dir/"
chmod +x "$test_dir/"*.zsh

installed=()
skipped=()
for target in "${targets[@]}"; do
  if command -v "$target" >/dev/null 2>&1; then
    ln -sf "$bin_dir/pro-cli" "$bin_dir/pro-$target"
    installed+=("pro-$target")
  else
    rm -f "$bin_dir/pro-$target"
    skipped+=("pro-$target")
  fi
done

if command -v gh >/dev/null 2>&1; then
  installed+=("pro-gh")
else
  print -- "Note: pro-gh was installed, but it requires gh on PATH before it can run."
fi

print -- "Installed core files into $share_dir"
print -- "Installed commands into $bin_dir"

if (( ${#installed[@]} > 0 )); then
  print -- "Wrappers installed:"
  printf '  %s\n' "${installed[@]}"
fi

if (( ${#skipped[@]} > 0 )); then
  print -- "Wrappers skipped because the target CLI was not found:"
  printf '  %s\n' "${skipped[@]}"
fi

if [[ ":$PATH:" != *":$bin_dir:"* ]]; then
  print -- ""
  print -- "Add this to your shell profile if $bin_dir is not already on PATH:"
  print -- "  export PATH=\"$bin_dir:\$PATH\""
fi

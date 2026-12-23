#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NVIM_BIN="${NVIM_BIN:-nvim}"
PRETTIER_BIN="${PRETTIER_BIN:-$(command -v prettier || printf "%s/.local/bin/prettier" "$HOME")}" 
[ -x "$PRETTIER_BIN" ] || { echo "missing Prettier: $PRETTIER_BIN" >&2; exit 1; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP/home"
export XDG_CONFIG_HOME="$TMP/xdg/config"
export XDG_DATA_HOME="$TMP/xdg/data"
export XDG_STATE_HOME="$TMP/xdg/state"
export XDG_CACHE_HOME="$TMP/xdg/cache"
mkdir -p "$HOME/unix-toolkit-tools/nvim-setup/config" "$TMP/xdg"
ln -s "$HERE/config/markdown.lua" "$HOME/unix-toolkit-tools/nvim-setup/config/markdown.lua"
printf '#  title\n\n-   first\n-   second\n' > "$TMP/auto.md"
printf '#  title\n\n-   first\n-   second\n' > "$TMP/off.md"
"$NVIM_BIN" --headless -u NONE --cmd "set rtp^=$HERE" \
  -c "lua dofile(\"$HERE/config/markdown.lua\")" "$TMP/auto.md" \
  -c 'lua vim.bo.filetype="markdown"' -c 'write' -c 'qa'
"$PRETTIER_BIN" --parser markdown --prose-wrap preserve --no-config --no-editorconfig < "$TMP/auto.md" > "$TMP/expected.md"
cmp -s "$TMP/auto.md" "$TMP/expected.md" || { echo "auto-format did not save Prettier output" >&2; diff -u "$TMP/expected.md" "$TMP/auto.md" || true; exit 1; }
"$NVIM_BIN" --headless -u NONE --cmd "set rtp^=$HERE" \
  -c "lua dofile(\"$HERE/config/markdown.lua\"); vim.cmd(\"MarkdownFormat off\")" "$TMP/off.md" \
  -c 'lua vim.bo.filetype="markdown"' -c 'write' -c 'qa'
printf '#  title\n\n-   first\n-   second\n' > "$TMP/expected.md"
cmp -s "$TMP/off.md" "$TMP/expected.md" || { echo "MarkdownFormat off still changed file" >&2; exit 1; }
echo 'Markdown save format: PASS; MarkdownFormat off: PASS'

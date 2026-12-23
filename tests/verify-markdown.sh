#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NVIM_BIN="${NVIM_BIN:-nvim}"
PRETTIER_BIN="${PRETTIER_BIN:-$HOME/.local/bin/prettier}"
[ -x "$PRETTIER_BIN" ] || { echo "missing Prettier: $PRETTIER_BIN" >&2; exit 1; }
TMP="$(mktemp -d "${TMPDIR:-/tmp}/nvim-setup-test.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
export XDG_CONFIG_HOME="$TMP/config" XDG_DATA_HOME="$TMP/data" XDG_STATE_HOME="$TMP/state" XDG_CACHE_HOME="$TMP/cache"
mkdir -p "$TMP/home/.local/bin" "$TMP/home/unix-toolkit-tools/nvim-setup/config"
export HOME="$TMP/home"
ln -s "$PRETTIER_BIN" "$HOME/.local/bin/prettier"
ln -s "$HERE/config/markdown.lua" "$HOME/unix-toolkit-tools/nvim-setup/config/markdown.lua"
"$NVIM_BIN" --headless -i NONE -u NONE \
  -c "lua dofile(\"$HERE/config/markdown.lua\"); vim.api.nvim_buf_set_lines(0,0,-1,false,{\"#  title\",\"\",\"-   first\",\"-   second\"}); vim.bo.filetype=\"markdown\"; vim.api.nvim_exec_autocmds(\"BufWritePre\",{buffer=0}); local s=table.concat(vim.api.nvim_buf_get_lines(0,0,-1,false),\"\\n\"); assert(s~=\"#  title\\n\\n-   first\\n-   second\"); print(\"Markdown autoformat: PASS\")" +qa!
"$NVIM_BIN" --headless -i NONE -u NONE \
  -c "lua dofile(\"$HERE/config/markdown.lua\"); vim.cmd(\"MarkdownFormat off\"); vim.api.nvim_buf_set_lines(0,0,-1,false,{\"#  title\",\"\",\"-   first\",\"-   second\"}); vim.bo.filetype=\"markdown\"; vim.api.nvim_exec_autocmds(\"BufWritePre\",{buffer=0}); assert(table.concat(vim.api.nvim_buf_get_lines(0,0,-1,false),\"\\n\")==\"#  title\\n\\n-   first\\n-   second\"); print(\"MarkdownFormat off: PASS\")" +qa!

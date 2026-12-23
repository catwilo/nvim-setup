#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NVIM_BIN="${NVIM_BIN:-nvim}"
"$NVIM_BIN" --headless -i NONE -u NONE \
  -c "lua dofile(\"$HERE/config/theme.lua\"); local h=vim.api.nvim_get_hl(0,{name=\"Normal\",link=false}); assert(vim.g.colors_name==\"vaporwave\"); assert(h.fg==0xffe5ef and h.bg==0x171020); print(\"Vaporwave theme: PASS (Normal fg=#ffe5ef bg=#171020)\")" +qa

#!/usr/bin/env bash
# nvim-setup — full idempotent installer with snapshot/rollback + bin resolution.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$HERE/versions.env"
# shellcheck disable=SC1091
source "$HERE/lib/state.sh"
# shellcheck disable=SC1091
source "$HERE/lib/resolve-bin.sh"

export PATH="$HOME/.local/bin:$PATH"
export npm_config_prefix="$HOME/.local"
export npm_config_engine_strict=true
bash "$HERE/lib/install-nvim.sh"

G='\033[32m'; R='\033[31m'; C='\033[36m'; Y='\033[33m'; B='\033[1m'; Z='\033[0m'
ok()   { printf "${G}  ✔  %s${Z}\n" "$1"; }
err()  { printf "${R}  ✗  %s${Z}\n" "$1" >&2; }
info() { printf "${C}  →  %s${Z}\n" "$1"; }
warn() { printf "${Y}  !  %s${Z}\n" "$1"; }
step() { printf "\n${B}══ %s ══${Z}\n" "$1"; }

command -v nvim >/dev/null || { err "nvim not in PATH"; exit 1; }
command -v npm >/dev/null || { err "npm not in PATH"; exit 1; }
node_major=$(node -p 'Number(process.versions.node.split(".")[0])') || exit 1
[ "$node_major" -ge "$NODE_MIN_MAJOR" ] || { err "Node $NODE_MIN_MAJOR+ required"; exit 1; }

step "0/6  Snapshot current versions (for rollback)"
snapshot_versions && ok "snapshot saved"

step "1/6  Installing nvim config"
NVIM_CFG="$HOME/.config/nvim"
mkdir -p "$NVIM_CFG"
for name in init.lua servers.lua; do
  target="$NVIM_CFG/$name"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    backup="$target.nvim-setup.bak"
    if [ -e "$backup" ]; then
      err "refusing to overwrite existing backup: $backup"
      exit 1
    fi
    mv -- "$target" "$backup"
    ok "saved previous config as $backup"
  fi
done
ln -sfn "$HERE/config/init.lua" "$NVIM_CFG/init.lua" && ok "init.lua -> $NVIM_CFG/init.lua"
ln -sfn "$HERE/lib/servers.lua" "$NVIM_CFG/servers.lua" && ok "servers.lua symlinked"

step "2/6  Syncing nvim plugins"
if nvim --headless "+Lazy! sync" +qa; then
  ok "plugins synced"
else
  err "plugin sync failed"
  exit 1
fi

step "3/6  Installing pinned npm LSP servers"
for spec in "${NPM_LSP_SERVERS[@]}"; do
  pkg="${spec%@*}"; want="${spec#*@}"
  pkgjson="$HOME/.local/lib/node_modules/$pkg/package.json"
  have=""
  if [ -f "$pkgjson" ]; then
    have="$(node -p 'require(process.argv[1]).version' "$pkgjson")" || exit 1
  fi
  if [ "$have" = "$want" ]; then ok "$spec (present)"; continue; fi
  info "installing $spec ..."
  if npm install -g "$spec" --no-fund --no-audit; then
    ok "$spec"
  else
    err "failed: $spec"
    exit 1
  fi
done

step "4/6  Resolving server binaries"
while IFS= read -r cmd; do
  [ -z "$cmd" ] && continue
  if resolve_bin "$cmd" >/dev/null; then ok "$cmd"; else warn "could not resolve $cmd"; fi
done < <(grep -oE 'cmd = "[^"]+"' "$HERE/lib/servers.lua" | sed 's/cmd = "//; s/"$//' | grep -v lua-language-server)

step "5/6  Installing lua-language-server"
bash "$HERE/lib/install-lua-ls.sh"

step "6/6  Verifying"
if bash "$HERE/lib/verify.sh"; then
  ok "Setup complete."
else
  warn "Verification failed — rolling back to previous versions"
  rollback_versions && warn "rolled back; re-run after fixing versions.env"
  exit 1
fi

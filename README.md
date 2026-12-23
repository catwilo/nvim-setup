# nvim-setup

Reproducible Neovim IDE setup. LSP + completion + diagnostics for
TypeScript/React, SCSS/CSS, JSON, Lua. Pinned versions, snapshot/rollback,
binary resolution. Host-side (no container), clipboard via clipso (OSC52 + X11).

Neovim 0.12.2 on Linux x86_64 (0.11+ on Termux) | Node 20+ | lazy.nvim

## Install

    bash ~/unix-toolkit-tools/nvim-setup/install.sh

Runs: install verified Neovim -> snapshot -> plugin sync -> pinned npm
servers in ~/.local -> binary resolution -> LuaLS -> verify. npm uses a
user-local prefix and does not change system packages.

On Termux, LuaLS comes from the native `lua-language-server` package.

## Verify

    bash ~/unix-toolkit-tools/nvim-setup/lib/verify.sh

## Versions and rollback

All versions pinned in versions.env (single source of truth).

    lib/state.sh show       current snapshot
    lib/state.sh snapshot   save current global versions
    lib/state.sh rollback   reinstall the snapshot exact npm versions

## Add a language

1. Add one entry to lib/servers.lua (cmd = the server binary name).
2. Add its npm package to NPM_LSP_SERVERS in versions.env (pinned).
3. Run install.sh. The config enables a server only if its binary resolves.

## Keymaps (LSP)

gd definition, gr references, K hover, <leader>rn rename,
<leader>ca code action, [d / ]d prev/next diagnostic.

## Theme and Markdown

Edit config/palette.lua to change the vaporwave colors; config/theme.lua maps
them to editor highlights. Restart Neovim to apply changes.
Markdown formats on save using the pinned local Prettier installation.
Use :MarkdownFormat off to disable it for the session and :MarkdownFormat on
to enable it again. Formatter errors stop the save and preserve buffer text.

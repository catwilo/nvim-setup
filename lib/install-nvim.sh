#!/usr/bin/env bash
# Install the pinned Neovim binary without changing system packages.
set -Eeuo pipefail
IFS=$'\n\t'

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../versions.env"
export PATH="$HOME/.local/bin:$PATH"

version=$(nvim --version 2>/dev/null || true)
version=${version%%$'\n'*}
if [[ $version == "NVIM v$NVIM_VERSION"* ]]; then
    exit 0
fi

if [[ -n ${TERMUX_VERSION:-} || -d /data/data/com.termux ]]; then
    if [[ $version =~ ^NVIM[[:space:]]v([0-9]+)\.([0-9]+)\. ]] &&
       (( BASH_REMATCH[1] > 0 || BASH_REMATCH[2] >= 11 )); then
        exit 0
    fi
    printf 'Neovim 0.11+ is required; update the Termux neovim package.\n' >&2
    exit 1
fi

if [[ $(uname -s) != Linux || $(uname -m) != x86_64 ]]; then
    printf 'Neovim installer supports Linux x86_64 only.\n' >&2
    exit 1
fi

dest="$HOME/.local/opt/nvim-$NVIM_VERSION"
link="$HOME/.local/bin/nvim"
if [[ -e $link && ! -L $link ]]; then
    printf 'Refusing to replace existing file: %s\n' "$link" >&2
    exit 1
fi
if [[ -e $dest && ! -x $dest/bin/nvim ]]; then
    printf 'Incomplete Neovim installation at %s\n' "$dest" >&2
    exit 1
fi
if [[ ! -x $dest/bin/nvim ]]; then
    mkdir -p "$HOME/.local/opt" "$HOME/.local/bin"
    temp_dir=$(mktemp -d "$HOME/.local/opt/.nvim-setup.XXXXXX")
    trap 'rm -rf -- "$temp_dir"' EXIT
    archive="$temp_dir/nvim.tar.gz"
    curl -fL --retry 3 --output "$archive" \
        "https://github.com/neovim/neovim/releases/download/v$NVIM_VERSION/nvim-linux-x86_64.tar.gz"
    printf '%s  %s\n' "$NVIM_SHA256" "$archive" | sha256sum -c -
    tar -xzf "$archive" -C "$temp_dir"
    [[ -x $temp_dir/nvim-linux-x86_64/bin/nvim ]]
    mv "$temp_dir/nvim-linux-x86_64" "$dest"
fi
installed=$("$dest/bin/nvim" --version)
installed=${installed%%$'\n'*}
[[ $installed == "NVIM v$NVIM_VERSION"* ]]
mkdir -p "$HOME/.local/bin"
ln -sfn "$dest/bin/nvim" "$link"
printf 'Installed %s at %s\n' "$installed" "$link"

#!/usr/bin/env bash
set -euo pipefail
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KERNEL_VERSION="${KERNEL_VERSION:-$(tr -d '[:space:]' < "$repo_root/VERSION")}"
if [ "$EUID" -ne 0 ]; then APT_COMMAND=(sudo apt-get); else APT_COMMAND=(apt-get); fi
"${APT_COMMAND[@]}" update -q
"${APT_COMMAND[@]}" install -y --no-install-recommends \
    build-essential ca-certificates curl devscripts equivs git lintian debhelper-compat pkg-config \
    "linux-image-$KERNEL_VERSION" "linux-headers-$KERNEL_VERSION"

export CARGO_HOME="$repo_root/.cargo"
export RUSTUP_HOME="$repo_root/.rustup"
if [ ! -x "$CARGO_HOME/bin/rustup" ]; then
    installer="$(mktemp)"
    trap 'rm -f "$installer"' EXIT
    curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs -o "$installer"
    sh "$installer" -y --no-modify-path --profile minimal --default-toolchain stable
else
    "$CARGO_HOME/bin/rustup" toolchain install stable --profile minimal
fi

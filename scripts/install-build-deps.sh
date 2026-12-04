#!/usr/bin/env bash

# SPDX-License-Identifier: BSD-3-Clause
# Copyright 2026 <Nitrux Latinoamericana S.C. <hello@nxos.org>>


# -- Exit on errors.

set -euo pipefail


# -- Read the target kernel version.

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KERNEL_VERSION="${KERNEL_VERSION:-$(tr -d '[:space:]' < "$repo_root/VERSION")}"


# -- Check if running as root.

if [ "$EUID" -ne 0 ]; then APT_COMMAND=(sudo apt-get); else APT_COMMAND=(apt-get); fi


# -- Install build packages.

"${APT_COMMAND[@]}" update -q
"${APT_COMMAND[@]}" install -y --no-install-recommends \
    build-essential ca-certificates curl devscripts equivs git lintian debhelper-compat pkg-config \
    "linux-image-$KERNEL_VERSION" "linux-headers-$KERNEL_VERSION"


# -- Install the Rust toolchain.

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

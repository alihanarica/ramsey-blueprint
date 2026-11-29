#!/usr/bin/env bash
# Reference installer; review before use. Managed environments: approved wrapper.
set -euo pipefail
export RAMSEY_PREFIX="${RAMSEY_PREFIX:-${XDG_DATA_HOME:-$HOME/.local/share}/ramsey-blueprint}"
export ELAN_HOME="$RAMSEY_PREFIX/elan"
mkdir -p "$RAMSEY_PREFIX/bin"
if [ ! -x "$ELAN_HOME/bin/elan" ]; then
  installer=$(mktemp)
  trap 'rm -f "$installer"' EXIT
  curl --fail --location --retry 2 https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -o "$installer"
  bash "$installer" -y --default-toolchain none --no-modify-path
fi
export PATH="$ELAN_HOME/bin:$PATH"
elan toolchain install leanprover/lean4:v4.16.0
elan default leanprover/lean4:v4.16.0
ln -sf "$ELAN_HOME/bin/lean" "$RAMSEY_PREFIX/bin/lean"
ln -sf "$ELAN_HOME/bin/lake" "$RAMSEY_PREFIX/bin/lake"
lean --version
lake --version

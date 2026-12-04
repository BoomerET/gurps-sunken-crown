#!/usr/bin/env bash
# Copy the compendiums from Foundry into the repo and unpack them to JSON in src/packs.
#   npm run pull
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/sync-lib.sh"

require_closed

# Replace packs/ outright: copying a LevelDB database over an older copy can corrupt it.
rm -rf packs
$SUDO cp -a "$MOD/packs" packs
$SUDO chown -R "$(id -un):$(id -gn)" packs
npm run unpack
snapshot_local "$SNAP"
echo
echo "Pulled.  Changes in the repo:"
git status --short

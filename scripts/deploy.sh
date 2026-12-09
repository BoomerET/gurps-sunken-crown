#!/usr/bin/env bash
# Build the compendiums and install the module into Foundry.
#   npm run deploy              normal deploy
#   npm run deploy -- --force   overwrite compendium edits on the server (they will be lost)
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/sync-lib.sh"

FORCE=""
[[ "${1:-}" == "--force" ]] && FORCE=1

require_closed

if [[ -z "$FORCE" && -d "$MOD/packs" ]]; then
  if [[ ! -d "$SNAP" ]]; then
    echo "There's no record of a previous pull or deploy, so I can't tell whether" >&2
    echo "the server has compendium edits that aren't in the repo yet." >&2
    echo "Run  npm run pull  first.  (Or  npm run deploy -- --force  to overwrite the server.)" >&2
    exit 1
  fi
  echo "Checking the server for compendium edits that aren't in the repo..."
  snapshot_server .sync/server-now
  if ! diff -rq "$SNAP" .sync/server-now >/dev/null; then
    echo "The server's compendiums have changed since your last pull or deploy:" >&2
    diff -rq "$SNAP" .sync/server-now | sed 's#\.sync/##g' | head -20 >&2
    echo "Run  npm run pull  to bring those edits into the repo first." >&2
    echo "(Or  npm run deploy -- --force  to overwrite them.)" >&2
    exit 1
  fi
fi

npm run build
$SUDO mkdir -p "$MOD"
# Replace the packs outright: copying a LevelDB database over an older copy can corrupt it.
$SUDO rm -rf "$MOD/packs"
$SUDO cp -a README.md LICENSE packs "$MOD"/
# Install module.json without its manifest and download URLs, so Foundry's
# Update / Update All can never replace this working copy with a GitHub release.
# The repo's module.json (and every release) keeps them.
DEPLOY_MANIFEST="$(mktemp)"
node -e '
  const fs = require("fs");
  const m = JSON.parse(fs.readFileSync("module.json", "utf8"));
  delete m.manifest;
  delete m.download;
  fs.writeFileSync(process.argv[1], JSON.stringify(m, null, 2) + "\n");
' "$DEPLOY_MANIFEST"
$SUDO cp "$DEPLOY_MANIFEST" "$MOD/module.json"
rm -f "$DEPLOY_MANIFEST"
# Map images and other files the scenes use.  Replaced outright, like the packs.
if [[ -d assets ]]; then
  $SUDO rm -rf "$MOD/assets"
  $SUDO cp -a assets "$MOD"/
fi
$SUDO chown -R "$FOUNDRY_OWNER" "$MOD"
snapshot_local "$SNAP"
echo "Deployed to $MOD.  Launch the world to see the changes."

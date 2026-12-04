# Shared settings and helpers for scripts/deploy.sh and scripts/pull-packs.sh.
# Run those scripts from the repo on the Foundry server, as your normal user (not root).

# Where Foundry keeps this module, and the account Foundry runs as.
MOD="${SUNKEN_MOD:-/var/lib/foundryvtt/data/Data/modules/gurps-sunken-crown}"
FOUNDRY_OWNER="${SUNKEN_FOUNDRY_OWNER:-foundry:foundry}"
SUDO="${SUNKEN_SUDO-sudo}"

# Snapshot of the compendium contents as of the last pull or deploy (JSON, not committed).
SNAP=".sync/last-sync"

cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [[ $EUID -eq 0 && -z "${SUNKEN_ALLOW_ROOT:-}" ]]; then
  echo "Run this as your normal user, not root.  It uses sudo only where it needs to." >&2
  exit 1
fi

# Refuse to touch the databases while Foundry has them open (a world using the module is running).
require_closed() {
  if ! command -v lsof >/dev/null; then
    echo "lsof isn't installed, so I can't check whether Foundry has the compendiums open." >&2
    echo "Install it with:  sudo apt install lsof" >&2
    exit 1
  fi
  local open_files
  open_files="$($SUDO lsof +D "$MOD/packs" 2>/dev/null || true)"
  if [[ -n "$open_files" ]]; then
    echo "Foundry has this module's compendiums open." >&2
    echo "Return to Setup (or shut the world down) and run this again." >&2
    exit 1
  fi
}

# Extract a copy of the server's compendiums to JSON in $1, for comparing.
snapshot_server() {
  local tmp
  tmp="$(mktemp -d)"
  $SUDO cp -a "$MOD/packs" "$tmp/packs"
  $SUDO chown -R "$(id -un):$(id -gn)" "$tmp"
  rm -rf "$1"
  node scripts/packs.mjs snapshot "$tmp/packs" "$1"
  rm -rf "$tmp"
}

# Extract the repo's built compendiums to JSON in $1.
snapshot_local() {
  rm -rf "$1"
  node scripts/packs.mjs snapshot packs "$1"
}

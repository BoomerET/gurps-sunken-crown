# The Sunken Crown

A homebrew megadungeon for **GURPS 4th Edition**, packaged as a Foundry VTT module for the [GURPS Game Aid](https://github.com/crnormand/gurps).

Three centuries ago, the sorcerer-king Aldric Varrow's citadel dropped into the earth, leaving a sinkhole ringed by seven granite tors.  The ruin keeps going down.

> **Unofficial.**  This is a fan project, not affiliated with or endorsed by Steve Jackson Games.  GURPS is a trademark of Steve Jackson Games.  All content here is original; rules are referenced by name only.  You need the GURPS Basic Set to play.

## Requirements

- Foundry VTT v14
- GURPS 4th Edition Game Aid (Unofficial) 0.18.27 or later

## Install

In Foundry, go to **Add-on Modules → Install Module** and paste this manifest URL:

```
https://github.com/BoomerET/gurps-sunken-crown/releases/latest/download/module.json
```

## What's in it

| Compendium | Contents |
| --- | --- |
| Lore & Locations | Region, Hollin's Ford, entrances, wildlife, rumors |
| Bestiary & NPCs | Creatures and characters (in progress) |
| Tables | Surface encounters, weather, rumors |
| Maps | Scenes (in progress) |
| Treasure | Unique items (in progress) |
| The Sunken Crown | Adventure: imports everything at once (in progress) |

## Development

Content lives as JSON in `src/packs/`.  The compiled compendium databases in `packs/` are build output and aren't committed.

Run these on the Foundry server, from the repo, as your normal user (not root):

```
npm install
npm run build    # src/packs -> packs (compendium databases)
npm run deploy   # build, then install the module into Foundry
npm run pull     # copy compendiums edited in Foundry back into src/packs
```

`deploy` and `pull` refuse to run while a world has the compendiums open, so return to Setup first.  `deploy` also refuses if the server's compendiums have been edited in Foundry since your last pull or deploy, so you can't overwrite that work by accident.  Run `npm run pull` first, or `npm run deploy -- --force` to overwrite the server's copy anyway.

The scripts assume Foundry keeps its data in `/var/lib/foundryvtt/data/Data` and runs as the `foundry` user.  If yours differs, edit the two settings at the top of `scripts/sync-lib.sh`.

## Releasing

Publish a GitHub release with a tag like `v0.1.0`.  The release workflow builds the packs, stamps the version into `module.json`, and attaches `module.json` and `module.zip` to the release.

## License

MIT.  See [LICENSE](LICENSE).

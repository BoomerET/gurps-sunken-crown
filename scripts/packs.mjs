// Compile JSON sources in src/packs into Foundry compendium databases in packs/,
// or extract the databases back into JSON after editing content inside Foundry.
//   npm run build   -> src/packs/<name>  ->  packs/<name>
//   npm run unpack  -> packs/<name>      ->  src/packs/<name>
//   node scripts/packs.mjs snapshot <packsDir> <outDir>   (used by deploy.sh / pull-packs.sh)
// Close the world in Foundry (or stop the server) before running these: Foundry locks the databases.
import { compilePack, extractPack } from "@foundryvtt/foundryvtt-cli";
import { existsSync, mkdirSync, readFileSync } from "node:fs";

const [mode, fromRoot, toRoot] = process.argv.slice(2);
const manifest = JSON.parse(readFileSync("module.json", "utf8"));

for (const pack of manifest.packs) {
  const src = `src/packs/${pack.name}`;
  const dest = `packs/${pack.name}`;
  if (mode === "pack") {
    mkdirSync(src, { recursive: true }); // packs with no content yet still get an empty database
    await compilePack(src, dest, { log: true, recursive: true });
  } else if (mode === "unpack") {
    if (!existsSync(dest)) continue;
    await extractPack(dest, src, { log: true, clean: true });
  } else if (mode === "snapshot" && fromRoot && toRoot) {
    const db = `${fromRoot}/${pack.name}`;
    if (!existsSync(db)) continue;
    await extractPack(db, `${toRoot}/${pack.name}`, { clean: true });
  } else {
    console.error("usage: node scripts/packs.mjs pack | unpack | snapshot <packsDir> <outDir>");
    process.exit(1);
  }
}

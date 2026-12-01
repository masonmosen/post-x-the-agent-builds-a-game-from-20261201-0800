// Entry program for make.fun's "The agent builds a game from one prompt".
// It does exactly one thing: copy POST.json (the X post's address) from
// this repository into the output directory the house reads.
//
// Run it like the kit says:
//   mkdir -p out && MAKEFUN_BOT_DIR=. MAKEFUN_OUTPUT_DIR=out node main.ts
//
// Standard library only, no network. The two runs must write the same
// bytes, so this copies the file byte for byte and never rewrites it.
import { copyFileSync, mkdirSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const repoDir = process.env.MAKEFUN_BOT_DIR
  ? resolve(process.env.MAKEFUN_BOT_DIR)
  : dirname(fileURLToPath(import.meta.url));
const outputDir = process.env.MAKEFUN_OUTPUT_DIR
  ? process.env.MAKEFUN_OUTPUT_DIR
  : "/output";

mkdirSync(outputDir, { recursive: true });
copyFileSync(join(repoDir, "POST.json"), join(outputDir, "POST.json"));

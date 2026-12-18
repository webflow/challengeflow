import { spawn } from "node:child_process";
import { existsSync, readdirSync } from "node:fs";
import { join } from "node:path";
import { createInterface } from "node:readline/promises";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";

const challengesRoot = fileURLToPath(new URL("../challenges/", import.meta.url));

function directories(path) {
  if (!existsSync(path)) return [];
  return readdirSync(path, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && /^[a-z0-9][a-z0-9-]*$/.test(entry.name))
    .map((entry) => entry.name)
    .sort();
}

async function run() {
  const [, , command, ...args] = process.argv;
  const { values } = parseArgs({ args, options: { challenge: { type: "string" } } });
  const challenges = directories(join(challengesRoot, "typescript"))
    .filter((name) => existsSync(join(challengesRoot, "typescript", name, "package.json")))
    .map((name) => `typescript/${name}`);
  if (!challenges.length) throw new Error("No Node.js challenge is available. Run start-interview to open your interview challenge.");

  let selected = values.challenge;
  if (selected === undefined && challenges.length === 1) selected = challenges[0];
  if (selected === undefined && process.stdin.isTTY && process.stdout.isTTY) {
    for (const [index, challenge] of challenges.entries()) console.log(`${index + 1}. ${challenge}`);
    const prompt = createInterface({ input: process.stdin, output: process.stdout });
    try {
      const answer = (await prompt.question("Choose a challenge: ")).trim();
      if (/^[1-9][0-9]*$/.test(answer)) selected = challenges[Number(answer) - 1];
    } finally {
      prompt.close();
    }
  }
  if (!challenges.includes(selected)) {
    throw new Error(`Use --challenge with one of: ${challenges.join(", ")}`);
  }

  const child = spawn(process.execPath, [process.env.npm_execpath, "run", command], {
    cwd: join(challengesRoot, selected),
    stdio: "inherit",
  });
  process.once("SIGINT", () => child.kill("SIGINT"));
  process.once("SIGTERM", () => child.kill("SIGTERM"));
  child.once("error", fail);
  child.once("exit", (code, signal) => {
    process.exitCode = code ?? (signal === "SIGINT" ? 130 : 143);
  });
}

function fail(error) {
  console.error(error.message);
  process.exitCode = 1;
}

run().catch(fail);

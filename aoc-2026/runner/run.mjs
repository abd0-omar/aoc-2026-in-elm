#!/usr/bin/env node
import { spawnSync } from "node:child_process";
import fs from "node:fs";
import { createRequire } from "node:module";
import path from "node:path";
import { performance } from "node:perf_hooks";

const ROOT = path.resolve(import.meta.dirname, "..");
const USE_COLOR = Boolean(process.stdout.isTTY) && !process.env.NO_COLOR;

const c = {
  bold: (s) => (USE_COLOR ? `\x1b[1m${s}\x1b[0m` : s),
  dim: (s) => (USE_COLOR ? `\x1b[2m${s}\x1b[0m` : s),
  green: (s) => (USE_COLOR ? `\x1b[32m${s}\x1b[0m` : s),
  red: (s) => (USE_COLOR ? `\x1b[31m${s}\x1b[0m` : s),
  yellow: (s) => (USE_COLOR ? `\x1b[33m${s}\x1b[0m` : s),
  cyan: (s) => (USE_COLOR ? `\x1b[36m${s}\x1b[0m` : s),
};

function printUsage() {
  console.log(`Usage: node runner/run.mjs <day> [options]

Arguments:
  <day>            Day number (1..25, 01..25) or NN

Options:
  -p, --part <1|2> Run only Part 1 or Part 2
  --opt, --optimize Compile with elm make --optimize
  --skip-sample    Skip sample assertion and run directly on real input
  --sample-only    Run only on sample input
  --input <path>   Override input file path
  -h, --help       Show this help message`);
}

function parseArgs(argv) {
  const opts = {
    dayArg: null,
    part: null,
    optimize: false,
    skipSample: false,
    sampleOnly: false,
    inputOverride: null,
    help: false,
  };

  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === "-h" || arg === "--help") {
      opts.help = true;
    } else if (arg === "--opt" || arg === "--optimize") {
      opts.optimize = true;
    } else if (arg === "--skip-sample") {
      opts.skipSample = true;
    } else if (arg === "--sample-only") {
      opts.sampleOnly = true;
    } else if (arg === "-p" || arg === "--part") {
      const val = argv[++i];
      if (val !== "1" && val !== "2") {
        throw new Error(`Invalid --part value "${val ?? ""}". Expected 1 or 2.`);
      }
      opts.part = Number(val);
    } else if (arg === "--input") {
      const val = argv[++i];
      if (!val) {
        throw new Error("Missing path after --input.");
      }
      opts.inputOverride = val;
    } else if (arg.startsWith("-")) {
      throw new Error(`Unknown option: ${arg}`);
    } else if (opts.dayArg === null) {
      opts.dayArg = arg;
    } else {
      throw new Error(`Unexpected argument: ${arg}`);
    }
  }

  return opts;
}

function resolveDay(dayArg) {
  if (!dayArg) {
    throw new Error("Missing <day> argument (e.g., 01 or 1).");
  }
  if (dayArg.toUpperCase() === "NN") {
    return { id: "NN", moduleName: "DayNN" };
  }
  if (!/^\d{1,2}$/.test(dayArg)) {
    throw new Error(`Invalid day "${dayArg}". Expected 1..25 (or NN).`);
  }
  const num = Number(dayArg);
  if (num < 1 || num > 25) {
    throw new Error(`Day ${num} out of range. Expected 1..25.`);
  }
  const id = String(num).padStart(2, "0");
  return { id, moduleName: `Day${id}` };
}

function formatDuration(ms) {
  if (ms < 1) {
    return `${(ms * 1000).toFixed(0)} µs`;
  }
  if (ms < 1000) {
    return `${ms.toFixed(2)} ms`;
  }
  return `${(ms / 1000).toFixed(3)} s`;
}

function formatValue(label, value, suffix = "") {
  if (value.includes("\n")) {
    return `${label} =${suffix ? ` ${suffix}` : ""}\n${value}`;
  }
  return `${label} = ${value}${suffix ? `  ${suffix}` : ""}`;
}

function writeIfChanged(filePath, content) {
  if (fs.existsSync(filePath) && fs.readFileSync(filePath, "utf8") === content) {
    return;
  }
  fs.writeFileSync(filePath, content, "utf8");
}

function normalizeInput(raw) {
  return raw.replace(/\r\n/g, "\n").replace(/\n$/, "");
}

function callElm(app, action, input = "") {
  return new Promise((resolve) => {
    let settled = false;
    const t0 = performance.now();

    const handler = (response) => {
      if (settled) return;
      settled = true;
      const elapsedMs = performance.now() - t0;
      app.ports.onResponse.unsubscribe(handler);
      resolve({ response, elapsedMs });
    };

    app.ports.onResponse.subscribe(handler);

    try {
      app.ports.onCommand.send({ action, input });
    } catch (err) {
      if (!settled) {
        settled = true;
        const elapsedMs = performance.now() - t0;
        app.ports.onResponse.unsubscribe(handler);
        resolve({
          response: {
            ok: false,
            error: err instanceof Error ? err.message : String(err),
          },
          elapsedMs,
        });
      }
    }
  });
}

async function runPart({ app, partNumber, action, meta, opts, inputPath, realInput }) {
  console.log(`\n${c.bold(c.cyan(`=== Part ${partNumber} ===`))}`);

  const sampleText = meta.sample ?? "";
  const hasRealSample = sampleText !== "" && sampleText !== "<TEST-INPUT>";

  if (!opts.skipSample) {
    if (!hasRealSample) {
      console.log(c.dim("Sample: skipped (no sample input set)"));
    } else {
      const { response, elapsedMs } = await callElm(app, action, sampleText);
      const timing = c.dim(`[${formatDuration(elapsedMs)}]`);

      if (!response.ok) {
        console.log(`${c.red("Sample: ERROR")}  ${timing}`);
        console.log(`  ${response.error}`);
        return false;
      }

      if (meta.expectedSample === null) {
        console.log(
          formatValue("Sample", c.yellow(response.value), `${timing} ${c.dim("(no expected value set)")}`)
        );
      } else if (response.value === meta.expectedSample) {
        const preview = response.value.includes("\n")
          ? `\n${response.value}`
          : ` (${response.value})`;
        console.log(`${c.green("Sample: PASS")}${preview}  ${timing}`);
      } else {
        console.log(`${c.red("Sample: FAIL")}  ${timing}`);
        console.log(`  expected: ${meta.expectedSample}`);
        console.log(`  actual:   ${response.value}`);
        return false;
      }
    }
  }

  if (opts.sampleOnly) {
    return true;
  }

  if (realInput === null) {
    const relInput = path.relative(ROOT, inputPath);
    console.log(c.dim(`Input:  skipped (${relInput} is missing or empty)`));
    return true;
  }

  const { response, elapsedMs } = await callElm(app, action, realInput);
  const timing = c.dim(`[${formatDuration(elapsedMs)}]`);

  if (!response.ok) {
    console.log(`${c.red("Result: ERROR")}  ${timing}`);
    console.log(`  ${response.error}`);
    return false;
  }

  console.log(formatValue("Result", c.bold(response.value), timing));
  return true;
}

async function main() {
  let opts;
  try {
    opts = parseArgs(process.argv.slice(2));
  } catch (err) {
    console.error(c.red(`Error: ${err.message}`));
    printUsage();
    process.exit(1);
  }

  if (opts.help) {
    printUsage();
    return;
  }

  let dayInfo;
  try {
    dayInfo = resolveDay(opts.dayArg);
  } catch (err) {
    console.error(c.red(`Error: ${err.message}`));
    process.exit(1);
  }

  const dayFile = path.join(ROOT, "src", `${dayInfo.moduleName}.elm`);
  if (!fs.existsSync(dayFile)) {
    console.error(c.red(`File not found: src/${dayInfo.moduleName}.elm`));
    if (dayInfo.id !== "NN") {
      console.error(`Run: ${c.bold(`just new ${dayInfo.id}`)}`);
    }
    process.exit(1);
  }

  const cacheDir = path.join(ROOT, ".aoc-cache");
  fs.mkdirSync(cacheDir, { recursive: true });
  writeIfChanged(path.join(cacheDir, "package.json"), '{"type":"commonjs"}\n');

  const mainElmPath = path.join(ROOT, "runner", "Main.elm");
  const mainElmSource = [
    "module Main exposing (main)",
    "",
    `import ${dayInfo.moduleName}`,
    "import Runner",
    "",
    "",
    "main : Runner.Program",
    "main =",
    `    Runner.run ${dayInfo.moduleName}.day`,
    "",
  ].join("\n");
  writeIfChanged(mainElmPath, mainElmSource);

  const outFileName = opts.optimize
    ? `day${dayInfo.id}.opt.js`
    : `day${dayInfo.id}.js`;
  const outFile = path.join(cacheDir, outFileName);

  const elmArgs = ["make", "runner/Main.elm", `--output=${path.relative(ROOT, outFile)}`];
  if (opts.optimize) {
    elmArgs.push("--optimize");
  }

  const compile = spawnSync("elm", elmArgs, {
    cwd: ROOT,
    stdio: "inherit",
  });
  if (compile.error) {
    console.error(c.red(`Failed to invoke elm: ${compile.error.message}`));
    process.exit(1);
  }
  if (compile.status !== 0) {
    process.exit(compile.status ?? 1);
  }

  const require = createRequire(import.meta.url);
  const { Elm } = require(outFile);
  const app = Elm.Main.init();

  const { response: meta } = await callElm(app, "meta");
  const bannerTag = opts.optimize ? ` ${c.yellow("[optimized]")}` : "";
  console.log(c.bold(`Advent of Code 2026 - Day ${dayInfo.id}`) + bannerTag);

  const inputPath = opts.inputOverride
    ? path.resolve(process.cwd(), opts.inputOverride)
    : path.join(ROOT, "input", `${dayInfo.id}.txt`);

  let realInput = null;
  if (fs.existsSync(inputPath)) {
    const raw = normalizeInput(fs.readFileSync(inputPath, "utf8"));
    if (raw.length > 0) {
      realInput = raw;
    }
  } else if (opts.inputOverride) {
    console.error(c.red(`Input file not found: ${opts.inputOverride}`));
    process.exit(1);
  }

  let allOk = true;

  if (opts.part === null || opts.part === 1) {
    const ok = await runPart({
      app,
      partNumber: 1,
      action: "part1",
      meta: meta.part1,
      opts,
      inputPath,
      realInput,
    });
    allOk = allOk && ok;
  }

  if (opts.part === 2 && !meta.part2.enabled) {
    console.error(
      c.yellow(`\nPart 2 is not enabled yet in src/${dayInfo.moduleName}.elm (part2 = Nothing).`)
    );
    process.exit(1);
  }

  if ((opts.part === null || opts.part === 2) && meta.part2.enabled) {
    const ok = await runPart({
      app,
      partNumber: 2,
      action: "part2",
      meta: meta.part2,
      opts,
      inputPath,
      realInput,
    });
    allOk = allOk && ok;
  }

  if (!allOk) {
    process.exit(1);
  }
}

main();

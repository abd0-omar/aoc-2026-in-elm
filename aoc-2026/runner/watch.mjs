#!/usr/bin/env node
import { spawn } from "node:child_process";
import fs from "node:fs";
import path from "node:path";

const ROOT = path.resolve(import.meta.dirname, "..");
const SRC_DIR = path.join(ROOT, "src");
const INPUT_DIR = path.join(ROOT, "input");
const DEBOUNCE_MS = 80;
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
  console.log(`Usage: node runner/watch.mjs [day] [options]

Arguments:
  [day]             Optional day number (1..25, 01..25) or NN
                    If omitted, auto-runs the most recently edited src/DayXX.elm
                    and switches automatically whenever you save another day's file.

Options:
  --no-clear        Keep previous terminal output between runs
  -p, --part <1|2>  Run only Part 1 or Part 2
  --opt, --optimize Compile with elm make --optimize
  --skip-sample     Skip sample assertion and run directly on real input
  --sample-only     Run only on sample input
  --input <path>    Override input file path
  -h, --help        Show this help message`);
}

function parseArgs(argv) {
  const opts = {
    dayArg: null,
    clear: true,
    inputOverride: null,
    inputDisplay: null,
    forwardArgs: [],
    help: false,
  };

  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === "-h" || arg === "--help") {
      opts.help = true;
    } else if (arg === "--no-clear") {
      opts.clear = false;
    } else if (arg === "--opt" || arg === "--optimize" || arg === "--skip-sample" || arg === "--sample-only") {
      opts.forwardArgs.push(arg);
    } else if (arg === "-p" || arg === "--part") {
      const val = argv[++i];
      if (val !== "1" && val !== "2") {
        throw new Error(`Invalid --part value "${val ?? ""}". Expected 1 or 2.`);
      }
      opts.forwardArgs.push(arg, val);
    } else if (arg === "--input") {
      const val = argv[++i];
      if (!val) {
        throw new Error("Missing path after --input.");
      }
      const resolvedInput = path.resolve(process.cwd(), val);
      opts.inputOverride = resolvedInput;
      opts.inputDisplay = val;
      opts.forwardArgs.push(arg, resolvedInput);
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
  if (dayArg.toUpperCase() === "NN") {
    return { id: "NN", moduleName: "DayNN", inputFile: "NN.txt" };
  }
  if (!/^\d{1,2}$/.test(dayArg)) {
    throw new Error(`Invalid day "${dayArg}". Expected 1..25 (or NN).`);
  }
  const num = Number(dayArg);
  if (num < 1 || num > 25) {
    throw new Error(`Day ${num} out of range. Expected 1..25.`);
  }
  const id = String(num).padStart(2, "0");
  return { id, moduleName: `Day${id}`, inputFile: `${id}.txt` };
}

function dayFromSrcRelPath(relPath) {
  const match = relPath.match(/^Day(\d{2})\.elm$/);
  if (!match) return null;
  const num = Number(match[1]);
  if (num < 1 || num > 25) return null;
  const id = match[1];
  return { id, moduleName: `Day${id}`, inputFile: `${id}.txt` };
}

function dayFromInputRelPath(relPath) {
  const match = relPath.match(/^(\d{2})\.txt$/);
  if (!match) return null;
  const num = Number(match[1]);
  if (num < 1 || num > 25) return null;
  const id = match[1];
  return { id, moduleName: `Day${id}`, inputFile: `${id}.txt` };
}

function findLatestDay() {
  if (!fs.existsSync(SRC_DIR)) return null;
  const candidates = [];
  for (const name of fs.readdirSync(SRC_DIR)) {
    const info = dayFromSrcRelPath(name);
    if (!info) continue;
    try {
      const stat = fs.statSync(path.join(SRC_DIR, name));
      candidates.push({ info, mtimeMs: stat.mtimeMs });
    } catch {
      // Ignore files deleted concurrently
    }
  }
  candidates.sort((a, b) => b.mtimeMs - a.mtimeMs || b.info.id.localeCompare(a.info.id));
  return candidates[0]?.info ?? null;
}

function formatTime() {
  return new Date().toLocaleTimeString([], { hour12: false });
}

function watchDir(dirPath, recursive, listener) {
  try {
    return fs.watch(dirPath, { recursive }, listener);
  } catch (err) {
    if (recursive && err?.code === "ERR_FEATURE_UNAVAILABLE_ON_PLATFORM") {
      return fs.watch(dirPath, listener);
    }
    throw err;
  }
}

function main() {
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

  let lockedDay = null;
  if (opts.dayArg !== null) {
    try {
      lockedDay = resolveDay(opts.dayArg);
    } catch (err) {
      console.error(c.red(`Error: ${err.message}`));
      process.exit(1);
    }

    const dayFile = path.join(SRC_DIR, `${lockedDay.moduleName}.elm`);
    if (!fs.existsSync(dayFile)) {
      console.error(c.red(`File not found: src/${lockedDay.moduleName}.elm`));
      if (lockedDay.id !== "NN") {
        console.error(`Run: ${c.bold(`just new ${lockedDay.id}`)}`);
      }
      process.exit(1);
    }
  }

  fs.mkdirSync(INPUT_DIR, { recursive: true });

  let activeDay = lockedDay ?? findLatestDay();
  let currentChild = null;
  let killTimer = null;
  let debounceTimer = null;
  let pendingTrigger = null;
  let shuttingDown = false;
  const watchers = [];

  function clearScreen() {
    if (opts.clear && process.stdout.isTTY) {
      process.stdout.write("\x1Bc");
    }
  }

  function showWaitingForDay() {
    clearScreen();
    console.log(
      c.yellow(
        `[${formatTime()}] No DayXX.elm files found in src/ yet — waiting for a day file (e.g. run 'just new 01')...`
      )
    );
  }

  function startRun(day, reason) {
    const dayPath = path.join(SRC_DIR, `${day.moduleName}.elm`);
    if (!fs.existsSync(dayPath)) {
      if (!lockedDay) {
        activeDay = findLatestDay();
        if (activeDay) {
          startRun(activeDay, "switched to latest day");
        } else {
          showWaitingForDay();
        }
      } else {
        clearScreen();
        console.log(c.red(`[${formatTime()}] Missing src/${day.moduleName}.elm — waiting...`));
      }
      return;
    }

    clearScreen();
    const mode = lockedDay ? `day ${day.id}` : `auto: day ${day.id}`;
    const flags = opts.forwardArgs.length ? ` ${opts.forwardArgs.join(" ")}` : "";
    const hint = process.stdin.isTTY ? "  (Enter: rerun, Ctrl+C: stop)" : "  (Ctrl+C: stop)";
    console.log(
      `${c.dim(`[${formatTime()}]`)} ${c.cyan(`watch ${mode}${flags}`)} ${c.dim(`— ${reason}${hint}`)}\n`
    );

    const child = spawn(
      process.execPath,
      [path.join(ROOT, "runner", "run.mjs"), day.id, ...opts.forwardArgs],
      {
        cwd: ROOT,
        stdio: ["ignore", "inherit", "inherit"],
      }
    );

    currentChild = child;

    child.on("error", (err) => {
      if (currentChild === child) {
        currentChild = null;
      }
      clearTimeout(killTimer);
      killTimer = null;
      console.error(c.red(`Failed to run watcher child: ${err.message}`));
    });

    child.on("close", () => {
      if (currentChild === child) {
        currentChild = null;
      }
      clearTimeout(killTimer);
      killTimer = null;

      if (shuttingDown) return;

      if (pendingTrigger) {
        flushPending();
      } else {
        console.log(c.dim(`\n[${formatTime()}] Watching src/ and input/...`));
      }
    });
  }

  function flushPending() {
    if (shuttingDown || !pendingTrigger) return;

    if (currentChild) {
      if (!killTimer) {
        const dying = currentChild;
        dying.kill("SIGTERM");
        killTimer = setTimeout(() => {
          killTimer = null;
          if (currentChild === dying) {
            dying.kill("SIGKILL");
          }
        }, 500);
      }
      return;
    }

    const { day, reason } = pendingTrigger;
    pendingTrigger = null;
    startRun(day, reason);
  }

  function scheduleRun(day, reason) {
    if (shuttingDown) return;
    activeDay = day;
    pendingTrigger = { day, reason };
    clearTimeout(debounceTimer);
    debounceTimer = setTimeout(() => {
      debounceTimer = null;
      flushPending();
    }, DEBOUNCE_MS);
  }

  watchers.push(
    watchDir(SRC_DIR, true, (_eventType, rawFilename) => {
      if (!rawFilename) return;
      const rel = rawFilename.toString().replace(/\\/g, "/");
      const base = path.basename(rel);
      if (base.startsWith(".") || !base.endsWith(".elm")) return;

      const matched = dayFromSrcRelPath(rel);

      if (lockedDay) {
        if (matched && matched.moduleName !== lockedDay.moduleName) return;
        if (rel === "DayNN.elm" && lockedDay.moduleName !== "DayNN") return;
        scheduleRun(lockedDay, `src/${rel}`);
        return;
      }

      if (rel === "DayNN.elm") return;

      if (matched) {
        scheduleRun(matched, `src/${rel}`);
      } else {
        const target = activeDay ?? findLatestDay();
        if (target) {
          scheduleRun(target, `src/${rel}`);
        }
      }
    })
  );

  watchers.push(
    watchDir(INPUT_DIR, false, (_eventType, rawFilename) => {
      if (!rawFilename) return;
      const rel = rawFilename.toString().replace(/\\/g, "/");
      const base = path.basename(rel);
      if (base.startsWith(".") || !base.endsWith(".txt")) return;

      if (opts.inputOverride) return;

      if (lockedDay) {
        if (rel === lockedDay.inputFile) {
          scheduleRun(lockedDay, `input/${rel}`);
        }
        return;
      }

      const matched = dayFromInputRelPath(rel);
      if (matched && fs.existsSync(path.join(SRC_DIR, `${matched.moduleName}.elm`))) {
        scheduleRun(matched, `input/${rel}`);
      }
    })
  );

  if (opts.inputOverride) {
    const customDir = path.dirname(opts.inputOverride);
    const customBase = path.basename(opts.inputOverride);
    if (fs.existsSync(customDir)) {
      watchers.push(
        watchDir(customDir, false, (_eventType, rawFilename) => {
          if (!rawFilename) return;
          if (rawFilename.toString() !== customBase) return;
          const target = lockedDay ?? activeDay ?? findLatestDay();
          if (target) {
            scheduleRun(target, opts.inputDisplay ?? opts.inputOverride);
          }
        })
      );
    }
  }

  if (process.stdin.isTTY) {
    process.stdin.setEncoding("utf8");
    process.stdin.on("data", () => {
      const target = lockedDay ?? activeDay ?? findLatestDay();
      if (target) {
        scheduleRun(target, "manual rerun");
      }
    });
  }

  function shutdown() {
    if (shuttingDown) return;
    shuttingDown = true;
    clearTimeout(debounceTimer);
    clearTimeout(killTimer);
    for (const watcher of watchers) {
      try {
        watcher.close();
      } catch {
        // Ignore close errors
      }
    }
    if (process.stdin.isTTY) {
      process.stdin.pause();
    }
    if (currentChild) {
      currentChild.kill("SIGTERM");
    }
    process.exit(0);
  }

  process.on("SIGINT", shutdown);
  process.on("SIGTERM", shutdown);

  if (activeDay) {
    startRun(activeDay, "initial run");
  } else {
    showWaitingForDay();
  }
}

main();

#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";

const ROOT = path.resolve(import.meta.dirname, "..");

const rawDay = process.argv[2];
if (!rawDay || !/^\d{1,2}$/.test(rawDay)) {
  console.error("Usage: node runner/new.mjs <day>   (e.g., 1 or 01..25)");
  process.exit(1);
}

const dayNum = Number(rawDay);
if (dayNum < 1 || dayNum > 25) {
  console.error(`Error: day ${dayNum} out of range. Expected 1..25.`);
  process.exit(1);
}

const dayId = String(dayNum).padStart(2, "0");
const templatePath = path.join(ROOT, "src", "DayNN.elm");
const destElmPath = path.join(ROOT, "src", `Day${dayId}.elm`);
const destInputPath = path.join(ROOT, "input", `${dayId}.txt`);

if (!fs.existsSync(templatePath)) {
  console.error("Error: template src/DayNN.elm not found.");
  process.exit(1);
}

if (fs.existsSync(destElmPath)) {
  console.error(`Error: src/Day${dayId}.elm already exists — refusing to overwrite.`);
  process.exit(1);
}

const template = fs.readFileSync(templatePath, "utf8");
const content = template
  .replace(/^module DayNN\b/m, `module Day${dayId}`)
  .replace(/\bAoc\.day 0\b/, `Aoc.day ${dayNum}`);

fs.writeFileSync(destElmPath, content, "utf8");
console.log(`Created src/Day${dayId}.elm`);

fs.mkdirSync(path.join(ROOT, "input"), { recursive: true });
if (!fs.existsSync(destInputPath)) {
  fs.writeFileSync(destInputPath, "", "utf8");
  console.log(`Created input/${dayId}.txt (empty)`);
} else {
  console.log(`Kept existing input/${dayId}.txt`);
}

console.log(`\nNext steps:`);
console.log(`  1. Paste your puzzle input into input/${dayId}.txt`);
console.log(`  2. Fill in sample & expected answer in src/Day${dayId}.elm`);
console.log(`  3. Run: just run ${dayId}`);

# Advent of Code 2026 in Elm

Minimal, stdlib-only Elm `0.19.3` setup for solving Advent of Code 2026 — inspired by [aoc-2025-in-rust](../aoc-2025-in-rust).

Each day is a single pure Elm module (`src/Day01.elm`), compiled and executed via a tiny zero-dependency Node `Platform.worker` runner that reads gitignored `input/NN.txt` files, asserts your sample input first, prints `Debug.log`, and times Part 1 and Part 2 separately.

## Daily Workflow

1. **Scaffold a new day:**
   ```bash
   just new 01
   ```
   Copies `src/DayNN.elm` → `src/Day01.elm` and creates an empty `input/01.txt`.

2. **Add sample & puzzle input:**
   - Paste your real puzzle input into `input/01.txt` (gitignored via `input/*.txt`).
   - Paste the example into `sample` and fill in the expected Part 1 answer in `src/Day01.elm`.

3. **Iterate on Part 1:**
   ```bash
   just watch
   # or lock to a specific day / run once:
   just watch 01 --sample-only
   just run 01
   ```
   - Compiles only `Day01.elm` (broken WIP in other days won't interfere).
   - Runs `part1` on `sample` and verifies it matches `expectedSample`.
   - If the sample passes, runs `part1` on `input/01.txt` and prints the answer with execution time.
   - `Debug.log` prints directly to your terminal.

4. **Move to Part 2:**
   - Uncomment `part2` in `src/Day01.elm` and set its expected sample answer.
   - If Part 2 has a different example input, pipe `|> Aoc.withSample sample2`.
   - Run only Part 2 while iterating:
     ```bash
     just run 01 --part 2
     ```

5. **Benchmark with `--optimize`:**
   ```bash
   just opt 01
   ```
   Compiles with `elm make --optimize` (requires removing any `Debug.log` calls first).

## Commands (`just`)

| Command | Description |
| --- | --- |
| `just new <day>` | Create `src/DayXX.elm` and empty `input/XX.txt` |
| `just run <day> [flags]` | Compile & run a day (dev build, `Debug.log` allowed) |
| `just watch [day] [flags]` | Watch `src/` and `input/` and re-run on save (auto-detects edited day if omitted) |
| `just opt <day> [flags]` | Compile & run a day with `--optimize` |
| `just test` | Run `elm-test` unit tests |
| `just test-watch` | Run `elm-test --watch` |
| `just fmt` | Format Elm files with `elm-format` |
| `just review` | Run `elm-review` linter |
| `just review-fix` | Run `elm-review --fix` with interactive autofixes |
| `just check` | Type-check all `src/*.elm` modules and `tests/` |
| `just clean` | Clear `.aoc-cache/` and generated `runner/Main.elm` |

### Runner Flags

Pass after the day number (e.g., `just run 01 --part 2 --skip-sample`):

- `-p, --part <1|2>` — run only Part 1 or Part 2
- `--opt, --optimize` — compile with `elm make --optimize`
- `--skip-sample` — skip the sample check and run directly on real input
- `--sample-only` — run only against the sample input
- `--input <path>` — run against a custom input file

## Flexible Part Builders (`src/Aoc.elm`)

- `Aoc.partInt : (String -> Int) -> Maybe Int -> Part`
- `Aoc.partString : (String -> String) -> Maybe String -> Part` (great for OCR / string answers)
- `Aoc.partIntResult` / `Aoc.partStringResult` (when you want explicit `Err String` parse errors)
- `Aoc.withSample : String -> Part -> Part` (override `sample` for a specific part)
- Pass `Nothing` as the expected sample answer to run the sample without asserting, or leave `sample` empty to skip it.

## Elm AoC Tips & Gotchas

- **Large integers & `//`:** Elm compiles to JS `Number` (exact integers up to $2^{53} - 1 = 9{,}007{,}199{,}254{,}740{,}991$). While `+`, `-`, `*`, `modBy`, and `remainderBy` stay exact up to $2^{53} - 1$, **integer division `//` and `Bitwise` truncate to signed 32-bit ints (`| 0`)**! For positive numbers exceeding $2^{31} - 1$, use `floor (toFloat a / toFloat b)` instead of `a // b`.
- **Trailing newlines:** `runner/run.mjs` normalizes `\r\n` to `\n` and strips a single trailing `\n` from `input/NN.txt` (preserving leading spaces), so file inputs match triple-quoted `"""..."""` samples.
- **Tail-call optimization:** Elm compiles self-recursive tail calls into JS `while` loops — keep recursive search/simulation helpers tail-recursive when iterating thousands of steps to avoid JS stack overflow.
- **`Debug.log` vs `--optimize`:** Use `Debug.log` freely with `just run <day>`, then delete them before running `just opt <day>`.

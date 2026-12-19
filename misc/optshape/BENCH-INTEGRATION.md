# Optshape beside the z88dk benchmark site

This note records how the sister suite turns results on and off in its
HTML, how the published neighbour site is built, and a proposal for
carrying optshape as a second part of that site. Nothing in this file
changes `z88dk/z88dk-bench`. Line numbers are from `zlfn/z80-bench` at
`3307ac3f684cab16cdff97120696186a9b5926d9` (17 Dec 2026) and
`z88dk/z88dk-bench` `main` at `c7e8eccf301f904767d1c75ab935319373c47178`
(17 Dec 2026). The live page checked the same day is
https://z88dk.github.io/z88dk-bench/ (title `z88dk Benchmarks`, heading
`z88dk compiler benchmarks`).

## Sister suite: what can be left out of the HTML

`zlfn/z80-bench` publishes a GitHub Pages site. Three different
mechanisms decide what a visitor sees. Only the third is a presentation
toggle. The data branch does not store the toggle.

### What a run measures

`bench.py` selects compilers, CPUs, presets and benchmarks before it
writes a result file. The flags are `--compiler`, `--target`, `--preset`
and `--bench` (`bench.py` 708–712). Targets are `z80` and `sm83`
(`bench.py` 34). The daily workflow does not pass those flags, so a
daily run measures the full matrix (`daily.yml` 239–244). A result whose
compiler has no flags for that CPU is recorded as `unsupported` and is
not a zero.

### What enters the published score

Each benchmark has a `tier`. The default is `core` (`bench.py` 110).
`extended` is set on the 64-bit and float programs
(`benchmarks/mandel/bench.toml` 5, and the same key in `linsolve`,
`pi64` and `fact64`). When the run JSON is written, a benchmark is
`scored` exactly when its tier is `core` (`bench.py` 840–846).

`tools/publish.py` `summarize` builds the geometric mean only over that
scored set (`publish.py` 48, 59). A compiler with no non-unsupported
row for that CPU, preset and scored benchmark is left out of the
summary object (`publish.py` 63–68). Extended benchmarks are still
stored on the run and in `history/<bench>.json` when their tier is
`core` or `extended` (`publish.py` 140–144). They do not move the
Overall score.

### What the page shows

The site is static files. `pages.yml` checks out the `data` branch into
`site/data` (lines 37–46) and uploads the `site` directory (lines 55–58).
`app.js` then fetches `data/index.json`, `data/runs/<latest>.json` and
the description files (`app.js` 1804–1818). `index.json` is rebuilt
from the run files on every publish (`publish.py` 110–128). It lists
runs, versions and summaries. It does not list hidden compilers.

Presentation state lives in the browser:

| Control | Keys on | Where it is stored | Effect |
| --- | --- | --- | --- |
| CPU, preset, rank, history view | `target`, `preset`, `rank`, `hview` | `localStorage` key `view` (`app.js` 27, 1751, 1780) | One CPU and one preset at a time. The buttons are in `site/index.html` 47–59 and 97–100. |
| Benchmark tier | `tier` | same `view` object | Core or extended tables (`index.html` 108–110). Does not change the Overall score. |
| Compiler eye | compiler name | `localStorage` key `hidden` (`app.js` 109–118, 423–430) | Drops that compiler from Overall bars, the matrix and the history legend. `compilers()` is `available()` minus this set (`app.js` 103–106). |
| History series | compiler name | `localStorage` key `history` (`app.js` 633–639, 1168–1175) | Which lines the history chart draws. Until the visitor chooses, the default is compilers whose `compilers-info.toml` entry has `history = true` (file header, lines 2–3; `sdcc`, `llvm-z80` and `80cc` set it). |

`available()` (`app.js` 96–100) already drops the baseline compiler and
any compiler whose results on the selected CPU are all `unsupported`.
The eye toggle is an extra hide on top of that. `Show all` clears the
set (`app.js` 1742–1744).

### What is worth borrowing

Borrow the CPU filter, not the localStorage keys.

A compiler that cannot target the CPU is absent from that CPU's table.
That is `available()`, and it matches an optshape rule already: do not
print a column of dashes for sdcc on 8080. A task the compiler did run,
but did not score, stays in the table as an em dash. That is a missing
cell, not a missing compiler.

Do not borrow `hidden` for the wiki page. The wiki is a generated
document with no browser state. The neighbour site already has a
chart-only hide (see below). Persisting it across reloads, the way
`hidden` does, is optional and only useful once optshape is an HTML
page.

Do not borrow `tier` as a way to drop float tasks. Optshape already
publishes two indexes: the slice of the 14 base tasks, and the float
index of fadd and fdiv where a float library exists. Both stay visible
in the CPU section. The sister suite's split is the same idea, with
the score using only the core tier.

## Neighbour site

`z88dk/z88dk-bench` is the whole-program history. The measuring tool
and the benchmarks live in `z88dk/z88dk`, at `test/suites/bench_history.py`.
This repository holds the records and the page (README lines 7–19).

### Where the history comes from

- `runs/` is one JSON file per measurement. A record is not rewritten
  (README lines 8–10). A cell is a tuple the site reads as benchmark,
  CPU, column, size, ticks, status (`site/build_site.py` 61 and 131).
- `events/` records tool and benchmark changes the compilers cannot
  report (README lines 11–12).
- There is no data branch. History is files on `main`.

The state at a date is the latest cell per benchmark, CPU and column
from the runs up to that date (`build_site.py` 8–11 and 122–143). A
run lists only the columns it measured, so an older column stays in
later snapshots until a newer cell replaces it.

### What refreshes the page

`.github/workflows/bench.yml`:

- Schedule `30 5 * * *` (line 11), or `workflow_dispatch` with `image`,
  `columns` and `force` (lines 12–20).
- The measure job runs only when the event is not a push (line 48).
  It pulls `z88dk/z88dk:latest` and skips when that digest equals the
  last measured run, unless `force` is set (lines 62–68).
- The image measures `sccz80+inline`, `80cc-fp` and `80cc-sp` (lines
  18 and 44). zsdcc, xcc, x80cc and llvmz80 are committed by hand
  (file header, lines 4–7; README lines 32–39).
- A new run is committed and pushed to `main` (lines 86–110).
- The site job runs on that push, or when the schedule measured
  something (lines 112–115). It runs `python3 site/build_site.py public`
  (line 125) and deploys the `public` directory with Pages (lines
  126–130). A push that only touches `runs/`, `events/`, `site/` or
  the workflow also rebuilds (lines 24–30).

`build_site.py` writes `BENCH_HISTORY.jsonl` (every record), `data.json`
(one snapshot per run) and `index.html` by substituting `/*DATA*/[]` in
`site/template.html` (lines 146–154). The live page is that file: the
snapshot array is inline, and there is no separate `data.json` fetch
and no optshape section.

### Extension points already on the page

`site/template.html`:

- Tabs Overview, History, Matrix, Changes (line 24).
- View state `st` (line 41): CPU (default `z80`, plus `all` on the
  overview), baseline, metric, benchmark, and `hc`, the set of
  compilers hidden on the chart.
- Clicking a legend entry adds or removes that compiler from `hc`
  (lines 52 and 62–63). The set lasts for the page view. It is not
  written to localStorage.
- The matrix skips a benchmark that has no cell on the selected CPU
  (line 97) and draws a missing cell as an em dash with class `na`
  (line 99).
- CPUs and benchmarks are discovered from the snapshot keys
  (`benchmark|cpu`, lines 35–37). A new CPU appears when a run records
  it. No CPU list is hard-coded except the default `z80`.

## Proposal

Two parts of one system, on the existing neighbour site.

| Part | Name on the page | Question it answers | Scale |
| --- | --- | --- | --- |
| 1, already published | Whole programs | How did this compiler's programs change across z88dk commits? | Lower is better, against a baseline compiler. Ticks and bytes. |
| 2, optshape | Lowering shapes | How close is this compiler's lowering to the hand reference for this CPU? | Higher is better, percent of that reference. Ceiling 100. |

The shared name is the live heading, `z88dk compiler benchmarks`. The
two parts do not share a chart axis. A visitor who reads both should
see the part name in the tab and the scale in the note under it.

### What optshape publishes

The daily workflow already checks out the `data` branch and copies
`optshape/REPORT.md`, both SVGs and `optshape/versions.json`
(`.github/workflows/optshape-daily.yml` 115–176). Stamps stay in
`versions.json`. Add one file next to them, `optshape/results.json`,
produced from the same `REPORT.md` the wiki is produced from. Do not
make the neighbour site parse the proof markdown.

Schema `optshape.results` version 1:

```json
{
  "schema": 1,
  "generated": "2026-12-18",
  "commit": "<z88dk-ext sha that produced the prove>",
  "stamps": { "z88dk": "<short stamp>", "sdcc": "<short stamp>" },
  "cpus": ["z80", "8080", "8085", "sm83"],
  "tasks": ["byte-sum", "screen-copy", "serial-out", "lib-strlen", "isort", "huffman", "rle", "switch-op", "indirect", "word-div", "const-div", "hist-rmw", "stride-store", "lib-memcpy"],
  "float_tasks": ["fadd", "fdiv"],
  "presets": { "speed": "speed", "size_index": "size", "size_scores": "minsize" },
  "compilers": ["sccz80", "80cc", "zsdcc", "sdcc", "llvm-z80", "uc80"],
  "indexes": {
    "z80": {
      "sccz80": {
        "slice": { "speed": 0.0, "size": 0.0, "balanced": 0.0 },
        "float": { "speed": 0.0, "size": 0.0, "balanced": 0.0 }
      }
    }
  },
  "scores": {
    "z80": {
      "sccz80": {
        "speed": { "byte-sum": 0.0 },
        "minsize": { "byte-sum": 0.0 }
      }
    }
  },
  "absent": [
    { "compiler": "sdcc", "cpu": "sm83", "reason": "this sdcc is z80-only and rejects -msm83" }
  ]
}
```

Rules for the object:

- A compiler key is omitted from a CPU when that compiler has no
  measured cell there. That is the sister `available()` rule and the
  wiki column rule.
- A task key is omitted when that compiler has no numeric score for
  it. The page draws an em dash. The task stays in `tasks`, so a
  missing key is a hole, not a dropped benchmark.
- `indexes.<cpu>.<compiler>.float` is omitted when that CPU has no
  float library. sm83 has `math32_gbz80` in this tree, so its float
  object is present when fadd and fdiv scored. `has_math32` is the
  test the runner already uses.
- `scores` use the speed preset and the minsize preset. `indexes.slice.size`
  is the size preset, the same split the wiki states.
- `absent` is the honest list (unsupported toolchain, no preset row,
  no float library). It is not a column of zeroes.
- `stamps` is the object already written to `versions.json`, copied
  so a consumer does not need a second file. `versions.json` remains
  the stamp the next daily run compares.
- Numbers are the published percents, one decimal, already half-up
  rounded in the report. No second rounding.

`REPORT.md` stays the proof record. The wiki page stays the reading
copy inside this repository. `results.json` is the machine copy for
the neighbour site.

### How the sister toggles map onto the CPU sections

The wiki sections, in order z80, 8080, 8085, sm83, are the static form
of the sister CPU control. Inside a section the compilers are the
columns, which is the sister matrix with the CPU already chosen.

| Sister mechanism | Optshape CPU section |
| --- | --- |
| `available()` drops `unsupported` on the selected CPU | Omit the compiler column |
| Eye toggle (`hidden`) | Not used on the wiki. On an HTML page, reuse the neighbour legend click (`template.html` 62–63) if a visitor wants fewer lines on a chart |
| `tier` / `scored` | Already the slice index versus the float index. Both stay on the page when float was scored |
| History series default `history = true` | No optshape history until more than one `results.json` is retained. See the open decisions |
| `index.json` | Not the toggle store. The optshape analogue of the latest pointer is the single `results.json` on the data branch |

### What the neighbour maintainers would change

This lane does not edit that repository. The suggested change, when
they want it:

1. In `bench.yml`, after the checkout (or in the site job), fetch
   `optshape/results.json` from `z88dk/z88dk-ext` branch `data` at a
   pinned commit, and pass the file to `build_site.py`. A missing file
   builds the current site unchanged.
2. `build_site.py` embeds the object as a second substitution, the
   same way `/*DATA*/[]` embeds snapshots. Do not fetch it from the
   browser at view time: the current page is one file and works
   offline from that file.
3. Add a nav button `Shapes` next to Overview, History, Matrix and
   Changes (`template.html` 24). The view reads `results.json` only.
4. Inside that view, a CPU select whose options are `results.cpus`.
   Default `z80`. Tables: index summary, speed scores, minsize scores.
   Columns are the compilers present for that CPU. A hole in `scores`
   is an em dash (`td.na` already exists, line 18 and 99). Float
   columns appear only when `indexes.<cpu>.<compiler>.float` exists.
5. A one-line note of the scale: higher is closer to the hand
   reference, 100 is a match. Link the proof at the data-branch
   `REPORT.md` and the wiki page. Do not plot these percents on the
   Overview chart, which is a ratio to a baseline compiler.
6. The chart legend hide (`st.hc`) can apply to a shapes chart later.
   The first page does not need it: the CPU section is already a
   small set of columns.

gb-llvm stays off the optshape roster. The sister daily run fetches it
(`daily.yml` sets `GB_LLVM_BIN`) and can show it. Optshape measures six
compilers. gb-llvm is not one of them, and this tree has no gb-llvm
binary. The llvm-z80 row is a different compiler, and its clang does
accept `--target=sm83`: probed 2026-12-18, it emits gbz80 but under
its own calling convention (source in BC, destination in DE, result
in BC), not the sdcccall(1) shape the references use. That row
therefore stays `absent` on sm83 here rather than a stand-in for
gb-llvm; wiring it needs a reference ABI of its own.

### Phased recommendation

1. Keep publishing stamps, `REPORT.md` and the SVGs on the `data`
   branch. Add `optshape/results.json` in the same publish step once
   the schema above is accepted. The wiki CPU sections in this
   repository do not wait on that file.
2. Neighbour site: one `Shapes` tab, latest JSON only, CPU sections,
   em dash for a hole, no compiler column when the compiler is absent.
   No change to Overview, History, Matrix or Changes.
3. History of lowering scores only after the data branch keeps each
   day's JSON (a `optshape/runs/<date>.json` beside the latest file).
   Until then a chart has one point. The sister `history/<bench>.json`
   pattern is the model, keyed by CPU and compiler rather than by a
   whole-program benchmark name.
4. A persisted compiler hide, copied from the sister `hidden` key, only
   if the Shapes tab grows a chart that is hard to read with every
   compiler drawn. The table does not need it.

### Open decisions for the maintainer

- Whether part 2 lives on https://z88dk.github.io/z88dk-bench/ or the
  wiki remains the only reading copy. This note recommends the site,
  with the wiki kept as the page this repository already generates.
- Whether the neighbour workflow should rebuild when the optshape
  `data` branch moves (`repository_dispatch` from the optshape daily
  run) or on its own morning schedule. A schedule can lag a day. A
  dispatch needs a token the optshape workflow does not have today.
- Whether `results.json` is latest-only, matching the current
  `REPORT.md` overwrite, or append-only like `runs/` on the neighbour
  site. History (phase 3) needs append-only. Phase 2 does not.
- The score note must stay visible, because the two parts point in
  opposite directions: whole programs reward a smaller tick count,
  lowering shapes reward a higher percent of the reference.
- sm83 on the Shapes tab uses the roster name `sm83`. The tools that
  produced the cells are named in the section note (`zcc +gb`,
  `z80asm -mgbz80`, `ticks -mgbz80`). The whole-program history does
  not currently record an sm83 column; adding one there is a separate
  change to `bench_history.py` and is not part of this proposal.
- gb-llvm is out of scope for optshape until it is one of the measured
  compilers and a binary is part of the daily image.

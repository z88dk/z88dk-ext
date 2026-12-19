# optshape

This directory is a standalone working example of the optshape
compiler-lowering benchmark proposed in
[z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417).
The proposal text is the design. This tree is the first slice of that
design: fifteen base tasks, four CPUs (z80, 8080, 8085 and sm83), speed and size references, two seeds,
and a score whose ceiling is 100.

![optshape speed and minsize radars](optshape.svg)

![optshape z80 speed and size webs](optshape-z80.svg)

`optshape-z80.svg` is the z80 pair from that radar: the speed web on
the left and the size web on the right. The size web is the minsize
preset, the same row the eight-panel radar calls size. It is the picture
to insert when a wiki page only wants z80.

It does not use a z88dk makefile and it does not need the z88dk source
tree. `zcc`, `z88dk-z80asm` and `z88dk-ticks` must be on `PATH`.

## Run

```
make -C misc/optshape prove
```

That runs `python3 scripts/optshape.py prove`. The runner rebuilds
`build/`, writes `REPORT.md` here, and copies the report and the exact
argv log to the proof directory. That directory is `build/proof` by
default; set `OPTSHAPE_PROOF` to an absolute path to keep a copy outside
the tree. The example sources do not bake in a personal path. The
runner still checks `~/src/sdcc/bin/sdcc` when `sdcc` is not on `PATH`
and `OPTSHAPE_SDCC` is unset; that fallback is documented with the
compiler table below. `build/` is generated and is not part of the
example sources.

Speed and size references can differ. The runner defines `OPT_SPEED=1`
when it assembles a speed reference and `OPT_SPEED=0` for a size
reference, so one file can hold both accepted sequences.

A cell is one compiler, one CPU, one preset and one task. The runner
compiles the kernel with `zcc -c`, upstream `sdcc -S`, llvm-z80
`clang --target=z80 -S -ffreestanding`, or uc80, links it with
`z88dk-z80asm` against `src/harness.asm` and `src/runtime.asm`,
patches a seed into the image, and times the marker window with
`z88dk-ticks`. `scripts/make_web.py` then reads `REPORT.md` and writes
`optshape.svg` (speed and minsize radars) and `optshape-z80.svg` (the
z80 speed web beside the z80 size web).

## What a run proves

`bench_seed` is a 16-bit word whose linked value is 0. The runner
patches it little-endian after the link and does not recompile.
`bench_prepare` (assembly) sets `n = 224 + (seed & 0x1F)` and fills 256
bytes with `s = (s * 33 + 1) & 0xFFFF`, storing the low byte. The host
Python uses the same recurrence.

The two seeds are `0x1357` (n = 247, the published ticks) and `0xACE1`
(n = 225, the deletion check). Both must match. The base was raised
from 64 to 96 in the first review and from 96 to 224 in the second, as
the byte-sum loop got faster, because the proposal says to
raise `n` until the 5 percent entry rule holds. A checksum miss or a
counter hit scores 0. `src/kernels/byte_sum_broken.c` is that miss: it
stores one byte and the prove run requires both seeds to fail.

The timed window is the entry of `bench_begin` through the call that
arrives at `bench_end`. The ticks counter limit is 999999999. Kernel
bytes are `__code_compiler_size` from the map, the kernel object only.

The score is `100 * reference / measured`, half-up to one decimal.
Equal to the reference is 100.0. A correct result better than the
reference is an oracle fault: the prove fails and the cell is not
published as a number above 100. A speed-goal cell is reported as an
oracle exception instead when its checksum passed, its ticks beat the
speed reference, and its kernel bytes exceed the speed budget for
that task, CPU and ABI. The budget is the fair speed class, so a win
inside it still means the reference is not optimum. The exception is
not a failure and not a published score. A size-goal cell smaller
than its reference stays an oracle fault. Absent compilers and CPUs
are `absent`, not 0.

The slice index is the geometric mean of the fifteen task scores for
the speed preset and for the size preset. An oracle-exception cell is
omitted, and a missing score is not treated as 0. A 0 in a group
makes that index 0. The report names the lowest task.

80cc switch-op and word-div pass at every preset on z80, 8080 and
8085, and the slice index counts those scores. The numbers use the
fixed compiler from
[z88dk/z88dk#3418](https://github.com/z88dk/z88dk/pull/3418), branch
`fm/80cc-jt-wordpr` at `954628436c`. Before that fix both were 80cc
miscompilations, not harness faults (sccz80 shares the ABI, harness
and helpers): word-div's exit block stored the accumulator low byte
through the source end pointer, leaving `dst[0]` at its prefill, and
switch-op's jump-table arms read the accumulator through HL after HL
had been loaded with the arm address. That compiler also includes the
serial-out repair. Measuring an inlined body's optimised cost cloned
the function and freed the clone with `ir_func_free`, which released
a `PortInfo` shared with the original, and the passes that follow
read that port. `serial_out.c` crashed there. The clone is freed with
`ir_free_cloned_func`, which leaves the shared port in place.

## Tasks

| Task | Kernel | Reference |
| --- | --- | --- |
| byte-sum | wrapping sum of `n` bytes into `dst[0]` | size: B-counter, `inc l`, page-aligned scored n. Speed: `add a,(hl)` / `inc hl`, 16-bit count (26 T/byte on z80, 27 T on 8080 and 8085) |
| screen-copy | stores through a `volatile` pointer | z80 both goals: `ldir`, skipping n = 0. 8080/8085 size: one-byte `inc l` / `inc e` B-counter. Speed: one odd byte, then two stack pairs per trip, any n and any alignment |
| serial-out | `__sfr __at 0xD0` | size: one-byte `inc l` B-counter, immediate `out (n),a`. Speed: z80 `otir` pages plus an eight-`outi` unroll within the ABI budget; 8080/8085 one stack pair per trip |
| isort | `spm_sort` of 20 `struct cvu_sprite`, then the stdcbench Y update `n` times | size: inlined Coleco key, key in C and shift index in B. Speed: 20-byte key table, filled once and rewritten after each Y store |
| huffman | iterative `cvu_get_huffman`, `n` symbols | register-resident walk for both goals. z80 `srl`; 8080 and 8085 `rrca` |
| rle | `cvu_get_rle`, `n` output bytes | inlined input, `left` in C, escape in memory. One sequence for both goals |
| switch-op | eight-way `switch` on `src[i] & 7`, accumulator stored at `dst[0]` | compare chain for both goals. A jump table measured slower (38372 T) and larger (120 bytes) than the chain (31905 T, 117 bytes) on z80 smallc, and loses on 8080 and 8085 the same way |
| indirect | eight function pointers, the same operations as switch-op | the switch-op body. A compiler that keeps the eight calls scores below it |
| word-div | `acc = (acc + src[i]) / ((src[i] & 15) + 1)`, `acc` starts at 1 | speed: sixteen restoring steps unrolled in the kernel, divisor in C. Size: the same steps as a `code_lib` helper behind a call |
| const-div | little-endian `uint16` words divided by 10 | speed: thirteen unrolled restoring steps (top three dividend bits become the initial remainder). Size: a `code_lib` helper call with `cp 10` |
| hist-rmw | `dst[src[i] & 15]++` | speed: `inc (hl)` at base + bin. Size: page-aligned bin in L |
| stride-store | `dst[k] = 0` for `k = 0, stride, ...` while `k < n`, stride `(src[0] & 7) + 1` | speed: counted stride-1 loop behind one runtime compare, general loop for any other stride. Size: the general loop alone. Bytes the stride skips stay the complement |
| lib-memcpy | calls `memcpy` | size: three-byte tail jump `jp _memcpy` on every ABI (the entry shape already matches). sdcccall(1) speed: the same jump. Other z80 speed: `ldir`, n = 0 skipped. 8080/8085 speed: count halved so the shift carry is the odd byte, one leading byte, then one stack pair per trip |
| crc32 | reflected CRC-32 of `n` bytes, init `0xFFFFFFFF`, polynomial `0xEDB88320`, no table | size: one step and an 8-trip counter, state in a register pair. Speed: those eight steps unrolled in the kernel |
| frame-array | 16-byte local array, `loc[i] = i`, then `acc += loc[src[i] & 15]` and `loc[k]++`. acc is an unsigned int; the fold also includes `loc[15]` and `loc[0]` | one sequence for both goals on every CPU. On z80 it forms `loc[k]` from SP under EXX; elsewhere it walks the same slots from SP. sm83 uses `ld hl,sp+d` |

Screen-copy prefills every destination byte with the complement of the
source byte at that index. A dropped store fails for every value,
including 0 and `0xFF` (seed `0x1357` stores `0xFF` at source index 39,
so a constant `0xFF` prefill does not catch a kernel that skips `0xFF`).
llvm-z80 does not accept `__sfr __at`. serial-out for that compiler is
the inline `out (0xd0), a` from the issue. uc80 accepts
`__sfr __at(0xD0)`. Serial-out's checksum word is `n`. The real check is the Lua `io_out`
log (`scripts/io_log.lua`). ticks reports the 16-bit port. Immediate
`out (n), a` places the accumulator on the high address byte; `outi`
and `otir` place the post-decrement `B` there. The checker compares
the low 8 bits with `0xD0` and the value byte, in order.

The proposal's z80 serial row names `out (c), a`. On this ticks model
a single `out (c), a` is 12 T and `__sfr __at` lowers to `out (n), a`
at 11 T, so the size loop uses the immediate port. The z80 speed
reference uses `otir` for a non-zero high byte and an `outi` unroll
for the low byte. `outi` is 16 T and `otir` is 21 T, so the unroll
is the faster fixed body that still fits the budget. 8080 and 8085
have only the immediate form; their speed reference pops one pair
and issues two immediate OUTs.

The speed reference is the fastest general sequence whose kernel
stays within `max(4 * size_reference_bytes, size_reference_bytes + 64)`
for that task, CPU and ABI and that also satisfies the 5 percent
entry rule at the scored n. Partial unrolling inside the budget is
allowed. A straight-line chain proportional to n, and a computed-jump
table, are not, even when they are faster. The published speed score
uses this budgeted reference. The old fully unrolled ceilings (256
`ldi`, 256 `outi`, 128 stack pairs) are not the 100 percent score.

Size references for byte-sum, 8080/8085 screen-copy and serial-out
keep the short page-aligned `inc l` loop. That loop sets the budget.
It is scored on the aligned buffers with n in 224..255, and it is not
swept. Every speed reference is general: any uint16 n, and buffers
that are not page-aligned. The proof rebuilds each speed reference
with 2048-byte buffers at offset 1 mod 256 and checks n = 1, 2, 7,
64, 255, 256, 257, 512 and 1024 at seed `0x1357`. crc32 and
frame-array also check n = 0 and seed `0xACE1` on that image. z80 screen-copy's
size reference is `ldir`, which is already general, so it is the
speed reference too. isort's size reference calls a shared key
routine; its speed reference is the key table. huffman and rle each
use a shorter size body; the speed body stays the faster sequence.
switch-op and indirect each use one sequence for both goals, so
that sequence is general. crc32 keeps a shorter size body (an
8-trip bit loop) and a faster speed body inside the budget that
size body sets. frame-array uses one general sequence for both
goals on every CPU. The crc32 state stays in a register pair. The
frame-array array stays in the frame and every body walks it from
SP: on z80 under EXX, and on sm83 with `ld hl,sp+d`.

Byte-sum, isort, rle, hist-rmw and word-div are the compute tasks checked by slope
remainder. Library and I/O tasks are exempt. Screen-copy is not in
that check. switch-op, indirect and stride-store are not either: the
opcode and the stride change the per-byte cost. const-div's slope
rounds to a negative remainder, and the z80 memcpy `ldir` remainder
sits just over 5 percent, so neither is added.
crc32 and frame-array are not in it either: the CRC init and the
16-byte fill are fixed entry costs, and the prove does not require
them under 5 percent. Huffman is checked differently: its per-symbol
cost depends on the stream bits, so no fixed slope describes it (the
marginal slope over n = 225..247 extrapolates to a negative
intercept). For huffman the runner instead times the n = 0 sweep run
and requires that pure entry/exit/setup to stay under 5 percent of
the published ticks. The runner subtracts `LOOP_COST * n` from every compute-task speed
reference (byte-sum, isort, rle, hist-rmw and word-div) at seed
`0x1357` and requires the remainder to be at least 0 and under 5
percent.
Byte-sum's payload is 26 T on z80 and 27 T on 8080 and 8085. A pair
unroll is about 19 T/byte and still misses 5 percent, so the speed
reference stays one byte per trip. isort uses the measured marginal
cost of the key-table body. rle uses the measured marginal cost of
the general-pointer body. The inner-loop comments
in `src/ref/` and the "Reference candidates reviewed" section of
`REPORT.md` record the costs, the remainders, and the sequences that
were tried and rejected.

### isort, Huffman and RLE

The C for these three tasks is the benchmark code. `kernel()` only
fills runtime buffers and calls that code. isort is `c90base-isort.c`:
`struct cvu_sprite` (y, x, name, tag), `spm_sort`, `cvu_get_sprite_y`
and `cvu_set_sprite_y`, `SPM_MAX_SPRITES` 20. The stdcbench driver
walks const `y_startpositions` tables for 15 scenes of 100 frames.
Those tables are not in the image. The kernel writes the four sprite
fields from `src`, writes the identity list, then runs the same update
with bound `n`: Y from sprite `i % 20`, plus 30 when `i % 8 == 0`,
plus 1, then the clamp. `% 20` and `% 8` stay in the C. The checksum
folds 40 bytes: the 20 list indexes, then the 20 final Y values in
sprite-index order. x, name and tag are written so the struct shape
is the benchmark struct. Only Y changes the fold, as in stdcbench,
whose validation also checks only the list and Y; the three fields
are external globals, so a `-c` compiler cannot delete those stores
without link-time optimisation (see `REPORT.md` for the measured
variant).

Huffman is `c90base-huffman-iterative.c` with the state struct from
`c90base-huffman.h`. The recursive file is the same branches with a
call, and it is not a measured task. The iterative function is what
the hand assembly lowers. A 255-node Coleco tree does not fit the
256-byte page, so the harness builds a 16-node tree in that node
format before the kernel runs. Root, ls, bs and rs are src[32..35].
The stream starts at src[36], LSB first. Symbol bytes and the stream
stay LCG bytes. The kernel sets `bit = 8` and calls the walker `n` times.

RLE is `cvu_get_rle` from `c90base-compression.c`. The escape byte is
a field loaded from src[0]. The harness writes `0x5A` there. The C
does not contain the constant 253. The encoded stream takes both the
literal return and the escape-run path, and the count is never 0.
The reference itself advances with `inc hl` / `inc de` and a 16-bit
count, so a stream may cross a page. Huffman and RLE are separate tasks so each
measured kernel is one of those functions. The hand assembly is split
the same way.

spth's Coleco routines (`cvu_get_huffman.s`, `cvu_get_rle.s`) are the
human bar for the z80 reference. They use IY and an indirect input
call. Translated to z88dk-z80asm and linked with the same prologue,
same page and n = 247, both seeds match the host fold. The Huffman
human kernel is 290597 T / 205 bytes (smallc and zsdcc) and 290550 T
/ 199 bytes (sdcc1). The walker is 89 bytes and the input helper is
10. The reference is 207080 T / 176 bytes on z80 smallc and zsdcc,
221268 / 193 on 8080, 206912 / 188 on 8085, and 207033 / 170 on sdcc1.
The node bytes are copied once onto a page-aligned table; the stream
pointer is a memory word loaded only at a refill, and the output
pointer is a memory word stepped at each emit. The RLE human
kernel is 103257 T / 176 bytes (smallc and zsdcc) and 103210 T / 170
bytes (sdcc1). The walker is 76 bytes and the input helper is 10. The
reference is 26148 T / 87 bytes on z80 smallc and zsdcc, 26486 / 88
on 8080, 25487 / 83 on 8085, and 26101 / 81 on sdcc1. The human kernels
are slower and larger on every z80 ABI, so
the reference keeps one portable sequence per task for both goals.
8080 and 8085 have no IY form of those routines. isort has no hand
assembly in that set. Its size reference is the inlined lowering of
`spm_sort`. Its speed reference keeps the same Coleco `+ 32` order in
a 20-byte key table: one fill before the n loop, one key store after
each Y store, and both sort probes load that byte.

Before these three tasks the committed report had 128 measured cells,
24 absent rows and 152 compiler-table rows. Absent rows are missing
compilers and CPUs, so they stay 24. The prove printout is the count
for this tree.

## CPUs

z80, 8080, 8085, and sm83. 8085 is the non-main row. sm83 is the gbz80
row: the tools are `zcc +gb`, `z80asm -mgbz80` and `ticks -mgbz80`.
vm1 and the later rows in the proposal are not in this slice.

References follow the ABI of the compiler under test.

| ABI | Compilers | Entry |
| --- | --- | --- |
| smallc | sccz80, 80cc | push dst, src, n; caller pops; result in HL |
| zsdcc | zsdcc, uc80 | push n, src, dst; caller pops; result in HL |
| sdcccall(1) | upstream sdcc, llvm-z80 | HL = dst, DE = src, n pushed; callee pops n |

sccz80 and 80cc are built for every CPU in this slice. zsdcc is built
for z80 and sm83. Upstream sdcc, llvm-z80 and uc80 are built for z80
only, and their 8080, 8085 and sm83 rows are absent. 8080 and 8085
rows for zsdcc are absent. 80cc drops `-fframe-pointer` on 8080, 8085
and sm83, which have no index registers.

`src/runtime.asm` vendors the helpers the presets call
(`l_gint*`, `l_gintspsp`, `l_pint`, `___sdcc_enter_ix`, `l_div_u`,
`l_divu_16_16x16`, `l_lt`, `l_ne`, `l_uge`, `___moduint`, `___sdcc_call_hl`).
isort's `% 20` and the Huffman and RLE function pointers lower to
those integer helpers. They are outside `code_compiler`. The link
does not use a z88dk clib.

## Compilers and presets

`compilers.toml` is the z80-bench table from
[zlfn/z80-bench](https://github.com/zlfn/z80-bench)
commit `3307ac3f684cab16cdff97120696186a9b5926d9`.
Presets are `minsize`, `size`, `speed` and `aggressive`. `minsize` and
`size` score against the size reference. `speed` and `aggressive`
score against the speed reference.

| Compiler | Toolchain | z80 presets (minsize, size, speed, aggressive) | This machine |
| --- | --- | --- | --- |
| sccz80 | z88dk `zcc -clib=classic -compiler=sccz80` | `-O3`; `-O2`; `-O2 --opt-code-speed`; `-O3 --opt-code-speed` | built |
| 80cc | z88dk `zcc -clib=classic -compiler=80cc` | `-O2 --opt-code-size`; `-O2`; `-O2 -fframe-pointer`; `-O3 -fframe-pointer` | built |
| zsdcc | z88dk `zcc -compiler=sdcc` | `-SO3 --max-allocs-per-node200000 --opt-code-size`; `-SO2` with the same allocs and `--opt-code-size`; `-SO2` with `--opt-code-speed`; `-SO3` with `--opt-code-speed` | built, z80 and sm83 |
| sdcc | upstream `sdcc -mz80 -S` | `--opt-code-size` or `--opt-code-speed`, then `--max-allocs-per-node` `200000` | built when `OPTSHAPE_SDCC`, `sdcc` on `PATH`, or `~/src/sdcc/bin/sdcc` exists. This is not the 4.6.0 baseline |
| sdcc-4.6.0 | the z80-bench baseline binary | same flags as sdcc | absent. Not aliased to a newer sdcc |
| llvm-z80 | prebuilt clang `--target=z80 -S -ffreestanding`, LLVM-Z80 23.1.6-r1 Linux-X64 | `-Oz`, `-Os`, `-O2`, `-O3` | built when `OPTSHAPE_LLVM` or `LLVM_Z80_BIN` is the clang binary or its `bin` directory. A `clang` on `PATH` counts only when its version text says llvm-z80. Not built from source |
| ez80-clang | ez80-clang in z80 mode | `-Oz`, `-Os`, `-O2`, `-O3` | absent |
| fcc | Fuzix C | `-Os`, `-Os`, `-O2`, `-O3` | absent |
| hitech | HI-TECH C | `-O` for every preset | absent |
| uc80 | PyPI wheel `uc80-0.10.6-py3-none-any.whl`. The runner adds `--entry kernel --no-embed-startup --no-embed-runtime` | `--opt-code-size` or `--opt-code-speed` | built when `OPTSHAPE_UC80` or `uc80` on `PATH` exists. `PYTHONPATH` is that install. Not built from source |
| dcc | dcc / dccpeep | `-Os` or `-Ot` | absent |
| gb-llvm | SM83 clang | `-Oz`, `-Os`, `-O2`, `-O3` on sm83 | absent. Not one of the measured compilers, and no gb-llvm binary is installed |

sm83 flag rows stay in `compilers.toml` so the file still matches the
suite. The runner reads `z80.<preset>` for z80, 8080 and 8085, and
`sm83.<preset>` for sccz80, 80cc and zsdcc. It does not invoke the
sdcc, llvm-z80 or gb-llvm sm83 rows. sm83 builds use `zcc +gb` and do
not pass `-clib=classic`.

There is no link-time optimisation flag.

## Layout

```
compilers.toml        preset table
Makefile              calls the Python runner
scripts/optshape.py   build, patch, time, score, write REPORT.md
scripts/make_web.py   read REPORT.md and write optshape.svg
scripts/io_log.lua    ticks io_out log
src/harness.asm       seed, fill, markers, checksum
src/runtime.asm       memcpy and the size-preset helpers
src/kernels/          the C kernels, plus the broken byte-sum
src/ref/              per-CPU, per-ABI reference asm
REPORT.md             last prove run
optshape.svg          speed and minsize radars from that report
optshape-z80.svg      z80 speed web and size web from that report
tools/build-sdcc.sh   SDCC trunk build used by the daily action
tools/build-ticks.sh  host z88dk-ticks and z88dk-z80asm from the pin
tools/z88dk-host.commit
                      z88dk commit those host tools are built from
tools/setup-z88dk.sh  docker zcc shim
tools/stamps.py       compare compiler stamps with the data branch
tools/publish-daily.sh
                      wiki, then the master report, then data stamps
scripts/make_wiki.py  wiki Optshape.md from REPORT.md
wiki/Optshape.template.md
                      page template for that generator
```

## Daily run

`.github/workflows/optshape-daily.yml` is the scheduled prove. It runs
at 00:37 UTC on a public `ubuntu-24.04` runner, and it can be started
by hand with the `force` input.

The action gathers four sources. llvm-z80 is the `nightly` release
asset `LLVM-Z80-nightly-Linux-X64.tar.xz`. SDCC is a build of
`llvm-z80/sdcc` branch `trunk`, z80 and sm83 ports only, cached by the
trunk SHA and `tools/build-sdcc.sh`. uc80 and um80 are the current PyPI
wheels, installed into a virtualenv. z88dk is the `z88dk/z88dk:latest`
image: `zcc` is a `docker run` shim that mounts the workspace at the
same absolute path.
`z88dk-ticks` and `z88dk-z80asm` are built on the host from the commit
in `tools/z88dk-host.commit`. That pin is z88dk master
`e6a7463ff69fe7b03bc7caa6c8d8af140b4730c7` (2026-12-18). The z80-bench
ticks pin `c16b712625c3379b168409a3eb003220b2a7563b` (2026-10-09) was
1445 commits behind master, so it was not reused.

`tools/stamps.py` records the image digest, the in-image `zcc` version,
the llvm-z80 version and commit, the SDCC trunk SHA, the uc80, um80,
uc_core and upeepz80 versions, the host-tool pin, and `ext-commit`.
`ext-commit` is the newest commit not authored by `github-actions[bot]`.
The publish step commits the report as that bot. A stamp of the bot
commit would make the next scheduled run prove again, write another
bot commit, and never stop. The checkout is depth 1, so the stamp walk
deepens a shallow history until a non-bot commit is present. GitHub does
not start a workflow from a `GITHUB_TOKEN` push. This workflow is
schedule and `workflow_dispatch`, not push, so that rule is only a
backstop. The author exclusion is what stops the loop. The action
compares the file with `optshape/versions.json` on the `data` branch.
When the stamps match and `force` is not set, it skips the prove and
does not publish.

A changed or forced run is `make -C misc/optshape prove` with
`OPTSHAPE_SDCC` pointing at the trunk `sdcc`. A non-zero prove
publishes nothing. On success `tools/publish-daily.sh` publishes in
three steps. The wiki push is first: a refused wiki token must not
record stamps. `scripts/make_wiki.py` renders `Optshape.md` from
`wiki/Optshape.template.md`. The wiki copy of `optshape.svg` is named
`optshape-web.svg`. Next, when the workflow ref is
`refs/heads/master`, it commits `REPORT.md` and both SVGs on `master`
as `github-actions[bot]` and pushes `HEAD:master`. The message is
`optshape: refresh report and diagrams (<date>; <short stamps>)`.
A dispatch from any other ref skips that commit, so it cannot
overwrite `master`. This `README.md` and the root `README.md` are
hand-written. That commit does not rewrite them. Last, it commits
`versions.json`, `REPORT.md` and both SVGs on the `data` branch and
pushes that branch. A failure before the data push leaves the stamps
unrecorded, and the next run proves again. Wiki and data still publish
on a non-master dispatch. That dispatch records the non-bot commit it
proved. The next master run skips only when its own non-bot commit and
compiler stamps equal that record, so a branch that changed the
benchmark sources cannot make master skip.

The action uses the built-in `GITHUB_TOKEN` with `contents: write`.
`actions/checkout` persists that token in the local git config
(`persist-credentials` defaults to true). The master push uses it.
The action does not use an organisation secret, a personal access
token, or a GitHub App. If the wiki token is refused, the run fails
and names the fallback (a fine-grained PAT for this repo, or publishing
only the data branch) instead of skipping the publish. A day with
unchanged compilers and an unchanged non-bot commit skips the prove
and leaves the wiki and the repository report as they are. A checksum
failure still publishes, with a score of 0. The wiki and data commit
messages count those cells.

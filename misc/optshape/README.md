# optshape

This directory is a standalone working example of the optshape
compiler-lowering benchmark proposed in
[z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417).
The proposal text is the design. This tree is the first slice of that
design: four tasks, three CPUs, speed and size references, two seeds,
and a score whose ceiling is 100.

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
compiles the kernel with `zcc -c` (or upstream `sdcc -S`), links it
with `z88dk-z80asm` against `src/harness.asm` and `src/runtime.asm`,
patches a seed into the image, and times the marker window with
`z88dk-ticks`.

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
published as a number above 100. Absent compilers and CPUs are
`absent`, not 0.

The slice index is the geometric mean of the four task scores for the
speed preset and for the size preset. Balanced is the geometric mean
of those two indexes. A 0 in the group makes the index 0. The report
names the lowest task.

## Tasks

| Task | Kernel | Reference |
| --- | --- | --- |
| byte-sum | wrapping sum of `n` bytes into `dst[0]` | one B-counter loop for both goals (`add a,(hl)` / `inc l` / `djnz` or `dec b` / `jp nz`: 24 T/byte on z80, 27 T on 8080, 25 T on 8085) |
| screen-copy | stores through a `volatile` pointer | speed: 256 `ldi` on z80 (16 T/byte), SHLX pairs on 8085 (16 T/byte), `pop` / `ld (hl),r` pairs on 8080 (17 T/byte); size: `ldir` on z80, one-byte `inc l` / `inc e` B-counter on 8080 and 8085 |
| serial-out | `__sfr __at 0xD0` | speed: 256 `outi` on z80 (16 T/byte), pop pairs on 8080 (20 T/byte) and 8085 (19 T/byte); size: one-byte `inc l` B-counter with immediate `out (n),a` |
| lib-strlen | calls `strlen` and stores the length | speed: `cpir` on z80, straight-line `cp (hl)` / `jp z` / `inc l` on 8080 (22 T/byte) and 8085 (18 T/byte); size: `call _strlen` |

`strlen` is the copy in `src/runtime.asm`, not the z88dk library. The
size reference's call stays in the kernel section. The body stays in
`code_lib`, so it is not part of the kernel-byte score. For lib-strlen
the filler forces every byte before index `n - 1` to be non-zero and
writes 0 at `n - 1`, so the length is `n - 1`.

Screen-copy prefills every destination byte with the complement of the
source byte at that index. A dropped store fails for every value,
including 0 and `0xFF` (seed `0x1357` stores `0xFF` at source index 39,
so a constant `0xFF` prefill does not catch a kernel that skips `0xFF`).
Serial-out's checksum word is `n`. The real check is the Lua `io_out`
log (`scripts/io_log.lua`). ticks reports the 16-bit port. Immediate
`out (n), a` places the accumulator on the high address byte; `outi`
and `otir` place the post-decrement `B` there. The checker compares
the low 8 bits with `0xD0` and the value byte, in order.

The proposal's z80 serial row names `out (c), a`. On this ticks model
a single `out (c), a` is 12 T and `__sfr __at` lowers to `out (n), a`
at 11 T, so the size loop uses the immediate port. The z80 speed
reference is a straight chain of `outi` (16 T/byte). `otir` repeats
that primitive at 21 T. 8080 and 8085 have only the immediate form;
their speed reference pops a pair and issues two immediate OUTs.

The B-counter loops load the counter from the low byte of `n`, so
they run 1..256 trips (256 loads 0 and wraps to 256 trips). The z80
`ldi` and `outi` chains use the same low-byte rule: a low byte of 0
runs all 256. They rely on the scored length domain (the proposal
range 64..256; this harness produces 224..255), which the reference
comments state per task. Byte-sum is the compute task. Its loop
payload is 24 times `n` on z80, 27 times `n` on 8080 and 25 times `n`
on 8085. The remainder (measured ticks minus that payload) is under
5 percent at seed `0x1357`; the runner checks it. A pair byte-sum was
remeasured against this entry and still misses 5 percent at n = 247.
A faster stack-pop sum has a smaller allowance for the same fixed
entry and was not re-timed. Library and I/O tasks are exempt. The
inner-loop comments in `src/ref/` and the "Reference candidates
reviewed" section of `REPORT.md` record the costs, the remainders, and
the sequences that were tried and rejected.

## CPUs

z80, 8080, and 8085. 8085 is the non-main row. vm1 and the later rows
in the proposal are not in this slice.

References follow the ABI of the compiler under test.

| ABI | Compilers | Entry |
| --- | --- | --- |
| smallc | sccz80, 80cc | push dst, src, n; caller pops; result in HL |
| zsdcc | zsdcc | push n, src, dst; caller pops; result in HL |
| sdcccall(1) | upstream sdcc | HL = dst, DE = src, n pushed; callee pops n; strlen returns DE |

zsdcc and upstream sdcc are built for z80 only. 8080 and 8085 rows for
those compilers are absent. 80cc drops `-fframe-pointer` on 8080 and
8085.

`src/runtime.asm` vendors the helpers the size presets call
(`l_gint*`, `l_gintspsp`, `l_pint`, `___sdcc_enter_ix`, `l_gintsp`).
They are outside `code_compiler`. The link does not use a z88dk clib.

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
| zsdcc | z88dk `zcc -compiler=sdcc` | `-SO3 --max-allocs-per-node200000 --opt-code-size`; `-SO2` with the same allocs and `--opt-code-size`; `-SO2` with `--opt-code-speed`; `-SO3` with `--opt-code-speed` | built, z80 only |
| sdcc | upstream `sdcc -mz80 -S` | `--opt-code-size` or `--opt-code-speed`, then `--max-allocs-per-node` `200000` | built when `OPTSHAPE_SDCC`, `sdcc` on `PATH`, or `~/src/sdcc/bin/sdcc` exists. This is not the 4.6.0 baseline |
| sdcc-4.6.0 | the z80-bench baseline binary | same flags as sdcc | absent. Not aliased to a newer sdcc |
| llvm-z80 | clang `-mz80` | `-Oz`, `-Os`, `-O2`, `-O3` | absent |
| ez80-clang | ez80-clang in z80 mode | `-Oz`, `-Os`, `-O2`, `-O3` | absent |
| fcc | Fuzix C | `-Os`, `-Os`, `-O2`, `-O3` | absent |
| hitech | HI-TECH C | `-O` for every preset | absent |
| uc80 | uc80 | `--opt-code-size` or `--opt-code-speed` | absent |
| dcc | dcc / dccpeep | `-Os` or `-Ot` | absent |
| gb-llvm | SM83 clang | `-Oz`, `-Os`, `-O2`, `-O3` on sm83 | absent. This slice has no SM83 row |

sm83 flag rows stay in `compilers.toml` so the file still matches the
suite. The runner scores the `z80.<preset>` arrays only.

There is no link-time optimisation flag.

## Layout

```
compilers.toml        preset table
Makefile              calls the Python runner
scripts/optshape.py   build, patch, time, score, write REPORT.md
scripts/io_log.lua    ticks io_out log
src/harness.asm       seed, fill, markers, checksum
src/runtime.asm       strlen and the size-preset helpers
src/kernels/          the C kernels, plus the broken byte-sum
src/ref/              per-CPU, per-ABI reference asm
REPORT.md             last prove run
```

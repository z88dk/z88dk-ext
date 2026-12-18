# optshape — human-readable results

optshape measures how effectively a compiler lowers a fixed set of C code shapes for each CPU. Each task is timed with `z88dk-ticks` and its kernel size is read from the map. The score is a percentage of the hand-lowered optimum for that task and CPU:

`score = 100 x reference / measured`

100 means the compiler matched the reviewed hand-lowered reference. A correct sequence faster than the reference moves the reference (oracle fault); scores above 100 are not published. A wrong result scores 0. A compiler with no build for that CPU is absent, not zero. Speed references are general (any 16-bit `n`, any buffer alignment) and must fit a code-size budget; fully unrolled straight-line chains are not the target.

The working example is in [`misc/optshape`](https://github.com/z88dk/z88dk-ext/tree/master/misc/optshape). The design proposal is [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417).

@STAMP@

## Spider web

![optshape compiler lowering web](optshape-web.svg)

Each web is one CPU and one goal (top row speed preset against the speed reference, bottom row size preset against the size reference). Each spoke is one benchmark task. The outer edge is 100%; each coloured polygon is one compiler. The closer a polygon reaches the edge on a spoke, the closer that compiler is to the best accepted hand lowering for that task and CPU.

### z80 side by side

![optshape z80 speed and size webs](optshape-z80.svg)

The z80 pair: the speed web on the left and the size (minsize) web on the right, with the same conventions as the six-panel radar.

## Summary indexes

Slice index = geometric mean of the 14 non-float task scores; float index = geometric mean of fadd and fdiv (where a float library exists); balanced = geometric mean of speed and size. A zero in a group makes the index zero.

@SUMMARY_TABLE@

80cc switch-op and word-div pass with the fixed 80cc from [z88dk/z88dk#3418](https://github.com/z88dk/z88dk/pull/3418) (branch fm/80cc-jt-wordpr, commit 954628436c); earlier runs exposed those two 80cc miscompiles and a serial-out use-after-free, all fixed there.

## Speed preset scores (%)

@SPEED_TABLE@

## Size preset scores (%)

@SIZE_TABLE@

## Full proof data

The complete proof matrix (every preset, ticks, kernel bytes and image bytes, reference self-checks and comparisons) is in [`misc/optshape/REPORT.md`](https://github.com/z88dk/z88dk-ext/blob/master/misc/optshape/REPORT.md).

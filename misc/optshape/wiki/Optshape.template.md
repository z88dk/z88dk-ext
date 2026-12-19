# optshape — human-readable results

optshape measures how effectively a compiler lowers a fixed set of C code shapes for each CPU. Each task is timed with `z88dk-ticks` and its kernel size is read from the map. The score is a percentage of the hand-lowered optimum for that task and CPU:

`score = 100 x reference / measured`

100 means the compiler matched the reviewed hand-lowered reference. A correct sequence faster than the reference inside the speed budget, or a smaller size-goal kernel, is an oracle fault and moves the reference; scores above 100 are not published. A correct speed-goal cell that beats the reference only by exceeding the speed budget is an oracle exception: an em dash, not a score. A wrong result scores 0. A compiler with no build for that CPU is absent, not zero. Speed references are general (any 16-bit `n`, any buffer alignment) and must fit a code-size budget; fully unrolled straight-line chains are not the target.

The working example is in [`misc/optshape`](https://github.com/z88dk/z88dk-ext/tree/master/misc/optshape). The design proposal is [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417).

@STAMP@

## Spider web

![optshape compiler lowering web](optshape-web.svg)

Each web is one CPU and one goal (top row speed preset against the speed reference, bottom row size preset against the size reference). The eight panels are z80, 8080, 8085 and sm83. Each spoke is one benchmark task. The outer edge is 100%; each coloured polygon is one compiler. The closer a polygon reaches the edge on a spoke, the closer that compiler is to the best accepted hand lowering for that task and CPU. A compiler with no target for that CPU is left off that web.

### z80 side by side

![optshape z80 speed and size webs](optshape-z80.svg)

The z80 pair: the speed web on the left and the size (minsize) web on the right, with the same conventions as the eight-panel radar.

## Results by CPU

One section per CPU that the report measured. The compilers are the columns. A compiler with no target for that CPU is left out of the section. A task that a listed compiler did not score is an em dash. An oracle exception is a correct speed-goal cell that beats the reference only because its kernel bytes exceed the speed budget. It is an em dash too, and it is left out of the slice index.[^oracle-exception] Slice index = geometric mean of the scored tasks; balanced = geometric mean of speed and size. A zero in a group makes the index zero. A missing score is not treated as zero. Speed scores are the speed preset. Size scores are the minsize preset. The size index is the slice index of the preset named size.

@CPU_SECTIONS@

[^oracle-exception]: @EXCEPTION_COUNT@

80cc switch-op and word-div pass with the fixed 80cc from [z88dk/z88dk#3418](https://github.com/z88dk/z88dk/pull/3418) (branch fm/80cc-jt-wordpr, commit 954628436c); earlier runs exposed those two 80cc miscompiles and a serial-out use-after-free, all fixed there.

## Full proof data

The complete proof matrix (every preset, ticks, kernel bytes and image bytes, reference self-checks and comparisons) is in [`misc/optshape/REPORT.md`](https://github.com/z88dk/z88dk-ext/blob/master/misc/optshape/REPORT.md).

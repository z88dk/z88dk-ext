# optshape example results

This file is the proof run of the standalone example in `misc/optshape`.
The example implements the proposal in [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417).
It is the first slice (byte-sum, screen-copy, serial-out, lib-strlen on z80, 8080 and 8085), not the full CPU catalogue.

## Command

```
make -C misc/optshape prove
```

That runs `python3 scripts/optshape.py prove`. The runner calls `zcc`, `z88dk-z80asm` and `z88dk-ticks` from `PATH`. It does not call a z88dk makefile.

A z80 sccz80 byte-sum speed cell is built and timed like this (paths under `build/`):

```
zcc +z80 -clib=classic -compiler=sccz80 -mz80 -O2 --opt-code-speed -c -o kernel.o src/kernels/byte_sum.c
z88dk-z80asm -mz80 -b -m -s -Obuild -oimage.bin -I src/ref -DABI_SMALLC=1 -DABI_ZSDCC=0 -DABI_SDCC1=0 -D__CPU_Z80=1 -DOPT_SPEED=1 -DTASK_BYTE_SUM=1 -DTASK_SCREEN=0 -DTASK_SERIAL=0 -DTASK_STRLEN=0 src/harness.asm src/runtime.asm kernel.o
z88dk-ticks -mz80 -x image.map -pc 0 -start bench_begin -end bench_end -counter 999999999 image.1357.bin
z88dk-ticks -mz80 -x image.map -pc 0 -end bench_done -counter 999999999 -output seed.ram image.1357.bin
```

The second seed, `0xACE1`, is the same image with a different patched word and is checked, not published. Serial-out adds `-lua scripts/io_log.lua`. Upstream sdcc is `sdcc -mz80 -S` and the runner rewrites the assembly for `z88dk-z80asm`. Every argv of this run is in `build/commands.txt`.

## Tools

- `zcc`: Options: / zcc - Frontend for the z88dk Cross-C Compiler - v27814-85f2c68158-20261216
- `z88dk-z80asm`: Z80 Macro Assembler 27814-85f2c68158-20261216 / (c) InterLogic 1993-2009, Paulo Custodio 2011-2026
- `z88dk-ticks`: z88dk-ticks is derived from a silent Z80 emulator by Antonio Villena (v0.14c beta) / z88dk-ticks [-x <file>] [-pc X] [-start X] [-end X] [-counter X] <input_file>
- `sccz80`: Small-C/Plus - z80 Crosscompiler   Version: 27814-85f2c68158-20261216 / (C) 1980-2026 Cain, Van Zandt, Hendrix, Yorston, z88dk
- `80cc`: 80cc - z80 family Crosscompiler   Version: 27814-85f2c68158-20261216 / (C) 1980-2026 Cain, Van Zandt, Hendrix, Yorston, z88dk
- `zsdcc`: ZSDCC IS A MODIFICATION OF SDCC FOR Z88DK / Build: 4.6.0 #16639 (Linux) pr3093 Dec 16 2026
- `sdcc`: SDCC : z80 TD- 4.6.7 #17521 (Linux) / published under GNU General Public License (GPL)

Reference revision: sha256 `71ba0b9fa34e0504b5475f27f88741af778911db7d507ed5eb3b168d027bfc38` of `src/ref`.
Worktree HEAD while this file was generated: `b52adbf4030af0425d64353016069c826487d611`.
When this report is committed together with those sources, that HEAD is the parent of the adding commit. The digest is the revision the table uses.
Published seed `0x1357` gives n = 247. Deletion seed `0xACE1` gives n = 225. Both are in 64..256.
Score is `100 * reference / measured`, rounded half up to one decimal. A checksum miss or a counter hit scores 0. A correct result better than the reference is an oracle fault and is not published as a score above 100.

## Reference self-check

The reference program is patched and run on both seeds. Published ticks are seed `0x1357`. Kernel bytes are `__code_compiler_size`.

| Task | CPU | ABI | Goal | Ticks | Kernel bytes | Image bytes | Seeds |
| --- | --- | --- | --- | --- | --- | --- | --- |
| byte-sum | z80 | smallc | speed | 6727 | 33 | 785 | pass |
| byte-sum | z80 | smallc | size | 6727 | 33 | 785 | pass |
| byte-sum | 8080 | smallc | speed | 6975 | 35 | 779 | pass |
| byte-sum | 8080 | smallc | size | 6975 | 35 | 779 | pass |
| byte-sum | 8085 | smallc | speed | 6979 | 35 | 779 | pass |
| byte-sum | 8085 | smallc | size | 6979 | 35 | 779 | pass |
| byte-sum | z80 | zsdcc | speed | 6727 | 33 | 785 | pass |
| byte-sum | z80 | zsdcc | size | 6727 | 33 | 785 | pass |
| byte-sum | z80 | sdcc1 | speed | 6654 | 22 | 763 | pass |
| byte-sum | z80 | sdcc1 | size | 6654 | 22 | 763 | pass |
| screen-copy | z80 | smallc | speed | 5473 | 27 | 802 | pass |
| screen-copy | z80 | smallc | size | 5473 | 27 | 802 | pass |
| screen-copy | 8080 | smallc | speed | 7355 | 78 | 848 | pass |
| screen-copy | 8080 | smallc | size | 9923 | 34 | 804 | pass |
| screen-copy | 8085 | smallc | speed | 7773 | 78 | 848 | pass |
| screen-copy | 8085 | smallc | size | 10175 | 34 | 804 | pass |
| screen-copy | z80 | zsdcc | speed | 5473 | 27 | 802 | pass |
| screen-copy | z80 | zsdcc | size | 5473 | 27 | 802 | pass |
| screen-copy | z80 | sdcc1 | speed | 5400 | 16 | 780 | pass |
| screen-copy | z80 | sdcc1 | size | 5400 | 16 | 780 | pass |
| serial-out | z80 | smallc | speed | 5450 | 29 | 778 | pass |
| serial-out | z80 | smallc | size | 9367 | 23 | 772 | pass |
| serial-out | 8080 | smallc | speed | 6831 | 77 | 818 | pass |
| serial-out | 8080 | smallc | size | 9370 | 25 | 766 | pass |
| serial-out | 8085 | smallc | speed | 6995 | 77 | 818 | pass |
| serial-out | 8085 | smallc | size | 9372 | 25 | 766 | pass |
| serial-out | z80 | zsdcc | speed | 5450 | 29 | 778 | pass |
| serial-out | z80 | zsdcc | size | 9367 | 23 | 772 | pass |
| serial-out | z80 | sdcc1 | speed | 5364 | 18 | 756 | pass |
| serial-out | z80 | sdcc1 | size | 9281 | 12 | 750 | pass |
| lib-strlen | z80 | smallc | speed | 5544 | 41 | 814 | pass |
| lib-strlen | z80 | smallc | size | 11007 | 22 | 795 | pass |
| lib-strlen | 8080 | smallc | speed | 7369 | 63 | 831 | pass |
| lib-strlen | 8080 | smallc | size | 10510 | 22 | 790 | pass |
| lib-strlen | 8085 | smallc | speed | 6881 | 63 | 831 | pass |
| lib-strlen | 8085 | smallc | size | 10275 | 22 | 790 | pass |
| lib-strlen | z80 | zsdcc | speed | 5544 | 41 | 814 | pass |
| lib-strlen | z80 | zsdcc | size | 11061 | 28 | 801 | pass |
| lib-strlen | z80 | sdcc1 | speed | 5471 | 30 | 792 | pass |
| lib-strlen | z80 | sdcc1 | size | 10874 | 20 | 782 | pass |

A reference scored against itself is 100.0 whenever the seeds pass, because the measured ticks and the kernel bytes are the reference.

## Compiler cells

Presets come from `compilers.toml` (the z80-bench table). `minsize` and `size` score against the size reference. `speed` and `aggressive` score against the speed reference. 8080 and 8085 drop `-fframe-pointer`. zsdcc uses the zsdcc stack ABI. Upstream sdcc uses sdcccall(1). sccz80 and 80cc use the smallc ABI.

| Compiler | CPU | Preset | Flags | Task | Checksum | Ref ticks | Ticks | Ref bytes | Kernel bytes | Image bytes | Score | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| sccz80 | z80 | minsize | `-O3` | byte-sum | pass | 6727 | 144366 | 33 | 93 | 845 | 35.5 | pass |
| sccz80 | z80 | minsize | `-O3` | screen-copy | pass | 5473 | 157162 | 27 | 73 | 848 | 37.0 | pass |
| sccz80 | z80 | minsize | `-O3` | serial-out | pass | 9367 | 108675 | 23 | 55 | 804 | 41.8 | pass |
| sccz80 | z80 | minsize | `-O3` | lib-strlen | pass | 11007 | 11341 | 22 | 43 | 816 | 51.2 | pass |
| sccz80 | z80 | size | `-O2` | byte-sum | pass | 6727 | 144366 | 33 | 93 | 845 | 35.5 | pass |
| sccz80 | z80 | size | `-O2` | screen-copy | pass | 5473 | 157150 | 27 | 74 | 849 | 36.5 | pass |
| sccz80 | z80 | size | `-O2` | serial-out | pass | 9367 | 108675 | 23 | 55 | 804 | 41.8 | pass |
| sccz80 | z80 | size | `-O2` | lib-strlen | pass | 11007 | 11341 | 22 | 43 | 816 | 51.2 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6727 | 110665 | 33 | 112 | 864 | 6.1 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 5473 | 113336 | 27 | 94 | 869 | 4.8 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | serial-out | pass | 5450 | 81657 | 29 | 71 | 820 | 6.7 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5544 | 11219 | 41 | 61 | 834 | 49.4 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6727 | 110665 | 33 | 112 | 864 | 6.1 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 5473 | 113336 | 27 | 94 | 869 | 4.8 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 5450 | 81657 | 29 | 71 | 820 | 6.7 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5544 | 11219 | 41 | 61 | 834 | 49.4 | pass |
| sccz80 | 8080 | minsize | `-O3` | byte-sum | pass | 6975 | 169543 | 35 | 95 | 839 | 36.8 | pass |
| sccz80 | 8080 | minsize | `-O3` | screen-copy | pass | 9923 | 152457 | 34 | 73 | 843 | 46.6 | pass |
| sccz80 | 8080 | minsize | `-O3` | serial-out | pass | 9370 | 105207 | 25 | 55 | 796 | 45.5 | pass |
| sccz80 | 8080 | minsize | `-O3` | lib-strlen | pass | 10510 | 10844 | 22 | 43 | 811 | 51.2 | pass |
| sccz80 | 8080 | size | `-O2` | byte-sum | pass | 6975 | 164356 | 35 | 96 | 840 | 36.5 | pass |
| sccz80 | 8080 | size | `-O2` | screen-copy | pass | 9923 | 152447 | 34 | 74 | 844 | 45.9 | pass |
| sccz80 | 8080 | size | `-O2` | serial-out | pass | 9370 | 105207 | 25 | 55 | 796 | 45.5 | pass |
| sccz80 | 8080 | size | `-O2` | lib-strlen | pass | 10510 | 10844 | 22 | 43 | 811 | 51.2 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6975 | 117815 | 35 | 118 | 862 | 5.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 7355 | 110117 | 78 | 94 | 864 | 6.7 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | serial-out | pass | 6831 | 79179 | 77 | 71 | 812 | 8.6 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 7369 | 10724 | 63 | 61 | 829 | 68.7 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6975 | 117815 | 35 | 118 | 862 | 5.9 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 7355 | 110117 | 78 | 94 | 864 | 6.7 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 6831 | 79179 | 77 | 71 | 812 | 8.6 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 7369 | 10724 | 63 | 61 | 829 | 68.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | byte-sum | pass | 6979 | 78461 | 35 | 82 | 826 | 42.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | screen-copy | pass | 10175 | 75723 | 34 | 62 | 832 | 54.8 | pass |
| sccz80 | 8085 | minsize | `-O3` | serial-out | pass | 9372 | 55855 | 25 | 44 | 785 | 56.8 | pass |
| sccz80 | 8085 | minsize | `-O3` | lib-strlen | pass | 10275 | 10344 | 22 | 37 | 805 | 59.5 | pass |
| sccz80 | 8085 | size | `-O2` | byte-sum | pass | 6979 | 78461 | 35 | 82 | 826 | 42.7 | pass |
| sccz80 | 8085 | size | `-O2` | screen-copy | pass | 10175 | 75723 | 34 | 62 | 832 | 54.8 | pass |
| sccz80 | 8085 | size | `-O2` | serial-out | pass | 9372 | 55855 | 25 | 44 | 785 | 56.8 | pass |
| sccz80 | 8085 | size | `-O2` | lib-strlen | pass | 10275 | 10344 | 22 | 37 | 805 | 59.5 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6979 | 78461 | 35 | 82 | 826 | 8.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 7773 | 75723 | 78 | 62 | 832 | 10.3 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | serial-out | pass | 6995 | 55855 | 77 | 44 | 785 | 12.5 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 6881 | 10344 | 63 | 37 | 805 | 66.5 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6979 | 78461 | 35 | 82 | 826 | 8.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 7773 | 75723 | 78 | 62 | 832 | 10.3 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 6995 | 55855 | 77 | 44 | 785 | 12.5 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 6881 | 10344 | 63 | 37 | 805 | 66.5 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6727 | 24528 | 33 | 61 | 813 | 54.1 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 5473 | 21252 | 27 | 65 | 840 | 41.5 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | serial-out | pass | 9367 | 21193 | 23 | 38 | 787 | 60.5 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 11007 | 11031 | 22 | 28 | 801 | 78.6 | pass |
| 80cc | z80 | size | `-O2` | byte-sum | pass | 6727 | 23966 | 33 | 70 | 822 | 47.1 | pass |
| 80cc | z80 | size | `-O2` | screen-copy | pass | 5473 | 13365 | 27 | 67 | 842 | 40.3 | pass |
| 80cc | z80 | size | `-O2` | serial-out | pass | 9367 | 20631 | 23 | 47 | 796 | 48.9 | pass |
| 80cc | z80 | size | `-O2` | lib-strlen | pass | 11007 | 11004 | 22 | 33 | 806 | 66.7 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | byte-sum | pass | 6727 | 23966 | 33 | 70 | 822 | 28.1 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | screen-copy | pass | 5473 | 13365 | 27 | 67 | 842 | 41.0 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | serial-out | pass | 5450 | 20631 | 29 | 47 | 796 | 26.4 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | lib-strlen | pass | 5544 | 11004 | 41 | 33 | 806 | 50.4 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | byte-sum | pass | 6727 | 23966 | 33 | 70 | 822 | 28.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | screen-copy | pass | 5473 | 13365 | 27 | 67 | 842 | 41.0 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | serial-out | pass | 5450 | 20631 | 29 | 47 | 796 | 26.4 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | lib-strlen | pass | 5544 | 11004 | 41 | 33 | 806 | 50.4 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6975 | 24029 | 35 | 63 | 807 | 55.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9923 | 21141 | 34 | 72 | 842 | 47.2 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | serial-out | pass | 9370 | 20946 | 25 | 40 | 781 | 62.5 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 10510 | 10541 | 22 | 28 | 796 | 78.6 | pass |
| 80cc | 8080 | size | `-O2` | byte-sum | pass | 6975 | 23960 | 35 | 70 | 814 | 50.0 | pass |
| 80cc | 8080 | size | `-O2` | screen-copy | pass | 9923 | 13358 | 34 | 67 | 837 | 50.7 | pass |
| 80cc | 8080 | size | `-O2` | serial-out | pass | 9370 | 20877 | 25 | 47 | 788 | 53.2 | pass |
| 80cc | 8080 | size | `-O2` | lib-strlen | pass | 10510 | 10514 | 22 | 33 | 801 | 66.7 | pass |
| 80cc | 8080 | speed | `-O2` | byte-sum | pass | 6975 | 23960 | 35 | 70 | 814 | 29.1 | pass |
| 80cc | 8080 | speed | `-O2` | screen-copy | pass | 7355 | 13358 | 78 | 67 | 837 | 55.1 | pass |
| 80cc | 8080 | speed | `-O2` | serial-out | pass | 6831 | 20877 | 77 | 47 | 788 | 32.7 | pass |
| 80cc | 8080 | speed | `-O2` | lib-strlen | pass | 7369 | 10514 | 63 | 33 | 801 | 70.1 | pass |
| 80cc | 8080 | aggressive | `-O3` | byte-sum | pass | 6975 | 23960 | 35 | 70 | 814 | 29.1 | pass |
| 80cc | 8080 | aggressive | `-O3` | screen-copy | pass | 7355 | 13358 | 78 | 67 | 837 | 55.1 | pass |
| 80cc | 8080 | aggressive | `-O3` | serial-out | pass | 6831 | 20877 | 77 | 47 | 788 | 32.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | lib-strlen | pass | 7369 | 10514 | 63 | 33 | 801 | 70.1 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6979 | 22441 | 35 | 56 | 800 | 62.5 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 10175 | 18771 | 34 | 57 | 827 | 59.6 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | serial-out | pass | 9372 | 20605 | 25 | 39 | 780 | 64.1 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 10275 | 10241 | 22 | 27 | 795 | 81.5 | pass |
| 80cc | 8085 | size | `-O2` | byte-sum | pass | 6979 | 22441 | 35 | 56 | 800 | 62.5 | pass |
| 80cc | 8085 | size | `-O2` | screen-copy | pass | 10175 | 13315 | 34 | 55 | 825 | 61.8 | pass |
| 80cc | 8085 | size | `-O2` | serial-out | pass | 9372 | 20605 | 25 | 39 | 780 | 64.1 | pass |
| 80cc | 8085 | size | `-O2` | lib-strlen | pass | 10275 | 10241 | 22 | 27 | 795 | 81.5 | pass |
| 80cc | 8085 | speed | `-O2` | byte-sum | pass | 6979 | 22441 | 35 | 56 | 800 | 31.1 | pass |
| 80cc | 8085 | speed | `-O2` | screen-copy | pass | 7773 | 13315 | 78 | 55 | 825 | 58.4 | pass |
| 80cc | 8085 | speed | `-O2` | serial-out | pass | 6995 | 20605 | 77 | 39 | 780 | 33.9 | pass |
| 80cc | 8085 | speed | `-O2` | lib-strlen | pass | 6881 | 10241 | 63 | 27 | 795 | 67.2 | pass |
| 80cc | 8085 | aggressive | `-O3` | byte-sum | pass | 6979 | 22441 | 35 | 56 | 800 | 31.1 | pass |
| 80cc | 8085 | aggressive | `-O3` | screen-copy | pass | 7773 | 13315 | 78 | 55 | 825 | 58.4 | pass |
| 80cc | 8085 | aggressive | `-O3` | serial-out | pass | 6995 | 20605 | 77 | 39 | 780 | 33.9 | pass |
| 80cc | 8085 | aggressive | `-O3` | lib-strlen | pass | 6881 | 10241 | 63 | 27 | 795 | 67.2 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6727 | 33713 | 33 | 40 | 792 | 82.5 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5473 | 46567 | 27 | 47 | 822 | 57.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 9367 | 34405 | 23 | 32 | 781 | 71.9 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 11061 | 11061 | 28 | 28 | 801 | 100.0 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6727 | 33716 | 33 | 41 | 793 | 80.5 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5473 | 46852 | 27 | 55 | 830 | 49.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 9367 | 34405 | 23 | 32 | 781 | 71.9 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 11061 | 11061 | 28 | 28 | 801 | 100.0 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6727 | 33666 | 33 | 46 | 798 | 20.0 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 5473 | 46802 | 27 | 61 | 836 | 11.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 5450 | 34355 | 29 | 37 | 786 | 15.9 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5544 | 11011 | 41 | 33 | 806 | 50.3 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6727 | 33663 | 33 | 45 | 797 | 20.0 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 5473 | 46517 | 27 | 53 | 828 | 11.8 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 5450 | 34355 | 29 | 37 | 786 | 15.9 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5544 | 11011 | 41 | 33 | 806 | 50.3 | pass |
| zsdcc | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 6654 | 33718 | 22 | 54 | 795 | 40.7 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5400 | 52657 | 16 | 53 | 817 | 30.2 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 9281 | 26937 | 12 | 35 | 773 | 34.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 10874 | 10874 | 20 | 22 | 784 | 90.9 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 6654 | 33718 | 22 | 54 | 795 | 40.7 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5400 | 52657 | 16 | 53 | 817 | 30.2 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 9281 | 26937 | 12 | 35 | 773 | 34.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 10874 | 10874 | 20 | 22 | 784 | 90.9 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6654 | 33224 | 22 | 55 | 796 | 20.0 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 5400 | 46292 | 16 | 60 | 824 | 11.7 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 5364 | 26443 | 18 | 36 | 774 | 20.3 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 5471 | 10874 | 30 | 22 | 784 | 50.3 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6654 | 33224 | 22 | 55 | 796 | 20.0 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 5400 | 46292 | 16 | 60 | 824 | 11.7 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 5364 | 26443 | 18 | 36 | 774 | 20.3 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 5471 | 10874 | 30 | 22 | 784 | 50.3 | pass |
| sdcc | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| llvm-z80 | - | - |  | - |  |  |  |  |  |  |  | absent: compiler toolchain not installed here |
| ez80-clang | - | - |  | - |  |  |  |  |  |  |  | absent: compiler toolchain not installed here |
| fcc | - | - |  | - |  |  |  |  |  |  |  | absent: compiler toolchain not installed here |
| hitech | - | - |  | - |  |  |  |  |  |  |  | absent: compiler toolchain not installed here |
| uc80 | - | - |  | - |  |  |  |  |  |  |  | absent: compiler toolchain not installed here |
| dcc | - | - |  | - |  |  |  |  |  |  |  | absent: compiler toolchain not installed here |
| gb-llvm | - | - |  | - |  |  |  |  |  |  |  | absent: gb-llvm is an SM83 compiler; this slice has no SM83 row |
| sdcc-4.6.0 | - | - |  | - |  |  |  |  |  |  |  | absent: this tree does not pin the SDCC 4.6.0 baseline binary; the stashed sdcc is scored as sdcc |

## Slice index

Geometric mean of the four task scores for the speed preset and the size preset. This is the slice index, not the 24-task base index from the proposal. Balanced is the geometric mean of those two indexes.

| Compiler | CPU | Preset | Index | Note |
| --- | --- | --- | --- | --- |
| 80cc | 8080 | size | 54.8 | lowest byte-sum 50.0 |
| 80cc | 8080 | speed | 43.8 | lowest byte-sum 29.1 |
| 80cc | 8085 | size | 67.0 | lowest screen-copy 61.8 |
| 80cc | 8085 | speed | 45.1 | lowest byte-sum 31.1 |
| 80cc | z80 | size | 49.9 | lowest screen-copy 40.3 |
| 80cc | z80 | speed | 35.2 | lowest serial-out 26.4 |
| sccz80 | 8080 | size | 44.4 | lowest byte-sum 36.5 |
| sccz80 | 8080 | speed | 12.4 | lowest byte-sum 5.9 |
| sccz80 | 8085 | size | 53.0 | lowest byte-sum 42.7 |
| sccz80 | 8085 | speed | 16.6 | lowest byte-sum 8.9 |
| sccz80 | z80 | size | 40.8 | lowest byte-sum 35.5 |
| sccz80 | z80 | speed | 9.9 | lowest screen-copy 4.8 |
| sdcc | z80 | size | 44.2 | lowest screen-copy 30.2 |
| sdcc | z80 | speed | 22.1 | lowest screen-copy 11.7 |
| zsdcc | z80 | size | 73.0 | lowest screen-copy 49.1 |
| zsdcc | z80 | speed | 20.8 | lowest screen-copy 11.7 |

| Compiler | CPU | Balanced |
| --- | --- | --- |
| 80cc | 8080 | 49.0 |
| 80cc | 8085 | 55.0 |
| 80cc | z80 | 41.9 |
| sccz80 | 8080 | 23.4 |
| sccz80 | 8085 | 29.7 |
| sccz80 | z80 | 20.1 |
| sdcc | z80 | 31.3 |
| zsdcc | z80 | 39.0 |

## Broken run

Kernel `src/kernels/byte_sum_broken.c` stores `src[0]` and drops the rest of the sum. Built as sccz80, z80, speed (`-O2 --opt-code-speed`), and checked as byte-sum.

Score: 0.0
- seed 0x1357: result 56 expected 21 checksum fail
- seed 0xace1: result 2 expected 50 checksum fail

## Reference candidates reviewed

Second review. Every accepted change below passes both seeds against the host checksum and produces no oracle fault (152 cells, 0 failures in this run). Scratch variants were measured at the first review's n = 183 first; accepted loops were then integrated and re-proved at this run's n = 247 / 225. The first review's pair loops and its retained rejections (popping the argument block, computing strlen from n) stay rejected for the same ABI and honesty reasons.

Accepted:

- byte-sum: one B-counter loop for both goals (`add a,(hl)` / `inc hl` / `djnz` on z80, `dec b` / `jp nz` on 8080 and 8085). Measured slope 26 T per byte on z80, 27 T on 8080 and 8085. Kernel bytes 33 / 35 / 35 (sdcc1 22), against 54 for the first review's speed pair and 38 for its size loop. The seeded length was raised again (see Review delta) so the 5 percent entry rule holds: remainders 305 / 306 / 310 T, 4.4-4.5 percent at n = 247.
- screen-copy: z80 keeps `ldir` for both goals (21 T/byte). 8080 and 8085 move to a four-byte speed loop (measured slope 111 T per quad on 8080, 118 T on 8085) and a one-byte B-counter size loop (39 / 40 T per byte, 34 kernel bytes against 35).
- serial-out: z80 speed uses `otir` (21 T/byte; B is the counter, C is the port low byte 0xD0). 8080 and 8085 speed use four immediate OUTs per trip (103 / 106 T per quad). The size loop is the one-byte B-counter loop on every CPU (23 / 25 / 25 kernel bytes, sdcc1 12, against 26 for the first review's size loop).
- lib-strlen: z80 speed uses `cpir` with BC = 0 (21 T per scanned byte, no 8-bit length cap), keeping the start pointer in DE and deriving the length from the difference. 8080 and 8085 speed use the pointer-difference scan at four bytes per trip (114 / 106 T per quad) with no per-byte counter increment; the length is one 8-bit sub/sbb pair at the end. `call _strlen` stays as the size reference.
- harness and runner: the seeded length base rises from 96 to 224 (n = 247 / 225, still inside the proposal range 64..256 and the 256-byte buffers) so the faster byte-sum loop keeps the 5 percent rule. `percent()` now rounds half-up exactly for odd measured values, the rounded-over-100 oracle branch records a failure like the direct branch, and the absent-compiler note no longer claims a missing PATH executable for llvm-z80 (the host clang on PATH has no z80 target).

Rejected:

- Byte-sum pair and quad B-counter loops: faster per byte than the accepted loop (3951 T and 3451 T at z80 n = 183 in scratch, against 5063 T for the accepted single loop and 6905 T for the first review pair), but their remainders at n = 183 are 376 T (9.5 percent) and 408 T (11.8 percent). Raising n cannot fix them inside the proposal cap of 256: the pair loop would need n above about 365 and the quad loop above about 475 for a remainder under 5 percent. The accepted single loop plus the raised base is the combination that satisfies the rule.
- Eight-byte unrolls, measured in scratch at n = 183: byte-sum 3288 T on z80 (4.7 percent under the quad), screen-copy 8080 5425 T (2.8 percent under), serial-out 8080 5019 T (3.0 percent under), lib-strlen 8080 5315 T (4.1 percent under). Doubling the loop body again buys 2-6 percent; four bytes per trip is the accepted unroll cap for this slice.
- Guarded B-counter size loops: adding the n = 0 guard (`ld a,b` / `or c` / `jp z`, 5 bytes) to the byte-sum size loop measured 38 / 40 / 40 kernel bytes, no smaller than the first review size loop, against 33 / 35 / 35 unguarded. The unguarded loops run 1..256 trips (256 loads B = 0 and wraps to 256 trips) and rely on the scored domain, which this harness bounds to 224..255. `otir` as the z80 serial size reference measured 26 bytes, larger than the accepted 23-byte B-counter size loop, so it stays speed-only.
- `cpir` on 8080: the assembler and ticks accept the mnemonic under `-m8080`, but the 8080 has no ED block-compare instruction, and the ticks model charges it 9145 T at n = 183 for lib-strlen, slower than the accepted pointer-difference quad (5545 T). Not a form accepted for that CPU. `djnz` and the block instructions are likewise z80-only here; 8080 and 8085 close their loops with `dec b` / `jp nz`.
- B-counter copy loops on z80 screen-copy: pair 6300 T and quad 5847 T at n = 183, both slower than `ldir` at 4129 T. Retained from the first review: `out (c),a` alone (12 T against 11 T for immediate OUT, superseded on z80 by `otir`), `ldi` copy loops, accumulating byte-sum in A under a 16-bit BC test (the B-counter loop removes the need for that test, which is why the first review's objection no longer applies to byte-sum), popping the argument block in the prologue, and computing strlen from n.

## Review delta

Baseline is the first review at b52adbf (n = 183 / 193). Like-for-like speed-reference ticks at n = 183, measured in scratch for this review: byte-sum z80 6905 -> 5063, screen-copy 8080 7343 -> 5579, serial-out z80 7388 -> 4096 (`otir`), lib-strlen z80 7258 -> 4200 (`cpir`). This run then raises the seeded length to n = 247 / 225, so the published reference ticks in the table above are byte-sum z80 6727, screen-copy 8080 speed 7355, serial-out z80 speed 5450 and lib-strlen z80 speed 5544. Size references shrink where the B-counter loop applies (byte-sum 38 -> 33 bytes on z80, serial-out 26 -> 23), so size slice indexes move as well as speed: for example 80cc z80 speed 50.9 -> 35.2, zsdcc z80 speed 30.2 -> 20.8, 80cc z80 size 53.3 -> 49.9. Percentages are not comparable across the length change except through the like-for-like scratch numbers above.

## What this run does not claim

The other catalogue tasks (word-xor, library memcpy, float, io-order, and the rest) are not in this slice. vm1, gbz80 and the z80-superset rows are not in this slice; 8085 is the non-main row. llvm-z80, ez80-clang, fcc, hitech, uc80, dcc and gb-llvm are in the preset table and were not installed here, so they are absent rather than zero.


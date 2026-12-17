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

Reference revision: sha256 `452bbd061253c18709d3287bf4ee64b129d78368e55f665c06bcba20ec4f2c82` of `src/ref`.
Worktree HEAD while this file was generated: `1588ad762ef31ac3f08c5970199276e391cebb10`.
When this report is committed together with those sources, that HEAD is the parent of the adding commit. The digest is the revision the table uses.
Published seed `0x1357` gives n = 247. Deletion seed `0xACE1` gives n = 225. Both are in 64..256.
Score is `100 * reference / measured`, rounded half up to one decimal. A checksum miss or a counter hit scores 0. A correct result better than the reference is an oracle fault and is not published as a score above 100.

## Reference self-check

The reference program is patched and run on both seeds. Published ticks are seed `0x1357`. Kernel bytes are `__code_compiler_size`.

| Task | CPU | ABI | Goal | Ticks | Kernel bytes | Image bytes | Seeds |
| --- | --- | --- | --- | --- | --- | --- | --- |
| byte-sum | z80 | smallc | speed | 6207 | 28 | 900 | pass |
| byte-sum | z80 | smallc | size | 6207 | 28 | 900 | pass |
| byte-sum | 8080 | smallc | speed | 6950 | 30 | 891 | pass |
| byte-sum | 8080 | smallc | size | 6950 | 30 | 891 | pass |
| byte-sum | 8085 | smallc | speed | 6445 | 25 | 886 | pass |
| byte-sum | 8085 | smallc | size | 6445 | 25 | 886 | pass |
| byte-sum | z80 | zsdcc | speed | 6207 | 28 | 900 | pass |
| byte-sum | z80 | zsdcc | size | 6207 | 28 | 900 | pass |
| byte-sum | z80 | sdcc1 | speed | 6160 | 22 | 885 | pass |
| byte-sum | z80 | sdcc1 | size | 6160 | 22 | 885 | pass |
| screen-copy | z80 | smallc | speed | 4288 | 547 | 1419 | pass |
| screen-copy | z80 | smallc | size | 5447 | 22 | 894 | pass |
| screen-copy | 8080 | smallc | speed | 4807 | 738 | 1599 | pass |
| screen-copy | 8080 | smallc | size | 9898 | 29 | 890 | pass |
| screen-copy | 8085 | smallc | speed | 4434 | 576 | 1437 | pass |
| screen-copy | 8085 | smallc | size | 9147 | 24 | 885 | pass |
| screen-copy | z80 | zsdcc | speed | 4288 | 547 | 1419 | pass |
| screen-copy | z80 | zsdcc | size | 5447 | 22 | 894 | pass |
| screen-copy | z80 | sdcc1 | speed | 4241 | 541 | 1404 | pass |
| screen-copy | z80 | sdcc1 | size | 5400 | 16 | 879 | pass |
| serial-out | z80 | smallc | speed | 4246 | 539 | 1411 | pass |
| serial-out | z80 | smallc | size | 8850 | 14 | 886 | pass |
| serial-out | 8080 | smallc | speed | 5410 | 960 | 1821 | pass |
| serial-out | 8080 | smallc | size | 9350 | 16 | 877 | pass |
| serial-out | 8085 | smallc | speed | 5170 | 960 | 1821 | pass |
| serial-out | 8085 | smallc | size | 8860 | 16 | 877 | pass |
| serial-out | z80 | zsdcc | speed | 4292 | 543 | 1415 | pass |
| serial-out | z80 | zsdcc | size | 8892 | 17 | 889 | pass |
| serial-out | z80 | sdcc1 | speed | 4183 | 537 | 1400 | pass |
| serial-out | z80 | sdcc1 | size | 8787 | 12 | 875 | pass |
| lib-strlen | z80 | smallc | speed | 5518 | 36 | 908 | pass |
| lib-strlen | z80 | smallc | size | 11007 | 22 | 894 | pass |
| lib-strlen | 8080 | smallc | speed | 5750 | 1312 | 2173 | pass |
| lib-strlen | 8080 | smallc | size | 10510 | 22 | 883 | pass |
| lib-strlen | 8085 | smallc | speed | 4755 | 1307 | 2168 | pass |
| lib-strlen | 8085 | smallc | size | 10193 | 16 | 877 | pass |
| lib-strlen | z80 | zsdcc | speed | 5518 | 36 | 908 | pass |
| lib-strlen | z80 | zsdcc | size | 10961 | 19 | 891 | pass |
| lib-strlen | z80 | sdcc1 | speed | 5471 | 30 | 893 | pass |
| lib-strlen | z80 | sdcc1 | size | 10816 | 12 | 875 | pass |

A reference scored against itself is 100.0 whenever the seeds pass, because the measured ticks and the kernel bytes are the reference.

## Compiler cells

Presets come from `compilers.toml` (the z80-bench table). `minsize` and `size` score against the size reference. `speed` and `aggressive` score against the speed reference. 8080 and 8085 drop `-fframe-pointer`. zsdcc uses the zsdcc stack ABI. Upstream sdcc uses sdcccall(1). sccz80 and 80cc use the smallc ABI.

| Compiler | CPU | Preset | Flags | Task | Checksum | Ref ticks | Ticks | Ref bytes | Kernel bytes | Image bytes | Score | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| sccz80 | z80 | minsize | `-O3` | byte-sum | pass | 6207 | 144366 | 28 | 93 | 965 | 30.1 | pass |
| sccz80 | z80 | minsize | `-O3` | screen-copy | pass | 5447 | 157162 | 22 | 73 | 945 | 30.1 | pass |
| sccz80 | z80 | minsize | `-O3` | serial-out | pass | 8850 | 108675 | 14 | 55 | 927 | 25.5 | pass |
| sccz80 | z80 | minsize | `-O3` | lib-strlen | pass | 11007 | 11341 | 22 | 43 | 915 | 51.2 | pass |
| sccz80 | z80 | size | `-O2` | byte-sum | pass | 6207 | 144366 | 28 | 93 | 965 | 30.1 | pass |
| sccz80 | z80 | size | `-O2` | screen-copy | pass | 5447 | 157150 | 22 | 74 | 946 | 29.7 | pass |
| sccz80 | z80 | size | `-O2` | serial-out | pass | 8850 | 108675 | 14 | 55 | 927 | 25.5 | pass |
| sccz80 | z80 | size | `-O2` | lib-strlen | pass | 11007 | 11341 | 22 | 43 | 915 | 51.2 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6207 | 110665 | 28 | 112 | 984 | 5.6 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 4288 | 113336 | 547 | 94 | 966 | 3.8 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | serial-out | pass | 4246 | 81657 | 539 | 71 | 943 | 5.2 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5518 | 11219 | 36 | 61 | 933 | 49.2 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6207 | 110665 | 28 | 112 | 984 | 5.6 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 4288 | 113336 | 547 | 94 | 966 | 3.8 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 4246 | 81657 | 539 | 71 | 943 | 5.2 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5518 | 11219 | 36 | 61 | 933 | 49.2 | pass |
| sccz80 | 8080 | minsize | `-O3` | byte-sum | pass | 6950 | 169543 | 30 | 95 | 956 | 31.6 | pass |
| sccz80 | 8080 | minsize | `-O3` | screen-copy | pass | 9898 | 152457 | 29 | 73 | 934 | 39.7 | pass |
| sccz80 | 8080 | minsize | `-O3` | serial-out | pass | 9350 | 105207 | 16 | 55 | 916 | 29.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | lib-strlen | pass | 10510 | 10844 | 22 | 43 | 904 | 51.2 | pass |
| sccz80 | 8080 | size | `-O2` | byte-sum | pass | 6950 | 164356 | 30 | 96 | 957 | 31.3 | pass |
| sccz80 | 8080 | size | `-O2` | screen-copy | pass | 9898 | 152447 | 29 | 74 | 935 | 39.2 | pass |
| sccz80 | 8080 | size | `-O2` | serial-out | pass | 9350 | 105207 | 16 | 55 | 916 | 29.1 | pass |
| sccz80 | 8080 | size | `-O2` | lib-strlen | pass | 10510 | 10844 | 22 | 43 | 904 | 51.2 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6950 | 117815 | 30 | 118 | 979 | 5.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 4807 | 110117 | 738 | 94 | 955 | 4.4 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | serial-out | pass | 5410 | 79179 | 960 | 71 | 932 | 6.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5750 | 10724 | 1312 | 61 | 922 | 53.6 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6950 | 117815 | 30 | 118 | 979 | 5.9 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 4807 | 110117 | 738 | 94 | 955 | 4.4 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 5410 | 79179 | 960 | 71 | 932 | 6.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5750 | 10724 | 1312 | 61 | 922 | 53.6 | pass |
| sccz80 | 8085 | minsize | `-O3` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 943 | 30.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | screen-copy | pass | 9147 | 75723 | 24 | 62 | 923 | 38.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | serial-out | pass | 8860 | 55855 | 16 | 44 | 905 | 36.4 | pass |
| sccz80 | 8085 | minsize | `-O3` | lib-strlen | pass | 10193 | 10344 | 16 | 37 | 898 | 43.2 | pass |
| sccz80 | 8085 | size | `-O2` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 943 | 30.5 | pass |
| sccz80 | 8085 | size | `-O2` | screen-copy | pass | 9147 | 75723 | 24 | 62 | 923 | 38.7 | pass |
| sccz80 | 8085 | size | `-O2` | serial-out | pass | 8860 | 55855 | 16 | 44 | 905 | 36.4 | pass |
| sccz80 | 8085 | size | `-O2` | lib-strlen | pass | 10193 | 10344 | 16 | 37 | 898 | 43.2 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 943 | 8.2 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 4434 | 75723 | 576 | 62 | 923 | 5.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | serial-out | pass | 5170 | 55855 | 960 | 44 | 905 | 9.3 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 4755 | 10344 | 1307 | 37 | 898 | 46.0 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 943 | 8.2 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 4434 | 75723 | 576 | 62 | 923 | 5.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 5170 | 55855 | 960 | 44 | 905 | 9.3 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 4755 | 10344 | 1307 | 37 | 898 | 46.0 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6207 | 24528 | 28 | 61 | 933 | 45.9 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 5447 | 21252 | 22 | 65 | 937 | 33.8 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8850 | 21193 | 14 | 38 | 910 | 36.8 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 11007 | 11031 | 22 | 28 | 900 | 78.6 | pass |
| 80cc | z80 | size | `-O2` | byte-sum | pass | 6207 | 23966 | 28 | 70 | 942 | 40.0 | pass |
| 80cc | z80 | size | `-O2` | screen-copy | pass | 5447 | 13365 | 22 | 67 | 939 | 32.8 | pass |
| 80cc | z80 | size | `-O2` | serial-out | pass | 8850 | 20631 | 14 | 47 | 919 | 29.8 | pass |
| 80cc | z80 | size | `-O2` | lib-strlen | pass | 11007 | 11004 | 22 | 33 | 905 | 66.7 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | byte-sum | pass | 6207 | 23966 | 28 | 70 | 942 | 25.9 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | screen-copy | pass | 4288 | 13365 | 547 | 67 | 939 | 32.1 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | serial-out | pass | 4246 | 20631 | 539 | 47 | 919 | 20.6 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | lib-strlen | pass | 5518 | 11004 | 36 | 33 | 905 | 50.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | byte-sum | pass | 6207 | 23966 | 28 | 70 | 942 | 25.9 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | screen-copy | pass | 4288 | 13365 | 547 | 67 | 939 | 32.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | serial-out | pass | 4246 | 20631 | 539 | 47 | 919 | 20.6 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | lib-strlen | pass | 5518 | 11004 | 36 | 33 | 905 | 50.1 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6950 | 24029 | 30 | 63 | 924 | 47.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9898 | 21141 | 29 | 72 | 933 | 40.3 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | serial-out | pass | 9350 | 20946 | 16 | 40 | 901 | 40.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 10510 | 10541 | 22 | 28 | 889 | 78.6 | pass |
| 80cc | 8080 | size | `-O2` | byte-sum | pass | 6950 | 23960 | 30 | 70 | 931 | 42.9 | pass |
| 80cc | 8080 | size | `-O2` | screen-copy | pass | 9898 | 13358 | 29 | 67 | 928 | 43.3 | pass |
| 80cc | 8080 | size | `-O2` | serial-out | pass | 9350 | 20877 | 16 | 47 | 908 | 34.0 | pass |
| 80cc | 8080 | size | `-O2` | lib-strlen | pass | 10510 | 10514 | 22 | 33 | 894 | 66.7 | pass |
| 80cc | 8080 | speed | `-O2` | byte-sum | pass | 6950 | 23960 | 30 | 70 | 931 | 29.0 | pass |
| 80cc | 8080 | speed | `-O2` | screen-copy | pass | 4807 | 13358 | 738 | 67 | 928 | 36.0 | pass |
| 80cc | 8080 | speed | `-O2` | serial-out | pass | 5410 | 20877 | 960 | 47 | 908 | 25.9 | pass |
| 80cc | 8080 | speed | `-O2` | lib-strlen | pass | 5750 | 10514 | 1312 | 33 | 894 | 54.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | byte-sum | pass | 6950 | 23960 | 30 | 70 | 931 | 29.0 | pass |
| 80cc | 8080 | aggressive | `-O3` | screen-copy | pass | 4807 | 13358 | 738 | 67 | 928 | 36.0 | pass |
| 80cc | 8080 | aggressive | `-O3` | serial-out | pass | 5410 | 20877 | 960 | 47 | 908 | 25.9 | pass |
| 80cc | 8080 | aggressive | `-O3` | lib-strlen | pass | 5750 | 10514 | 1312 | 33 | 894 | 54.7 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 917 | 44.6 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9147 | 18771 | 24 | 57 | 918 | 42.1 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8860 | 20605 | 16 | 39 | 900 | 41.0 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 10193 | 10241 | 16 | 27 | 888 | 59.3 | pass |
| 80cc | 8085 | size | `-O2` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 917 | 44.6 | pass |
| 80cc | 8085 | size | `-O2` | screen-copy | pass | 9147 | 13315 | 24 | 55 | 916 | 43.6 | pass |
| 80cc | 8085 | size | `-O2` | serial-out | pass | 8860 | 20605 | 16 | 39 | 900 | 41.0 | pass |
| 80cc | 8085 | size | `-O2` | lib-strlen | pass | 10193 | 10241 | 16 | 27 | 888 | 59.3 | pass |
| 80cc | 8085 | speed | `-O2` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 917 | 28.7 | pass |
| 80cc | 8085 | speed | `-O2` | screen-copy | pass | 4434 | 13315 | 576 | 55 | 916 | 33.3 | pass |
| 80cc | 8085 | speed | `-O2` | serial-out | pass | 5170 | 20605 | 960 | 39 | 900 | 25.1 | pass |
| 80cc | 8085 | speed | `-O2` | lib-strlen | pass | 4755 | 10241 | 1307 | 27 | 888 | 46.4 | pass |
| 80cc | 8085 | aggressive | `-O3` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 917 | 28.7 | pass |
| 80cc | 8085 | aggressive | `-O3` | screen-copy | pass | 4434 | 13315 | 576 | 55 | 916 | 33.3 | pass |
| 80cc | 8085 | aggressive | `-O3` | serial-out | pass | 5170 | 20605 | 960 | 39 | 900 | 25.1 | pass |
| 80cc | 8085 | aggressive | `-O3` | lib-strlen | pass | 4755 | 10241 | 1307 | 27 | 888 | 46.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6207 | 33713 | 28 | 40 | 912 | 70.0 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5447 | 46567 | 22 | 47 | 919 | 46.8 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8892 | 34405 | 17 | 32 | 904 | 53.1 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 10961 | 11061 | 19 | 28 | 900 | 67.9 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6207 | 33716 | 28 | 41 | 913 | 68.3 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5447 | 46852 | 22 | 55 | 927 | 40.0 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8892 | 34405 | 17 | 32 | 904 | 53.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 10961 | 11061 | 19 | 28 | 900 | 67.9 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6207 | 33666 | 28 | 46 | 918 | 18.4 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 4288 | 46802 | 547 | 61 | 933 | 9.2 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 4292 | 34355 | 543 | 37 | 909 | 12.5 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5518 | 11011 | 36 | 33 | 905 | 50.1 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6207 | 33663 | 28 | 45 | 917 | 18.4 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 4288 | 46517 | 547 | 53 | 925 | 9.2 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 4292 | 34355 | 543 | 37 | 909 | 12.5 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5518 | 11011 | 36 | 33 | 905 | 50.1 | pass |
| zsdcc | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 6160 | 33718 | 22 | 54 | 917 | 40.7 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5400 | 52657 | 16 | 53 | 916 | 30.2 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8787 | 26937 | 12 | 35 | 898 | 34.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 10816 | 10874 | 12 | 22 | 885 | 54.5 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 6160 | 33718 | 22 | 54 | 917 | 40.7 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5400 | 52657 | 16 | 53 | 916 | 30.2 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8787 | 26937 | 12 | 35 | 898 | 34.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 10816 | 10874 | 12 | 22 | 885 | 54.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6160 | 33224 | 22 | 55 | 918 | 18.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 4241 | 46292 | 541 | 60 | 923 | 9.2 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 4183 | 26443 | 537 | 36 | 899 | 15.8 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 5471 | 10874 | 30 | 22 | 885 | 50.3 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6160 | 33224 | 22 | 55 | 918 | 18.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 4241 | 46292 | 541 | 60 | 923 | 9.2 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 4183 | 26443 | 537 | 36 | 899 | 15.8 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 5471 | 10874 | 30 | 22 | 885 | 50.3 | pass |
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
| 80cc | 8080 | size | 45.3 | lowest serial-out 34.0 |
| 80cc | 8080 | speed | 34.9 | lowest serial-out 25.9 |
| 80cc | 8085 | size | 46.6 | lowest serial-out 41.0 |
| 80cc | 8085 | speed | 32.5 | lowest serial-out 25.1 |
| 80cc | z80 | size | 40.2 | lowest serial-out 29.8 |
| 80cc | z80 | speed | 30.4 | lowest serial-out 20.6 |
| sccz80 | 8080 | size | 36.8 | lowest serial-out 29.1 |
| sccz80 | 8080 | speed | 9.9 | lowest screen-copy 4.4 |
| sccz80 | 8085 | size | 36.9 | lowest byte-sum 30.5 |
| sccz80 | 8085 | speed | 12.0 | lowest screen-copy 5.9 |
| sccz80 | z80 | size | 32.9 | lowest serial-out 25.5 |
| sccz80 | z80 | speed | 8.6 | lowest screen-copy 3.8 |
| sdcc | z80 | size | 38.9 | lowest screen-copy 30.2 |
| sdcc | z80 | speed | 19.2 | lowest screen-copy 9.2 |
| zsdcc | z80 | size | 56.0 | lowest screen-copy 40.0 |
| zsdcc | z80 | speed | 18.0 | lowest screen-copy 9.2 |

| Compiler | CPU | Balanced |
| --- | --- | --- |
| 80cc | 8080 | 39.7 |
| 80cc | 8085 | 38.9 |
| 80cc | z80 | 35.0 |
| sccz80 | 8080 | 19.0 |
| sccz80 | 8085 | 21.0 |
| sccz80 | z80 | 16.8 |
| sdcc | z80 | 27.3 |
| zsdcc | z80 | 31.8 |

## Broken run

Kernel `src/kernels/byte_sum_broken.c` stores `src[0]` and drops the rest of the sum. Built as sccz80, z80, speed (`-O2 --opt-code-speed`), and checked as byte-sum.

Score: 0.0
- seed 0x1357: result 56 expected 21 checksum fail
- seed 0xace1: result 2 expected 50 checksum fail

## Reference candidates reviewed

Third review. Accepted sequences below passed both seeds on z88dk-ticks. This run has 128 measured cells and 24 absent rows (152 rows in the compiler table) and 0 failures. The second review's published baseline at n = 247 is the comparison point. `compilers.toml` was checked against the z80-bench preset copy and left unchanged: a tighter reference lowers compiler scores, and a compiler that beat one would be an oracle fault.

Accepted, smallc at n = 247 unless another ABI is named. Ticks are the speed reference, then the size reference.

- Entry: smallc and zsdcc walk the argument block once (18 bytes; the three-walk entry was 23). 8085 smallc uses `ld de,sp+*` / `ld hl,(de)` / `ex (sp),hl` (13 bytes, LDSI and LHLX at 10 T). sdcccall(1) stays the 10-byte entry. Caller-cleanup blocks that are popped are pushed back.
- byte-sum, both goals: `add a,(hl)` / `inc l` / `djnz` on z80 (24 T, 6 byte loop) and `dec b` / `jp nz` on 8080 (27 T, `inc r` costs the same as `inc hl`) and 8085 (25 T). Page-aligned `bench_src` keeps `inc l` inside the 256-byte buffer for n = 1..256. z80 6207 T / 28 bytes, remainder 279 (4.49 percent), was 6727 / 33. 8080 6950 / 30, remainder 281 (4.04 percent), was 6975 / 35. 8085 6445 / 25, remainder 270 (4.19 percent), was 6979 / 35. sdcc1 6160 / 22, remainder 232 (3.77 percent), was 6654 / 22.
- screen-copy, z80: size stays `ldir` (21 T, 2 bytes) at 5447 T / 22 bytes, was 5473 / 27, the difference being the shorter prologue. sdcc1 size is unchanged at 5400 / 16. Speed is a chain of 256 `ldi` (2 bytes, 16 T), entered with `add ix,bc` / `jp (ix)`. A low byte of 0 runs all 256, which is n = 256. smallc 4288 T, was 5473. sdcc1 4241 T, was 5400. One `ldi` plus a jump is 26 T and still loses.
- screen-copy, 8085 speed: one odd byte, then 128 `pop hl` / `ld (de),hl` / `inc de` / `inc de` pairs (4 bytes, 32 T, 16 T/byte) and no loop-back. `jp (hl)` enters the chain. The caller's SP is saved in the code section and restored before the return. 4434 T / 576 bytes, was 7773 / 78. 8080 has no SHLX. Its chain is `pop bc` / `ld (hl),c` / `inc hl` / `ld (hl),b` / `inc hl` (5 bytes, 34 T, 17 T/byte). `jp (hl)` is the only computed jump and the chain needs HL as the destination, so the entry patches one `jp`. 4807 T / 738 bytes, was 7355 / 78. n = 0 copies nothing; n = 256 is 128 pairs. Size loops are the one-byte B counter with `inc l` / `inc e`: 8080 9898 T / 29 bytes (was 9923 / 34), 8085 9147 / 24 (was 10175 / 34).
- serial-out, z80 speed: a chain of 256 `outi` (2 bytes, 16 T). C is loaded with 0xD0 after `add ix,bc`. `outi` leaves DE alone, so sdcccall(1) can keep the return address there. smallc 4246 T, was 5450 (`otir` at 21 T). zsdcc 4292 T. sdcc1 4183 T, was 5364. `otir` puts the post-decrement B on the high address byte; immediate `out (n),a` puts A there. The checker compares the low 8 bits.
- serial-out, 8080 and 8085 speed: one odd byte, then 128 `pop bc` / `ld a,c` / `out (0xD0),a` / `ld a,b` / `out (0xD0),a` pairs (7 bytes). 8080 is 40 T (20 T/byte), 5410 T, was 6831. 8085 is 38 T (19 T/byte), 5170 T, was 6995. A byte loop of `ld a,(hl)` / `out` / `inc l` is 22 T on 8080 and 21 T on 8085. Size is that byte loop with a pop/push entry: z80 smallc 8850 T / 14 bytes (was 9367 / 23), zsdcc 8892 / 17 (was 9367 / 23), sdcc1 8787 / 12 (was 9281 / 12). 8080 9350 / 16 (was 9370 / 25). 8085 8860 / 16 (was 9372 / 25).
- lib-strlen speed: z80 keeps `cpir` (non-match 21 T, match 16 T). A `cp` / `jp` / `inc l` unroll is also 21 T per continuing byte and loses the 16 T match. smallc 5518 T / 36 bytes, was 5544 / 41. sdcc1 stays 5471 / 30. 8080 and 8085 have no `cpir`. One `xor a`, then 256 copies of `cp (hl)` / `jp z` / `inc l` (5 bytes, A stays 0). 8080 is 22 T, 5750 T / 1312 bytes, was 7369 / 63. 8085 is 18 T, 4755 / 1307, was 6881 / 63. The length is still the pointer difference, not n - 1.
- lib-strlen size: `call _strlen`, body in `code_lib`. 8085 smallc is LDSI / LHLX / SHLX, 10193 T / 16 bytes, was 10275 / 22. z80 and 8080 smallc stay on `l_gint6sp` at 22 bytes (11007 and 10510 T). zsdcc pops the caller-cleanup block, pushes it back, and calls, 10961 T / 19 bytes, was 11061 / 28. sdcc1 drops the unused length load, 10816 T / 12 bytes, was 10874 / 20, and still pops n.
- Harness: the destination is prefilled with the complement of the source, so a store skipped because the byte is 0xFF fails seed 0x1357 (that seed has 0xFF at index 39; a constant 0xFF prefill did not). 0xACE1 has no 0xFF in range, so a skip-0xFF kernel is correct for that input and still passes it; the cell fails because both seeds are required. `bench_src` and `bench_dst` are page-aligned. The old 8080/8085 quad `rar` chain reloaded the original high byte and yielded 192 quads at n = 256; it is gone. The new speed chains were checked at n = 1, 2, 3, 4, 128, 224, 254, 255 and 256. The screen checksum is a do-while, so n = 0 is not a meaningful empty-copy test. Low-byte B counters and the z80 chains treat a low byte of 0 as 256, which is n = 256 and not n = 0.
- Runner: the summary prints measured cells and absent rows separately. `oracle_fault` is called for every scored cell and is self-tested at startup (faster, tie, slower, and the half-up boundaries).

Rejected:

- Byte-sum pair loop, remeasured with this prologue at n = 247, both seeds correct: z80 4623 T (remainder 6.50 percent at 17.5 T/byte), 8080 5128 T (6.07 percent at 19.5 T/byte), 8085 4742 T (6.24 percent at 18 T/byte). The 5 percent rule still fails. A faster stack-pop sum has a smaller allowance for the same fixed entry, so it fails too; it was not re-timed. The second review's quad and eight-byte naive unrolls stay rejected on that rule. The chains accepted above are `ldi`, `outi`, SHLX and `pop`, not a longer copy of the naive byte body.
- One `ldi` or `outi` plus a jump (16 + 10) loses to `ldir` / `otir` (21) and to the straight chains (16). `cpir` on 8080 stays rejected: it is not an 8080 instruction, and the second review measured it slower than the pointer scan. `otir` as the z80 serial size reference stays larger than the 14-byte size loop. Guarded n = 0 B-counter loops stay larger than the unguarded 1..256 form. Computing strlen from n stays rejected. Popping a caller-cleanup block and not pushing it back stays rejected; the size entries that pop also push.
- `pop af` as the zsdcc serial length does not work. The low byte of n lands in F, and `push af` rebuilds flags, so the stacked word is not preserved and the counter is the high byte. `ex (sp),hl` reads the low byte and passed both seeds. An 8085 `ld hl,(de)` word scan was not timed: the load is 10 T and each byte still needs a zero test, which does not beat `cp (hl)` at 7 T.

## Review delta

Baseline is the second review at 586468b, n = 247 / 225. Same-length speed ticks, smallc: byte-sum z80 6727 -> 6207, 8080 6975 -> 6950, 8085 6979 -> 6445; screen-copy z80 5473 -> 4288, 8080 7355 -> 4807, 8085 7773 -> 4434; serial-out z80 5450 -> 4246, 8080 6831 -> 5410, 8085 6995 -> 5170; lib-strlen z80 5544 -> 5518, 8080 7369 -> 5750, 8085 6881 -> 4755. Size kernel bytes shrink where the entry or the call shrank (byte-sum z80 33 -> 28, serial-out z80 23 -> 14, lib-strlen zsdcc 28 -> 19, sdcc1 20 -> 12, 8085 smallc 22 -> 16). An intermediate 16-bit fix of the old quad shift added 8 to 10 T at n = 247 and was replaced by the chains above. Second-review slice indexes for scale: 80cc z80 size 49.9 speed 35.2, 8080 size 54.8 speed 43.8, 8085 size 67.0 speed 45.1; zsdcc z80 size 73.0 speed 20.8. This run's indexes are in the table above.

## What this run does not claim

The other catalogue tasks (word-xor, library memcpy, float, io-order, and the rest) are not in this slice. vm1, gbz80 and the z80-superset rows are not in this slice; 8085 is the non-main row. llvm-z80, ez80-clang, fcc, hitech, uc80, dcc and gb-llvm are in the preset table and were not installed here, so they are absent rather than zero. No `memory_write` log is collected; the screen-copy deletion check is the complement prefill.


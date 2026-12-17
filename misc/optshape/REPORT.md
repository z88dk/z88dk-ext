# optshape example results

This file is the proof run of the standalone example in `misc/optshape`.
The example implements the proposal in [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417).
The base slice is byte-sum, screen-copy, serial-out, lib-strlen, isort, huffman and rle on z80, 8080 and 8085. fadd and fdiv are scored beside that index where a math32 product exists. This is not the full CPU catalogue.

## Command

```
make -C misc/optshape prove
```

That runs `python3 scripts/optshape.py prove`. The runner calls `zcc`, `z88dk-z80asm` and `z88dk-ticks` from `PATH`. It does not call a z88dk makefile.

A z80 sccz80 byte-sum speed cell is built and timed like this (paths under `build/`):

```
zcc +z80 -clib=classic -compiler=sccz80 -mz80 -O2 --opt-code-speed -c -o kernel.o src/kernels/byte_sum.c
z88dk-z80asm -mz80 -b -m -s -Obuild -oimage.bin -I src/ref -DABI_SMALLC=1 -DABI_ZSDCC=0 -DABI_SDCC1=0 -D__CPU_Z80=1 -DOPT_SPEED=1 -DTASK_BYTE_SUM=1 -DTASK_SCREEN=0 -DTASK_SERIAL=0 -DTASK_STRLEN=0 -DTASK_ISORT=0 -DTASK_HUFFMAN=0 -DTASK_RLE=0 -DTASK_FADD=0 -DTASK_FDIV=0 src/harness.asm src/runtime.asm kernel.o
z88dk-ticks -mz80 -x image.map -pc 0 -start bench_begin -end bench_end -counter 999999999 image.1357.bin
z88dk-ticks -mz80 -x image.map -pc 0 -end bench_done -counter 999999999 -output seed.ram image.1357.bin
```

The second seed, `0xACE1`, is the same image with a different patched word and is checked, not published. Serial-out adds `-lua scripts/io_log.lua`. Upstream sdcc is `sdcc -mz80 -S` and the runner rewrites the assembly for `z88dk-z80asm`. Float tasks pass `--math32` to `zcc` and link that CPU's `math32` library. Every argv of this run is in `build/commands.txt`.

## Tools

- `zcc`: Options: / zcc - Frontend for the z88dk Cross-C Compiler - v27814-85f2c68158-20261216
- `z88dk-z80asm`: Z80 Macro Assembler 27814-85f2c68158-20261216 / (c) InterLogic 1993-2009, Paulo Custodio 2011-2026
- `z88dk-ticks`: z88dk-ticks is derived from a silent Z80 emulator by Antonio Villena (v0.14c beta) / z88dk-ticks [-x <file>] [-pc X] [-start X] [-end X] [-counter X] <input_file>
- `sccz80`: Small-C/Plus - z80 Crosscompiler   Version: 27814-85f2c68158-20261216 / (C) 1980-2026 Cain, Van Zandt, Hendrix, Yorston, z88dk
- `80cc`: 80cc - z80 family Crosscompiler   Version: 27814-85f2c68158-20261216 / (C) 1980-2026 Cain, Van Zandt, Hendrix, Yorston, z88dk
- `zsdcc`: ZSDCC IS A MODIFICATION OF SDCC FOR Z88DK / Build: 4.6.0 #16639 (Linux) pr3093 Dec 16 2026
- `sdcc`: SDCC : z80 TD- 4.6.7 #17521 (Linux) / published under GNU General Public License (GPL)

Reference revision: sha256 `41015274b0338208a869e11a17de7435ac7999f9cf6523d0243c2771f1b9f13d` of `src/ref`.
Worktree HEAD while this file was generated: `c0d12133588a89a2dc93a9665de0877a19cfbd1b`.
When this report is committed together with those sources, that HEAD is the parent of the adding commit. The digest is the revision the table uses.
Published seed `0x1357` gives n = 247. Deletion seed `0xACE1` gives n = 225. Both are in 64..256.
Score is `100 * reference / measured`, rounded half up to one decimal. A checksum miss or a counter hit scores 0. A correct result better than the reference is an oracle fault and is not published as a score above 100.

## Reference self-check

The reference program is patched and run on both seeds. Published ticks are seed `0x1357`. Kernel bytes are `__code_compiler_size`.

| Task | CPU | ABI | Goal | Ticks | Kernel bytes | Image bytes | Seeds |
| --- | --- | --- | --- | --- | --- | --- | --- |
| byte-sum | z80 | smallc | speed | 6207 | 28 | 1085 | pass |
| byte-sum | z80 | smallc | size | 6207 | 28 | 1085 | pass |
| byte-sum | 8080 | smallc | speed | 6950 | 30 | 1064 | pass |
| byte-sum | 8080 | smallc | size | 6950 | 30 | 1064 | pass |
| byte-sum | 8085 | smallc | speed | 6445 | 25 | 1097 | pass |
| byte-sum | 8085 | smallc | size | 6445 | 25 | 1097 | pass |
| byte-sum | z80 | zsdcc | speed | 6207 | 28 | 1085 | pass |
| byte-sum | z80 | zsdcc | size | 6207 | 28 | 1085 | pass |
| byte-sum | z80 | sdcc1 | speed | 6160 | 22 | 1070 | pass |
| byte-sum | z80 | sdcc1 | size | 6160 | 22 | 1070 | pass |
| screen-copy | z80 | smallc | speed | 4288 | 547 | 1604 | pass |
| screen-copy | z80 | smallc | size | 5447 | 22 | 1079 | pass |
| screen-copy | 8080 | smallc | speed | 4807 | 738 | 1772 | pass |
| screen-copy | 8080 | smallc | size | 9898 | 29 | 1063 | pass |
| screen-copy | 8085 | smallc | speed | 4434 | 576 | 1648 | pass |
| screen-copy | 8085 | smallc | size | 9147 | 24 | 1096 | pass |
| screen-copy | z80 | zsdcc | speed | 4288 | 547 | 1604 | pass |
| screen-copy | z80 | zsdcc | size | 5447 | 22 | 1079 | pass |
| screen-copy | z80 | sdcc1 | speed | 4241 | 541 | 1589 | pass |
| screen-copy | z80 | sdcc1 | size | 5400 | 16 | 1064 | pass |
| serial-out | z80 | smallc | speed | 4246 | 539 | 1596 | pass |
| serial-out | z80 | smallc | size | 8850 | 14 | 1071 | pass |
| serial-out | 8080 | smallc | speed | 5410 | 960 | 1994 | pass |
| serial-out | 8080 | smallc | size | 9350 | 16 | 1050 | pass |
| serial-out | 8085 | smallc | speed | 5170 | 960 | 2032 | pass |
| serial-out | 8085 | smallc | size | 8860 | 16 | 1088 | pass |
| serial-out | z80 | zsdcc | speed | 4292 | 543 | 1600 | pass |
| serial-out | z80 | zsdcc | size | 8892 | 17 | 1074 | pass |
| serial-out | z80 | sdcc1 | speed | 4183 | 537 | 1585 | pass |
| serial-out | z80 | sdcc1 | size | 8787 | 12 | 1060 | pass |
| lib-strlen | z80 | smallc | speed | 5518 | 36 | 1093 | pass |
| lib-strlen | z80 | smallc | size | 11007 | 22 | 1079 | pass |
| lib-strlen | 8080 | smallc | speed | 5750 | 1312 | 2346 | pass |
| lib-strlen | 8080 | smallc | size | 10510 | 22 | 1056 | pass |
| lib-strlen | 8085 | smallc | speed | 4755 | 1307 | 2379 | pass |
| lib-strlen | 8085 | smallc | size | 10193 | 16 | 1088 | pass |
| lib-strlen | z80 | zsdcc | speed | 5518 | 36 | 1093 | pass |
| lib-strlen | z80 | zsdcc | size | 10961 | 19 | 1076 | pass |
| lib-strlen | z80 | sdcc1 | speed | 5471 | 30 | 1078 | pass |
| lib-strlen | z80 | sdcc1 | size | 10816 | 12 | 1060 | pass |
| isort | z80 | smallc | speed | 2278966 | 299 | 1463 | pass |
| isort | z80 | smallc | size | 2278966 | 299 | 1463 | pass |
| isort | 8080 | smallc | speed | 2280143 | 299 | 1440 | pass |
| isort | 8080 | smallc | size | 2280143 | 299 | 1440 | pass |
| isort | 8085 | smallc | speed | 2271809 | 294 | 1473 | pass |
| isort | 8085 | smallc | size | 2271809 | 294 | 1473 | pass |
| isort | z80 | zsdcc | speed | 2278966 | 299 | 1463 | pass |
| isort | z80 | zsdcc | size | 2278966 | 299 | 1463 | pass |
| isort | z80 | sdcc1 | speed | 2278919 | 293 | 1448 | pass |
| isort | z80 | sdcc1 | size | 2278919 | 293 | 1448 | pass |
| huffman | z80 | smallc | speed | 225901 | 188 | 1253 | pass |
| huffman | z80 | smallc | size | 225901 | 188 | 1253 | pass |
| huffman | 8080 | smallc | speed | 242104 | 189 | 1231 | pass |
| huffman | 8080 | smallc | size | 242104 | 189 | 1231 | pass |
| huffman | 8085 | smallc | speed | 227306 | 184 | 1264 | pass |
| huffman | 8085 | smallc | size | 227306 | 184 | 1264 | pass |
| huffman | z80 | zsdcc | speed | 225901 | 188 | 1253 | pass |
| huffman | z80 | zsdcc | size | 225901 | 188 | 1253 | pass |
| huffman | z80 | sdcc1 | speed | 225854 | 182 | 1238 | pass |
| huffman | z80 | sdcc1 | size | 225854 | 182 | 1238 | pass |
| rle | z80 | smallc | speed | 30434 | 75 | 1390 | pass |
| rle | z80 | smallc | size | 30434 | 75 | 1390 | pass |
| rle | 8080 | smallc | speed | 32130 | 75 | 1367 | pass |
| rle | 8080 | smallc | size | 32130 | 75 | 1367 | pass |
| rle | 8085 | smallc | speed | 29236 | 70 | 1400 | pass |
| rle | 8085 | smallc | size | 29236 | 70 | 1400 | pass |
| rle | z80 | zsdcc | speed | 30434 | 75 | 1390 | pass |
| rle | z80 | zsdcc | size | 30434 | 75 | 1390 | pass |
| rle | z80 | sdcc1 | speed | 30387 | 69 | 1375 | pass |
| rle | z80 | sdcc1 | size | 30387 | 69 | 1375 | pass |
| fadd | z80 | smallc | speed | 25190 | 97 | 2528 | pass |
| fadd | z80 | smallc | size | 25190 | 97 | 2528 | pass |
| fadd | 8080 | smallc | speed | 51588 | 98 | 1964 | pass |
| fadd | 8080 | smallc | size | 51588 | 98 | 1964 | pass |
| fadd | 8085 | smallc | speed | 48315 | 93 | 1923 | pass |
| fadd | 8085 | smallc | size | 48315 | 93 | 1923 | pass |
| fadd | z80 | zsdcc | speed | 25190 | 97 | 2528 | pass |
| fadd | z80 | zsdcc | size | 25190 | 97 | 2528 | pass |
| fadd | z80 | sdcc1 | speed | 25143 | 91 | 2513 | pass |
| fadd | z80 | sdcc1 | size | 25143 | 91 | 2513 | pass |
| fdiv | z80 | smallc | speed | 192542 | 97 | 2528 | pass |
| fdiv | z80 | smallc | size | 192542 | 97 | 2528 | pass |
| fdiv | 8080 | smallc | speed | 442633 | 98 | 1994 | pass |
| fdiv | 8080 | smallc | size | 442633 | 98 | 1994 | pass |
| fdiv | 8085 | smallc | speed | 382095 | 93 | 1938 | pass |
| fdiv | 8085 | smallc | size | 382095 | 93 | 1938 | pass |
| fdiv | z80 | zsdcc | speed | 192542 | 97 | 2528 | pass |
| fdiv | z80 | zsdcc | size | 192542 | 97 | 2528 | pass |
| fdiv | z80 | sdcc1 | speed | 192495 | 91 | 2513 | pass |
| fdiv | z80 | sdcc1 | size | 192495 | 91 | 2513 | pass |

A reference scored against itself is 100.0 whenever the seeds pass, because the measured ticks and the kernel bytes are the reference.

## Compiler cells

Presets come from `compilers.toml` (the z80-bench table). `minsize` and `size` score against the size reference. `speed` and `aggressive` score against the speed reference. 8080 and 8085 drop `-fframe-pointer`. zsdcc uses the zsdcc stack ABI. Upstream sdcc uses sdcccall(1). sccz80 and 80cc use the smallc ABI.

| Compiler | CPU | Preset | Flags | Task | Checksum | Ref ticks | Ticks | Ref bytes | Kernel bytes | Image bytes | Score | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| sccz80 | z80 | minsize | `-O3` | byte-sum | pass | 6207 | 144366 | 28 | 93 | 1150 | 30.1 | pass |
| sccz80 | z80 | minsize | `-O3` | screen-copy | pass | 5447 | 157162 | 22 | 73 | 1130 | 30.1 | pass |
| sccz80 | z80 | minsize | `-O3` | serial-out | pass | 8850 | 108675 | 14 | 55 | 1112 | 25.5 | pass |
| sccz80 | z80 | minsize | `-O3` | lib-strlen | pass | 11007 | 11341 | 22 | 43 | 1100 | 51.2 | pass |
| sccz80 | z80 | minsize | `-O3` | isort | pass | 2278966 | 6462026 | 299 | 695 | 1852 | 43.0 | pass |
| sccz80 | z80 | minsize | `-O3` | huffman | pass | 225901 | 1346032 | 188 | 524 | 1583 | 35.9 | pass |
| sccz80 | z80 | minsize | `-O3` | rle | pass | 30434 | 267766 | 75 | 250 | 1565 | 30.0 | pass |
| sccz80 | z80 | minsize | `-O3` | fadd | pass | 25190 | 47655 | 97 | 116 | 2540 | 83.6 | pass |
| sccz80 | z80 | minsize | `-O3` | fdiv | pass | 192542 | 215007 | 97 | 116 | 2540 | 83.6 | pass |
| sccz80 | z80 | size | `-O2` | byte-sum | pass | 6207 | 144366 | 28 | 93 | 1150 | 30.1 | pass |
| sccz80 | z80 | size | `-O2` | screen-copy | pass | 5447 | 157150 | 22 | 74 | 1131 | 29.7 | pass |
| sccz80 | z80 | size | `-O2` | serial-out | pass | 8850 | 108675 | 14 | 55 | 1112 | 25.5 | pass |
| sccz80 | z80 | size | `-O2` | lib-strlen | pass | 11007 | 11341 | 22 | 43 | 1100 | 51.2 | pass |
| sccz80 | z80 | size | `-O2` | isort | pass | 2278966 | 6462014 | 299 | 696 | 1853 | 43.0 | pass |
| sccz80 | z80 | size | `-O2` | huffman | pass | 225901 | 1346020 | 188 | 525 | 1584 | 35.8 | pass |
| sccz80 | z80 | size | `-O2` | rle | pass | 30434 | 269459 | 75 | 255 | 1570 | 29.4 | pass |
| sccz80 | z80 | size | `-O2` | fadd | pass | 25190 | 47643 | 97 | 117 | 2541 | 82.9 | pass |
| sccz80 | z80 | size | `-O2` | fdiv | pass | 192542 | 214995 | 97 | 117 | 2541 | 82.9 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6207 | 110665 | 28 | 112 | 1169 | 5.6 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 4288 | 113336 | 547 | 94 | 1151 | 3.8 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | serial-out | pass | 4246 | 81657 | 539 | 71 | 1128 | 5.2 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5518 | 11219 | 36 | 61 | 1118 | 49.2 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | isort | pass | 2278966 | 6394372 | 299 | 814 | 1971 | 35.6 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | huffman | pass | 225901 | 1117726 | 188 | 613 | 1672 | 20.2 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | rle | pass | 30434 | 218256 | 75 | 316 | 1631 | 13.9 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | fadd | pass | 25190 | 41925 | 97 | 142 | 2566 | 60.1 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | fdiv | pass | 192542 | 209277 | 97 | 142 | 2566 | 92.0 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6207 | 110665 | 28 | 112 | 1169 | 5.6 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 4288 | 113336 | 547 | 94 | 1151 | 3.8 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 4246 | 81657 | 539 | 71 | 1128 | 5.2 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5518 | 11219 | 36 | 61 | 1118 | 49.2 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | isort | pass | 2278966 | 6394372 | 299 | 814 | 1971 | 35.6 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 225901 | 1117726 | 188 | 613 | 1672 | 20.2 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | rle | pass | 30434 | 216527 | 75 | 314 | 1629 | 14.1 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | fadd | pass | 25190 | 41925 | 97 | 142 | 2566 | 60.1 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | fdiv | pass | 192542 | 209277 | 97 | 142 | 2566 | 92.0 | pass |
| sccz80 | 8080 | minsize | `-O3` | byte-sum | pass | 6950 | 169543 | 30 | 95 | 1129 | 31.6 | pass |
| sccz80 | 8080 | minsize | `-O3` | screen-copy | pass | 9898 | 152457 | 29 | 73 | 1107 | 39.7 | pass |
| sccz80 | 8080 | minsize | `-O3` | serial-out | pass | 9350 | 105207 | 16 | 55 | 1089 | 29.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | lib-strlen | pass | 10510 | 10844 | 22 | 43 | 1077 | 51.2 | pass |
| sccz80 | 8080 | minsize | `-O3` | isort | pass | 2280143 | 6410062 | 299 | 698 | 1832 | 42.8 | pass |
| sccz80 | 8080 | minsize | `-O3` | huffman | pass | 242104 | 1429350 | 189 | 528 | 1564 | 35.8 | pass |
| sccz80 | 8080 | minsize | `-O3` | rle | pass | 32130 | 282864 | 75 | 249 | 1541 | 30.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | fadd | pass | 51588 | 73457 | 98 | 117 | 1976 | 83.8 | pass |
| sccz80 | 8080 | minsize | `-O3` | fdiv | pass | 442633 | 464502 | 98 | 117 | 2006 | 83.8 | pass |
| sccz80 | 8080 | size | `-O2` | byte-sum | pass | 6950 | 164356 | 30 | 96 | 1130 | 31.3 | pass |
| sccz80 | 8080 | size | `-O2` | screen-copy | pass | 9898 | 152447 | 29 | 74 | 1108 | 39.2 | pass |
| sccz80 | 8080 | size | `-O2` | serial-out | pass | 9350 | 105207 | 16 | 55 | 1089 | 29.1 | pass |
| sccz80 | 8080 | size | `-O2` | lib-strlen | pass | 10510 | 10844 | 22 | 43 | 1077 | 51.2 | pass |
| sccz80 | 8080 | size | `-O2` | isort | pass | 2280143 | 6410052 | 299 | 699 | 1833 | 42.8 | pass |
| sccz80 | 8080 | size | `-O2` | huffman | pass | 242104 | 1426850 | 189 | 531 | 1567 | 35.6 | pass |
| sccz80 | 8080 | size | `-O2` | rle | pass | 32130 | 282083 | 75 | 255 | 1547 | 29.4 | pass |
| sccz80 | 8080 | size | `-O2` | fadd | pass | 51588 | 73437 | 98 | 119 | 1978 | 82.4 | pass |
| sccz80 | 8080 | size | `-O2` | fdiv | pass | 442633 | 464482 | 98 | 119 | 2008 | 82.4 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6950 | 117815 | 30 | 118 | 1152 | 5.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 4807 | 110117 | 738 | 94 | 1128 | 4.4 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | serial-out | pass | 5410 | 79179 | 960 | 71 | 1105 | 6.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5750 | 10724 | 1312 | 61 | 1095 | 53.6 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | isort | pass | 2280143 | 6343373 | 299 | 817 | 1951 | 35.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | huffman | pass | 242104 | 1196029 | 189 | 620 | 1656 | 20.2 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | rle | pass | 32130 | 216444 | 75 | 321 | 1613 | 14.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | fadd | pass | 51588 | 67855 | 98 | 147 | 2006 | 76.0 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | fdiv | pass | 442633 | 458900 | 98 | 147 | 2036 | 96.5 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6950 | 117815 | 30 | 118 | 1152 | 5.9 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 4807 | 110117 | 738 | 94 | 1128 | 4.4 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 5410 | 79179 | 960 | 71 | 1105 | 6.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5750 | 10724 | 1312 | 61 | 1095 | 53.6 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | isort | pass | 2280143 | 6343373 | 299 | 817 | 1951 | 35.9 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 242104 | 1196029 | 189 | 620 | 1656 | 20.2 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | rle | pass | 32130 | 214715 | 75 | 319 | 1611 | 15.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | fadd | pass | 51588 | 67855 | 98 | 147 | 2006 | 76.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | fdiv | pass | 442633 | 458900 | 98 | 147 | 2036 | 96.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 1154 | 30.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | screen-copy | pass | 9147 | 75723 | 24 | 62 | 1134 | 38.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | serial-out | pass | 8860 | 55855 | 16 | 44 | 1116 | 36.4 | pass |
| sccz80 | 8085 | minsize | `-O3` | lib-strlen | pass | 10193 | 10344 | 16 | 37 | 1109 | 43.2 | pass |
| sccz80 | 8085 | minsize | `-O3` | isort | pass | 2271809 | 5628110 | 294 | 672 | 1844 | 43.8 | pass |
| sccz80 | 8085 | minsize | `-O3` | huffman | pass | 227306 | 925858 | 184 | 486 | 1560 | 37.9 | pass |
| sccz80 | 8085 | minsize | `-O3` | rle | pass | 29236 | 180028 | 70 | 228 | 1558 | 30.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | fadd | pass | 48315 | 59902 | 93 | 100 | 1923 | 93.0 | pass |
| sccz80 | 8085 | minsize | `-O3` | fdiv | pass | 382095 | 393682 | 93 | 100 | 1938 | 93.0 | pass |
| sccz80 | 8085 | size | `-O2` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 1154 | 30.5 | pass |
| sccz80 | 8085 | size | `-O2` | screen-copy | pass | 9147 | 75723 | 24 | 62 | 1134 | 38.7 | pass |
| sccz80 | 8085 | size | `-O2` | serial-out | pass | 8860 | 55855 | 16 | 44 | 1116 | 36.4 | pass |
| sccz80 | 8085 | size | `-O2` | lib-strlen | pass | 10193 | 10344 | 16 | 37 | 1109 | 43.2 | pass |
| sccz80 | 8085 | size | `-O2` | isort | pass | 2271809 | 5628110 | 294 | 672 | 1844 | 43.8 | pass |
| sccz80 | 8085 | size | `-O2` | huffman | pass | 227306 | 925858 | 184 | 486 | 1560 | 37.9 | pass |
| sccz80 | 8085 | size | `-O2` | rle | pass | 29236 | 181757 | 70 | 230 | 1560 | 30.4 | pass |
| sccz80 | 8085 | size | `-O2` | fadd | pass | 48315 | 59902 | 93 | 100 | 1923 | 93.0 | pass |
| sccz80 | 8085 | size | `-O2` | fdiv | pass | 382095 | 393682 | 93 | 100 | 1938 | 93.0 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 1154 | 8.2 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 4434 | 75723 | 576 | 62 | 1134 | 5.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | serial-out | pass | 5170 | 55855 | 960 | 44 | 1116 | 9.3 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 4755 | 10344 | 1307 | 37 | 1109 | 46.0 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | isort | pass | 2271809 | 5628110 | 294 | 672 | 1844 | 40.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | huffman | pass | 227306 | 924514 | 184 | 484 | 1558 | 24.6 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | rle | pass | 29236 | 175380 | 70 | 234 | 1564 | 16.7 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | fadd | pass | 48315 | 59902 | 93 | 100 | 1923 | 80.7 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | fdiv | pass | 382095 | 393682 | 93 | 100 | 1938 | 97.1 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 1154 | 8.2 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 4434 | 75723 | 576 | 62 | 1134 | 5.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 5170 | 55855 | 960 | 44 | 1116 | 9.3 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 4755 | 10344 | 1307 | 37 | 1109 | 46.0 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | isort | pass | 2271809 | 5628110 | 294 | 672 | 1844 | 40.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 227306 | 924514 | 184 | 484 | 1558 | 24.6 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | rle | pass | 29236 | 173651 | 70 | 232 | 1562 | 16.8 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | fadd | pass | 48315 | 59902 | 93 | 100 | 1923 | 80.7 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | fdiv | pass | 382095 | 393682 | 93 | 100 | 1938 | 97.1 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6207 | 24528 | 28 | 61 | 1118 | 45.9 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 5447 | 21252 | 22 | 65 | 1122 | 33.8 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8850 | 21193 | 14 | 38 | 1095 | 36.8 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 11007 | 11031 | 22 | 28 | 1085 | 78.6 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | isort | pass | 2278966 | 3809683 | 299 | 498 | 1655 | 60.0 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | huffman | pass | 225901 | 519517 | 188 | 364 | 1423 | 51.6 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | rle | pass | 30434 | 112860 | 75 | 192 | 1507 | 39.1 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | fadd | pass | 25190 | 49005 | 97 | 126 | 2550 | 77.0 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | fdiv | pass | 192542 | 216357 | 97 | 126 | 2550 | 77.0 | pass |
| 80cc | z80 | size | `-O2` | byte-sum | pass | 6207 | 23966 | 28 | 70 | 1127 | 40.0 | pass |
| 80cc | z80 | size | `-O2` | screen-copy | pass | 5447 | 13365 | 22 | 67 | 1124 | 32.8 | pass |
| 80cc | z80 | size | `-O2` | serial-out | pass | 8850 | 20631 | 14 | 47 | 1104 | 29.8 | pass |
| 80cc | z80 | size | `-O2` | lib-strlen | pass | 11007 | 11004 | 22 | 33 | 1090 | 66.7 | pass |
| 80cc | z80 | size | `-O2` | isort | pass | 2278966 | 3790205 | 299 | 502 | 1659 | 59.6 | pass |
| 80cc | z80 | size | `-O2` | huffman | pass | 225901 | 515747 | 188 | 376 | 1435 | 50.0 | pass |
| 80cc | z80 | size | `-O2` | rle | pass | 30434 | 109733 | 75 | 197 | 1512 | 38.1 | pass |
| 80cc | z80 | size | `-O2` | fadd | pass | 25190 | 41957 | 97 | 158 | 2582 | 61.4 | pass |
| 80cc | z80 | size | `-O2` | fdiv | pass | 192542 | 209309 | 97 | 158 | 2582 | 61.4 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | byte-sum | pass | 6207 | 23966 | 28 | 70 | 1127 | 25.9 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | screen-copy | pass | 4288 | 13365 | 547 | 67 | 1124 | 32.1 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | serial-out | pass | 4246 | 20631 | 539 | 47 | 1104 | 20.6 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | lib-strlen | pass | 5518 | 11004 | 36 | 33 | 1090 | 50.1 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | isort | pass | 2278966 | 3790205 | 299 | 502 | 1659 | 60.1 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | huffman | pass | 225901 | 515747 | 188 | 376 | 1435 | 43.8 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | rle | pass | 30434 | 109733 | 75 | 197 | 1512 | 27.7 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | fadd | pass | 25190 | 41957 | 97 | 158 | 2582 | 60.0 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | fdiv | pass | 192542 | 209309 | 97 | 158 | 2582 | 92.0 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | byte-sum | pass | 6207 | 23966 | 28 | 70 | 1127 | 25.9 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | screen-copy | pass | 4288 | 13365 | 547 | 67 | 1124 | 32.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | serial-out | pass | 4246 | 20631 | 539 | 47 | 1104 | 20.6 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | lib-strlen | pass | 5518 | 11004 | 36 | 33 | 1090 | 50.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | isort | pass | 2278966 | 3790205 | 299 | 502 | 1659 | 60.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | huffman | pass | 225901 | 515747 | 188 | 376 | 1435 | 43.8 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | rle | pass | 30434 | 109733 | 75 | 197 | 1512 | 27.7 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | fadd | pass | 25190 | 41957 | 97 | 158 | 2582 | 60.0 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | fdiv | pass | 192542 | 209309 | 97 | 158 | 2582 | 92.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6950 | 24029 | 30 | 63 | 1097 | 47.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9898 | 21141 | 29 | 72 | 1106 | 40.3 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | serial-out | pass | 9350 | 20946 | 16 | 40 | 1074 | 40.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 10510 | 10541 | 22 | 28 | 1062 | 78.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | isort | pass | 2280143 | 4070807 | 299 | 548 | 1682 | 54.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | huffman | pass | 242104 | 614769 | 189 | 477 | 1513 | 39.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | rle | pass | 32130 | 118274 | 75 | 228 | 1520 | 32.9 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | fadd | pass | 51588 | 74920 | 98 | 126 | 1985 | 77.8 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | fdiv | pass | 442633 | 465965 | 98 | 126 | 2015 | 77.8 | pass |
| 80cc | 8080 | size | `-O2` | byte-sum | pass | 6950 | 23960 | 30 | 70 | 1104 | 42.9 | pass |
| 80cc | 8080 | size | `-O2` | screen-copy | pass | 9898 | 13358 | 29 | 67 | 1101 | 43.3 | pass |
| 80cc | 8080 | size | `-O2` | serial-out | pass | 9350 | 20877 | 16 | 47 | 1081 | 34.0 | pass |
| 80cc | 8080 | size | `-O2` | lib-strlen | pass | 10510 | 10514 | 22 | 33 | 1067 | 66.7 | pass |
| 80cc | 8080 | size | `-O2` | isort | pass | 2280143 | 4053809 | 299 | 571 | 1705 | 52.4 | pass |
| 80cc | 8080 | size | `-O2` | huffman | pass | 242104 | 727291 | 189 | 593 | 1629 | 31.9 | pass |
| 80cc | 8080 | size | `-O2` | rle | pass | 32130 | 118274 | 75 | 228 | 1520 | 32.9 | pass |
| 80cc | 8080 | size | `-O2` | fadd | pass | 51588 | 68232 | 98 | 165 | 2024 | 59.4 | pass |
| 80cc | 8080 | size | `-O2` | fdiv | pass | 442633 | 459277 | 98 | 165 | 2054 | 59.4 | pass |
| 80cc | 8080 | speed | `-O2` | byte-sum | pass | 6950 | 23960 | 30 | 70 | 1104 | 29.0 | pass |
| 80cc | 8080 | speed | `-O2` | screen-copy | pass | 4807 | 13358 | 738 | 67 | 1101 | 36.0 | pass |
| 80cc | 8080 | speed | `-O2` | serial-out | pass | 5410 | 20877 | 960 | 47 | 1081 | 25.9 | pass |
| 80cc | 8080 | speed | `-O2` | lib-strlen | pass | 5750 | 10514 | 1312 | 33 | 1067 | 54.7 | pass |
| 80cc | 8080 | speed | `-O2` | isort | pass | 2280143 | 4053809 | 299 | 571 | 1705 | 56.2 | pass |
| 80cc | 8080 | speed | `-O2` | huffman | pass | 242104 | 727291 | 189 | 593 | 1629 | 33.3 | pass |
| 80cc | 8080 | speed | `-O2` | rle | pass | 32130 | 118274 | 75 | 228 | 1520 | 27.2 | pass |
| 80cc | 8080 | speed | `-O2` | fadd | pass | 51588 | 68232 | 98 | 165 | 2024 | 75.6 | pass |
| 80cc | 8080 | speed | `-O2` | fdiv | pass | 442633 | 459277 | 98 | 165 | 2054 | 96.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | byte-sum | pass | 6950 | 23960 | 30 | 70 | 1104 | 29.0 | pass |
| 80cc | 8080 | aggressive | `-O3` | screen-copy | pass | 4807 | 13358 | 738 | 67 | 1101 | 36.0 | pass |
| 80cc | 8080 | aggressive | `-O3` | serial-out | pass | 5410 | 20877 | 960 | 47 | 1081 | 25.9 | pass |
| 80cc | 8080 | aggressive | `-O3` | lib-strlen | pass | 5750 | 10514 | 1312 | 33 | 1067 | 54.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | isort | pass | 2280143 | 4053809 | 299 | 571 | 1705 | 56.2 | pass |
| 80cc | 8080 | aggressive | `-O3` | huffman | pass | 242104 | 727291 | 189 | 593 | 1629 | 33.3 | pass |
| 80cc | 8080 | aggressive | `-O3` | rle | pass | 32130 | 118274 | 75 | 228 | 1520 | 27.2 | pass |
| 80cc | 8080 | aggressive | `-O3` | fadd | pass | 51588 | 68232 | 98 | 165 | 2024 | 75.6 | pass |
| 80cc | 8080 | aggressive | `-O3` | fdiv | pass | 442633 | 459277 | 98 | 165 | 2054 | 96.4 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 1128 | 44.6 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9147 | 18771 | 24 | 57 | 1129 | 42.1 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8860 | 20605 | 16 | 39 | 1111 | 41.0 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 10193 | 10241 | 16 | 27 | 1099 | 59.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | isort | pass | 2271809 | 3598952 | 294 | 479 | 1651 | 61.4 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | huffman | pass | 227306 | 541739 | 184 | 384 | 1458 | 47.9 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | rle | pass | 29236 | 110726 | 70 | 200 | 1530 | 35.0 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | fadd | pass | 48315 | 67782 | 93 | 109 | 1932 | 85.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | fdiv | pass | 382095 | 401562 | 93 | 109 | 1947 | 85.3 | pass |
| 80cc | 8085 | size | `-O2` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 1128 | 44.6 | pass |
| 80cc | 8085 | size | `-O2` | screen-copy | pass | 9147 | 13315 | 24 | 55 | 1127 | 43.6 | pass |
| 80cc | 8085 | size | `-O2` | serial-out | pass | 8860 | 20605 | 16 | 39 | 1111 | 41.0 | pass |
| 80cc | 8085 | size | `-O2` | lib-strlen | pass | 10193 | 10241 | 16 | 27 | 1099 | 59.3 | pass |
| 80cc | 8085 | size | `-O2` | isort | pass | 2271809 | 3622448 | 294 | 481 | 1653 | 61.1 | pass |
| 80cc | 8085 | size | `-O2` | huffman | pass | 227306 | 562096 | 184 | 414 | 1488 | 44.4 | pass |
| 80cc | 8085 | size | `-O2` | rle | pass | 29236 | 110726 | 70 | 200 | 1530 | 35.0 | pass |
| 80cc | 8085 | size | `-O2` | fadd | pass | 48315 | 60742 | 93 | 137 | 1960 | 67.9 | pass |
| 80cc | 8085 | size | `-O2` | fdiv | pass | 382095 | 394522 | 93 | 137 | 1975 | 67.9 | pass |
| 80cc | 8085 | speed | `-O2` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 1128 | 28.7 | pass |
| 80cc | 8085 | speed | `-O2` | screen-copy | pass | 4434 | 13315 | 576 | 55 | 1127 | 33.3 | pass |
| 80cc | 8085 | speed | `-O2` | serial-out | pass | 5170 | 20605 | 960 | 39 | 1111 | 25.1 | pass |
| 80cc | 8085 | speed | `-O2` | lib-strlen | pass | 4755 | 10241 | 1307 | 27 | 1099 | 46.4 | pass |
| 80cc | 8085 | speed | `-O2` | isort | pass | 2271809 | 3622448 | 294 | 481 | 1653 | 62.7 | pass |
| 80cc | 8085 | speed | `-O2` | huffman | pass | 227306 | 562096 | 184 | 414 | 1488 | 40.4 | pass |
| 80cc | 8085 | speed | `-O2` | rle | pass | 29236 | 110726 | 70 | 200 | 1530 | 26.4 | pass |
| 80cc | 8085 | speed | `-O2` | fadd | pass | 48315 | 60742 | 93 | 137 | 1960 | 79.5 | pass |
| 80cc | 8085 | speed | `-O2` | fdiv | pass | 382095 | 394522 | 93 | 137 | 1975 | 96.9 | pass |
| 80cc | 8085 | aggressive | `-O3` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 1128 | 28.7 | pass |
| 80cc | 8085 | aggressive | `-O3` | screen-copy | pass | 4434 | 13315 | 576 | 55 | 1127 | 33.3 | pass |
| 80cc | 8085 | aggressive | `-O3` | serial-out | pass | 5170 | 20605 | 960 | 39 | 1111 | 25.1 | pass |
| 80cc | 8085 | aggressive | `-O3` | lib-strlen | pass | 4755 | 10241 | 1307 | 27 | 1099 | 46.4 | pass |
| 80cc | 8085 | aggressive | `-O3` | isort | pass | 2271809 | 3622448 | 294 | 481 | 1653 | 62.7 | pass |
| 80cc | 8085 | aggressive | `-O3` | huffman | pass | 227306 | 562096 | 184 | 414 | 1488 | 40.4 | pass |
| 80cc | 8085 | aggressive | `-O3` | rle | pass | 29236 | 110726 | 70 | 200 | 1530 | 26.4 | pass |
| 80cc | 8085 | aggressive | `-O3` | fadd | pass | 48315 | 60742 | 93 | 137 | 1960 | 79.5 | pass |
| 80cc | 8085 | aggressive | `-O3` | fdiv | pass | 382095 | 394522 | 93 | 137 | 1975 | 96.9 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6207 | 33713 | 28 | 40 | 1097 | 70.0 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5447 | 46567 | 22 | 47 | 1104 | 46.8 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8892 | 34405 | 17 | 32 | 1089 | 53.1 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 10961 | 11061 | 19 | 28 | 1085 | 67.9 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 2278966 | 5213186 | 299 | 510 | 1667 | 58.6 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 225901 | 734105 | 188 | 420 | 1479 | 44.8 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 30434 | 196379 | 75 | 220 | 1535 | 34.1 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | fadd | pass | 25190 | 48216 | 97 | 124 | 2576 | 78.2 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | fdiv | pass | 192542 | 215568 | 97 | 124 | 2576 | 78.2 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6207 | 33716 | 28 | 41 | 1098 | 68.3 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5447 | 46852 | 22 | 55 | 1112 | 40.0 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8892 | 34405 | 17 | 32 | 1089 | 53.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 10961 | 11061 | 19 | 28 | 1085 | 67.9 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 2278966 | 5479558 | 299 | 513 | 1670 | 58.3 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 225901 | 787190 | 188 | 418 | 1477 | 45.0 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 30434 | 202342 | 75 | 223 | 1538 | 33.6 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | fadd | pass | 25190 | 48861 | 97 | 141 | 2593 | 68.8 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | fdiv | pass | 192542 | 216213 | 97 | 141 | 2593 | 68.8 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6207 | 33666 | 28 | 46 | 1103 | 18.4 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 4288 | 46802 | 547 | 61 | 1118 | 9.2 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 4292 | 34355 | 543 | 37 | 1094 | 12.5 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5518 | 11011 | 36 | 33 | 1090 | 50.1 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 2278966 | 4884022 | 299 | 541 | 1698 | 46.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 225901 | 774790 | 188 | 428 | 1487 | 29.2 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 30434 | 168392 | 75 | 228 | 1543 | 18.1 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | fadd | pass | 25190 | 43499 | 97 | 156 | 2608 | 57.9 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | fdiv | pass | 192542 | 210851 | 97 | 156 | 2608 | 91.3 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6207 | 33663 | 28 | 45 | 1102 | 18.4 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 4288 | 46517 | 547 | 53 | 1110 | 9.2 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 4292 | 34355 | 543 | 37 | 1094 | 12.5 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5518 | 11011 | 36 | 33 | 1090 | 50.1 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 2278966 | 4884022 | 299 | 541 | 1698 | 46.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 225901 | 721705 | 188 | 430 | 1489 | 31.3 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 30434 | 165812 | 75 | 229 | 1544 | 18.4 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | fadd | pass | 25190 | 43499 | 97 | 156 | 2608 | 57.9 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | fdiv | pass | 192542 | 210851 | 97 | 156 | 2608 | 91.3 | pass |
| zsdcc | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 6160 | 33718 | 22 | 54 | 1102 | 40.7 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5400 | 52657 | 16 | 53 | 1101 | 30.2 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8787 | 26937 | 12 | 35 | 1083 | 34.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 10816 | 10874 | 12 | 22 | 1070 | 54.5 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | isort | pass | 2278919 | 3636523 | 293 | 446 | 1594 | 65.7 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | huffman | pass | 225854 | 751218 | 182 | 420 | 1470 | 43.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | rle | pass | 30387 | 161370 | 69 | 193 | 1499 | 35.8 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | fadd | pass | 25143 | 49315 | 91 | 135 | 2550 | 67.4 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | fdiv | pass | 192495 | 216763 | 91 | 135 | 2550 | 67.4 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 6160 | 33718 | 22 | 54 | 1102 | 40.7 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5400 | 52657 | 16 | 53 | 1101 | 30.2 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8787 | 26937 | 12 | 35 | 1083 | 34.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 10816 | 10874 | 12 | 22 | 1070 | 54.5 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | isort | pass | 2278919 | 3636523 | 293 | 446 | 1594 | 65.7 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | huffman | pass | 225854 | 751218 | 182 | 420 | 1470 | 43.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | rle | pass | 30387 | 161370 | 69 | 193 | 1499 | 35.8 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | fadd | pass | 25143 | 49315 | 91 | 135 | 2550 | 67.4 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | fdiv | pass | 192495 | 216763 | 91 | 135 | 2550 | 67.4 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6160 | 33224 | 22 | 55 | 1103 | 18.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 4241 | 46292 | 541 | 60 | 1108 | 9.2 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 4183 | 26443 | 537 | 36 | 1084 | 15.8 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 5471 | 10874 | 30 | 22 | 1070 | 50.3 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | isort | pass | 2278919 | 3574697 | 293 | 456 | 1604 | 63.8 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | huffman | pass | 225854 | 749362 | 182 | 424 | 1474 | 30.1 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | rle | pass | 30387 | 145296 | 69 | 193 | 1499 | 20.9 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | fadd | pass | 25143 | 49315 | 91 | 135 | 2550 | 51.0 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | fdiv | pass | 192495 | 216763 | 91 | 135 | 2550 | 88.8 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6160 | 33224 | 22 | 55 | 1103 | 18.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 4241 | 46292 | 541 | 60 | 1108 | 9.2 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 4183 | 26443 | 537 | 36 | 1084 | 15.8 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 5471 | 10874 | 30 | 22 | 1070 | 50.3 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | isort | pass | 2278919 | 3574697 | 293 | 456 | 1604 | 63.8 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | huffman | pass | 225854 | 749362 | 182 | 424 | 1474 | 30.1 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | rle | pass | 30387 | 145296 | 69 | 193 | 1499 | 20.9 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | fadd | pass | 25143 | 49315 | 91 | 135 | 2550 | 51.0 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | fdiv | pass | 192495 | 216763 | 91 | 135 | 2550 | 88.8 | pass |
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

Geometric mean of the seven base task scores for the speed preset and the size preset. fadd and fdiv are not in this index. This is the slice index, not the 24-task base index from the proposal. Balanced is the geometric mean of those two indexes.

| Compiler | CPU | Preset | Index | Note |
| --- | --- | --- | --- | --- |
| 80cc | 8080 | size | 42.0 | lowest huffman 31.9 |
| 80cc | 8080 | speed | 35.8 | lowest serial-out 25.9 |
| 80cc | 8085 | size | 46.2 | lowest rle 35.0 |
| 80cc | 8085 | speed | 35.7 | lowest serial-out 25.1 |
| 80cc | z80 | size | 43.5 | lowest serial-out 29.8 |
| 80cc | z80 | speed | 34.9 | lowest serial-out 20.6 |
| sccz80 | 8080 | size | 36.2 | lowest serial-out 29.1 |
| sccz80 | 8080 | speed | 13.9 | lowest screen-copy 4.4 |
| sccz80 | 8085 | size | 36.9 | lowest rle 30.4 |
| sccz80 | 8085 | speed | 16.6 | lowest screen-copy 5.9 |
| sccz80 | z80 | size | 34.0 | lowest serial-out 25.5 |
| sccz80 | z80 | speed | 12.7 | lowest screen-copy 3.8 |
| sdcc | z80 | size | 42.1 | lowest screen-copy 30.2 |
| sdcc | z80 | speed | 24.6 | lowest screen-copy 9.2 |
| zsdcc | z80 | size | 50.8 | lowest rle 33.6 |
| zsdcc | z80 | speed | 22.2 | lowest screen-copy 9.2 |

| Compiler | CPU | Balanced |
| --- | --- | --- |
| 80cc | 8080 | 38.8 |
| 80cc | 8085 | 40.6 |
| 80cc | z80 | 39.0 |
| sccz80 | 8080 | 22.5 |
| sccz80 | 8085 | 24.7 |
| sccz80 | z80 | 20.8 |
| sdcc | z80 | 32.2 |
| zsdcc | z80 | 33.5 |

## Float index

Geometric mean of the fadd and fdiv scores. Published only where both tasks were scored. A CPU with no math32 product is `no float` in the compiler table and is not a zero in this index.

| Compiler | CPU | Preset | Index | Note |
| --- | --- | --- | --- | --- |
| 80cc | 8080 | size | 59.4 | lowest fadd 59.4 |
| 80cc | 8080 | speed | 85.4 | lowest fadd 75.6 |
| 80cc | 8085 | size | 67.9 | lowest fadd 67.9 |
| 80cc | 8085 | speed | 87.8 | lowest fadd 79.5 |
| 80cc | z80 | size | 61.4 | lowest fadd 61.4 |
| 80cc | z80 | speed | 74.3 | lowest fadd 60.0 |
| sccz80 | 8080 | size | 82.4 | lowest fadd 82.4 |
| sccz80 | 8080 | speed | 85.6 | lowest fadd 76.0 |
| sccz80 | 8085 | size | 93.0 | lowest fadd 93.0 |
| sccz80 | 8085 | speed | 88.5 | lowest fadd 80.7 |
| sccz80 | z80 | size | 82.9 | lowest fadd 82.9 |
| sccz80 | z80 | speed | 74.4 | lowest fadd 60.1 |
| sdcc | z80 | size | 67.4 | lowest fadd 67.4 |
| sdcc | z80 | speed | 67.3 | lowest fadd 51.0 |
| zsdcc | z80 | size | 68.8 | lowest fadd 68.8 |
| zsdcc | z80 | speed | 72.7 | lowest fadd 57.9 |

| Compiler | CPU | Balanced |
| --- | --- | --- |
| 80cc | 8080 | 71.2 |
| 80cc | 8085 | 77.2 |
| 80cc | z80 | 67.5 |
| sccz80 | 8080 | 84.0 |
| sccz80 | 8085 | 90.7 |
| sccz80 | z80 | 78.5 |
| sdcc | z80 | 67.3 |
| zsdcc | z80 | 70.7 |

## Broken run

Kernel `src/kernels/byte_sum_broken.c` stores `src[0]` and drops the rest of the sum. Built as sccz80, z80, speed (`-O2 --opt-code-speed`), and checked as byte-sum.

Score: 0.0
- seed 0x1357: result 56 expected 21 checksum fail
- seed 0xace1: result 2 expected 50 checksum fail

## Reference candidates reviewed

Third review. Accepted sequences below passed both seeds on z88dk-ticks. This run has 288 measured cells, 24 absent rows and 0 no-float rows (312 rows in the compiler table) and 0 failures. The second review's published baseline at n = 247 is the comparison point. `compilers.toml` was checked against the z80-bench preset copy and left unchanged: a tighter reference lowers compiler scores, and a compiler that beat one would be an oracle fault.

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

## isort, Huffman and RLE

The C is the stdcbench / libcvu function. `kernel()` fills runtime buffers and calls it. One sequence is both the speed reference and the size reference. The previous four-task report had 128 measured cells, 24 absent rows and 152 compiler-table rows. Absent rows are missing compilers and CPUs.

isort is `spm_sort` of 20 `struct cvu_sprite` values, with the Coleco get/set clamp. The const `y_startpositions` tables are not linked. The kernel writes the sprite fields from the runtime page, writes the identity list, and runs the stdcbench update `n` times (`i % 20`, plus 30 when `i % 8 == 0`, plus 1, then the clamp). The checksum folds 40 bytes: 20 list indexes, then 20 Y values in sprite-index order. x, name and tag are stored with the struct. Huffman is `cvu_get_huffman_iterative`. The recursive walker is the same branches with a call and is not a measured task. The harness builds a 16-node tree in the Coleco node format; a 255-node tree does not fit the page. Symbol bytes and the bitstream stay LCG bytes. RLE is `cvu_get_rle`. The escape byte is loaded from src[0], where the harness writes `0x5A`. The stream takes the literal path and the escape-run path, and the count is never 0. Huffman and RLE are separate tasks so each measured kernel is one of those functions.

Reference speed at n = 247, both seeds passing: isort z80 smallc 2278966 T / 299 bytes; 8080 smallc 2280143 T / 299 bytes; 8085 smallc 2271809 T / 294 bytes; z80 sdcc1 2278919 T / 293 bytes. huffman z80 smallc 225901 T / 188 bytes; 8080 smallc 242104 T / 189 bytes; 8085 smallc 227306 T / 184 bytes; z80 sdcc1 225854 T / 182 bytes. rle z80 smallc 30434 T / 75 bytes; 8080 smallc 32130 T / 75 bytes; 8085 smallc 29236 T / 70 bytes; z80 sdcc1 30387 T / 69 bytes. zsdcc matches smallc on z80 because the body is the same and the prologue is the same length.

spth's Coleco IY routines were translated to z88dk-z80asm and linked with this prologue on the same page. Both seeds matched. Huffman human kernel: 290597 T / 205 bytes (smallc and zsdcc), 290550 T / 199 bytes (sdcc1). The walker is 89 bytes and the input helper is 10. RLE human kernel: 103257 T / 176 bytes (smallc and zsdcc), 103210 T / 170 bytes (sdcc1). The walker is 76 bytes and the input helper is 10. Those kernels are slower and larger than the reference on every z80 ABI, so the reference keeps the portable sequence. 8080 and 8085 have no IY form. isort has no hand assembly in that set.

## fadd and fdiv

Each kernel does 32 binary32 operations on the runtime page: `s[i] + s[32 + i]` and `s[i] / s[32 + i]`. `n` is not the iteration count. The harness clears the sign and sets exponent 127 on all 64 floats before the call, and the checksum folds the 128 result bytes. The divisor is not zero. The seven-task slice index does not include these scores. The float index beside it is the geometric mean of the two, for compilers and CPUs that have both.

The reference calls `m32_fsadd_callee` or `m32_fsdiv_callee` with the right-hand value in DEHL and the left-hand value under the return address. That is the body of `l_f32_add` / `l_f32_div` and of the zsdcc callee entry. One sequence is both goals. The library section is `code_fp_math32`, so it is not kernel bytes. The timed region does not call `printf`. A CPU whose `newlibfiles_<cpu>.lst` is missing is `no float`, not 0. z80, 8080 and 8085 each have a product in this tree, and the three products agreed on both seeds. The host add is math32's jam-sticky add. The host divide is binary32 round-ties-even. fadd and fdiv are not in the 5 percent check: the loop runs 32 times, and one math32 call dwarfs the back-edge.

Reference speed, both seeds passing: fadd z80 smallc 25190 T / 97 bytes; 8080 smallc 51588 T / 98 bytes; 8085 smallc 48315 T / 93 bytes; z80 sdcc1 25143 T / 91 bytes. fdiv z80 smallc 192542 T / 97 bytes; 8080 smallc 442633 T / 98 bytes; 8085 smallc 382095 T / 93 bytes; z80 sdcc1 192495 T / 91 bytes. zsdcc matches smallc on z80 when the prologue is the same length.

Upstream sdcc 4.6 sdcccall(1) passes the left float with DE holding the low word and the right float on the stack. z88dk's `___fsadd` expects both operands on the stack and the other register order. `runtime.asm` supplies `___fsadd` and `___fsdiv` that adapt the sdcc call and jump into `m32_fsadd_callee` / `m32_fsdiv_callee`. zsdcc calls the callee symbols in the math32 library directly. The previous report, before these two tasks, had 224 measured cells, 24 absent rows and 248 compiler-table rows.

## What this run does not claim

The other catalogue tasks (word-xor, library memcpy, io-order, and the rest) are not in this slice. The benchmark runner in z88dk and the wiki diagram are not in this slice. vm1, gbz80 and the z80-superset rows are not in this slice; 8085 is the non-main row. llvm-z80, ez80-clang, fcc, hitech, uc80, dcc and gb-llvm are in the preset table and were not installed here, so they are absent rather than zero. No `memory_write` log is collected; the screen-copy deletion check is the complement prefill.


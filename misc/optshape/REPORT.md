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
z88dk-z80asm -mz80 -b -m -s -Obuild -oimage.bin -I src/ref -DABI_SMALLC=1 -DABI_ZSDCC=0 -DABI_SDCC1=0 -D__CPU_Z80=1 -DOPT_SPEED=1 -DSWEEP=0 -DTASK_BYTE_SUM=1 -DTASK_SCREEN=0 -DTASK_SERIAL=0 -DTASK_STRLEN=0 -DTASK_ISORT=0 -DTASK_HUFFMAN=0 -DTASK_RLE=0 -DTASK_FADD=0 -DTASK_FDIV=0 src/harness.asm src/runtime.asm kernel.o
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

Reference revision: sha256 `d5069221e40e0c8e68ae79d2fb57c3c2e71b9e13e41a3989765e207404aebd70` of `src/ref`.
Worktree HEAD while this file was generated: `082d0447b3cca163b3d9735ec6e2429b860c21a1`.
When this report is committed together with those sources, that HEAD is the parent of the adding commit. The digest is the revision the table uses.
Published seed `0x1357` gives n = 247. Deletion seed `0xACE1` gives n = 225. Both are in 64..256.
Score is `100 * reference / measured`, rounded half up to one decimal. A checksum miss or a counter hit scores 0. A correct result better than the reference is an oracle fault and is not published as a score above 100.
Speed references are also run with `-DSWEEP=1`: 2048-byte buffers at offset 1 mod 256, seed `0x1357`, and n in 1, 2, 7, 64, 255, 256, 257, 512, 1024. A miss is a failure of this run. The short `inc l` size references are not swept. They set the speed budget and are scored on the page-aligned buffers only.

## Reference self-check

The reference program is patched and run on both seeds. Published ticks are seed `0x1357`. Kernel bytes are `__code_compiler_size`.

| Task | CPU | ABI | Goal | Ticks | Kernel bytes | Image bytes | Seeds |
| --- | --- | --- | --- | --- | --- | --- | --- |
| byte-sum | z80 | smallc | speed | 6747 | 63 | 1120 | pass |
| byte-sum | z80 | smallc | size | 6207 | 28 | 1085 | pass |
| byte-sum | 8080 | smallc | speed | 6998 | 69 | 1103 | pass |
| byte-sum | 8080 | smallc | size | 6950 | 30 | 1064 | pass |
| byte-sum | 8085 | smallc | speed | 6979 | 64 | 1136 | pass |
| byte-sum | 8085 | smallc | size | 6445 | 25 | 1097 | pass |
| byte-sum | z80 | zsdcc | speed | 6747 | 63 | 1120 | pass |
| byte-sum | z80 | zsdcc | size | 6207 | 28 | 1085 | pass |
| byte-sum | z80 | sdcc1 | speed | 6700 | 57 | 1105 | pass |
| byte-sum | z80 | sdcc1 | size | 6160 | 22 | 1070 | pass |
| screen-copy | z80 | smallc | speed | 5465 | 27 | 1084 | pass |
| screen-copy | z80 | smallc | size | 5465 | 27 | 1084 | pass |
| screen-copy | 8080 | smallc | speed | 6240 | 112 | 1151 | pass |
| screen-copy | 8080 | smallc | size | 9898 | 29 | 1063 | pass |
| screen-copy | 8085 | smallc | speed | 5929 | 96 | 1171 | pass |
| screen-copy | 8085 | smallc | size | 9147 | 24 | 1096 | pass |
| screen-copy | z80 | zsdcc | speed | 5465 | 27 | 1084 | pass |
| screen-copy | z80 | zsdcc | size | 5465 | 27 | 1084 | pass |
| screen-copy | z80 | sdcc1 | speed | 5418 | 21 | 1069 | pass |
| screen-copy | z80 | sdcc1 | size | 5418 | 21 | 1069 | pass |
| serial-out | z80 | smallc | speed | 4691 | 77 | 1135 | pass |
| serial-out | z80 | smallc | size | 8850 | 14 | 1071 | pass |
| serial-out | 8080 | smallc | speed | 8286 | 63 | 1099 | pass |
| serial-out | 8080 | smallc | size | 9350 | 16 | 1050 | pass |
| serial-out | 8085 | smallc | speed | 8036 | 63 | 1137 | pass |
| serial-out | 8085 | smallc | size | 8860 | 16 | 1088 | pass |
| serial-out | z80 | zsdcc | speed | 4572 | 103 | 1163 | pass |
| serial-out | z80 | zsdcc | size | 8935 | 27 | 1086 | pass |
| serial-out | z80 | sdcc1 | speed | 4628 | 75 | 1124 | pass |
| serial-out | z80 | sdcc1 | size | 8787 | 12 | 1060 | pass |
| lib-strlen | z80 | smallc | speed | 5518 | 36 | 1093 | pass |
| lib-strlen | z80 | smallc | size | 11007 | 22 | 1079 | pass |
| lib-strlen | 8080 | smallc | speed | 5990 | 85 | 1119 | pass |
| lib-strlen | 8080 | smallc | size | 10510 | 22 | 1056 | pass |
| lib-strlen | 8085 | smallc | speed | 5487 | 80 | 1152 | pass |
| lib-strlen | 8085 | smallc | size | 10193 | 16 | 1088 | pass |
| lib-strlen | z80 | zsdcc | speed | 5518 | 36 | 1093 | pass |
| lib-strlen | z80 | zsdcc | size | 10961 | 19 | 1076 | pass |
| lib-strlen | z80 | sdcc1 | speed | 5471 | 30 | 1078 | pass |
| lib-strlen | z80 | sdcc1 | size | 10816 | 12 | 1060 | pass |
| isort | z80 | smallc | speed | 1699002 | 333 | 1517 | pass |
| isort | z80 | smallc | size | 1845717 | 305 | 1469 | pass |
| isort | 8080 | smallc | speed | 1714849 | 336 | 1497 | pass |
| isort | 8080 | smallc | size | 1865723 | 308 | 1449 | pass |
| isort | 8085 | smallc | speed | 1682834 | 331 | 1530 | pass |
| isort | 8085 | smallc | size | 1829799 | 303 | 1482 | pass |
| isort | z80 | zsdcc | speed | 1699002 | 333 | 1517 | pass |
| isort | z80 | zsdcc | size | 1845717 | 305 | 1469 | pass |
| isort | z80 | sdcc1 | speed | 1698955 | 327 | 1502 | pass |
| isort | z80 | sdcc1 | size | 1845670 | 299 | 1454 | pass |
| huffman | z80 | smallc | speed | 207085 | 188 | 1322 | pass |
| huffman | z80 | smallc | size | 207085 | 188 | 1322 | pass |
| huffman | 8080 | smallc | speed | 221268 | 193 | 1578 | pass |
| huffman | 8080 | smallc | size | 221268 | 193 | 1578 | pass |
| huffman | 8085 | smallc | speed | 206912 | 188 | 1578 | pass |
| huffman | 8085 | smallc | size | 206912 | 188 | 1578 | pass |
| huffman | z80 | zsdcc | speed | 207085 | 188 | 1322 | pass |
| huffman | z80 | zsdcc | size | 207085 | 188 | 1322 | pass |
| huffman | z80 | sdcc1 | speed | 207038 | 182 | 1322 | pass |
| huffman | z80 | sdcc1 | size | 207038 | 182 | 1322 | pass |
| rle | z80 | smallc | speed | 31432 | 91 | 1407 | pass |
| rle | z80 | smallc | size | 31432 | 91 | 1407 | pass |
| rle | 8080 | smallc | speed | 32170 | 91 | 1384 | pass |
| rle | 8080 | smallc | size | 32170 | 91 | 1384 | pass |
| rle | 8085 | smallc | speed | 30972 | 86 | 1417 | pass |
| rle | 8085 | smallc | size | 30972 | 86 | 1417 | pass |
| rle | z80 | zsdcc | speed | 31432 | 91 | 1407 | pass |
| rle | z80 | zsdcc | size | 31432 | 91 | 1407 | pass |
| rle | z80 | sdcc1 | speed | 31385 | 85 | 1392 | pass |
| rle | z80 | sdcc1 | size | 31385 | 85 | 1392 | pass |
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
| sccz80 | z80 | minsize | `-O3` | screen-copy | pass | 5465 | 157162 | 27 | 73 | 1130 | 37.0 | pass |
| sccz80 | z80 | minsize | `-O3` | serial-out | pass | 8850 | 108675 | 14 | 55 | 1112 | 25.5 | pass |
| sccz80 | z80 | minsize | `-O3` | lib-strlen | pass | 11007 | 11341 | 22 | 43 | 1100 | 51.2 | pass |
| sccz80 | z80 | minsize | `-O3` | isort | pass | 1845717 | 6462026 | 305 | 695 | 1852 | 43.9 | pass |
| sccz80 | z80 | minsize | `-O3` | huffman | pass | 207085 | 1346032 | 188 | 524 | 1583 | 35.9 | pass |
| sccz80 | z80 | minsize | `-O3` | rle | pass | 31432 | 267766 | 91 | 250 | 1565 | 36.4 | pass |
| sccz80 | z80 | minsize | `-O3` | fadd | pass | 25190 | 47655 | 97 | 116 | 2540 | 83.6 | pass |
| sccz80 | z80 | minsize | `-O3` | fdiv | pass | 192542 | 215007 | 97 | 116 | 2540 | 83.6 | pass |
| sccz80 | z80 | size | `-O2` | byte-sum | pass | 6207 | 144366 | 28 | 93 | 1150 | 30.1 | pass |
| sccz80 | z80 | size | `-O2` | screen-copy | pass | 5465 | 157150 | 27 | 74 | 1131 | 36.5 | pass |
| sccz80 | z80 | size | `-O2` | serial-out | pass | 8850 | 108675 | 14 | 55 | 1112 | 25.5 | pass |
| sccz80 | z80 | size | `-O2` | lib-strlen | pass | 11007 | 11341 | 22 | 43 | 1100 | 51.2 | pass |
| sccz80 | z80 | size | `-O2` | isort | pass | 1845717 | 6462014 | 305 | 696 | 1853 | 43.8 | pass |
| sccz80 | z80 | size | `-O2` | huffman | pass | 207085 | 1346020 | 188 | 525 | 1584 | 35.8 | pass |
| sccz80 | z80 | size | `-O2` | rle | pass | 31432 | 269459 | 91 | 255 | 1570 | 35.7 | pass |
| sccz80 | z80 | size | `-O2` | fadd | pass | 25190 | 47643 | 97 | 117 | 2541 | 82.9 | pass |
| sccz80 | z80 | size | `-O2` | fdiv | pass | 192542 | 214995 | 97 | 117 | 2541 | 82.9 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6747 | 110665 | 63 | 112 | 1169 | 6.1 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 5465 | 113336 | 27 | 94 | 1151 | 4.8 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | serial-out | pass | 4691 | 81657 | 77 | 71 | 1128 | 5.7 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5518 | 11219 | 36 | 61 | 1118 | 49.2 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | isort | pass | 1699002 | 6394372 | 333 | 814 | 1971 | 26.6 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | huffman | pass | 207085 | 1117726 | 188 | 613 | 1672 | 18.5 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | rle | pass | 31432 | 218256 | 91 | 316 | 1631 | 14.4 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | fadd | pass | 25190 | 41925 | 97 | 142 | 2566 | 60.1 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | fdiv | pass | 192542 | 209277 | 97 | 142 | 2566 | 92.0 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6747 | 110665 | 63 | 112 | 1169 | 6.1 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 5465 | 113336 | 27 | 94 | 1151 | 4.8 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 4691 | 81657 | 77 | 71 | 1128 | 5.7 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5518 | 11219 | 36 | 61 | 1118 | 49.2 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | isort | pass | 1699002 | 6394372 | 333 | 814 | 1971 | 26.6 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 207085 | 1117726 | 188 | 613 | 1672 | 18.5 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | rle | pass | 31432 | 216527 | 91 | 314 | 1629 | 14.5 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | fadd | pass | 25190 | 41925 | 97 | 142 | 2566 | 60.1 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | fdiv | pass | 192542 | 209277 | 97 | 142 | 2566 | 92.0 | pass |
| sccz80 | 8080 | minsize | `-O3` | byte-sum | pass | 6950 | 169543 | 30 | 95 | 1129 | 31.6 | pass |
| sccz80 | 8080 | minsize | `-O3` | screen-copy | pass | 9898 | 152457 | 29 | 73 | 1107 | 39.7 | pass |
| sccz80 | 8080 | minsize | `-O3` | serial-out | pass | 9350 | 105207 | 16 | 55 | 1089 | 29.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | lib-strlen | pass | 10510 | 10844 | 22 | 43 | 1077 | 51.2 | pass |
| sccz80 | 8080 | minsize | `-O3` | isort | pass | 1865723 | 6410062 | 308 | 698 | 1832 | 44.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | huffman | pass | 221268 | 1429350 | 193 | 528 | 1820 | 36.6 | pass |
| sccz80 | 8080 | minsize | `-O3` | rle | pass | 32170 | 282864 | 91 | 249 | 1541 | 36.5 | pass |
| sccz80 | 8080 | minsize | `-O3` | fadd | pass | 51588 | 73457 | 98 | 117 | 1976 | 83.8 | pass |
| sccz80 | 8080 | minsize | `-O3` | fdiv | pass | 442633 | 464502 | 98 | 117 | 2006 | 83.8 | pass |
| sccz80 | 8080 | size | `-O2` | byte-sum | pass | 6950 | 164356 | 30 | 96 | 1130 | 31.3 | pass |
| sccz80 | 8080 | size | `-O2` | screen-copy | pass | 9898 | 152447 | 29 | 74 | 1108 | 39.2 | pass |
| sccz80 | 8080 | size | `-O2` | serial-out | pass | 9350 | 105207 | 16 | 55 | 1089 | 29.1 | pass |
| sccz80 | 8080 | size | `-O2` | lib-strlen | pass | 10510 | 10844 | 22 | 43 | 1077 | 51.2 | pass |
| sccz80 | 8080 | size | `-O2` | isort | pass | 1865723 | 6410052 | 308 | 699 | 1833 | 44.1 | pass |
| sccz80 | 8080 | size | `-O2` | huffman | pass | 221268 | 1426850 | 193 | 531 | 1823 | 36.3 | pass |
| sccz80 | 8080 | size | `-O2` | rle | pass | 32170 | 282083 | 91 | 255 | 1547 | 35.7 | pass |
| sccz80 | 8080 | size | `-O2` | fadd | pass | 51588 | 73437 | 98 | 119 | 1978 | 82.4 | pass |
| sccz80 | 8080 | size | `-O2` | fdiv | pass | 442633 | 464482 | 98 | 119 | 2008 | 82.4 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6998 | 117815 | 69 | 118 | 1152 | 5.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 6240 | 110117 | 112 | 94 | 1128 | 5.7 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | serial-out | pass | 8286 | 79179 | 63 | 71 | 1105 | 10.5 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5990 | 10724 | 85 | 61 | 1095 | 55.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | isort | pass | 1714849 | 6343373 | 336 | 817 | 1951 | 27.0 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | huffman | pass | 221268 | 1196029 | 193 | 620 | 1912 | 18.5 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | rle | pass | 32170 | 216444 | 91 | 321 | 1613 | 14.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | fadd | pass | 51588 | 67855 | 98 | 147 | 2006 | 76.0 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | fdiv | pass | 442633 | 458900 | 98 | 147 | 2036 | 96.5 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6998 | 117815 | 69 | 118 | 1152 | 5.9 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 6240 | 110117 | 112 | 94 | 1128 | 5.7 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 8286 | 79179 | 63 | 71 | 1105 | 10.5 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5990 | 10724 | 85 | 61 | 1095 | 55.9 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | isort | pass | 1714849 | 6343373 | 336 | 817 | 1951 | 27.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 221268 | 1196029 | 193 | 620 | 1912 | 18.5 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | rle | pass | 32170 | 214715 | 91 | 319 | 1611 | 15.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | fadd | pass | 51588 | 67855 | 98 | 147 | 2006 | 76.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | fdiv | pass | 442633 | 458900 | 98 | 147 | 2036 | 96.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 1154 | 30.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | screen-copy | pass | 9147 | 75723 | 24 | 62 | 1134 | 38.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | serial-out | pass | 8860 | 55855 | 16 | 44 | 1116 | 36.4 | pass |
| sccz80 | 8085 | minsize | `-O3` | lib-strlen | pass | 10193 | 10344 | 16 | 37 | 1109 | 43.2 | pass |
| sccz80 | 8085 | minsize | `-O3` | isort | pass | 1829799 | 5628110 | 303 | 672 | 1844 | 45.1 | pass |
| sccz80 | 8085 | minsize | `-O3` | huffman | pass | 206912 | 925858 | 188 | 486 | 1816 | 38.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | rle | pass | 30972 | 180028 | 86 | 228 | 1558 | 37.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | fadd | pass | 48315 | 59902 | 93 | 100 | 1923 | 93.0 | pass |
| sccz80 | 8085 | minsize | `-O3` | fdiv | pass | 382095 | 393682 | 93 | 100 | 1938 | 93.0 | pass |
| sccz80 | 8085 | size | `-O2` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 1154 | 30.5 | pass |
| sccz80 | 8085 | size | `-O2` | screen-copy | pass | 9147 | 75723 | 24 | 62 | 1134 | 38.7 | pass |
| sccz80 | 8085 | size | `-O2` | serial-out | pass | 8860 | 55855 | 16 | 44 | 1116 | 36.4 | pass |
| sccz80 | 8085 | size | `-O2` | lib-strlen | pass | 10193 | 10344 | 16 | 37 | 1109 | 43.2 | pass |
| sccz80 | 8085 | size | `-O2` | isort | pass | 1829799 | 5628110 | 303 | 672 | 1844 | 45.1 | pass |
| sccz80 | 8085 | size | `-O2` | huffman | pass | 206912 | 925858 | 188 | 486 | 1816 | 38.7 | pass |
| sccz80 | 8085 | size | `-O2` | rle | pass | 30972 | 181757 | 86 | 230 | 1560 | 37.4 | pass |
| sccz80 | 8085 | size | `-O2` | fadd | pass | 48315 | 59902 | 93 | 100 | 1923 | 93.0 | pass |
| sccz80 | 8085 | size | `-O2` | fdiv | pass | 382095 | 393682 | 93 | 100 | 1938 | 93.0 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6979 | 78461 | 64 | 82 | 1154 | 8.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 5929 | 75723 | 96 | 62 | 1134 | 7.8 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | serial-out | pass | 8036 | 55855 | 63 | 44 | 1116 | 14.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5487 | 10344 | 80 | 37 | 1109 | 53.0 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | isort | pass | 1682834 | 5628110 | 331 | 672 | 1844 | 29.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | huffman | pass | 206912 | 924514 | 188 | 484 | 1814 | 22.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | rle | pass | 30972 | 175380 | 86 | 234 | 1564 | 17.7 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | fadd | pass | 48315 | 59902 | 93 | 100 | 1923 | 80.7 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | fdiv | pass | 382095 | 393682 | 93 | 100 | 1938 | 97.1 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6979 | 78461 | 64 | 82 | 1154 | 8.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 5929 | 75723 | 96 | 62 | 1134 | 7.8 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 8036 | 55855 | 63 | 44 | 1116 | 14.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5487 | 10344 | 80 | 37 | 1109 | 53.0 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | isort | pass | 1682834 | 5628110 | 331 | 672 | 1844 | 29.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 206912 | 924514 | 188 | 484 | 1814 | 22.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | rle | pass | 30972 | 173651 | 86 | 232 | 1562 | 17.8 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | fadd | pass | 48315 | 59902 | 93 | 100 | 1923 | 80.7 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | fdiv | pass | 382095 | 393682 | 93 | 100 | 1938 | 97.1 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6207 | 24528 | 28 | 61 | 1118 | 45.9 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 5465 | 21252 | 27 | 65 | 1122 | 41.5 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8850 | 21193 | 14 | 38 | 1095 | 36.8 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 11007 | 11031 | 22 | 28 | 1085 | 78.6 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | isort | pass | 1845717 | 3809683 | 305 | 498 | 1655 | 61.2 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | huffman | pass | 207085 | 519517 | 188 | 364 | 1423 | 51.6 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | rle | pass | 31432 | 112860 | 91 | 192 | 1507 | 47.4 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | fadd | pass | 25190 | 49005 | 97 | 126 | 2550 | 77.0 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | fdiv | pass | 192542 | 216357 | 97 | 126 | 2550 | 77.0 | pass |
| 80cc | z80 | size | `-O2` | byte-sum | pass | 6207 | 23966 | 28 | 70 | 1127 | 40.0 | pass |
| 80cc | z80 | size | `-O2` | screen-copy | pass | 5465 | 13365 | 27 | 67 | 1124 | 40.3 | pass |
| 80cc | z80 | size | `-O2` | serial-out | pass | 8850 | 20631 | 14 | 47 | 1104 | 29.8 | pass |
| 80cc | z80 | size | `-O2` | lib-strlen | pass | 11007 | 11004 | 22 | 33 | 1090 | 66.7 | pass |
| 80cc | z80 | size | `-O2` | isort | pass | 1845717 | 3790205 | 305 | 502 | 1659 | 60.8 | pass |
| 80cc | z80 | size | `-O2` | huffman | pass | 207085 | 515747 | 188 | 376 | 1435 | 50.0 | pass |
| 80cc | z80 | size | `-O2` | rle | pass | 31432 | 109733 | 91 | 197 | 1512 | 46.2 | pass |
| 80cc | z80 | size | `-O2` | fadd | pass | 25190 | 41957 | 97 | 158 | 2582 | 61.4 | pass |
| 80cc | z80 | size | `-O2` | fdiv | pass | 192542 | 209309 | 97 | 158 | 2582 | 61.4 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | byte-sum | pass | 6747 | 23966 | 63 | 70 | 1127 | 28.2 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | screen-copy | pass | 5465 | 13365 | 27 | 67 | 1124 | 40.9 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | serial-out | pass | 4691 | 20631 | 77 | 47 | 1104 | 22.7 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | lib-strlen | pass | 5518 | 11004 | 36 | 33 | 1090 | 50.1 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | isort | pass | 1699002 | 3790205 | 333 | 502 | 1659 | 44.8 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | huffman | pass | 207085 | 515747 | 188 | 376 | 1435 | 40.2 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | rle | pass | 31432 | 109733 | 91 | 197 | 1512 | 28.6 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | fadd | pass | 25190 | 41957 | 97 | 158 | 2582 | 60.0 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | fdiv | pass | 192542 | 209309 | 97 | 158 | 2582 | 92.0 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | byte-sum | pass | 6747 | 23966 | 63 | 70 | 1127 | 28.2 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | screen-copy | pass | 5465 | 13365 | 27 | 67 | 1124 | 40.9 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | serial-out | pass | 4691 | 20631 | 77 | 47 | 1104 | 22.7 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | lib-strlen | pass | 5518 | 11004 | 36 | 33 | 1090 | 50.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | isort | pass | 1699002 | 3790205 | 333 | 502 | 1659 | 44.8 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | huffman | pass | 207085 | 515747 | 188 | 376 | 1435 | 40.2 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | rle | pass | 31432 | 109733 | 91 | 197 | 1512 | 28.6 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | fadd | pass | 25190 | 41957 | 97 | 158 | 2582 | 60.0 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | fdiv | pass | 192542 | 209309 | 97 | 158 | 2582 | 92.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6950 | 24029 | 30 | 63 | 1097 | 47.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9898 | 21141 | 29 | 72 | 1106 | 40.3 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | serial-out | pass | 9350 | 20946 | 16 | 40 | 1074 | 40.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 10510 | 10541 | 22 | 28 | 1062 | 78.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | isort | pass | 1865723 | 4070807 | 308 | 548 | 1682 | 56.2 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | huffman | pass | 221268 | 614769 | 193 | 477 | 1769 | 40.5 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | rle | pass | 32170 | 118274 | 91 | 228 | 1520 | 39.9 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | fadd | pass | 51588 | 74920 | 98 | 126 | 1985 | 77.8 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | fdiv | pass | 442633 | 465965 | 98 | 126 | 2015 | 77.8 | pass |
| 80cc | 8080 | size | `-O2` | byte-sum | pass | 6950 | 23960 | 30 | 70 | 1104 | 42.9 | pass |
| 80cc | 8080 | size | `-O2` | screen-copy | pass | 9898 | 13358 | 29 | 67 | 1101 | 43.3 | pass |
| 80cc | 8080 | size | `-O2` | serial-out | pass | 9350 | 20877 | 16 | 47 | 1081 | 34.0 | pass |
| 80cc | 8080 | size | `-O2` | lib-strlen | pass | 10510 | 10514 | 22 | 33 | 1067 | 66.7 | pass |
| 80cc | 8080 | size | `-O2` | isort | pass | 1865723 | 4053809 | 308 | 571 | 1705 | 53.9 | pass |
| 80cc | 8080 | size | `-O2` | huffman | pass | 221268 | 727291 | 193 | 593 | 1885 | 32.5 | pass |
| 80cc | 8080 | size | `-O2` | rle | pass | 32170 | 118274 | 91 | 228 | 1520 | 39.9 | pass |
| 80cc | 8080 | size | `-O2` | fadd | pass | 51588 | 68232 | 98 | 165 | 2024 | 59.4 | pass |
| 80cc | 8080 | size | `-O2` | fdiv | pass | 442633 | 459277 | 98 | 165 | 2054 | 59.4 | pass |
| 80cc | 8080 | speed | `-O2` | byte-sum | pass | 6998 | 23960 | 69 | 70 | 1104 | 29.2 | pass |
| 80cc | 8080 | speed | `-O2` | screen-copy | pass | 6240 | 13358 | 112 | 67 | 1101 | 46.7 | pass |
| 80cc | 8080 | speed | `-O2` | serial-out | pass | 8286 | 20877 | 63 | 47 | 1081 | 39.7 | pass |
| 80cc | 8080 | speed | `-O2` | lib-strlen | pass | 5990 | 10514 | 85 | 33 | 1067 | 57.0 | pass |
| 80cc | 8080 | speed | `-O2` | isort | pass | 1714849 | 4053809 | 336 | 571 | 1705 | 42.3 | pass |
| 80cc | 8080 | speed | `-O2` | huffman | pass | 221268 | 727291 | 193 | 593 | 1885 | 30.4 | pass |
| 80cc | 8080 | speed | `-O2` | rle | pass | 32170 | 118274 | 91 | 228 | 1520 | 27.2 | pass |
| 80cc | 8080 | speed | `-O2` | fadd | pass | 51588 | 68232 | 98 | 165 | 2024 | 75.6 | pass |
| 80cc | 8080 | speed | `-O2` | fdiv | pass | 442633 | 459277 | 98 | 165 | 2054 | 96.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | byte-sum | pass | 6998 | 23960 | 69 | 70 | 1104 | 29.2 | pass |
| 80cc | 8080 | aggressive | `-O3` | screen-copy | pass | 6240 | 13358 | 112 | 67 | 1101 | 46.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | serial-out | pass | 8286 | 20877 | 63 | 47 | 1081 | 39.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | lib-strlen | pass | 5990 | 10514 | 85 | 33 | 1067 | 57.0 | pass |
| 80cc | 8080 | aggressive | `-O3` | isort | pass | 1714849 | 4053809 | 336 | 571 | 1705 | 42.3 | pass |
| 80cc | 8080 | aggressive | `-O3` | huffman | pass | 221268 | 727291 | 193 | 593 | 1885 | 30.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | rle | pass | 32170 | 118274 | 91 | 228 | 1520 | 27.2 | pass |
| 80cc | 8080 | aggressive | `-O3` | fadd | pass | 51588 | 68232 | 98 | 165 | 2024 | 75.6 | pass |
| 80cc | 8080 | aggressive | `-O3` | fdiv | pass | 442633 | 459277 | 98 | 165 | 2054 | 96.4 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 1128 | 44.6 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9147 | 18771 | 24 | 57 | 1129 | 42.1 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8860 | 20605 | 16 | 39 | 1111 | 41.0 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 10193 | 10241 | 16 | 27 | 1099 | 59.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | isort | pass | 1829799 | 3598952 | 303 | 479 | 1651 | 63.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | huffman | pass | 206912 | 541739 | 188 | 384 | 1714 | 49.0 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | rle | pass | 30972 | 110726 | 86 | 200 | 1530 | 43.0 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | fadd | pass | 48315 | 67782 | 93 | 109 | 1932 | 85.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | fdiv | pass | 382095 | 401562 | 93 | 109 | 1947 | 85.3 | pass |
| 80cc | 8085 | size | `-O2` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 1128 | 44.6 | pass |
| 80cc | 8085 | size | `-O2` | screen-copy | pass | 9147 | 13315 | 24 | 55 | 1127 | 43.6 | pass |
| 80cc | 8085 | size | `-O2` | serial-out | pass | 8860 | 20605 | 16 | 39 | 1111 | 41.0 | pass |
| 80cc | 8085 | size | `-O2` | lib-strlen | pass | 10193 | 10241 | 16 | 27 | 1099 | 59.3 | pass |
| 80cc | 8085 | size | `-O2` | isort | pass | 1829799 | 3622448 | 303 | 481 | 1653 | 63.0 | pass |
| 80cc | 8085 | size | `-O2` | huffman | pass | 206912 | 562096 | 188 | 414 | 1744 | 45.4 | pass |
| 80cc | 8085 | size | `-O2` | rle | pass | 30972 | 110726 | 86 | 200 | 1530 | 43.0 | pass |
| 80cc | 8085 | size | `-O2` | fadd | pass | 48315 | 60742 | 93 | 137 | 1960 | 67.9 | pass |
| 80cc | 8085 | size | `-O2` | fdiv | pass | 382095 | 394522 | 93 | 137 | 1975 | 67.9 | pass |
| 80cc | 8085 | speed | `-O2` | byte-sum | pass | 6979 | 22441 | 64 | 56 | 1128 | 31.1 | pass |
| 80cc | 8085 | speed | `-O2` | screen-copy | pass | 5929 | 13315 | 96 | 55 | 1127 | 44.5 | pass |
| 80cc | 8085 | speed | `-O2` | serial-out | pass | 8036 | 20605 | 63 | 39 | 1111 | 39.0 | pass |
| 80cc | 8085 | speed | `-O2` | lib-strlen | pass | 5487 | 10241 | 80 | 27 | 1099 | 53.6 | pass |
| 80cc | 8085 | speed | `-O2` | isort | pass | 1682834 | 3622448 | 331 | 481 | 1653 | 46.5 | pass |
| 80cc | 8085 | speed | `-O2` | huffman | pass | 206912 | 562096 | 188 | 414 | 1744 | 36.8 | pass |
| 80cc | 8085 | speed | `-O2` | rle | pass | 30972 | 110726 | 86 | 200 | 1530 | 28.0 | pass |
| 80cc | 8085 | speed | `-O2` | fadd | pass | 48315 | 60742 | 93 | 137 | 1960 | 79.5 | pass |
| 80cc | 8085 | speed | `-O2` | fdiv | pass | 382095 | 394522 | 93 | 137 | 1975 | 96.9 | pass |
| 80cc | 8085 | aggressive | `-O3` | byte-sum | pass | 6979 | 22441 | 64 | 56 | 1128 | 31.1 | pass |
| 80cc | 8085 | aggressive | `-O3` | screen-copy | pass | 5929 | 13315 | 96 | 55 | 1127 | 44.5 | pass |
| 80cc | 8085 | aggressive | `-O3` | serial-out | pass | 8036 | 20605 | 63 | 39 | 1111 | 39.0 | pass |
| 80cc | 8085 | aggressive | `-O3` | lib-strlen | pass | 5487 | 10241 | 80 | 27 | 1099 | 53.6 | pass |
| 80cc | 8085 | aggressive | `-O3` | isort | pass | 1682834 | 3622448 | 331 | 481 | 1653 | 46.5 | pass |
| 80cc | 8085 | aggressive | `-O3` | huffman | pass | 206912 | 562096 | 188 | 414 | 1744 | 36.8 | pass |
| 80cc | 8085 | aggressive | `-O3` | rle | pass | 30972 | 110726 | 86 | 200 | 1530 | 28.0 | pass |
| 80cc | 8085 | aggressive | `-O3` | fadd | pass | 48315 | 60742 | 93 | 137 | 1960 | 79.5 | pass |
| 80cc | 8085 | aggressive | `-O3` | fdiv | pass | 382095 | 394522 | 93 | 137 | 1975 | 96.9 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6207 | 33713 | 28 | 40 | 1097 | 70.0 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5465 | 46567 | 27 | 47 | 1104 | 57.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8935 | 34405 | 27 | 32 | 1089 | 84.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 10961 | 11061 | 19 | 28 | 1085 | 67.9 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 1845717 | 5213186 | 305 | 510 | 1667 | 59.8 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 207085 | 734105 | 188 | 420 | 1479 | 44.8 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 31432 | 196379 | 91 | 220 | 1535 | 41.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | fadd | pass | 25190 | 48216 | 97 | 124 | 2576 | 78.2 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | fdiv | pass | 192542 | 215568 | 97 | 124 | 2576 | 78.2 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6207 | 33716 | 28 | 41 | 1098 | 68.3 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5465 | 46852 | 27 | 55 | 1112 | 49.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8935 | 34405 | 27 | 32 | 1089 | 84.4 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 10961 | 11061 | 19 | 28 | 1085 | 67.9 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 1845717 | 5479558 | 305 | 513 | 1670 | 59.5 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 207085 | 787190 | 188 | 418 | 1477 | 45.0 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 31432 | 202342 | 91 | 223 | 1538 | 40.8 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | fadd | pass | 25190 | 48861 | 97 | 141 | 2593 | 68.8 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | fdiv | pass | 192542 | 216213 | 97 | 141 | 2593 | 68.8 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6747 | 33666 | 63 | 46 | 1103 | 20.0 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 5465 | 46802 | 27 | 61 | 1118 | 11.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 4572 | 34355 | 103 | 37 | 1094 | 13.3 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5518 | 11011 | 36 | 33 | 1090 | 50.1 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 1699002 | 4884022 | 333 | 541 | 1698 | 34.8 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 207085 | 774790 | 188 | 428 | 1487 | 26.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 31432 | 168392 | 91 | 228 | 1543 | 18.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | fadd | pass | 25190 | 43499 | 97 | 156 | 2608 | 57.9 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | fdiv | pass | 192542 | 210851 | 97 | 156 | 2608 | 91.3 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6747 | 33663 | 63 | 45 | 1102 | 20.0 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 5465 | 46517 | 27 | 53 | 1110 | 11.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 4572 | 34355 | 103 | 37 | 1094 | 13.3 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5518 | 11011 | 36 | 33 | 1090 | 50.1 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 1699002 | 4884022 | 333 | 541 | 1698 | 34.8 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 207085 | 721705 | 188 | 430 | 1489 | 28.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 31432 | 165812 | 91 | 229 | 1544 | 19.0 | pass |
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
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5418 | 52657 | 21 | 53 | 1101 | 39.6 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8787 | 26937 | 12 | 35 | 1083 | 34.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 10816 | 10874 | 12 | 22 | 1070 | 54.5 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | isort | pass | 1845670 | 3636523 | 299 | 446 | 1594 | 67.0 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | huffman | pass | 207038 | 751218 | 182 | 420 | 1470 | 43.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | rle | pass | 31385 | 161370 | 85 | 193 | 1499 | 44.0 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | fadd | pass | 25143 | 49315 | 91 | 135 | 2550 | 67.4 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | fdiv | pass | 192495 | 216763 | 91 | 135 | 2550 | 67.4 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 6160 | 33718 | 22 | 54 | 1102 | 40.7 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5418 | 52657 | 21 | 53 | 1101 | 39.6 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8787 | 26937 | 12 | 35 | 1083 | 34.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 10816 | 10874 | 12 | 22 | 1070 | 54.5 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | isort | pass | 1845670 | 3636523 | 299 | 446 | 1594 | 67.0 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | huffman | pass | 207038 | 751218 | 182 | 420 | 1470 | 43.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | rle | pass | 31385 | 161370 | 85 | 193 | 1499 | 44.0 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | fadd | pass | 25143 | 49315 | 91 | 135 | 2550 | 67.4 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | fdiv | pass | 192495 | 216763 | 91 | 135 | 2550 | 67.4 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6700 | 33224 | 57 | 55 | 1103 | 20.2 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 5418 | 46292 | 21 | 60 | 1108 | 11.7 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 4628 | 26443 | 75 | 36 | 1084 | 17.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 5471 | 10874 | 30 | 22 | 1070 | 50.3 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | isort | pass | 1698955 | 3574697 | 327 | 456 | 1604 | 47.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | huffman | pass | 207038 | 749362 | 182 | 424 | 1474 | 27.6 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | rle | pass | 31385 | 145296 | 85 | 193 | 1499 | 21.6 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | fadd | pass | 25143 | 49315 | 91 | 135 | 2550 | 51.0 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | fdiv | pass | 192495 | 216763 | 91 | 135 | 2550 | 88.8 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6700 | 33224 | 57 | 55 | 1103 | 20.2 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 5418 | 46292 | 21 | 60 | 1108 | 11.7 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 4628 | 26443 | 75 | 36 | 1084 | 17.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 5471 | 10874 | 30 | 22 | 1070 | 50.3 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | isort | pass | 1698955 | 3574697 | 327 | 456 | 1604 | 47.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | huffman | pass | 207038 | 749362 | 182 | 424 | 1474 | 27.6 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | rle | pass | 31385 | 145296 | 85 | 193 | 1499 | 21.6 | pass |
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
| 80cc | 8080 | size | 43.5 | lowest huffman 32.5 |
| 80cc | 8080 | speed | 37.7 | lowest rle 27.2 |
| 80cc | 8085 | size | 47.9 | lowest serial-out 41.0 |
| 80cc | 8085 | speed | 39.1 | lowest rle 28.0 |
| 80cc | z80 | size | 46.2 | lowest serial-out 29.8 |
| 80cc | z80 | speed | 35.2 | lowest serial-out 22.7 |
| sccz80 | 8080 | size | 37.5 | lowest serial-out 29.1 |
| sccz80 | 8080 | speed | 14.7 | lowest screen-copy 5.7 |
| sccz80 | 8085 | size | 38.3 | lowest byte-sum 30.5 |
| sccz80 | 8085 | speed | 18.1 | lowest screen-copy 7.8 |
| sccz80 | z80 | size | 36.1 | lowest serial-out 25.5 |
| sccz80 | z80 | speed | 12.9 | lowest screen-copy 4.8 |
| sdcc | z80 | size | 45.2 | lowest serial-out 34.3 |
| sdcc | z80 | speed | 24.9 | lowest screen-copy 11.7 |
| zsdcc | z80 | size | 57.6 | lowest rle 40.8 |
| zsdcc | z80 | speed | 22.3 | lowest screen-copy 11.7 |

| Compiler | CPU | Balanced |
| --- | --- | --- |
| 80cc | 8080 | 40.5 |
| 80cc | 8085 | 43.3 |
| 80cc | z80 | 40.4 |
| sccz80 | 8080 | 23.5 |
| sccz80 | 8085 | 26.3 |
| sccz80 | z80 | 21.6 |
| sdcc | z80 | 33.5 |
| zsdcc | z80 | 35.8 |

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

Speed references are the fastest general sequence inside `max(4 * size_reference_bytes, size_reference_bytes + 64)` for that task, CPU and ABI that also satisfies the 5 percent entry rule at the scored n (byte-sum, isort and rle by slope remainder; huffman by its timed n=0 entry run, because its per-symbol cost depends on the stream bits). This run has 288 measured cells, 24 absent rows and 0 no-float rows (312 rows in the compiler table) and 0 failures. `compilers.toml` was not retuned. A correct compiler cell faster than its reference is an oracle fault.

The speed body is correct for any uint16 n and for a buffer at any address. The proof sweep covers n = 1, 2, 7, 64, 255, 256, 257, 512 and 1024 on 2048-byte buffers at offset 1 mod 256. Size references for byte-sum, 8080/8085 screen-copy and serial-out keep the short page-aligned `inc l` loop. That loop sets the budget and is not the speed score. z80 screen-copy's size reference is `ldir`, so it is the speed reference as well. isort's size reference inlines the Coleco key; its speed reference fills a 20-byte key table once and rewrites that sprite's key after each Y store. huffman, rle, fadd and fdiv use one sequence for both goals, and that sequence is general.

- byte-sum speed: `add a,(hl)` / `inc hl` and a 16-bit count. z80 is 26 T (`djnz`), 8080 and 8085 are 27 T (`dec b` / `jp nz`). The size loop stays `inc l` on the scored page. z80 smallc 6747 T / 63 bytes, remainder 325 (4.82 percent); 8080 smallc 6998 T / 69 bytes, remainder 329 (4.70 percent); 8085 smallc 6979 T / 64 bytes, remainder 310 (4.44 percent); z80 zsdcc 6747 T / 63 bytes; z80 sdcc1 6700 T / 57 bytes.
- screen-copy speed, z80: `ldir`, with n = 0 skipped because `ldir` of length 0 copies 65536 bytes. One `ldi` plus a jump is 26 T and loses to `ldir`. z80 smallc 5465 T / 27 bytes; 8080 smallc 6240 T / 112 bytes; 8085 smallc 5929 T / 96 bytes; z80 zsdcc 5465 T / 27 bytes; z80 sdcc1 5418 T / 21 bytes.
- screen-copy speed, 8080 and 8085: one odd byte, then two stack pairs per trip. The pair count is 16-bit, pointers use `inc hl` / `inc de`, and the caller's SP is saved and restored. 8085 stores with `ld (de),hl` (32 T per pair). 8080 stores a popped pair through HL (34 T per pair) because it has no `ld (de),hl` and no `ld sp,de`. A four-pair body does not fit the budget. The size loops stay the one-byte `inc l` / `inc e` B-counter.
- serial-out speed, z80: a non-zero high byte emits 256-byte `otir` pages. The low byte is an `outi` unroll filling each ABI budget (eight per trip on smallc and sdcccall(1), sixteen on zsdcc, whose 27-byte size reference allows 108 bytes), then `otir` for the remainder. `outi` leaves DE alone, so sdcccall(1) keeps its return address there. z80 smallc 4691 T / 77 bytes; 8080 smallc 8286 T / 63 bytes; 8085 smallc 8036 T / 63 bytes; z80 zsdcc 4572 T / 103 bytes; z80 sdcc1 4628 T / 75 bytes.
- serial-out speed, 8080 and 8085: one odd byte, then one stack pair and two immediate OUTs per trip. A measured two-pair body (odd pair first, then two pairs per trip) is 95 bytes at 7168 T on 8080 and does not fit the 80-byte budget. The size loop stays `inc l` and `out (n),a`.
- lib-strlen speed: z80 keeps `cpir` (non-match 21 T, match 16 T), which already has no page-alignment assumption. 8080 and 8085 use ten `cp (hl)` / `jp z` / `inc hl` and then jump back, the widest unroll inside each budget (twelve compares are 95 bytes on 8080 and 90 on 8085). The matching compare does not increment, and the length is the pointer difference. A 256-step `inc l` chain does not fit the budget. z80 smallc 5518 T / 36 bytes; 8080 smallc 5990 T / 85 bytes; 8085 smallc 5487 T / 80 bytes; z80 zsdcc 5518 T / 36 bytes; z80 sdcc1 5471 T / 30 bytes.
- lib-strlen size: `call _strlen` in `src/runtime.asm`. The body stays in `code_lib`, so it is not kernel bytes. The runtime scan uses `inc hl`.
- isort speed: both probes load a key byte from a 20-byte table filled once before the n loop. Each Y store rewrites that sprite's key. C and B stay the inserted key and the shift index. The size body keeps the inlined `(stored + 32)` form, and that form sets the budget. Rebuilding the table inside every sort measured 2016779 T on z80 smallc and lost to the inlined body.
- Entry: smallc and zsdcc walk the argument block once (18 bytes). 8085 smallc uses LDSI / LHLX (13 bytes). sdcccall(1) stays the 10-byte entry. Caller-cleanup blocks that are popped are pushed back. Serial keeps its own per-ABI entry so the speed body can see both bytes of n.
- Harness: the destination is prefilled with the complement of the source, so a store skipped because the byte is 0xFF fails seed 0x1357 (that seed has 0xFF at index 39). The scored buffers are page-aligned and 256 bytes. The sweep buffers are 2048 bytes at offset 1 mod 256. Screen-copy skips n = 0. A low-byte B-counter is only the size reference, where the scored n fits in one byte.
- Runner: speed kernel bytes above the budget fail the prove. `oracle_fault` is called for every scored cell and is self-tested at startup (faster, tie, slower, and the half-up boundaries).

Rejected as the speed score, kept only as an unbudgeted ceiling from the previous reference at n = 247:

- z80 screen-copy, 256 `ldi` entered by `add ix,bc` / `jp (ix)`: 4288 T / 547 bytes (smallc), 4241 T / 541 bytes (sdcc1). `ldir` is the speed reference.
- z80 serial-out, 256 `outi`: 4246 T / 539 bytes (smallc), 4292 / 543 (zsdcc), 4183 / 537 (sdcc1).
- 8085 screen-copy, 128 SHLX pairs and no loop-back: 4434 T / 576 bytes. 8080, 128 `pop bc` pairs: 4807 T / 738 bytes.
- 8080 serial-out, 128 pop pairs: 5410 T. 8085, the same shape: 5170 T.
- 8080 lib-strlen, 256 `cp (hl)` / `jp z` / `inc l`: 5750 T / 1312 bytes. 8085: 4755 T / 1307 bytes.
- Byte-sum pair loop, both seeds correct, still outside the 5 percent rule: z80 4623 T (6.50 percent at 17.5 T/byte), 8080 5128 T (6.07 percent at 19.5 T/byte), 8085 4742 T (6.24 percent at 18 T/byte). A faster stack-pop sum has a smaller allowance for the same fixed entry. The speed reference stays one `inc hl` per byte.
- One `ldi` or `outi` plus a jump loses to `ldir` / `otir`. `cpir` is not an 8080 instruction. Computing strlen from n stays rejected. `pop af` as the zsdcc serial length parks the low byte in F.

## Review delta

The previous speed references for screen-copy, serial-out and 8080/8085 lib-strlen were the straight-line ceilings listed above. This run scores against the budgeted general sequences. The reference table has the new ticks and kernel bytes. Size ticks for the `inc l` loops are unchanged. z80 screen-copy size and speed are both `ldir`, with an n = 0 skip. `compilers.toml` is unchanged. This run's indexes are in the table above.

## isort, Huffman and RLE

The C is the stdcbench / libcvu function. `kernel()` fills runtime buffers and calls it. Huffman and RLE use one sequence for both goals. isort's size reference inlines the Coleco key; its speed reference is the 20-byte key table. The previous four-task report had 128 measured cells, 24 absent rows and 152 compiler-table rows. Absent rows are missing compilers and CPUs.

isort is `spm_sort` of 20 `struct cvu_sprite` values, with the Coleco get/set clamp. The const `y_startpositions` tables are not linked. The kernel writes the sprite fields from the runtime page, writes the identity list, and runs the stdcbench update `n` times (`i % 20`, plus 30 when `i % 8 == 0`, plus 1, then the clamp). The checksum folds 40 bytes: 20 list indexes, then 20 Y values in sprite-index order. x, name and tag are stored with the struct but do not change the fold: in stdcbench they are never read by the sort and never validated either, and as external globals their stores cannot be deleted by a `-c` compiler without link-time optimisation (a kernel variant with those stores removed passes both seeds and saves only about 0.3 percent of the sccz80 speed ticks, 6375652 against 6394372, so the fold follows the stdcbench validation set). Huffman is `cvu_get_huffman_iterative`. The recursive walker is the same branches with a call and is not a measured task. The harness builds a 16-node tree in the Coleco node format; a 255-node tree does not fit the page. Symbol bytes and the bitstream stay LCG bytes. RLE is `cvu_get_rle`. The escape byte is loaded from src[0], where the harness writes `0x5A`. The stream takes the literal path and the escape-run path, and the count is never 0. Huffman and RLE are separate tasks so each measured kernel is one of those functions.

Reference speed at n = 247, both seeds passing: isort z80 smallc 1699002 T / 333 bytes; 8080 smallc 1714849 T / 336 bytes; 8085 smallc 1682834 T / 331 bytes; z80 sdcc1 1698955 T / 327 bytes. huffman z80 smallc 207085 T / 188 bytes; 8080 smallc 221268 T / 193 bytes; 8085 smallc 206912 T / 188 bytes; z80 sdcc1 207038 T / 182 bytes. rle z80 smallc 31432 T / 91 bytes; 8080 smallc 32170 T / 91 bytes; 8085 smallc 30972 T / 86 bytes; z80 sdcc1 31385 T / 85 bytes. zsdcc matches smallc on z80 because the body is the same and the prologue is the same length.

Two reference bodies moved in this round. The isort size body inlines the Y key at both sort sites, with the key in C and the shift index in B (the subroutine-plus-memory form measured 2278026 T on z80 smallc). The isort speed body keeps that register pair and loads both probes from a 20-byte key table, filled once before the n loop and rewritten after each Y store. The huffman stream pointer lives in a memory word loaded only at a refill, so node lookups need no HL push/pop (the HL-resident form measured 241534 T on z80 smallc).

spth's Coleco IY routines were translated to z88dk-z80asm and linked with this prologue on the same page. Both seeds matched. Huffman human kernel: 290597 T / 205 bytes (smallc and zsdcc), 290550 T / 199 bytes (sdcc1). The walker is 89 bytes and the input helper is 10. RLE human kernel: 103257 T / 176 bytes (smallc and zsdcc), 103210 T / 170 bytes (sdcc1). The walker is 76 bytes and the input helper is 10. Those kernels are slower and larger than the reference on every z80 ABI, so the reference keeps the portable sequence. 8080 and 8085 have no IY form. isort has no hand assembly in that set.

## fadd and fdiv

Each kernel does 32 binary32 operations on the runtime page: `s[i] + s[32 + i]` and `s[i] / s[32 + i]`. `n` is not the iteration count. The harness clears the sign and sets exponent 127 on all 64 floats before the call, and the checksum folds the 128 result bytes. The divisor is not zero. The seven-task slice index does not include these scores. The float index beside it is the geometric mean of the two, for compilers and CPUs that have both.

The reference calls `m32_fsadd_callee` or `m32_fsdiv_callee` with the right-hand value in DEHL and the left-hand value under the return address. That is the body of `l_f32_add` / `l_f32_div` and of the zsdcc callee entry. One sequence is both goals. The library section is `code_fp_math32`, so it is not kernel bytes. The timed region does not call `printf` (the runner fails the prove if a float image map references `printf`). The reference map must show the callee symbol; compiler builds are judged by the checksum, so a compiler with its own soft-float runtime scores normally instead of failing the prove. A CPU with no math32 product (neither its `newlibfiles_<cpu>.lst` nor a built `math32*.lib`) is `no float`, not 0. z80, 8080 and 8085 each have a product in this tree, and the three products agreed on both seeds. The host add is math32's jam-sticky add. The host divide is binary32 round-ties-even. fadd and fdiv are not in the 5 percent check: the loop runs 32 times, and one math32 call dwarfs the back-edge.

Reference speed, both seeds passing: fadd z80 smallc 25190 T / 97 bytes; 8080 smallc 51588 T / 98 bytes; 8085 smallc 48315 T / 93 bytes; z80 sdcc1 25143 T / 91 bytes. fdiv z80 smallc 192542 T / 97 bytes; 8080 smallc 442633 T / 98 bytes; 8085 smallc 382095 T / 93 bytes; z80 sdcc1 192495 T / 91 bytes. zsdcc matches smallc on z80 when the prologue is the same length.

Upstream sdcc 4.6 sdcccall(1) passes the left float with DE holding the low word and the right float on the stack. z88dk's `___fsadd` expects both operands on the stack and the other register order. `runtime.asm` supplies `___fsadd` and `___fsdiv` that adapt the sdcc call and jump into `m32_fsadd_callee` / `m32_fsdiv_callee`. zsdcc calls the callee symbols in the math32 library directly. The previous report, before these two tasks, had 224 measured cells, 24 absent rows and 248 compiler-table rows.

## What this run does not claim

The other catalogue tasks (word-xor, library memcpy, io-order, and the rest) are not in this slice. The benchmark runner in z88dk and the wiki diagram are not in this slice. vm1, gbz80 and the z80-superset rows are not in this slice; 8085 is the non-main row. llvm-z80, ez80-clang, fcc, hitech, uc80, dcc and gb-llvm are in the preset table and were not installed here, so they are absent rather than zero. No `memory_write` log is collected; the screen-copy deletion check is the complement prefill.


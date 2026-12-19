# optshape example results

This file is the proof run of the standalone example in `misc/optshape`.
The example implements the proposal in [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417).
The base slice is byte-sum, screen-copy, serial-out, isort, huffman, rle, switch-op, indirect, word-div, const-div, hist-rmw, stride-store, lib-memcpy, crc32, frame-array on z80, 8080, 8085 and sm83. The slice index is the geometric mean of those fifteen tasks. sm83 is the gbz80 tool target (`zcc +gb`, `z80asm -mgbz80`, `ticks -mgbz80`); `+sm83` and `-msm83` are not tool spellings. This is not the full CPU catalogue.

## Command

```
make -C misc/optshape prove
```

That runs `python3 scripts/optshape.py prove`. The runner calls `zcc`, `z88dk-z80asm` and `z88dk-ticks` from `PATH`. It does not call a z88dk makefile.

A z80 sccz80 byte-sum speed cell is built and timed like this (paths under `build/`):

```
zcc +z80 -clib=classic -compiler=sccz80 -mz80 -O2 --opt-code-speed -c -o kernel.o src/kernels/byte_sum.c
z88dk-z80asm -mz80 -b -m -s -Obuild -oimage.bin -I src/ref -DABI_SMALLC=1 -DABI_ZSDCC=0 -DABI_SDCC1=0 -D__CPU_Z80=1 -DOPT_SPEED=1 -DSWEEP=0 -DTASK_BYTE_SUM=1 -DTASK_SCREEN=0 -DTASK_SERIAL=0 -DTASK_ISORT=0 -DTASK_HUFFMAN=0 -DTASK_RLE=0 -DTASK_SWITCH=0 -DTASK_INDIRECT=0 -DTASK_WORDDIV=0 -DTASK_CONSTDIV=0 -DTASK_HIST=0 -DTASK_STRIDE=0 -DTASK_MEMCPY=0 -DTASK_CRC32=0 -DTASK_FRAME=0 src/harness.asm src/runtime.asm kernel.o
z88dk-ticks -mz80 -x image.map -pc 0 -start bench_begin -end bench_end -counter 999999999 image.1357.bin
z88dk-ticks -mz80 -x image.map -pc 0 -end bench_done -counter 999999999 -output seed.ram image.1357.bin
```

The second seed, `0xACE1`, is the same image with a different patched word and is checked, not published. Serial-out adds `-lua scripts/io_log.lua`. Upstream sdcc is `sdcc -mz80 -S` and the runner rewrites the assembly for `z88dk-z80asm`. llvm-z80 is `clang --target=z80 -S -ffreestanding` plus the same kind of rewrite. uc80 is `uc80 --entry kernel --no-embed-startup --no-embed-runtime` plus the preset flag, rewritten the same way. Every argv of this run is in `build/commands.txt`.

## Tools

- `zcc`: Options: / zcc - Frontend for the z88dk Cross-C Compiler - v27871-0d2fc6b766-20261218
- `z88dk-z80asm`: Z80 Macro Assembler 27868-e6a7463ff6-20261218 / (c) InterLogic 1993-2009, Paulo Custodio 2011-2026
- `z88dk-ticks`: z88dk-ticks is derived from a silent Z80 emulator by Antonio Villena (v0.14c beta) / z88dk-ticks [-x <file>] [-pc X] [-start X] [-end X] [-counter X] <input_file>
- `sccz80`: Small-C/Plus - z80 Crosscompiler   Version: 27871-0d2fc6b766-20261218 / (C) 1980-2026 Cain, Van Zandt, Hendrix, Yorston, z88dk
- `80cc`: 80cc - z80 family Crosscompiler   Version: 27871-0d2fc6b766-20261218 / (C) 1980-2026 Cain, Van Zandt, Hendrix, Yorston, z88dk
- `zsdcc`: ZSDCC IS A MODIFICATION OF SDCC FOR Z88DK / Build: 4.6.0 #16639 (Linux) pr3093 Dec 18 2026
- `sdcc`: SDCC : z80/sm83 TD- 4.6.7 #17579 (Linux) / published under GNU General Public License (GPL)
- `llvm-z80`: clang version 24.0.0git (https://github.com/llvm-z80/llvm-z80 959cca56d82f30bf055e155972c42c819266531a) / Target: unknown
- `uc80`: uc80 0.11.0, uc_core 0.5.0, upeepz80 0.2.8, um80 0.4.4 / PyPI wheel uc80-0.11.0-py3-none-any.whl

Reference revision: sha256 `797f1ab707e5b9204d6ad57f951394624ff57e12f4d8fc2b196263da0f16ada4` of `src/ref`.
Worktree HEAD while this file was generated: `034689145170a8eae828127730b340e36a574a0d`.
When this report is committed together with those sources, that HEAD is the parent of the adding commit. The digest is the revision the table uses.
Published seed `0x1357` gives n = 247. Deletion seed `0xACE1` gives n = 225. Both are in 64..256.
Score is `100 * reference / measured`, rounded half up to one decimal. A checksum miss or a counter hit scores 0. A correct result better than the reference is an oracle fault and is not published as a score above 100. The budget is the fair speed class. Beating the speed reference inside `max(4 * size_reference_bytes, size_reference_bytes + 64)` means the reference is not optimum, and that stays an oracle fault. A speed-goal cell (the speed or aggressive preset) whose checksum passed, whose ticks are strictly under the speed reference, and whose kernel bytes exceed that budget bought the win with code or data the reference is not allowed to use. That cell is an oracle exception: ticks and kernel bytes are reported, the score is empty, the prove does not fail, and the cell is left out of the slice index. A missing score is not treated as 0. A size-goal cell smaller than its reference stays an oracle fault.
Speed references are also run with `-DSWEEP=1`: 2048-byte buffers at offset 1 mod 256, seed `0x1357`, and n in 1, 2, 7, 64, 255, 256, 257, 512, 1024. crc32 and frame-array also check n = 0 and seed `0xACE1` on that image. A miss is a failure of this run. The short `inc l` size references are not swept. They set the speed budget and are scored on the page-aligned buffers only.

## Reference self-check

The reference program is patched and run on both seeds. Published ticks are seed `0x1357`. Kernel bytes are `__code_compiler_size`.

| Task | CPU | ABI | Goal | Ticks | Kernel bytes | Image bytes | Seeds |
| --- | --- | --- | --- | --- | --- | --- | --- |
| byte-sum | z80 | smallc | speed | 6747 | 63 | 1249 | pass |
| byte-sum | z80 | smallc | size | 6200 | 27 | 1213 | pass |
| byte-sum | 8080 | smallc | speed | 6998 | 69 | 1188 | pass |
| byte-sum | 8080 | smallc | size | 6943 | 29 | 1148 | pass |
| byte-sum | 8085 | smallc | speed | 6979 | 64 | 1221 | pass |
| byte-sum | 8085 | smallc | size | 6438 | 24 | 1181 | pass |
| byte-sum | sm83 | smallc | speed | 4696 | 102 | 1336 | pass |
| byte-sum | sm83 | smallc | size | 6276 | 26 | 1260 | pass |
| byte-sum | z80 | zsdcc | speed | 6747 | 63 | 1251 | pass |
| byte-sum | z80 | zsdcc | size | 6194 | 26 | 1214 | pass |
| byte-sum | sm83 | zsdcc | speed | 4696 | 102 | 1333 | pass |
| byte-sum | sm83 | zsdcc | size | 6284 | 27 | 1258 | pass |
| byte-sum | z80 | sdcc1 | speed | 6700 | 57 | 1230 | pass |
| byte-sum | z80 | sdcc1 | size | 6130 | 19 | 1192 | pass |
| screen-copy | z80 | smallc | speed | 5462 | 26 | 1212 | pass |
| screen-copy | z80 | smallc | size | 5462 | 26 | 1212 | pass |
| screen-copy | 8080 | smallc | speed | 6240 | 112 | 1236 | pass |
| screen-copy | 8080 | smallc | size | 9891 | 28 | 1147 | pass |
| screen-copy | 8085 | smallc | speed | 5929 | 96 | 1256 | pass |
| screen-copy | 8085 | smallc | size | 9147 | 24 | 1181 | pass |
| screen-copy | sm83 | smallc | speed | 6844 | 92 | 1331 | pass |
| screen-copy | sm83 | smallc | size | 9224 | 24 | 1258 | pass |
| screen-copy | z80 | zsdcc | speed | 5462 | 26 | 1214 | pass |
| screen-copy | z80 | zsdcc | size | 5462 | 26 | 1214 | pass |
| screen-copy | sm83 | zsdcc | speed | 6844 | 92 | 1328 | pass |
| screen-copy | sm83 | zsdcc | size | 9216 | 23 | 1254 | pass |
| screen-copy | z80 | sdcc1 | speed | 5415 | 20 | 1193 | pass |
| screen-copy | z80 | sdcc1 | size | 5415 | 20 | 1193 | pass |
| serial-out | z80 | smallc | speed | 4646 | 69 | 1255 | pass |
| serial-out | z80 | smallc | size | 8850 | 14 | 1200 | pass |
| serial-out | 8080 | smallc | speed | 8286 | 63 | 1184 | pass |
| serial-out | 8080 | smallc | size | 9350 | 16 | 1135 | pass |
| serial-out | 8085 | smallc | speed | 8036 | 63 | 1222 | pass |
| serial-out | 8085 | smallc | size | 8860 | 16 | 1173 | pass |
| serial-out | sm83 | smallc | speed | 6080 | 77 | 1311 | pass |
| serial-out | sm83 | smallc | size | 8168 | 16 | 1250 | pass |
| serial-out | z80 | zsdcc | speed | 4707 | 79 | 1267 | pass |
| serial-out | z80 | zsdcc | size | 8892 | 17 | 1205 | pass |
| serial-out | sm83 | zsdcc | speed | 6080 | 77 | 1308 | pass |
| serial-out | sm83 | zsdcc | size | 8164 | 16 | 1247 | pass |
| serial-out | z80 | sdcc1 | speed | 4583 | 67 | 1240 | pass |
| serial-out | z80 | sdcc1 | size | 8787 | 12 | 1185 | pass |
| isort | z80 | smallc | speed | 1699002 | 333 | 1646 | pass |
| isort | z80 | smallc | size | 2109143 | 277 | 1570 | pass |
| isort | 8080 | smallc | speed | 1714569 | 328 | 1574 | pass |
| isort | 8080 | smallc | size | 2122758 | 299 | 1525 | pass |
| isort | 8085 | smallc | speed | 1682834 | 331 | 1615 | pass |
| isort | 8085 | smallc | size | 2096479 | 294 | 1558 | pass |
| isort | sm83 | smallc | speed | 1888728 | 315 | 1676 | pass |
| isort | sm83 | smallc | size | 2235336 | 281 | 1622 | pass |
| isort | z80 | zsdcc | speed | 1699002 | 333 | 1648 | pass |
| isort | z80 | zsdcc | size | 2109143 | 277 | 1572 | pass |
| isort | sm83 | zsdcc | speed | 1888728 | 315 | 1673 | pass |
| isort | sm83 | zsdcc | size | 2235336 | 281 | 1619 | pass |
| isort | z80 | sdcc1 | speed | 1698955 | 327 | 1627 | pass |
| isort | z80 | sdcc1 | size | 2109096 | 271 | 1551 | pass |
| huffman | z80 | smallc | speed | 207080 | 176 | 1578 | pass |
| huffman | z80 | smallc | size | 212512 | 156 | 1578 | pass |
| huffman | 8080 | smallc | speed | 221268 | 193 | 1834 | pass |
| huffman | 8080 | smallc | size | 221324 | 173 | 1834 | pass |
| huffman | 8085 | smallc | speed | 206912 | 188 | 1834 | pass |
| huffman | 8085 | smallc | size | 206968 | 168 | 1834 | pass |
| huffman | sm83 | smallc | speed | 241184 | 217 | 1834 | pass |
| huffman | sm83 | smallc | size | 241200 | 197 | 1834 | pass |
| huffman | z80 | zsdcc | speed | 207080 | 176 | 1578 | pass |
| huffman | z80 | zsdcc | size | 212512 | 156 | 1578 | pass |
| huffman | sm83 | zsdcc | speed | 241184 | 217 | 1834 | pass |
| huffman | sm83 | zsdcc | size | 241200 | 197 | 1834 | pass |
| huffman | z80 | sdcc1 | speed | 207033 | 170 | 1578 | pass |
| huffman | z80 | sdcc1 | size | 212465 | 150 | 1578 | pass |
| rle | z80 | smallc | speed | 26148 | 87 | 1532 | pass |
| rle | z80 | smallc | size | 29146 | 80 | 1525 | pass |
| rle | 8080 | smallc | speed | 26486 | 88 | 1466 | pass |
| rle | 8080 | smallc | size | 28316 | 86 | 1464 | pass |
| rle | 8085 | smallc | speed | 25487 | 83 | 1499 | pass |
| rle | 8085 | smallc | size | 27317 | 81 | 1497 | pass |
| rle | sm83 | smallc | speed | 25208 | 79 | 1572 | pass |
| rle | sm83 | smallc | size | 26672 | 77 | 1570 | pass |
| rle | z80 | zsdcc | speed | 26148 | 87 | 1534 | pass |
| rle | z80 | zsdcc | size | 29146 | 80 | 1527 | pass |
| rle | sm83 | zsdcc | speed | 25208 | 79 | 1569 | pass |
| rle | sm83 | zsdcc | size | 26672 | 77 | 1567 | pass |
| rle | z80 | sdcc1 | speed | 26101 | 81 | 1513 | pass |
| rle | z80 | sdcc1 | size | 29099 | 74 | 1506 | pass |
| switch-op | z80 | smallc | speed | 30736 | 100 | 1286 | pass |
| switch-op | z80 | smallc | size | 30736 | 100 | 1286 | pass |
| switch-op | 8080 | smallc | speed | 33195 | 117 | 1236 | pass |
| switch-op | 8080 | smallc | size | 33195 | 117 | 1236 | pass |
| switch-op | 8085 | smallc | speed | 29305 | 112 | 1269 | pass |
| switch-op | 8085 | smallc | size | 29305 | 112 | 1269 | pass |
| switch-op | sm83 | smallc | speed | 28492 | 97 | 1331 | pass |
| switch-op | sm83 | smallc | size | 28492 | 97 | 1331 | pass |
| switch-op | z80 | zsdcc | speed | 30736 | 100 | 1288 | pass |
| switch-op | z80 | zsdcc | size | 30736 | 100 | 1288 | pass |
| switch-op | sm83 | zsdcc | speed | 28492 | 97 | 1328 | pass |
| switch-op | sm83 | zsdcc | size | 28492 | 97 | 1328 | pass |
| switch-op | z80 | sdcc1 | speed | 30689 | 94 | 1267 | pass |
| switch-op | z80 | sdcc1 | size | 30689 | 94 | 1267 | pass |
| indirect | z80 | smallc | speed | 30736 | 100 | 1286 | pass |
| indirect | z80 | smallc | size | 30736 | 100 | 1286 | pass |
| indirect | 8080 | smallc | speed | 33195 | 117 | 1236 | pass |
| indirect | 8080 | smallc | size | 33195 | 117 | 1236 | pass |
| indirect | 8085 | smallc | speed | 29305 | 112 | 1269 | pass |
| indirect | 8085 | smallc | size | 29305 | 112 | 1269 | pass |
| indirect | sm83 | smallc | speed | 28492 | 97 | 1331 | pass |
| indirect | sm83 | smallc | size | 28492 | 97 | 1331 | pass |
| indirect | z80 | zsdcc | speed | 30736 | 100 | 1288 | pass |
| indirect | z80 | zsdcc | size | 30736 | 100 | 1288 | pass |
| indirect | sm83 | zsdcc | speed | 28492 | 97 | 1328 | pass |
| indirect | sm83 | zsdcc | size | 28492 | 97 | 1328 | pass |
| indirect | z80 | sdcc1 | speed | 30689 | 94 | 1267 | pass |
| indirect | z80 | sdcc1 | size | 30689 | 94 | 1267 | pass |
| word-div | z80 | smallc | speed | 155930 | 166 | 1366 | pass |
| word-div | z80 | smallc | size | 209625 | 54 | 1254 | pass |
| word-div | 8080 | smallc | speed | 149517 | 182 | 1317 | pass |
| word-div | 8080 | smallc | size | 217195 | 56 | 1191 | pass |
| word-div | 8085 | smallc | speed | 144891 | 177 | 1350 | pass |
| word-div | 8085 | smallc | size | 208123 | 51 | 1224 | pass |
| word-div | sm83 | smallc | speed | 131172 | 168 | 1416 | pass |
| word-div | sm83 | smallc | size | 184520 | 51 | 1299 | pass |
| word-div | z80 | zsdcc | speed | 155930 | 166 | 1368 | pass |
| word-div | z80 | zsdcc | size | 209625 | 54 | 1256 | pass |
| word-div | sm83 | zsdcc | speed | 131172 | 168 | 1413 | pass |
| word-div | sm83 | zsdcc | size | 184520 | 51 | 1296 | pass |
| word-div | z80 | sdcc1 | speed | 155883 | 160 | 1347 | pass |
| word-div | z80 | sdcc1 | size | 206354 | 43 | 1230 | pass |
| const-div | z80 | smallc | speed | 85409 | 181 | 1367 | pass |
| const-div | z80 | smallc | size | 119057 | 53 | 1255 | pass |
| const-div | 8080 | smallc | speed | 84776 | 194 | 1313 | pass |
| const-div | 8080 | smallc | size | 122291 | 55 | 1192 | pass |
| const-div | 8085 | smallc | speed | 81661 | 189 | 1346 | pass |
| const-div | 8085 | smallc | size | 117085 | 50 | 1225 | pass |
| const-div | sm83 | smallc | speed | 82020 | 181 | 1415 | pass |
| const-div | sm83 | smallc | size | 113012 | 51 | 1301 | pass |
| const-div | z80 | zsdcc | speed | 85409 | 181 | 1369 | pass |
| const-div | z80 | zsdcc | size | 119057 | 53 | 1257 | pass |
| const-div | sm83 | zsdcc | speed | 82020 | 181 | 1412 | pass |
| const-div | sm83 | zsdcc | size | 113012 | 51 | 1298 | pass |
| const-div | z80 | sdcc1 | speed | 85362 | 175 | 1348 | pass |
| const-div | z80 | sdcc1 | size | 119010 | 47 | 1236 | pass |
| hist-rmw | z80 | smallc | speed | 24489 | 42 | 1228 | pass |
| hist-rmw | z80 | smallc | size | 18288 | 31 | 1217 | pass |
| hist-rmw | 8080 | smallc | speed | 23991 | 42 | 1161 | pass |
| hist-rmw | 8080 | smallc | size | 18783 | 33 | 1152 | pass |
| hist-rmw | 8085 | smallc | speed | 24225 | 37 | 1194 | pass |
| hist-rmw | 8085 | smallc | size | 18526 | 28 | 1185 | pass |
| hist-rmw | sm83 | smallc | speed | 22116 | 57 | 1291 | pass |
| hist-rmw | sm83 | smallc | size | 21080 | 30 | 1264 | pass |
| hist-rmw | z80 | zsdcc | speed | 24489 | 42 | 1230 | pass |
| hist-rmw | z80 | zsdcc | size | 18282 | 30 | 1218 | pass |
| hist-rmw | sm83 | zsdcc | speed | 22116 | 57 | 1288 | pass |
| hist-rmw | sm83 | zsdcc | size | 21072 | 29 | 1260 | pass |
| hist-rmw | z80 | sdcc1 | speed | 24442 | 36 | 1209 | pass |
| hist-rmw | z80 | sdcc1 | size | 18218 | 23 | 1196 | pass |
| stride-store | z80 | smallc | speed | 10500 | 73 | 1259 | pass |
| stride-store | z80 | smallc | size | 16396 | 43 | 1229 | pass |
| stride-store | 8080 | smallc | speed | 10257 | 73 | 1192 | pass |
| stride-store | 8080 | smallc | size | 16888 | 45 | 1164 | pass |
| stride-store | 8085 | smallc | speed | 10482 | 68 | 1225 | pass |
| stride-store | 8085 | smallc | size | 15641 | 40 | 1197 | pass |
| stride-store | sm83 | smallc | speed | 11332 | 70 | 1304 | pass |
| stride-store | sm83 | smallc | size | 18184 | 43 | 1277 | pass |
| stride-store | z80 | zsdcc | speed | 10500 | 73 | 1261 | pass |
| stride-store | z80 | zsdcc | size | 16396 | 43 | 1231 | pass |
| stride-store | sm83 | zsdcc | speed | 11332 | 70 | 1301 | pass |
| stride-store | sm83 | zsdcc | size | 18184 | 43 | 1274 | pass |
| stride-store | z80 | sdcc1 | speed | 10453 | 67 | 1240 | pass |
| stride-store | z80 | sdcc1 | size | 16349 | 37 | 1210 | pass |
| lib-memcpy | z80 | smallc | speed | 5465 | 27 | 1213 | pass |
| lib-memcpy | z80 | smallc | size | 5485 | 3 | 1189 | pass |
| lib-memcpy | 8080 | smallc | speed | 8792 | 66 | 1187 | pass |
| lib-memcpy | 8080 | smallc | size | 12155 | 3 | 1122 | pass |
| lib-memcpy | 8085 | smallc | speed | 7301 | 58 | 1217 | pass |
| lib-memcpy | 8085 | smallc | size | 12652 | 3 | 1160 | pass |
| lib-memcpy | sm83 | smallc | speed | 7164 | 67 | 1303 | pass |
| lib-memcpy | sm83 | smallc | size | 14244 | 3 | 1237 | pass |
| lib-memcpy | z80 | zsdcc | speed | 5465 | 27 | 1215 | pass |
| lib-memcpy | z80 | zsdcc | size | 5496 | 3 | 1191 | pass |
| lib-memcpy | sm83 | zsdcc | speed | 7164 | 67 | 1300 | pass |
| lib-memcpy | sm83 | zsdcc | size | 14212 | 3 | 1234 | pass |
| lib-memcpy | z80 | sdcc1 | speed | 5397 | 3 | 1176 | pass |
| lib-memcpy | z80 | sdcc1 | size | 5397 | 3 | 1176 | pass |
| crc32 | z80 | smallc | speed | 157839 | 265 | 1525 | pass |
| crc32 | z80 | smallc | size | 191433 | 85 | 1345 | pass |
| crc32 | 8080 | smallc | speed | 229742 | 309 | 1528 | pass |
| crc32 | 8080 | smallc | size | 302607 | 93 | 1312 | pass |
| crc32 | 8085 | smallc | speed | 201106 | 304 | 1561 | pass |
| crc32 | 8085 | smallc | size | 273230 | 88 | 1345 | pass |
| crc32 | sm83 | smallc | speed | 176660 | 271 | 1597 | pass |
| crc32 | sm83 | smallc | size | 257676 | 96 | 1422 | pass |
| crc32 | z80 | zsdcc | speed | 157839 | 265 | 1527 | pass |
| crc32 | z80 | zsdcc | size | 191433 | 85 | 1347 | pass |
| crc32 | sm83 | zsdcc | speed | 176660 | 271 | 1594 | pass |
| crc32 | sm83 | zsdcc | size | 257676 | 96 | 1419 | pass |
| crc32 | z80 | sdcc1 | speed | 157792 | 259 | 1506 | pass |
| crc32 | z80 | sdcc1 | size | 191386 | 79 | 1326 | pass |
| frame-array | z80 | smallc | speed | 31671 | 84 | 1270 | pass |
| frame-array | z80 | smallc | size | 31671 | 84 | 1270 | pass |
| frame-array | 8080 | smallc | speed | 45488 | 103 | 1222 | pass |
| frame-array | 8080 | smallc | size | 45488 | 103 | 1222 | pass |
| frame-array | 8085 | smallc | speed | 44484 | 98 | 1255 | pass |
| frame-array | 8085 | smallc | size | 44484 | 98 | 1255 | pass |
| frame-array | sm83 | smallc | speed | 45564 | 87 | 1321 | pass |
| frame-array | sm83 | smallc | size | 45564 | 87 | 1321 | pass |
| frame-array | z80 | zsdcc | speed | 31671 | 84 | 1272 | pass |
| frame-array | z80 | zsdcc | size | 31671 | 84 | 1272 | pass |
| frame-array | sm83 | zsdcc | speed | 45564 | 87 | 1318 | pass |
| frame-array | sm83 | zsdcc | size | 45564 | 87 | 1318 | pass |
| frame-array | z80 | sdcc1 | speed | 31624 | 78 | 1251 | pass |
| frame-array | z80 | sdcc1 | size | 31624 | 78 | 1251 | pass |

A reference scored against itself is 100.0 whenever the seeds pass, because the measured ticks and the kernel bytes are the reference.

## Compiler cells

Presets come from `compilers.toml` (the z80-bench table). `minsize` and `size` score against the size reference. `speed` and `aggressive` score against the speed reference. 8080, 8085 and sm83 drop `-fframe-pointer`. zsdcc and uc80 use the zsdcc stack ABI. Upstream sdcc and llvm-z80 use sdcccall(1). sccz80 and 80cc use the smallc ABI. sccz80 and 80cc are built for every CPU. zsdcc is built for z80 and sm83. Upstream sdcc, llvm-z80 and uc80 are z80 only; their 8080, 8085 and sm83 rows are absent. gb-llvm is not a measured compiler.

| Compiler | CPU | Preset | Flags | Task | Checksum | Ref ticks | Ticks | Ref bytes | Kernel bytes | Image bytes | Score | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| sccz80 | z80 | minsize | `-O3` | byte-sum | pass | 6200 | 144366 | 27 | 93 | 1279 | 29.0 | pass |
| sccz80 | z80 | minsize | `-O3` | screen-copy | pass | 5462 | 157162 | 26 | 73 | 1259 | 35.6 | pass |
| sccz80 | z80 | minsize | `-O3` | serial-out | pass | 8850 | 108675 | 14 | 55 | 1241 | 25.5 | pass |
| sccz80 | z80 | minsize | `-O3` | isort | pass | 2109143 | 6462026 | 277 | 695 | 1981 | 39.9 | pass |
| sccz80 | z80 | minsize | `-O3` | huffman | pass | 212512 | 1346032 | 156 | 524 | 1712 | 29.8 | pass |
| sccz80 | z80 | minsize | `-O3` | rle | pass | 29146 | 267766 | 80 | 250 | 1694 | 32.0 | pass |
| sccz80 | z80 | minsize | `-O3` | switch-op | pass | 30736 | 263907 | 100 | 254 | 1440 | 39.4 | pass |
| sccz80 | z80 | minsize | `-O3` | indirect | pass | 30736 | 215238 | 100 | 207 | 1410 | 48.3 | pass |
| sccz80 | z80 | minsize | `-O3` | word-div | pass | 209625 | 495160 | 54 | 144 | 1330 | 37.5 | pass |
| sccz80 | z80 | minsize | `-O3` | const-div | pass | 119057 | 278149 | 53 | 146 | 1332 | 36.3 | pass |
| sccz80 | z80 | minsize | `-O3` | hist-rmw | pass | 18288 | 140198 | 31 | 52 | 1238 | 59.6 | pass |
| sccz80 | z80 | minsize | `-O3` | stride-store | pass | 16396 | 149514 | 43 | 71 | 1257 | 60.6 | pass |
| sccz80 | z80 | minsize | `-O3` | lib-memcpy | pass | 5485 | 5782 | 3 | 17 | 1203 | 17.6 | pass |
| sccz80 | z80 | minsize | `-O3` | crc32 | pass | 191433 | 1099213 | 85 | 267 | 1527 | 31.8 | pass |
| sccz80 | z80 | minsize | `-O3` | frame-array | pass | 31671 | 241597 | 84 | 261 | 1447 | 32.2 | pass |
| sccz80 | z80 | size | `-O2` | byte-sum | pass | 6200 | 144366 | 27 | 93 | 1279 | 29.0 | pass |
| sccz80 | z80 | size | `-O2` | screen-copy | pass | 5462 | 157150 | 26 | 74 | 1260 | 35.1 | pass |
| sccz80 | z80 | size | `-O2` | serial-out | pass | 8850 | 108675 | 14 | 55 | 1241 | 25.5 | pass |
| sccz80 | z80 | size | `-O2` | isort | pass | 2109143 | 6462014 | 277 | 696 | 1982 | 39.8 | pass |
| sccz80 | z80 | size | `-O2` | huffman | pass | 212512 | 1346020 | 156 | 525 | 1713 | 29.7 | pass |
| sccz80 | z80 | size | `-O2` | rle | pass | 29146 | 269459 | 80 | 255 | 1699 | 31.4 | pass |
| sccz80 | z80 | size | `-O2` | switch-op | pass | 30736 | 263907 | 100 | 254 | 1440 | 39.4 | pass |
| sccz80 | z80 | size | `-O2` | indirect | pass | 30736 | 215362 | 100 | 208 | 1411 | 48.1 | pass |
| sccz80 | z80 | size | `-O2` | word-div | pass | 209625 | 495148 | 54 | 145 | 1331 | 37.2 | pass |
| sccz80 | z80 | size | `-O2` | const-div | pass | 119057 | 268555 | 53 | 151 | 1337 | 35.1 | pass |
| sccz80 | z80 | size | `-O2` | hist-rmw | pass | 18288 | 140198 | 31 | 52 | 1238 | 59.6 | pass |
| sccz80 | z80 | size | `-O2` | stride-store | pass | 16396 | 149514 | 43 | 71 | 1257 | 60.6 | pass |
| sccz80 | z80 | size | `-O2` | lib-memcpy | pass | 5485 | 5782 | 3 | 17 | 1203 | 17.6 | pass |
| sccz80 | z80 | size | `-O2` | crc32 | pass | 191433 | 1099185 | 85 | 272 | 1532 | 31.3 | pass |
| sccz80 | z80 | size | `-O2` | frame-array | pass | 31671 | 236374 | 84 | 265 | 1451 | 31.7 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6747 | 110665 | 63 | 112 | 1298 | 6.1 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 5462 | 113336 | 26 | 94 | 1280 | 4.8 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | serial-out | pass | 4646 | 81657 | 69 | 71 | 1257 | 5.7 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | isort | pass | 1699002 | 6394372 | 333 | 814 | 2100 | 26.6 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | huffman | pass | 207080 | 1117726 | 176 | 613 | 1801 | 18.5 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | rle | pass | 26148 | 218256 | 87 | 316 | 1760 | 12.0 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | switch-op | pass | 30736 | 230206 | 100 | 273 | 1459 | 13.4 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | indirect | pass | 30736 | 164755 | 100 | 236 | 1439 | 18.7 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | word-div | pass | 155930 | 434484 | 166 | 186 | 1372 | 35.9 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | const-div | pass | 85409 | 231806 | 181 | 176 | 1362 | 36.8 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | hist-rmw | pass | 24489 | 116665 | 42 | 65 | 1251 | 21.0 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | stride-store | pass | 10500 | 105700 | 73 | 95 | 1281 | 9.9 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | lib-memcpy | pass | 5465 | 5755 | 27 | 22 | 1208 | 95.0 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | crc32 | pass | 157839 | 1092390 | 265 | 282 | 1542 | 14.4 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | frame-array | pass | 31671 | 200869 | 84 | 304 | 1490 | 15.8 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6747 | 110665 | 63 | 112 | 1298 | 6.1 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 5462 | 113336 | 26 | 94 | 1280 | 4.8 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 4646 | 81657 | 69 | 71 | 1257 | 5.7 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | isort | pass | 1699002 | 6394372 | 333 | 814 | 2100 | 26.6 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 207080 | 1117726 | 176 | 613 | 1801 | 18.5 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | rle | pass | 26148 | 216527 | 87 | 314 | 1758 | 12.1 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | switch-op | pass | 30736 | 230206 | 100 | 273 | 1459 | 13.4 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | indirect | pass | 30736 | 164755 | 100 | 236 | 1439 | 18.7 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | word-div | pass | 155930 | 434484 | 166 | 186 | 1372 | 35.9 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | const-div | pass | 85409 | 231806 | 181 | 176 | 1362 | 36.8 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | hist-rmw | pass | 24489 | 116665 | 42 | 65 | 1251 | 21.0 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | stride-store | pass | 10500 | 105700 | 73 | 95 | 1281 | 9.9 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | lib-memcpy | pass | 5465 | 5755 | 27 | 22 | 1208 | 95.0 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | crc32 | pass | 157839 | 1092386 | 265 | 281 | 1541 | 14.4 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | frame-array | pass | 31671 | 200869 | 84 | 304 | 1490 | 15.8 | pass |
| sccz80 | 8080 | minsize | `-O3` | byte-sum | pass | 6943 | 169543 | 29 | 95 | 1214 | 30.5 | pass |
| sccz80 | 8080 | minsize | `-O3` | screen-copy | pass | 9891 | 152457 | 28 | 73 | 1192 | 38.4 | pass |
| sccz80 | 8080 | minsize | `-O3` | serial-out | pass | 9350 | 105207 | 16 | 55 | 1174 | 29.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | isort | pass | 2122758 | 6410062 | 299 | 698 | 1917 | 42.8 | pass |
| sccz80 | 8080 | minsize | `-O3` | huffman | pass | 221324 | 1429350 | 173 | 528 | 1905 | 32.8 | pass |
| sccz80 | 8080 | minsize | `-O3` | rle | pass | 28316 | 282864 | 86 | 249 | 1626 | 34.5 | pass |
| sccz80 | 8080 | minsize | `-O3` | switch-op | pass | 33195 | 257392 | 117 | 254 | 1373 | 46.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | indirect | pass | 33195 | 209549 | 117 | 205 | 1341 | 57.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | word-div | pass | 217195 | 519764 | 56 | 146 | 1265 | 38.4 | pass |
| sccz80 | 8080 | minsize | `-O3` | const-div | pass | 122291 | 291229 | 55 | 151 | 1270 | 36.4 | pass |
| sccz80 | 8080 | minsize | `-O3` | hist-rmw | pass | 18783 | 136978 | 33 | 52 | 1171 | 63.5 | pass |
| sccz80 | 8080 | minsize | `-O3` | stride-store | pass | 16888 | 145058 | 45 | 71 | 1190 | 63.4 | pass |
| sccz80 | 8080 | minsize | `-O3` | lib-memcpy | pass | 12155 | 12451 | 3 | 17 | 1136 | 17.6 | pass |
| sccz80 | 8080 | minsize | `-O3` | crc32 | pass | 302607 | 1487149 | 93 | 263 | 1482 | 35.4 | pass |
| sccz80 | 8080 | minsize | `-O3` | frame-array | pass | 45488 | 276158 | 103 | 264 | 1383 | 39.0 | pass |
| sccz80 | 8080 | size | `-O2` | byte-sum | pass | 6943 | 164356 | 29 | 96 | 1215 | 30.2 | pass |
| sccz80 | 8080 | size | `-O2` | screen-copy | pass | 9891 | 152447 | 28 | 74 | 1193 | 37.8 | pass |
| sccz80 | 8080 | size | `-O2` | serial-out | pass | 9350 | 105207 | 16 | 55 | 1174 | 29.1 | pass |
| sccz80 | 8080 | size | `-O2` | isort | pass | 2122758 | 6410052 | 299 | 699 | 1918 | 42.8 | pass |
| sccz80 | 8080 | size | `-O2` | huffman | pass | 221324 | 1426850 | 173 | 531 | 1908 | 32.6 | pass |
| sccz80 | 8080 | size | `-O2` | rle | pass | 28316 | 282083 | 86 | 255 | 1632 | 33.7 | pass |
| sccz80 | 8080 | size | `-O2` | switch-op | pass | 33195 | 257392 | 117 | 254 | 1373 | 46.1 | pass |
| sccz80 | 8080 | size | `-O2` | indirect | pass | 33195 | 209704 | 117 | 206 | 1342 | 56.8 | pass |
| sccz80 | 8080 | size | `-O2` | word-div | pass | 217195 | 514567 | 56 | 148 | 1267 | 37.8 | pass |
| sccz80 | 8080 | size | `-O2` | const-div | pass | 122291 | 279790 | 55 | 157 | 1276 | 35.0 | pass |
| sccz80 | 8080 | size | `-O2` | hist-rmw | pass | 18783 | 136978 | 33 | 52 | 1171 | 63.5 | pass |
| sccz80 | 8080 | size | `-O2` | stride-store | pass | 16888 | 145058 | 45 | 71 | 1190 | 63.4 | pass |
| sccz80 | 8080 | size | `-O2` | lib-memcpy | pass | 12155 | 12451 | 3 | 17 | 1136 | 17.6 | pass |
| sccz80 | 8080 | size | `-O2` | crc32 | pass | 302607 | 1479462 | 93 | 270 | 1489 | 34.4 | pass |
| sccz80 | 8080 | size | `-O2` | frame-array | pass | 45488 | 262938 | 103 | 271 | 1390 | 38.0 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6998 | 117815 | 69 | 118 | 1237 | 5.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 6240 | 110117 | 112 | 94 | 1213 | 5.7 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | serial-out | pass | 8286 | 79179 | 63 | 71 | 1190 | 10.5 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | isort | pass | 1714569 | 6343373 | 328 | 817 | 2036 | 27.0 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | huffman | pass | 221268 | 1196029 | 193 | 620 | 1997 | 18.5 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | rle | pass | 26486 | 216444 | 88 | 321 | 1698 | 12.2 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | switch-op | pass | 33195 | 224683 | 117 | 273 | 1392 | 14.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | indirect | pass | 33195 | 160550 | 117 | 234 | 1370 | 20.7 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | word-div | pass | 149517 | 442049 | 182 | 192 | 1311 | 33.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | const-div | pass | 84776 | 236155 | 194 | 185 | 1304 | 35.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | hist-rmw | pass | 23991 | 113941 | 42 | 65 | 1184 | 21.1 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | stride-store | pass | 10257 | 102728 | 73 | 95 | 1214 | 10.0 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | lib-memcpy | pass | 8792 | 12424 | 66 | 22 | 1141 | 70.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | crc32 | pass | 229742 | 1452140 | 309 | 284 | 1503 | 15.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | frame-array | pass | 45488 | 206404 | 103 | 316 | 1435 | 22.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6998 | 117815 | 69 | 118 | 1237 | 5.9 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 6240 | 110117 | 112 | 94 | 1213 | 5.7 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 8286 | 79179 | 63 | 71 | 1190 | 10.5 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | isort | pass | 1714569 | 6343373 | 328 | 817 | 2036 | 27.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 221268 | 1196029 | 193 | 620 | 1997 | 18.5 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | rle | pass | 26486 | 214715 | 88 | 319 | 1696 | 12.3 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | switch-op | pass | 33195 | 224683 | 117 | 273 | 1392 | 14.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | indirect | pass | 33195 | 160550 | 117 | 234 | 1370 | 20.7 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | word-div | pass | 149517 | 442049 | 182 | 192 | 1311 | 33.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | const-div | pass | 84776 | 236155 | 194 | 185 | 1304 | 35.9 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | hist-rmw | pass | 23991 | 113941 | 42 | 65 | 1184 | 21.1 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | stride-store | pass | 10257 | 102728 | 73 | 95 | 1214 | 10.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | lib-memcpy | pass | 8792 | 12424 | 66 | 22 | 1141 | 70.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | crc32 | pass | 229742 | 1452135 | 309 | 283 | 1502 | 15.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | frame-array | pass | 45488 | 206404 | 103 | 316 | 1435 | 22.0 | pass |
| sccz80 | 8085 | minsize | `-O3` | byte-sum | pass | 6438 | 78461 | 24 | 82 | 1239 | 29.3 | pass |
| sccz80 | 8085 | minsize | `-O3` | screen-copy | pass | 9147 | 75723 | 24 | 62 | 1219 | 38.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | serial-out | pass | 8860 | 55855 | 16 | 44 | 1201 | 36.4 | pass |
| sccz80 | 8085 | minsize | `-O3` | isort | pass | 2096479 | 5628110 | 294 | 672 | 1929 | 43.8 | pass |
| sccz80 | 8085 | minsize | `-O3` | huffman | pass | 206968 | 925858 | 168 | 486 | 1901 | 34.6 | pass |
| sccz80 | 8085 | minsize | `-O3` | rle | pass | 27317 | 180028 | 81 | 228 | 1643 | 35.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | switch-op | pass | 29305 | 196525 | 112 | 247 | 1404 | 45.3 | pass |
| sccz80 | 8085 | minsize | `-O3` | indirect | pass | 29305 | 124235 | 112 | 197 | 1371 | 56.9 | pass |
| sccz80 | 8085 | minsize | `-O3` | word-div | pass | 208123 | 360241 | 51 | 121 | 1278 | 42.1 | pass |
| sccz80 | 8085 | minsize | `-O3` | const-div | pass | 117085 | 185487 | 50 | 116 | 1273 | 43.1 | pass |
| sccz80 | 8085 | minsize | `-O3` | hist-rmw | pass | 18526 | 70428 | 28 | 51 | 1208 | 54.9 | pass |
| sccz80 | 8085 | minsize | `-O3` | stride-store | pass | 15641 | 68334 | 40 | 62 | 1219 | 64.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | lib-memcpy | pass | 12652 | 12796 | 3 | 19 | 1176 | 15.8 | pass |
| sccz80 | 8085 | minsize | `-O3` | crc32 | pass | 273230 | 1379668 | 88 | 230 | 1487 | 38.3 | pass |
| sccz80 | 8085 | minsize | `-O3` | frame-array | pass | 44484 | 150606 | 98 | 215 | 1372 | 45.6 | pass |
| sccz80 | 8085 | size | `-O2` | byte-sum | pass | 6438 | 78461 | 24 | 82 | 1239 | 29.3 | pass |
| sccz80 | 8085 | size | `-O2` | screen-copy | pass | 9147 | 75723 | 24 | 62 | 1219 | 38.7 | pass |
| sccz80 | 8085 | size | `-O2` | serial-out | pass | 8860 | 55855 | 16 | 44 | 1201 | 36.4 | pass |
| sccz80 | 8085 | size | `-O2` | isort | pass | 2096479 | 5628110 | 294 | 672 | 1929 | 43.8 | pass |
| sccz80 | 8085 | size | `-O2` | huffman | pass | 206968 | 925858 | 168 | 486 | 1901 | 34.6 | pass |
| sccz80 | 8085 | size | `-O2` | rle | pass | 27317 | 181757 | 81 | 230 | 1645 | 35.2 | pass |
| sccz80 | 8085 | size | `-O2` | switch-op | pass | 29305 | 196525 | 112 | 247 | 1404 | 45.3 | pass |
| sccz80 | 8085 | size | `-O2` | indirect | pass | 29305 | 124359 | 112 | 198 | 1372 | 56.6 | pass |
| sccz80 | 8085 | size | `-O2` | word-div | pass | 208123 | 360241 | 51 | 121 | 1278 | 42.1 | pass |
| sccz80 | 8085 | size | `-O2` | const-div | pass | 117085 | 185487 | 50 | 116 | 1273 | 43.1 | pass |
| sccz80 | 8085 | size | `-O2` | hist-rmw | pass | 18526 | 70428 | 28 | 51 | 1208 | 54.9 | pass |
| sccz80 | 8085 | size | `-O2` | stride-store | pass | 15641 | 68334 | 40 | 62 | 1219 | 64.5 | pass |
| sccz80 | 8085 | size | `-O2` | lib-memcpy | pass | 12652 | 12796 | 3 | 19 | 1176 | 15.8 | pass |
| sccz80 | 8085 | size | `-O2` | crc32 | pass | 273230 | 1379676 | 88 | 232 | 1489 | 37.9 | pass |
| sccz80 | 8085 | size | `-O2` | frame-array | pass | 44484 | 150606 | 98 | 215 | 1372 | 45.6 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6979 | 78461 | 64 | 82 | 1239 | 8.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 5929 | 75723 | 96 | 62 | 1219 | 7.8 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | serial-out | pass | 8036 | 55855 | 63 | 44 | 1201 | 14.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | isort | pass | 1682834 | 5628110 | 331 | 672 | 1929 | 29.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | huffman | pass | 206912 | 924514 | 188 | 484 | 1899 | 22.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | rle | pass | 25487 | 175380 | 83 | 234 | 1649 | 14.5 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | switch-op | pass | 29305 | 196525 | 112 | 247 | 1404 | 14.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | indirect | pass | 29305 | 124235 | 112 | 197 | 1371 | 23.6 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | word-div | pass | 144891 | 360241 | 177 | 121 | 1278 | 40.2 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | const-div | pass | 81661 | 185487 | 189 | 116 | 1273 | 44.0 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | hist-rmw | pass | 24225 | 70428 | 37 | 51 | 1208 | 34.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | stride-store | pass | 10482 | 68334 | 68 | 62 | 1219 | 15.3 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | lib-memcpy | pass | 7301 | 12796 | 58 | 19 | 1176 | 57.1 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | crc32 | pass | 201106 | 1379672 | 304 | 231 | 1488 | 14.6 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | frame-array | pass | 44484 | 150606 | 98 | 215 | 1372 | 29.5 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6979 | 78461 | 64 | 82 | 1239 | 8.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 5929 | 75723 | 96 | 62 | 1219 | 7.8 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 8036 | 55855 | 63 | 44 | 1201 | 14.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | isort | pass | 1682834 | 5628110 | 331 | 672 | 1929 | 29.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 206912 | 924514 | 188 | 484 | 1899 | 22.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | rle | pass | 25487 | 173651 | 83 | 232 | 1647 | 14.7 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | switch-op | pass | 29305 | 196525 | 112 | 247 | 1404 | 14.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | indirect | pass | 29305 | 124235 | 112 | 197 | 1371 | 23.6 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | word-div | pass | 144891 | 360241 | 177 | 121 | 1278 | 40.2 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | const-div | pass | 81661 | 185487 | 189 | 116 | 1273 | 44.0 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | hist-rmw | pass | 24225 | 70428 | 37 | 51 | 1208 | 34.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | stride-store | pass | 10482 | 68334 | 68 | 62 | 1219 | 15.3 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | lib-memcpy | pass | 7301 | 12796 | 58 | 19 | 1176 | 57.1 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | crc32 | pass | 201106 | 1379668 | 304 | 230 | 1487 | 14.6 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | frame-array | pass | 44484 | 150606 | 98 | 215 | 1372 | 29.5 | pass |
| sccz80 | sm83 | minsize | `-O3` | byte-sum | pass | 6276 | 85564 | 26 | 91 | 1325 | 28.6 | pass |
| sccz80 | sm83 | minsize | `-O3` | screen-copy | pass | 9224 | 108288 | 24 | 70 | 1304 | 34.3 | pass |
| sccz80 | sm83 | minsize | `-O3` | serial-out | pass | 8168 | 79464 | 16 | 46 | 1280 | 34.8 | pass |
| sccz80 | sm83 | minsize | `-O3` | isort | pass | 2235336 | 7429944 | 281 | 733 | 2067 | 38.3 | pass |
| sccz80 | sm83 | minsize | `-O3` | huffman | pass | 241200 | 1249764 | 197 | 527 | 2019 | 37.4 | pass |
| sccz80 | sm83 | minsize | `-O3` | rle | pass | 26672 | 310724 | 77 | 283 | 1775 | 27.2 | pass |
| sccz80 | sm83 | minsize | `-O3` | switch-op | pass | 28492 | 269308 | 97 | 237 | 1471 | 40.9 | pass |
| sccz80 | sm83 | minsize | `-O3` | indirect | pass | 28492 | 161484 | 97 | 224 | 1475 | 43.3 | pass |
| sccz80 | sm83 | minsize | `-O3` | word-div | pass | 184520 | 431968 | 51 | 141 | 1375 | 36.2 | pass |
| sccz80 | sm83 | minsize | `-O3` | const-div | pass | 113012 | 275964 | 51 | 143 | 1377 | 35.7 | pass |
| sccz80 | sm83 | minsize | `-O3` | hist-rmw | pass | 21080 | 100212 | 30 | 58 | 1292 | 51.7 | pass |
| sccz80 | sm83 | minsize | `-O3` | stride-store | pass | 18184 | 114240 | 43 | 75 | 1309 | 57.3 | pass |
| sccz80 | sm83 | minsize | `-O3` | lib-memcpy | pass | 14244 | 14472 | 3 | 25 | 1259 | 12.0 | pass |
| sccz80 | sm83 | minsize | `-O3` | crc32 | pass | 257676 | 1162660 | 96 | 244 | 1570 | 39.3 | pass |
| sccz80 | sm83 | minsize | `-O3` | frame-array | pass | 45564 | 200208 | 87 | 246 | 1480 | 35.4 | pass |
| sccz80 | sm83 | size | `-O2` | byte-sum | pass | 6276 | 85476 | 26 | 89 | 1323 | 29.2 | pass |
| sccz80 | sm83 | size | `-O2` | screen-copy | pass | 9224 | 88396 | 24 | 66 | 1300 | 36.4 | pass |
| sccz80 | sm83 | size | `-O2` | serial-out | pass | 8168 | 59624 | 16 | 43 | 1277 | 37.2 | pass |
| sccz80 | sm83 | size | `-O2` | isort | pass | 2235336 | 7361856 | 281 | 704 | 2038 | 39.9 | pass |
| sccz80 | sm83 | size | `-O2` | huffman | pass | 241200 | 1146968 | 197 | 518 | 2010 | 38.0 | pass |
| sccz80 | sm83 | size | `-O2` | rle | pass | 26672 | 235536 | 77 | 272 | 1764 | 28.3 | pass |
| sccz80 | sm83 | size | `-O2` | switch-op | pass | 28492 | 251452 | 97 | 236 | 1470 | 41.1 | pass |
| sccz80 | sm83 | size | `-O2` | indirect | pass | 28492 | 141644 | 97 | 221 | 1472 | 43.9 | pass |
| sccz80 | sm83 | size | `-O2` | word-div | pass | 184520 | 424860 | 51 | 135 | 1369 | 37.8 | pass |
| sccz80 | sm83 | size | `-O2` | const-div | pass | 113012 | 246304 | 51 | 137 | 1371 | 37.2 | pass |
| sccz80 | sm83 | size | `-O2` | hist-rmw | pass | 21080 | 80372 | 30 | 55 | 1289 | 54.5 | pass |
| sccz80 | sm83 | size | `-O2` | stride-store | pass | 18184 | 74588 | 43 | 68 | 1302 | 63.2 | pass |
| sccz80 | sm83 | size | `-O2` | lib-memcpy | pass | 14244 | 14420 | 3 | 24 | 1258 | 12.5 | pass |
| sccz80 | sm83 | size | `-O2` | crc32 | pass | 257676 | 1162424 | 96 | 241 | 1567 | 39.8 | pass |
| sccz80 | sm83 | size | `-O2` | frame-array | pass | 45564 | 190872 | 87 | 237 | 1471 | 36.7 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 4696 | 85476 | 102 | 89 | 1323 | 5.5 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 6844 | 88396 | 92 | 66 | 1300 | 7.7 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | serial-out | pass | 6080 | 59624 | 77 | 43 | 1277 | 10.2 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | isort | pass | 1888728 | 7360788 | 315 | 702 | 2036 | 25.7 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | huffman | pass | 241184 | 1082048 | 217 | 552 | 2044 | 22.3 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | rle | pass | 25208 | 244504 | 79 | 296 | 1788 | 10.3 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | switch-op | pass | 28492 | 251452 | 97 | 236 | 1470 | 11.3 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | indirect | pass | 28492 | 141644 | 97 | 221 | 1472 | 20.1 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | word-div | pass | 131172 | 424856 | 168 | 134 | 1368 | 30.9 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | const-div | pass | 82020 | 264508 | 181 | 156 | 1390 | 31.0 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | hist-rmw | pass | 22116 | 80372 | 57 | 55 | 1289 | 27.5 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | stride-store | pass | 11332 | 74588 | 70 | 68 | 1302 | 15.2 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | lib-memcpy | pass | 7164 | 14420 | 67 | 24 | 1258 | 49.7 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | crc32 | pass | 176660 | 1162420 | 271 | 240 | 1566 | 15.2 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | frame-array | pass | 45564 | 211484 | 87 | 242 | 1476 | 21.5 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 4696 | 85620 | 102 | 100 | 1334 | 5.5 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 6844 | 88396 | 92 | 66 | 1300 | 7.7 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 6080 | 59624 | 77 | 43 | 1277 | 10.2 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | isort | pass | 1888728 | 7369760 | 315 | 709 | 2043 | 25.6 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 241184 | 1082068 | 217 | 552 | 2044 | 22.3 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | rle | pass | 25208 | 242528 | 79 | 294 | 1786 | 10.4 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | switch-op | pass | 28492 | 251452 | 97 | 236 | 1470 | 11.3 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | indirect | pass | 28492 | 141644 | 97 | 221 | 1472 | 20.1 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | word-div | pass | 131172 | 431916 | 168 | 147 | 1381 | 30.4 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | const-div | pass | 82020 | 268096 | 181 | 169 | 1403 | 30.6 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | hist-rmw | pass | 22116 | 80372 | 57 | 55 | 1289 | 27.5 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | stride-store | pass | 11332 | 74588 | 70 | 68 | 1302 | 15.2 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | lib-memcpy | pass | 7164 | 14420 | 67 | 24 | 1258 | 49.7 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | crc32 | pass | 176660 | 1162560 | 271 | 250 | 1576 | 15.2 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | frame-array | pass | 45564 | 211836 | 87 | 265 | 1499 | 21.5 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6200 | 24528 | 27 | 61 | 1247 | 44.3 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 5462 | 21252 | 26 | 65 | 1251 | 40.0 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8850 | 21193 | 14 | 38 | 1224 | 36.8 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | isort | pass | 2109143 | 3809683 | 277 | 498 | 1784 | 55.6 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | huffman | pass | 212512 | 519517 | 156 | 364 | 1552 | 42.9 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | rle | pass | 29146 | 112860 | 80 | 192 | 1636 | 41.7 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | switch-op | pass | 30736 | 63192 | 100 | 168 | 1354 | 59.5 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | indirect | pass | 30736 | 89107 | 100 | 178 | 1381 | 56.2 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | word-div | pass | 209625 | 310693 | 54 | 114 | 1300 | 47.4 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | const-div | pass | 119057 | 212029 | 53 | 90 | 1276 | 58.9 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | hist-rmw | pass | 18288 | 31913 | 31 | 58 | 1244 | 53.4 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | stride-store | pass | 16396 | 42691 | 43 | 73 | 1259 | 58.9 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | lib-memcpy | pass | 5485 | 5781 | 3 | 19 | 1205 | 15.8 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | crc32 | pass | 191433 | 321420 | 85 | 185 | 1445 | 45.9 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | frame-array | pass | 31671 | 95905 | 84 | 151 | 1337 | 55.6 | pass |
| 80cc | z80 | size | `-O2` | byte-sum | pass | 6200 | 23966 | 27 | 70 | 1256 | 38.6 | pass |
| 80cc | z80 | size | `-O2` | screen-copy | pass | 5462 | 13365 | 26 | 67 | 1253 | 38.8 | pass |
| 80cc | z80 | size | `-O2` | serial-out | pass | 8850 | 20631 | 14 | 47 | 1233 | 29.8 | pass |
| 80cc | z80 | size | `-O2` | isort | pass | 2109143 | 3790205 | 277 | 502 | 1788 | 55.2 | pass |
| 80cc | z80 | size | `-O2` | huffman | pass | 212512 | 515747 | 156 | 376 | 1564 | 41.5 | pass |
| 80cc | z80 | size | `-O2` | rle | pass | 29146 | 109733 | 80 | 197 | 1641 | 40.6 | pass |
| 80cc | z80 | size | `-O2` | switch-op | pass | 30736 | 62388 | 100 | 175 | 1361 | 57.1 | pass |
| 80cc | z80 | size | `-O2` | indirect | pass | 30736 | 88614 | 100 | 180 | 1383 | 55.6 | pass |
| 80cc | z80 | size | `-O2` | word-div | pass | 209625 | 308022 | 54 | 118 | 1304 | 45.8 | pass |
| 80cc | z80 | size | `-O2` | const-div | pass | 119057 | 182656 | 53 | 106 | 1292 | 50.0 | pass |
| 80cc | z80 | size | `-O2` | hist-rmw | pass | 18288 | 31351 | 31 | 67 | 1253 | 46.3 | pass |
| 80cc | z80 | size | `-O2` | stride-store | pass | 16396 | 42198 | 43 | 75 | 1261 | 57.3 | pass |
| 80cc | z80 | size | `-O2` | lib-memcpy | pass | 5485 | 5700 | 3 | 34 | 1220 | 8.8 | pass |
| 80cc | z80 | size | `-O2` | crc32 | pass | 191433 | 305577 | 85 | 192 | 1452 | 44.3 | pass |
| 80cc | z80 | size | `-O2` | frame-array | pass | 31671 | 95412 | 84 | 153 | 1339 | 54.9 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | byte-sum | pass | 6747 | 23966 | 63 | 70 | 1256 | 28.2 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | screen-copy | pass | 5462 | 13365 | 26 | 67 | 1253 | 40.9 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | serial-out | pass | 4646 | 20631 | 69 | 47 | 1233 | 22.5 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | isort | pass | 1699002 | 3790205 | 333 | 502 | 1788 | 44.8 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | huffman | pass | 207080 | 515747 | 176 | 376 | 1564 | 40.2 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | rle | pass | 26148 | 109733 | 87 | 197 | 1641 | 23.8 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | switch-op | pass | 30736 | 62388 | 100 | 175 | 1361 | 49.3 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | indirect | pass | 30736 | 88614 | 100 | 180 | 1383 | 34.7 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | word-div | pass | 155930 | 308022 | 166 | 118 | 1304 | 50.6 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | const-div | pass | 85409 | 182656 | 181 | 106 | 1292 | 46.8 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | hist-rmw | pass | 24489 | 31351 | 42 | 67 | 1253 | 78.1 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | stride-store | pass | 10500 | 42198 | 73 | 75 | 1261 | 24.9 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | lib-memcpy | pass | 5465 | 5700 | 27 | 34 | 1220 | 95.9 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | crc32 | pass | 157839 | 305577 | 265 | 192 | 1452 | 51.7 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | frame-array | pass | 31671 | 95412 | 84 | 153 | 1339 | 33.2 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | byte-sum | pass | 6747 | 23966 | 63 | 70 | 1256 | 28.2 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | screen-copy | pass | 5462 | 13365 | 26 | 67 | 1253 | 40.9 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | serial-out | pass | 4646 | 20631 | 69 | 47 | 1233 | 22.5 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | isort | pass | 1699002 | 3790205 | 333 | 502 | 1788 | 44.8 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | huffman | pass | 207080 | 515747 | 176 | 376 | 1564 | 40.2 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | rle | pass | 26148 | 109733 | 87 | 197 | 1641 | 23.8 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | switch-op | pass | 30736 | 62388 | 100 | 175 | 1361 | 49.3 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | indirect | pass | 30736 | 88614 | 100 | 180 | 1383 | 34.7 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | word-div | pass | 155930 | 308022 | 166 | 118 | 1304 | 50.6 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | const-div | pass | 85409 | 182656 | 181 | 106 | 1292 | 46.8 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | hist-rmw | pass | 24489 | 31351 | 42 | 67 | 1253 | 78.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | stride-store | pass | 10500 | 42198 | 73 | 75 | 1261 | 24.9 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | lib-memcpy | pass | 5465 | 5700 | 27 | 34 | 1220 | 95.9 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | crc32 | pass | 157839 | 305577 | 265 | 192 | 1452 | 51.7 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | frame-array | pass | 31671 | 95412 | 84 | 153 | 1339 | 33.2 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6943 | 24029 | 29 | 63 | 1182 | 46.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9891 | 21141 | 28 | 72 | 1191 | 38.9 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | serial-out | pass | 9350 | 20946 | 16 | 40 | 1159 | 40.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | isort | pass | 2122758 | 4070807 | 299 | 548 | 1767 | 54.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | huffman | pass | 221324 | 614769 | 173 | 477 | 1854 | 36.3 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | rle | pass | 28316 | 118274 | 86 | 228 | 1605 | 37.7 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | switch-op | pass | 33195 | 65983 | 117 | 181 | 1300 | 64.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | indirect | pass | 33195 | 101369 | 117 | 180 | 1316 | 65.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | word-div | pass | 217195 | 340794 | 56 | 141 | 1260 | 39.7 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | const-div | pass | 122291 | 212033 | 55 | 93 | 1212 | 59.1 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | hist-rmw | pass | 18783 | 42682 | 33 | 45 | 1164 | 73.3 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | stride-store | pass | 16888 | 66659 | 45 | 74 | 1193 | 60.8 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | lib-memcpy | pass | 12155 | 12448 | 3 | 19 | 1138 | 15.8 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | crc32 | pass | 302607 | 373961 | 93 | 211 | 1430 | 44.1 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | frame-array | pass | 45488 | 124620 | 103 | 194 | 1313 | 53.1 | pass |
| 80cc | 8080 | size | `-O2` | byte-sum | pass | 6943 | 23960 | 29 | 70 | 1189 | 41.4 | pass |
| 80cc | 8080 | size | `-O2` | screen-copy | pass | 9891 | 13358 | 28 | 67 | 1186 | 41.8 | pass |
| 80cc | 8080 | size | `-O2` | serial-out | pass | 9350 | 20877 | 16 | 47 | 1166 | 34.0 | pass |
| 80cc | 8080 | size | `-O2` | isort | pass | 2122758 | 4053809 | 299 | 571 | 1790 | 52.4 | pass |
| 80cc | 8080 | size | `-O2` | huffman | pass | 221324 | 727291 | 173 | 593 | 1970 | 29.2 | pass |
| 80cc | 8080 | size | `-O2` | rle | pass | 28316 | 118274 | 86 | 228 | 1605 | 37.7 | pass |
| 80cc | 8080 | size | `-O2` | switch-op | pass | 33195 | 65914 | 117 | 188 | 1307 | 62.2 | pass |
| 80cc | 8080 | size | `-O2` | indirect | pass | 33195 | 93465 | 117 | 184 | 1320 | 63.6 | pass |
| 80cc | 8080 | size | `-O2` | word-div | pass | 217195 | 334125 | 56 | 146 | 1265 | 38.4 | pass |
| 80cc | 8080 | size | `-O2` | const-div | pass | 122291 | 194909 | 55 | 122 | 1241 | 45.1 | pass |
| 80cc | 8080 | size | `-O2` | hist-rmw | pass | 18783 | 35944 | 33 | 57 | 1176 | 57.9 | pass |
| 80cc | 8080 | size | `-O2` | stride-store | pass | 16888 | 66632 | 45 | 79 | 1198 | 57.0 | pass |
| 80cc | 8080 | size | `-O2` | lib-memcpy | pass | 12155 | 12367 | 3 | 34 | 1153 | 8.8 | pass |
| 80cc | 8080 | size | `-O2` | crc32 | pass | 302607 | 373881 | 93 | 229 | 1448 | 40.6 | pass |
| 80cc | 8080 | size | `-O2` | frame-array | pass | 45488 | 126884 | 103 | 207 | 1326 | 49.8 | pass |
| 80cc | 8080 | speed | `-O2` | byte-sum | pass | 6998 | 23960 | 69 | 70 | 1189 | 29.2 | pass |
| 80cc | 8080 | speed | `-O2` | screen-copy | pass | 6240 | 13358 | 112 | 67 | 1186 | 46.7 | pass |
| 80cc | 8080 | speed | `-O2` | serial-out | pass | 8286 | 20877 | 63 | 47 | 1166 | 39.7 | pass |
| 80cc | 8080 | speed | `-O2` | isort | pass | 1714569 | 4053809 | 328 | 571 | 1790 | 42.3 | pass |
| 80cc | 8080 | speed | `-O2` | huffman | pass | 221268 | 727291 | 193 | 593 | 1970 | 30.4 | pass |
| 80cc | 8080 | speed | `-O2` | rle | pass | 26486 | 118274 | 88 | 228 | 1605 | 22.4 | pass |
| 80cc | 8080 | speed | `-O2` | switch-op | pass | 33195 | 65914 | 117 | 188 | 1307 | 50.4 | pass |
| 80cc | 8080 | speed | `-O2` | indirect | pass | 33195 | 93465 | 117 | 184 | 1320 | 35.5 | pass |
| 80cc | 8080 | speed | `-O2` | word-div | pass | 149517 | 334125 | 182 | 146 | 1265 | 44.7 | pass |
| 80cc | 8080 | speed | `-O2` | const-div | pass | 84776 | 194909 | 194 | 122 | 1241 | 43.5 | pass |
| 80cc | 8080 | speed | `-O2` | hist-rmw | pass | 23991 | 35944 | 42 | 57 | 1176 | 66.7 | pass |
| 80cc | 8080 | speed | `-O2` | stride-store | pass | 10257 | 66632 | 73 | 79 | 1198 | 15.4 | pass |
| 80cc | 8080 | speed | `-O2` | lib-memcpy | pass | 8792 | 12367 | 66 | 34 | 1153 | 71.1 | pass |
| 80cc | 8080 | speed | `-O2` | crc32 | pass | 229742 | 373881 | 309 | 229 | 1448 | 61.4 | pass |
| 80cc | 8080 | speed | `-O2` | frame-array | pass | 45488 | 126884 | 103 | 207 | 1326 | 35.9 | pass |
| 80cc | 8080 | aggressive | `-O3` | byte-sum | pass | 6998 | 23960 | 69 | 70 | 1189 | 29.2 | pass |
| 80cc | 8080 | aggressive | `-O3` | screen-copy | pass | 6240 | 13358 | 112 | 67 | 1186 | 46.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | serial-out | pass | 8286 | 20877 | 63 | 47 | 1166 | 39.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | isort | pass | 1714569 | 4053809 | 328 | 571 | 1790 | 42.3 | pass |
| 80cc | 8080 | aggressive | `-O3` | huffman | pass | 221268 | 727291 | 193 | 593 | 1970 | 30.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | rle | pass | 26486 | 118274 | 88 | 228 | 1605 | 22.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | switch-op | pass | 33195 | 65914 | 117 | 188 | 1307 | 50.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | indirect | pass | 33195 | 93465 | 117 | 184 | 1320 | 35.5 | pass |
| 80cc | 8080 | aggressive | `-O3` | word-div | pass | 149517 | 334125 | 182 | 146 | 1265 | 44.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | const-div | pass | 84776 | 194909 | 194 | 122 | 1241 | 43.5 | pass |
| 80cc | 8080 | aggressive | `-O3` | hist-rmw | pass | 23991 | 35944 | 42 | 57 | 1176 | 66.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | stride-store | pass | 10257 | 66632 | 73 | 79 | 1198 | 15.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | lib-memcpy | pass | 8792 | 12367 | 66 | 34 | 1153 | 71.1 | pass |
| 80cc | 8080 | aggressive | `-O3` | crc32 | pass | 229742 | 373881 | 309 | 229 | 1448 | 61.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | frame-array | pass | 45488 | 126884 | 103 | 207 | 1326 | 35.9 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6438 | 22441 | 24 | 56 | 1213 | 42.9 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9147 | 18771 | 24 | 57 | 1214 | 42.1 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8860 | 20605 | 16 | 39 | 1196 | 41.0 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | isort | pass | 2096479 | 3598952 | 294 | 479 | 1736 | 61.4 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | huffman | pass | 206968 | 541739 | 168 | 384 | 1799 | 43.8 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | rle | pass | 27317 | 110726 | 81 | 200 | 1615 | 40.5 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | switch-op | pass | 29305 | 61491 | 112 | 168 | 1325 | 66.7 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | indirect | pass | 29305 | 82350 | 112 | 157 | 1331 | 71.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | word-div | pass | 208123 | 303998 | 51 | 115 | 1272 | 44.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | const-div | pass | 117085 | 164394 | 50 | 78 | 1235 | 64.1 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | hist-rmw | pass | 18526 | 35178 | 28 | 46 | 1203 | 60.9 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | stride-store | pass | 15641 | 52738 | 40 | 56 | 1213 | 71.4 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | lib-memcpy | pass | 12652 | 12796 | 3 | 19 | 1176 | 15.8 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | crc32 | pass | 273230 | 322274 | 88 | 194 | 1451 | 45.4 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | frame-array | pass | 44484 | 109026 | 98 | 171 | 1328 | 57.3 | pass |
| 80cc | 8085 | size | `-O2` | byte-sum | pass | 6438 | 22441 | 24 | 56 | 1213 | 42.9 | pass |
| 80cc | 8085 | size | `-O2` | screen-copy | pass | 9147 | 13315 | 24 | 55 | 1212 | 43.6 | pass |
| 80cc | 8085 | size | `-O2` | serial-out | pass | 8860 | 20605 | 16 | 39 | 1196 | 41.0 | pass |
| 80cc | 8085 | size | `-O2` | isort | pass | 2096479 | 3622448 | 294 | 481 | 1738 | 61.1 | pass |
| 80cc | 8085 | size | `-O2` | huffman | pass | 206968 | 562096 | 168 | 414 | 1829 | 40.6 | pass |
| 80cc | 8085 | size | `-O2` | rle | pass | 27317 | 110726 | 81 | 200 | 1615 | 40.5 | pass |
| 80cc | 8085 | size | `-O2` | switch-op | pass | 29305 | 61491 | 112 | 168 | 1325 | 66.7 | pass |
| 80cc | 8085 | size | `-O2` | indirect | pass | 29305 | 82350 | 112 | 157 | 1331 | 71.3 | pass |
| 80cc | 8085 | size | `-O2` | word-div | pass | 208123 | 303998 | 51 | 115 | 1272 | 44.3 | pass |
| 80cc | 8085 | size | `-O2` | const-div | pass | 117085 | 164394 | 50 | 78 | 1235 | 64.1 | pass |
| 80cc | 8085 | size | `-O2` | hist-rmw | pass | 18526 | 35178 | 28 | 46 | 1203 | 60.9 | pass |
| 80cc | 8085 | size | `-O2` | stride-store | pass | 15641 | 52738 | 40 | 56 | 1213 | 71.4 | pass |
| 80cc | 8085 | size | `-O2` | lib-memcpy | pass | 12652 | 12796 | 3 | 19 | 1176 | 15.8 | pass |
| 80cc | 8085 | size | `-O2` | crc32 | pass | 273230 | 322274 | 88 | 194 | 1451 | 45.4 | pass |
| 80cc | 8085 | size | `-O2` | frame-array | pass | 44484 | 109026 | 98 | 171 | 1328 | 57.3 | pass |
| 80cc | 8085 | speed | `-O2` | byte-sum | pass | 6979 | 22441 | 64 | 56 | 1213 | 31.1 | pass |
| 80cc | 8085 | speed | `-O2` | screen-copy | pass | 5929 | 13315 | 96 | 55 | 1212 | 44.5 | pass |
| 80cc | 8085 | speed | `-O2` | serial-out | pass | 8036 | 20605 | 63 | 39 | 1196 | 39.0 | pass |
| 80cc | 8085 | speed | `-O2` | isort | pass | 1682834 | 3622448 | 331 | 481 | 1738 | 46.5 | pass |
| 80cc | 8085 | speed | `-O2` | huffman | pass | 206912 | 562096 | 188 | 414 | 1829 | 36.8 | pass |
| 80cc | 8085 | speed | `-O2` | rle | pass | 25487 | 110726 | 83 | 200 | 1615 | 23.0 | pass |
| 80cc | 8085 | speed | `-O2` | switch-op | pass | 29305 | 61491 | 112 | 168 | 1325 | 47.7 | pass |
| 80cc | 8085 | speed | `-O2` | indirect | pass | 29305 | 82350 | 112 | 157 | 1331 | 35.6 | pass |
| 80cc | 8085 | speed | `-O2` | word-div | pass | 144891 | 303998 | 177 | 115 | 1272 | 47.7 | pass |
| 80cc | 8085 | speed | `-O2` | const-div | pass | 81661 | 164394 | 189 | 78 | 1235 | 49.7 | pass |
| 80cc | 8085 | speed | `-O2` | hist-rmw | pass | 24225 | 35178 | 37 | 46 | 1203 | 68.9 | pass |
| 80cc | 8085 | speed | `-O2` | stride-store | pass | 10482 | 52738 | 68 | 56 | 1213 | 19.9 | pass |
| 80cc | 8085 | speed | `-O2` | lib-memcpy | pass | 7301 | 12796 | 58 | 19 | 1176 | 57.1 | pass |
| 80cc | 8085 | speed | `-O2` | crc32 | pass | 201106 | 322274 | 304 | 194 | 1451 | 62.4 | pass |
| 80cc | 8085 | speed | `-O2` | frame-array | pass | 44484 | 109026 | 98 | 171 | 1328 | 40.8 | pass |
| 80cc | 8085 | aggressive | `-O3` | byte-sum | pass | 6979 | 22441 | 64 | 56 | 1213 | 31.1 | pass |
| 80cc | 8085 | aggressive | `-O3` | screen-copy | pass | 5929 | 13315 | 96 | 55 | 1212 | 44.5 | pass |
| 80cc | 8085 | aggressive | `-O3` | serial-out | pass | 8036 | 20605 | 63 | 39 | 1196 | 39.0 | pass |
| 80cc | 8085 | aggressive | `-O3` | isort | pass | 1682834 | 3622448 | 331 | 481 | 1738 | 46.5 | pass |
| 80cc | 8085 | aggressive | `-O3` | huffman | pass | 206912 | 562096 | 188 | 414 | 1829 | 36.8 | pass |
| 80cc | 8085 | aggressive | `-O3` | rle | pass | 25487 | 110726 | 83 | 200 | 1615 | 23.0 | pass |
| 80cc | 8085 | aggressive | `-O3` | switch-op | pass | 29305 | 61491 | 112 | 168 | 1325 | 47.7 | pass |
| 80cc | 8085 | aggressive | `-O3` | indirect | pass | 29305 | 82350 | 112 | 157 | 1331 | 35.6 | pass |
| 80cc | 8085 | aggressive | `-O3` | word-div | pass | 144891 | 303998 | 177 | 115 | 1272 | 47.7 | pass |
| 80cc | 8085 | aggressive | `-O3` | const-div | pass | 81661 | 164394 | 189 | 78 | 1235 | 49.7 | pass |
| 80cc | 8085 | aggressive | `-O3` | hist-rmw | pass | 24225 | 35178 | 37 | 46 | 1203 | 68.9 | pass |
| 80cc | 8085 | aggressive | `-O3` | stride-store | pass | 10482 | 52738 | 68 | 56 | 1213 | 19.9 | pass |
| 80cc | 8085 | aggressive | `-O3` | lib-memcpy | pass | 7301 | 12796 | 58 | 19 | 1176 | 57.1 | pass |
| 80cc | 8085 | aggressive | `-O3` | crc32 | pass | 201106 | 322274 | 304 | 194 | 1451 | 62.4 | pass |
| 80cc | 8085 | aggressive | `-O3` | frame-array | pass | 44484 | 109026 | 98 | 171 | 1328 | 40.8 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6276 | 24236 | 26 | 58 | 1292 | 44.8 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9224 | 21336 | 24 | 63 | 1297 | 38.1 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8168 | 23152 | 16 | 39 | 1273 | 41.0 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | isort | pass | 2235336 | 4443248 | 281 | 534 | 1868 | 52.6 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | huffman | pass | 241200 | 603176 | 197 | 413 | 1905 | 47.7 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | rle | pass | 26672 | 140192 | 77 | 225 | 1717 | 34.2 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | switch-op | pass | 28492 | 63572 | 97 | 152 | 1386 | 63.8 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | indirect | pass | 28492 | 92536 | 97 | 158 | 1409 | 61.4 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | word-div | pass | 184520 | 360616 | 51 | 112 | 1346 | 45.5 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | const-div | pass | 113012 | 203328 | 51 | 96 | 1330 | 53.1 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | hist-rmw | pass | 21080 | 35008 | 30 | 46 | 1280 | 65.2 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | stride-store | pass | 18184 | 82464 | 43 | 73 | 1307 | 58.9 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | lib-memcpy | pass | 14244 | 14412 | 3 | 24 | 1258 | 12.5 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | crc32 | pass | 257676 | 285600 | 96 | 170 | 1496 | 56.5 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | frame-array | pass | 45564 | 117308 | 87 | 160 | 1394 | 54.4 | pass |
| 80cc | sm83 | size | `-O2` | byte-sum | pass | 6276 | 24236 | 26 | 58 | 1292 | 44.8 | pass |
| 80cc | sm83 | size | `-O2` | screen-copy | pass | 9224 | 14392 | 24 | 60 | 1294 | 40.0 | pass |
| 80cc | sm83 | size | `-O2` | serial-out | pass | 8168 | 23152 | 16 | 39 | 1273 | 41.0 | pass |
| 80cc | sm83 | size | `-O2` | isort | pass | 2235336 | 4450164 | 281 | 541 | 1875 | 51.9 | pass |
| 80cc | sm83 | size | `-O2` | huffman | pass | 241200 | 670996 | 197 | 474 | 1966 | 41.6 | pass |
| 80cc | sm83 | size | `-O2` | rle | pass | 26672 | 140192 | 77 | 225 | 1717 | 34.2 | pass |
| 80cc | sm83 | size | `-O2` | switch-op | pass | 28492 | 63572 | 97 | 152 | 1386 | 63.8 | pass |
| 80cc | sm83 | size | `-O2` | indirect | pass | 28492 | 92536 | 97 | 158 | 1409 | 61.4 | pass |
| 80cc | sm83 | size | `-O2` | word-div | pass | 184520 | 360616 | 51 | 112 | 1346 | 45.5 | pass |
| 80cc | sm83 | size | `-O2` | const-div | pass | 113012 | 203328 | 51 | 96 | 1330 | 53.1 | pass |
| 80cc | sm83 | size | `-O2` | hist-rmw | pass | 21080 | 35008 | 30 | 46 | 1280 | 65.2 | pass |
| 80cc | sm83 | size | `-O2` | stride-store | pass | 18184 | 82464 | 43 | 73 | 1307 | 58.9 | pass |
| 80cc | sm83 | size | `-O2` | lib-memcpy | pass | 14244 | 14412 | 3 | 24 | 1258 | 12.5 | pass |
| 80cc | sm83 | size | `-O2` | crc32 | pass | 257676 | 285600 | 96 | 170 | 1496 | 56.5 | pass |
| 80cc | sm83 | size | `-O2` | frame-array | pass | 45564 | 117308 | 87 | 160 | 1394 | 54.4 | pass |
| 80cc | sm83 | speed | `-O2` | byte-sum | pass | 4696 | 24236 | 102 | 58 | 1292 | 19.4 | pass |
| 80cc | sm83 | speed | `-O2` | screen-copy | pass | 6844 | 14392 | 92 | 60 | 1294 | 47.6 | pass |
| 80cc | sm83 | speed | `-O2` | serial-out | pass | 6080 | 23152 | 77 | 39 | 1273 | 26.3 | pass |
| 80cc | sm83 | speed | `-O2` | isort | pass | 1888728 | 4450164 | 315 | 541 | 1875 | 42.4 | pass |
| 80cc | sm83 | speed | `-O2` | huffman | pass | 241184 | 670996 | 217 | 474 | 1966 | 35.9 | pass |
| 80cc | sm83 | speed | `-O2` | rle | pass | 25208 | 140192 | 79 | 225 | 1717 | 18.0 | pass |
| 80cc | sm83 | speed | `-O2` | switch-op | pass | 28492 | 63572 | 97 | 152 | 1386 | 44.8 | pass |
| 80cc | sm83 | speed | `-O2` | indirect | pass | 28492 | 92536 | 97 | 158 | 1409 | 30.8 | pass |
| 80cc | sm83 | speed | `-O2` | word-div | pass | 131172 | 360616 | 168 | 112 | 1346 | 36.4 | pass |
| 80cc | sm83 | speed | `-O2` | const-div | pass | 82020 | 203328 | 181 | 96 | 1330 | 40.3 | pass |
| 80cc | sm83 | speed | `-O2` | hist-rmw | pass | 22116 | 35008 | 57 | 46 | 1280 | 63.2 | pass |
| 80cc | sm83 | speed | `-O2` | stride-store | pass | 11332 | 82464 | 70 | 73 | 1307 | 13.7 | pass |
| 80cc | sm83 | speed | `-O2` | lib-memcpy | pass | 7164 | 14412 | 67 | 24 | 1258 | 49.7 | pass |
| 80cc | sm83 | speed | `-O2` | crc32 | pass | 176660 | 285600 | 271 | 170 | 1496 | 61.9 | pass |
| 80cc | sm83 | speed | `-O2` | frame-array | pass | 45564 | 117308 | 87 | 160 | 1394 | 38.8 | pass |
| 80cc | sm83 | aggressive | `-O3` | byte-sum | pass | 4696 | 24236 | 102 | 58 | 1292 | 19.4 | pass |
| 80cc | sm83 | aggressive | `-O3` | screen-copy | pass | 6844 | 14392 | 92 | 60 | 1294 | 47.6 | pass |
| 80cc | sm83 | aggressive | `-O3` | serial-out | pass | 6080 | 23152 | 77 | 39 | 1273 | 26.3 | pass |
| 80cc | sm83 | aggressive | `-O3` | isort | pass | 1888728 | 4450164 | 315 | 541 | 1875 | 42.4 | pass |
| 80cc | sm83 | aggressive | `-O3` | huffman | pass | 241184 | 670996 | 217 | 474 | 1966 | 35.9 | pass |
| 80cc | sm83 | aggressive | `-O3` | rle | pass | 25208 | 140192 | 79 | 225 | 1717 | 18.0 | pass |
| 80cc | sm83 | aggressive | `-O3` | switch-op | pass | 28492 | 63572 | 97 | 152 | 1386 | 44.8 | pass |
| 80cc | sm83 | aggressive | `-O3` | indirect | pass | 28492 | 92536 | 97 | 158 | 1409 | 30.8 | pass |
| 80cc | sm83 | aggressive | `-O3` | word-div | pass | 131172 | 360616 | 168 | 112 | 1346 | 36.4 | pass |
| 80cc | sm83 | aggressive | `-O3` | const-div | pass | 82020 | 203328 | 181 | 96 | 1330 | 40.3 | pass |
| 80cc | sm83 | aggressive | `-O3` | hist-rmw | pass | 22116 | 35008 | 57 | 46 | 1280 | 63.2 | pass |
| 80cc | sm83 | aggressive | `-O3` | stride-store | pass | 11332 | 82464 | 70 | 73 | 1307 | 13.7 | pass |
| 80cc | sm83 | aggressive | `-O3` | lib-memcpy | pass | 7164 | 14412 | 67 | 24 | 1258 | 49.7 | pass |
| 80cc | sm83 | aggressive | `-O3` | crc32 | pass | 176660 | 285600 | 271 | 170 | 1496 | 61.9 | pass |
| 80cc | sm83 | aggressive | `-O3` | frame-array | pass | 45564 | 117308 | 87 | 160 | 1394 | 38.8 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6194 | 33713 | 26 | 40 | 1228 | 65.0 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5462 | 46567 | 26 | 47 | 1235 | 55.3 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8892 | 34405 | 17 | 32 | 1220 | 53.1 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 2109143 | 5213186 | 277 | 510 | 1798 | 54.3 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 212512 | 734105 | 156 | 420 | 1610 | 37.1 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 29146 | 196379 | 80 | 220 | 1666 | 36.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | switch-op | pass | 30736 | 86140 | 100 | 134 | 1322 | 74.6 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | indirect | pass | 30736 | 108178 | 100 | 179 | 1384 | 55.9 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | word-div | pass | 209625 | 328031 | 54 | 73 | 1261 | 74.0 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | const-div | pass | 119057 | 183206 | 53 | 123 | 1311 | 43.1 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | hist-rmw | pass | 18282 | 49225 | 30 | 43 | 1231 | 69.8 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | stride-store | pass | 16396 | 33980 | 43 | 49 | 1237 | 87.8 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-memcpy | pass | 5496 | 5798 | 3 | 33 | 1221 | 9.1 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | crc32 | pass | 191433 | 570409 | 85 | 158 | 1420 | 53.8 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | frame-array | pass | 31671 | 72468 | 84 | 122 | 1310 | 68.9 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6194 | 33716 | 26 | 41 | 1229 | 63.4 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5462 | 46852 | 26 | 55 | 1243 | 47.3 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8892 | 34405 | 17 | 32 | 1220 | 53.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 2109143 | 5479558 | 277 | 513 | 1801 | 54.0 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 212512 | 787190 | 156 | 418 | 1608 | 37.3 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 29146 | 202342 | 80 | 223 | 1669 | 35.9 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | switch-op | pass | 30736 | 86143 | 100 | 135 | 1323 | 74.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | indirect | pass | 30736 | 111142 | 100 | 177 | 1382 | 56.5 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | word-div | pass | 209625 | 332724 | 54 | 76 | 1264 | 71.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | const-div | pass | 119057 | 185051 | 53 | 125 | 1313 | 42.4 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | hist-rmw | pass | 18282 | 49225 | 30 | 43 | 1231 | 69.8 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | stride-store | pass | 16396 | 33980 | 43 | 49 | 1237 | 87.8 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-memcpy | pass | 5496 | 5798 | 3 | 33 | 1221 | 9.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | crc32 | pass | 191433 | 570402 | 85 | 160 | 1422 | 53.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | frame-array | pass | 31671 | 72468 | 84 | 122 | 1310 | 68.9 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6747 | 33666 | 63 | 46 | 1234 | 20.0 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 5462 | 46802 | 26 | 61 | 1249 | 11.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 4707 | 34355 | 79 | 37 | 1225 | 13.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 1699002 | 4884022 | 333 | 541 | 1829 | 34.8 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 207080 | 774790 | 176 | 428 | 1618 | 26.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 26148 | 168392 | 87 | 228 | 1674 | 15.5 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | switch-op | pass | 30736 | 80685 | 100 | 132 | 1320 | 38.1 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | indirect | pass | 30736 | 86056 | 100 | 180 | 1385 | 35.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | word-div | pass | 155930 | 330945 | 166 | 82 | 1270 | 47.1 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | const-div | pass | 85409 | 185001 | 181 | 130 | 1318 | 46.2 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | hist-rmw | pass | 24489 | 49175 | 42 | 48 | 1236 | 49.8 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | stride-store | pass | 10500 | 33930 | 73 | 54 | 1242 | 30.9 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-memcpy | pass | 5465 | 5745 | 27 | 40 | 1228 | 95.1 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | crc32 | pass | 157839 | 570352 | 265 | 165 | 1427 | 27.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | frame-array | pass | 31671 | 72418 | 84 | 127 | 1315 | 43.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6747 | 33663 | 63 | 45 | 1233 | 20.0 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 5462 | 46517 | 26 | 53 | 1241 | 11.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 4707 | 34355 | 79 | 37 | 1225 | 13.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 1699002 | 4884022 | 333 | 541 | 1829 | 34.8 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 207080 | 721705 | 176 | 430 | 1620 | 28.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 26148 | 165812 | 87 | 229 | 1675 | 15.8 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | switch-op | pass | 30736 | 80682 | 100 | 131 | 1319 | 38.1 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | indirect | pass | 30736 | 86056 | 100 | 180 | 1385 | 35.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | word-div | pass | 155930 | 330945 | 166 | 82 | 1270 | 47.1 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | const-div | pass | 85409 | 183156 | 181 | 128 | 1316 | 46.6 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | hist-rmw | pass | 24489 | 49175 | 42 | 48 | 1236 | 49.8 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | stride-store | pass | 10500 | 33930 | 73 | 54 | 1242 | 30.9 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-memcpy | pass | 5465 | 5745 | 27 | 40 | 1228 | 95.1 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | crc32 | pass | 157839 | 570359 | 265 | 163 | 1425 | 27.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | frame-array | pass | 31671 | 72418 | 84 | 127 | 1315 | 43.7 | pass |
| zsdcc | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6284 | 36920 | 27 | 43 | 1274 | 62.8 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 9216 | 62624 | 23 | 56 | 1287 | 41.1 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8164 | 32864 | 16 | 25 | 1256 | 64.0 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 2235336 | 5142056 | 281 | 556 | 1887 | 50.5 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 241200 | 1031256 | 197 | 466 | 1955 | 42.3 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 26672 | 234448 | 77 | 234 | 1723 | 32.9 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | switch-op | pass | 28492 | 116700 | 97 | 149 | 1380 | 65.1 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | indirect | pass | 28492 | 111700 | 97 | 154 | 1402 | 63.0 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | word-div | pass | 184520 | 390052 | 51 | 84 | 1315 | 60.7 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | const-div | pass | 113012 | 202532 | 51 | 99 | 1330 | 51.5 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | hist-rmw | pass | 21072 | 49660 | 29 | 37 | 1268 | 78.4 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | stride-store | pass | 18184 | 35964 | 43 | 51 | 1282 | 84.3 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-memcpy | pass | 14212 | 14404 | 3 | 23 | 1254 | 13.0 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | crc32 | pass | 257676 | 574416 | 96 | 148 | 1471 | 64.9 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | frame-array | pass | 45564 | 93600 | 87 | 123 | 1354 | 70.7 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6284 | 36920 | 27 | 43 | 1274 | 62.8 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 9216 | 62624 | 23 | 56 | 1287 | 41.1 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8164 | 32864 | 16 | 25 | 1256 | 64.0 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 2235336 | 5142056 | 281 | 556 | 1887 | 50.5 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 241200 | 1031256 | 197 | 466 | 1955 | 42.3 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 26672 | 234448 | 77 | 234 | 1723 | 32.9 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | switch-op | pass | 28492 | 116700 | 97 | 149 | 1380 | 65.1 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | indirect | pass | 28492 | 111700 | 97 | 154 | 1402 | 63.0 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | word-div | pass | 184520 | 390052 | 51 | 84 | 1315 | 60.7 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | const-div | pass | 113012 | 202532 | 51 | 99 | 1330 | 51.5 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | hist-rmw | pass | 21072 | 49660 | 29 | 37 | 1268 | 78.4 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | stride-store | pass | 18184 | 35964 | 43 | 51 | 1282 | 84.3 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-memcpy | pass | 14212 | 14404 | 3 | 23 | 1254 | 13.0 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | crc32 | pass | 257676 | 574416 | 96 | 148 | 1471 | 64.9 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | frame-array | pass | 45564 | 93600 | 87 | 123 | 1354 | 70.7 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 4696 | 36920 | 102 | 43 | 1274 | 12.7 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 6844 | 58672 | 92 | 58 | 1289 | 11.7 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 6080 | 32864 | 77 | 25 | 1256 | 18.5 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 1888728 | 4897144 | 315 | 563 | 1894 | 38.6 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 241184 | 1002652 | 217 | 463 | 1952 | 24.1 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 25208 | 178440 | 79 | 235 | 1724 | 14.1 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | switch-op | pass | 28492 | 114972 | 97 | 141 | 1372 | 24.8 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | indirect | pass | 28492 | 111700 | 97 | 154 | 1402 | 25.5 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | word-div | pass | 131172 | 390052 | 168 | 84 | 1315 | 33.6 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | const-div | pass | 82020 | 202532 | 181 | 99 | 1330 | 40.5 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | hist-rmw | pass | 22116 | 49660 | 57 | 37 | 1268 | 44.5 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | stride-store | pass | 11332 | 35964 | 70 | 51 | 1282 | 31.5 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-memcpy | pass | 7164 | 14380 | 67 | 24 | 1255 | 49.8 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | crc32 | pass | 176660 | 574416 | 271 | 148 | 1471 | 30.8 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | frame-array | pass | 45564 | 93600 | 87 | 123 | 1354 | 48.7 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 4696 | 36920 | 102 | 43 | 1274 | 12.7 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 6844 | 58672 | 92 | 58 | 1289 | 11.7 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 6080 | 32864 | 77 | 25 | 1256 | 18.5 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 1888728 | 4897144 | 315 | 563 | 1894 | 38.6 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 241184 | 1002652 | 217 | 463 | 1952 | 24.1 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 25208 | 178440 | 79 | 235 | 1724 | 14.1 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | switch-op | pass | 28492 | 114972 | 97 | 141 | 1372 | 24.8 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | indirect | pass | 28492 | 111700 | 97 | 154 | 1402 | 25.5 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | word-div | pass | 131172 | 390052 | 168 | 84 | 1315 | 33.6 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | const-div | pass | 82020 | 202532 | 181 | 99 | 1330 | 40.5 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | hist-rmw | pass | 22116 | 49660 | 57 | 37 | 1268 | 44.5 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | stride-store | pass | 11332 | 35964 | 70 | 51 | 1282 | 31.5 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-memcpy | pass | 7164 | 14380 | 67 | 24 | 1255 | 49.8 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | crc32 | pass | 176660 | 574416 | 271 | 148 | 1471 | 30.8 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | frame-array | pass | 45564 | 93600 | 87 | 123 | 1354 | 48.7 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 6130 | 33718 | 19 | 54 | 1227 | 35.2 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5415 | 52657 | 20 | 53 | 1226 | 37.7 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8787 | 26937 | 12 | 35 | 1208 | 34.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | isort | pass | 2109096 | 3636523 | 271 | 446 | 1719 | 60.8 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | huffman | pass | 212465 | 751218 | 150 | 420 | 1595 | 35.7 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | rle | pass | 29099 | 161370 | 74 | 193 | 1624 | 38.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | switch-op | pass | 30689 | 107731 | 94 | 185 | 1358 | 50.8 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | indirect | pass | 30689 | 83145 | 94 | 170 | 1344 | 55.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | word-div | pass | 206354 | 315241 | 43 | 87 | 1260 | 49.4 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | const-div | pass | 119010 | 177220 | 47 | 123 | 1296 | 38.2 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | hist-rmw | pass | 18218 | 41778 | 23 | 48 | 1221 | 47.9 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | stride-store | pass | 16349 | 35140 | 37 | 50 | 1223 | 74.0 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | lib-memcpy | pass | 5397 | 5535 | 3 | 23 | 1196 | 13.0 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | crc32 | pass | 191386 | 1017611 | 79 | 216 | 1463 | 36.6 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | frame-array | pass | 31624 | 100366 | 78 | 152 | 1325 | 51.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 6130 | 33718 | 19 | 54 | 1227 | 35.2 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5415 | 52657 | 20 | 53 | 1226 | 37.7 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8787 | 26937 | 12 | 35 | 1208 | 34.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | isort | pass | 2109096 | 3636523 | 271 | 446 | 1719 | 60.8 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | huffman | pass | 212465 | 751218 | 150 | 420 | 1595 | 35.7 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | rle | pass | 29099 | 161370 | 74 | 193 | 1624 | 38.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | switch-op | pass | 30689 | 107731 | 94 | 185 | 1358 | 50.8 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | indirect | pass | 30689 | 83145 | 94 | 170 | 1344 | 55.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | word-div | pass | 206354 | 315241 | 43 | 87 | 1260 | 49.4 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | const-div | pass | 119010 | 177220 | 47 | 123 | 1296 | 38.2 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | hist-rmw | pass | 18218 | 41778 | 23 | 48 | 1221 | 47.9 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | stride-store | pass | 16349 | 35140 | 37 | 50 | 1223 | 74.0 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | lib-memcpy | pass | 5397 | 5535 | 3 | 23 | 1196 | 13.0 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | crc32 | pass | 191386 | 1017611 | 79 | 216 | 1463 | 36.6 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | frame-array | pass | 31624 | 100366 | 78 | 152 | 1325 | 51.3 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6700 | 33224 | 57 | 55 | 1228 | 20.2 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 5415 | 46292 | 20 | 60 | 1233 | 11.7 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 4583 | 26443 | 67 | 36 | 1209 | 17.3 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | isort | pass | 1698955 | 3574697 | 327 | 456 | 1729 | 47.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | huffman | pass | 207033 | 749362 | 170 | 424 | 1599 | 27.6 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | rle | pass | 26101 | 145296 | 81 | 193 | 1624 | 18.0 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | switch-op | pass | 30689 | 85752 | 94 | 167 | 1340 | 35.8 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | indirect | pass | 30689 | 68598 | 94 | 169 | 1343 | 44.7 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | word-div | pass | 155883 | 314747 | 160 | 88 | 1261 | 49.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | const-div | pass | 85362 | 177220 | 175 | 124 | 1297 | 48.2 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | hist-rmw | pass | 24442 | 41284 | 36 | 50 | 1223 | 59.2 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | stride-store | pass | 10453 | 30229 | 67 | 56 | 1229 | 34.6 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | lib-memcpy | pass | 5397 | 5535 | 3 | 23 | 1196 | 97.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | crc32 | pass | 157792 | 978872 | 259 | 223 | 1470 | 16.1 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | frame-array | pass | 31624 | 72102 | 78 | 159 | 1332 | 43.9 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6700 | 33224 | 57 | 55 | 1228 | 20.2 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 5415 | 46292 | 20 | 60 | 1233 | 11.7 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 4583 | 26443 | 67 | 36 | 1209 | 17.3 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | isort | pass | 1698955 | 3574697 | 327 | 456 | 1729 | 47.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | huffman | pass | 207033 | 749362 | 170 | 424 | 1599 | 27.6 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | rle | pass | 26101 | 145296 | 81 | 193 | 1624 | 18.0 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | switch-op | pass | 30689 | 85752 | 94 | 167 | 1340 | 35.8 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | indirect | pass | 30689 | 68598 | 94 | 169 | 1343 | 44.7 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | word-div | pass | 155883 | 314747 | 160 | 88 | 1261 | 49.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | const-div | pass | 85362 | 177220 | 175 | 124 | 1297 | 48.2 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | hist-rmw | pass | 24442 | 41284 | 36 | 50 | 1223 | 59.2 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | stride-store | pass | 10453 | 30229 | 67 | 56 | 1229 | 34.6 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | lib-memcpy | pass | 5397 | 5535 | 3 | 23 | 1196 | 97.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | crc32 | pass | 157792 | 978872 | 259 | 223 | 1470 | 16.1 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | frame-array | pass | 31624 | 72102 | 78 | 159 | 1332 | 43.9 | pass |
| sdcc | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | sm83 | minsize |  | - |  |  |  |  |  |  |  | absent: this sdcc is z80-only and rejects -msm83 |
| sdcc | sm83 | size |  | - |  |  |  |  |  |  |  | absent: this sdcc is z80-only and rejects -msm83 |
| sdcc | sm83 | speed |  | - |  |  |  |  |  |  |  | absent: this sdcc is z80-only and rejects -msm83 |
| sdcc | sm83 | aggressive |  | - |  |  |  |  |  |  |  | absent: this sdcc is z80-only and rejects -msm83 |
| llvm-z80 | z80 | minsize | `-Oz` | byte-sum | pass | 6130 | 13573 | 19 | 27 | 1200 | 70.4 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | screen-copy | pass | 5415 | 14790 | 20 | 23 | 1196 | 87.0 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | serial-out | pass | 8787 | 14275 | 12 | 21 | 1194 | 57.1 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | isort | pass | 2109096 | 3795267 | 271 | 399 | 1683 | 67.9 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | huffman | pass | 212465 | 775919 | 150 | 354 | 1529 | 42.4 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | rle | pass | 29099 | 148054 | 74 | 213 | 1644 | 34.7 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | switch-op | pass | 30689 | 53215 | 94 | 121 | 1295 | 77.7 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | indirect | pass | 30689 | 52967 | 94 | 119 | 1293 | 79.0 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | word-div | pass | 206354 | 289840 | 43 | 49 | 1222 | 87.8 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | const-div | pass | 119010 | 153549 | 47 | 52 | 1227 | 90.4 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | hist-rmw | pass | 18218 | 36274 | 23 | 40 | 1215 | 57.5 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | stride-store | pass | 16349 | 36078 | 37 | 43 | 1218 | 86.0 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | lib-memcpy | pass | 5397 | 5397 | 3 | 3 | 1176 | 100.0 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | crc32 | pass | 191386 | 665938 | 79 | 193 | 1446 | 40.9 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | frame-array | pass | 31624 | 52765 | 78 | 89 | 1280 | 87.6 | pass |
| llvm-z80 | z80 | size | `-Os` | byte-sum | pass | 6130 | 13573 | 19 | 28 | 1201 | 67.9 | pass |
| llvm-z80 | z80 | size | `-Os` | screen-copy | pass | 5415 | 14790 | 20 | 23 | 1196 | 87.0 | pass |
| llvm-z80 | z80 | size | `-Os` | serial-out | pass | 8787 | 14275 | 12 | 21 | 1194 | 57.1 | pass |
| llvm-z80 | z80 | size | `-Os` | isort | pass | 2109096 | 3599004 | 271 | 404 | 1692 | 67.1 | pass |
| llvm-z80 | z80 | size | `-Os` | huffman | pass | 212465 | 732219 | 150 | 376 | 1551 | 39.9 | pass |
| llvm-z80 | z80 | size | `-Os` | rle | pass | 29099 | 147186 | 74 | 219 | 1650 | 33.8 | pass |
| llvm-z80 | z80 | size | `-Os` | switch-op | pass | 30689 | 57908 | 94 | 128 | 1304 | 73.4 | pass |
| llvm-z80 | z80 | size | `-Os` | indirect | pass | 30689 | 57660 | 94 | 126 | 1302 | 74.6 | pass |
| llvm-z80 | z80 | size | `-Os` | word-div | pass | 206354 | 289840 | 43 | 50 | 1223 | 86.0 | pass |
| llvm-z80 | z80 | size | `-Os` | const-div | pass | 119010 | 155886 | 47 | 58 | 1235 | 81.0 | pass |
| llvm-z80 | z80 | size | `-Os` | hist-rmw | pass | 18218 | 35791 | 23 | 42 | 1217 | 54.8 | pass |
| llvm-z80 | z80 | size | `-Os` | stride-store | pass | 16349 | 28205 | 37 | 57 | 1234 | 64.9 | pass |
| llvm-z80 | z80 | size | `-Os` | lib-memcpy | pass | 5397 | 5397 | 3 | 3 | 1176 | 100.0 | pass |
| llvm-z80 | z80 | size | `-Os` | crc32 | pass | 191386 | 668010 | 79 | 241 | 1498 | 32.8 | pass |
| llvm-z80 | z80 | size | `-Os` | frame-array | pass | 31624 | 52870 | 78 | 97 | 1288 | 80.4 | pass |
| llvm-z80 | z80 | speed | `-O2` | byte-sum | pass | 6700 | 11834 | 57 | 29 | 1202 | 56.6 | pass |
| llvm-z80 | z80 | speed | `-O2` | screen-copy | pass | 5415 | 14790 | 20 | 23 | 1196 | 36.6 | pass |
| llvm-z80 | z80 | speed | `-O2` | serial-out | pass | 4583 | 14275 | 67 | 21 | 1194 | 32.1 | pass |
| llvm-z80 | z80 | speed | `-O2` | isort | pass | 1698955 | 3567984 | 327 | 600 | 1888 | 47.6 | pass |
| llvm-z80 | z80 | speed | `-O2` | huffman | pass | 207033 | 730451 | 170 | 377 | 1552 | 28.3 | pass |
| llvm-z80 | z80 | speed | `-O2` | rle | pass | 26101 | 147186 | 81 | 219 | 1650 | 17.7 | pass |
| llvm-z80 | z80 | speed | `-O2` | switch-op | pass | 30689 | 54956 | 94 | 128 | 1304 | 55.8 | pass |
| llvm-z80 | z80 | speed | `-O2` | indirect | pass | 30689 | 54708 | 94 | 126 | 1302 | 56.1 | pass |
| llvm-z80 | z80 | speed | `-O2` | word-div | pass | 155883 | 288101 | 160 | 51 | 1224 | 54.1 | pass |
| llvm-z80 | z80 | speed | `-O2` | const-div | pass | 85362 | 155886 | 175 | 58 | 1235 | 54.8 | pass |
| llvm-z80 | z80 | speed | `-O2` | hist-rmw | pass | 24442 | 35791 | 36 | 42 | 1217 | 68.3 | pass |
| llvm-z80 | z80 | speed | `-O2` | stride-store | pass | 10453 | 28205 | 67 | 57 | 1234 | 37.1 | pass |
| llvm-z80 | z80 | speed | `-O2` | lib-memcpy | pass | 5397 | 5397 | 3 | 3 | 1176 | 100.0 | pass |
| llvm-z80 | z80 | speed | `-O2` | crc32 | pass | 157792 | 479853 | 259 | 589 | 1842 | 32.9 | pass |
| llvm-z80 | z80 | speed | `-O2` | frame-array | pass | 31624 | 53313 | 78 | 171 | 1362 | 59.3 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | byte-sum | pass | 6700 | 11834 | 57 | 29 | 1202 | 56.6 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | screen-copy | pass | 5415 | 13051 | 20 | 25 | 1198 | 41.5 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | serial-out | pass | 4583 | 12536 | 67 | 23 | 1196 | 36.6 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | isort | pass | 1698955 | 2826403 | 327 | 776 | 2059 | 60.1 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | huffman | pass | 207033 | 313524 | 170 | 426 | 1612 | 66.0 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | rle | pass | 26101 | 49454 | 81 | 104 | 1537 | 52.8 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | switch-op | pass | 30689 | 54956 | 94 | 128 | 1304 | 55.8 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | indirect | pass | 30689 | 54708 | 94 | 126 | 1302 | 56.1 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | word-div | pass | 155883 | 288101 | 160 | 51 | 1224 | 54.1 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | const-div | pass | 85362 | 155015 | 175 | 60 | 1237 | 55.1 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | hist-rmw | pass | 24442 | 35791 | 36 | 42 | 1217 | 68.3 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | stride-store | pass | 10453 | 28205 | 67 | 57 | 1234 | 37.1 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | lib-memcpy | pass | 5397 | 5397 | 3 | 3 | 1176 | 100.0 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | crc32 | pass | 157792 | 479853 | 259 | 589 | 1842 | 32.9 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | frame-array | pass | 31624 | 53313 | 78 | 171 | 1362 | 59.3 | pass |
| llvm-z80 | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| llvm-z80 | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| llvm-z80 | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| llvm-z80 | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| llvm-z80 | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| llvm-z80 | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| llvm-z80 | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| llvm-z80 | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| llvm-z80 | sm83 | minsize |  | - |  |  |  |  |  |  |  | absent: llvm-z80 sm83 uses a non-sdcccall(1) convention; no reference ABI for it |
| llvm-z80 | sm83 | size |  | - |  |  |  |  |  |  |  | absent: llvm-z80 sm83 uses a non-sdcccall(1) convention; no reference ABI for it |
| llvm-z80 | sm83 | speed |  | - |  |  |  |  |  |  |  | absent: llvm-z80 sm83 uses a non-sdcccall(1) convention; no reference ABI for it |
| llvm-z80 | sm83 | aggressive |  | - |  |  |  |  |  |  |  | absent: llvm-z80 sm83 uses a non-sdcccall(1) convention; no reference ABI for it |
| uc80 | z80 | minsize | `--opt-code-size` | byte-sum | pass | 6194 | 44831 | 26 | 77 | 1268 | 33.8 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | screen-copy | pass | 5462 | 56666 | 26 | 79 | 1271 | 32.9 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | serial-out | pass | 8892 | 56232 | 17 | 87 | 1275 | 19.5 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | isort | pass | 2109143 | 3766172 | 277 | 510 | 1819 | 54.3 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | huffman | pass | 212512 | 425248 | 156 | 346 | 1536 | 45.1 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | rle | pass | 29146 | 139561 | 80 | 209 | 1655 | 38.3 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | switch-op | pass | 30736 | 78401 | 100 | 174 | 1366 | 57.5 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | indirect | pass | 30736 | 140125 | 100 | 316 | 1505 | 31.6 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | word-div | pass | 209625 | 355260 | 54 | 118 | 1312 | 45.8 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | const-div | pass | 119057 | 213824 | 53 | 146 | 1340 | 36.3 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | hist-rmw | pass | 18282 | 56612 | 30 | 69 | 1259 | 43.5 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | stride-store | pass | 16396 | 44347 | 43 | 77 | 1269 | 55.8 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | lib-memcpy | pass | 5496 | 5748 | 3 | 38 | 1226 | 7.9 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | crc32 | pass | 191433 | 507264 | 85 | 241 | 1510 | 35.3 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | frame-array | pass | 31671 | 95025 | 84 | 186 | 1395 | 45.2 | pass |
| uc80 | z80 | size | `--opt-code-size` | byte-sum | pass | 6194 | 44831 | 26 | 77 | 1268 | 33.8 | pass |
| uc80 | z80 | size | `--opt-code-size` | screen-copy | pass | 5462 | 56666 | 26 | 79 | 1271 | 32.9 | pass |
| uc80 | z80 | size | `--opt-code-size` | serial-out | pass | 8892 | 56232 | 17 | 87 | 1275 | 19.5 | pass |
| uc80 | z80 | size | `--opt-code-size` | isort | pass | 2109143 | 3766172 | 277 | 510 | 1819 | 54.3 | pass |
| uc80 | z80 | size | `--opt-code-size` | huffman | pass | 212512 | 425248 | 156 | 346 | 1536 | 45.1 | pass |
| uc80 | z80 | size | `--opt-code-size` | rle | pass | 29146 | 139561 | 80 | 209 | 1655 | 38.3 | pass |
| uc80 | z80 | size | `--opt-code-size` | switch-op | pass | 30736 | 78401 | 100 | 174 | 1366 | 57.5 | pass |
| uc80 | z80 | size | `--opt-code-size` | indirect | pass | 30736 | 140125 | 100 | 316 | 1505 | 31.6 | pass |
| uc80 | z80 | size | `--opt-code-size` | word-div | pass | 209625 | 355260 | 54 | 118 | 1312 | 45.8 | pass |
| uc80 | z80 | size | `--opt-code-size` | const-div | pass | 119057 | 213824 | 53 | 146 | 1340 | 36.3 | pass |
| uc80 | z80 | size | `--opt-code-size` | hist-rmw | pass | 18282 | 56612 | 30 | 69 | 1259 | 43.5 | pass |
| uc80 | z80 | size | `--opt-code-size` | stride-store | pass | 16396 | 44347 | 43 | 77 | 1269 | 55.8 | pass |
| uc80 | z80 | size | `--opt-code-size` | lib-memcpy | pass | 5496 | 5748 | 3 | 38 | 1226 | 7.9 | pass |
| uc80 | z80 | size | `--opt-code-size` | crc32 | pass | 191433 | 507264 | 85 | 241 | 1510 | 35.3 | pass |
| uc80 | z80 | size | `--opt-code-size` | frame-array | pass | 31671 | 95025 | 84 | 186 | 1395 | 45.2 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | byte-sum | pass | 6747 | 44815 | 63 | 74 | 1265 | 15.1 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | screen-copy | pass | 5462 | 56650 | 26 | 76 | 1268 | 9.6 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | serial-out | pass | 4707 | 56232 | 79 | 87 | 1275 | 8.4 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | isort | pass | 1699002 | 3142967 | 333 | 475 | 1784 | 54.1 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | huffman | pass | 207080 | 422491 | 176 | 344 | 1534 | 49.0 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | rle | pass | 26148 | 136096 | 87 | 208 | 1654 | 19.2 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | switch-op | pass | 30736 | 74433 | 100 | 171 | 1363 | 41.3 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | indirect | pass | 30736 | 140125 | 100 | 316 | 1505 | 21.9 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | word-div | pass | 155930 | 351292 | 166 | 115 | 1309 | 44.4 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | const-div | pass | 85409 | 211840 | 181 | 143 | 1337 | 40.3 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | hist-rmw | pass | 24489 | 56596 | 42 | 66 | 1256 | 43.3 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | stride-store | pass | 10500 | 44347 | 73 | 77 | 1269 | 23.7 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | lib-memcpy | pass | 5465 | 5748 | 27 | 38 | 1226 | 95.1 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | crc32 | pass | 157839 | 119348 | 265 | 1280 | 2567 |  | oracle exception: 1280 kernel bytes over speed budget 340 (ticks 119348 beat reference 157839) |
| uc80 | z80 | speed | `--opt-code-speed` | frame-array | pass | 31671 | 95009 | 84 | 183 | 1392 | 33.3 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | byte-sum | pass | 6747 | 44815 | 63 | 74 | 1265 | 15.1 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | screen-copy | pass | 5462 | 56650 | 26 | 76 | 1268 | 9.6 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | serial-out | pass | 4707 | 56232 | 79 | 87 | 1275 | 8.4 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | isort | pass | 1699002 | 3142967 | 333 | 475 | 1784 | 54.1 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | huffman | pass | 207080 | 422491 | 176 | 344 | 1534 | 49.0 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | rle | pass | 26148 | 136096 | 87 | 208 | 1654 | 19.2 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | switch-op | pass | 30736 | 74433 | 100 | 171 | 1363 | 41.3 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | indirect | pass | 30736 | 140125 | 100 | 316 | 1505 | 21.9 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | word-div | pass | 155930 | 351292 | 166 | 115 | 1309 | 44.4 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | const-div | pass | 85409 | 211840 | 181 | 143 | 1337 | 40.3 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | hist-rmw | pass | 24489 | 56596 | 42 | 66 | 1256 | 43.3 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | stride-store | pass | 10500 | 44347 | 73 | 77 | 1269 | 23.7 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | lib-memcpy | pass | 5465 | 5748 | 27 | 38 | 1226 | 95.1 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | crc32 | pass | 157839 | 119348 | 265 | 1280 | 2567 |  | oracle exception: 1280 kernel bytes over speed budget 340 (ticks 119348 beat reference 157839) |
| uc80 | z80 | aggressive | `--opt-code-speed` | frame-array | pass | 31671 | 95009 | 84 | 183 | 1392 | 33.3 | pass |
| uc80 | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| uc80 | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| uc80 | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| uc80 | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| uc80 | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| uc80 | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| uc80 | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| uc80 | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| uc80 | sm83 | minsize |  | - |  |  |  |  |  |  |  | absent: uc80 is not installed and has no sm83 preset |
| uc80 | sm83 | size |  | - |  |  |  |  |  |  |  | absent: uc80 is not installed and has no sm83 preset |
| uc80 | sm83 | speed |  | - |  |  |  |  |  |  |  | absent: uc80 is not installed and has no sm83 preset |
| uc80 | sm83 | aggressive |  | - |  |  |  |  |  |  |  | absent: uc80 is not installed and has no sm83 preset |
| ez80-clang | - | - |  | - |  |  |  |  |  |  |  | absent: compiler toolchain not installed here |
| fcc | - | - |  | - |  |  |  |  |  |  |  | absent: compiler toolchain not installed here |
| hitech | - | - |  | - |  |  |  |  |  |  |  | absent: compiler toolchain not installed here |
| dcc | - | - |  | - |  |  |  |  |  |  |  | absent: compiler toolchain not installed here |
| gb-llvm | - | - |  | - |  |  |  |  |  |  |  | absent: gb-llvm is not installed and is not one of the measured compilers |
| sdcc-4.6.0 | - | - |  | - |  |  |  |  |  |  |  | absent: this tree does not pin the SDCC 4.6.0 baseline binary; the stashed sdcc is scored as sdcc |

## Slice index

Geometric mean of the task scores for the speed preset and the size preset, 15 tasks when every cell is scored. An oracle-exception cell is omitted the way an absent cell is omitted, and a missing score is not entered as 0. An in-budget oracle fault blanks the index. This is the slice index, not the 24-task base index from the proposal. Balanced is the geometric mean of those two indexes.

| Compiler | CPU | Preset | Index | Note |
| --- | --- | --- | --- | --- |
| 80cc | 8080 | size | 40.6 | lowest lib-memcpy 8.8 |
| 80cc | 8080 | speed | 39.5 | lowest stride-store 15.4 |
| 80cc | 8085 | size | 48.4 | lowest lib-memcpy 15.8 |
| 80cc | 8085 | speed | 41.3 | lowest stride-store 19.9 |
| 80cc | sm83 | size | 45.6 | lowest lib-memcpy 12.5 |
| 80cc | sm83 | speed | 34.9 | lowest stride-store 13.7 |
| 80cc | z80 | size | 41.3 | lowest lib-memcpy 8.8 |
| 80cc | z80 | speed | 40.8 | lowest serial-out 22.5 |
| llvm-z80 | z80 | size | 63.5 | lowest crc32 32.8 |
| llvm-z80 | z80 | speed | 45.4 | lowest rle 17.7 |
| sccz80 | 8080 | size | 38.0 | lowest lib-memcpy 17.6 |
| sccz80 | 8080 | speed | 17.4 | lowest screen-copy 5.7 |
| sccz80 | 8085 | size | 39.8 | lowest lib-memcpy 15.8 |
| sccz80 | 8085 | speed | 21.2 | lowest screen-copy 7.8 |
| sccz80 | sm83 | size | 36.5 | lowest lib-memcpy 12.5 |
| sccz80 | sm83 | speed | 17.3 | lowest byte-sum 5.5 |
| sccz80 | z80 | size | 35.1 | lowest lib-memcpy 17.6 |
| sccz80 | z80 | speed | 16.3 | lowest screen-copy 4.8 |
| sdcc | z80 | size | 41.3 | lowest lib-memcpy 13.0 |
| sdcc | z80 | speed | 32.7 | lowest screen-copy 11.7 |
| uc80 | z80 | size | 35.6 | lowest lib-memcpy 7.9 |
| uc80 | z80 | speed | 29.2 | lowest serial-out 8.4; 1 oracle exception omitted |
| zsdcc | sm83 | size | 52.2 | lowest lib-memcpy 13.0 |
| zsdcc | sm83 | speed | 27.2 | lowest screen-copy 11.7 |
| zsdcc | z80 | size | 49.9 | lowest lib-memcpy 9.1 |
| zsdcc | z80 | speed | 31.1 | lowest screen-copy 11.7 |

| Compiler | CPU | Balanced |
| --- | --- | --- |
| 80cc | 8080 | 40.0 |
| 80cc | 8085 | 44.7 |
| 80cc | sm83 | 39.9 |
| 80cc | z80 | 41.0 |
| llvm-z80 | z80 | 53.7 |
| sccz80 | 8080 | 25.7 |
| sccz80 | 8085 | 29.0 |
| sccz80 | sm83 | 25.1 |
| sccz80 | z80 | 23.9 |
| sdcc | z80 | 36.7 |
| uc80 | z80 | 32.2 |
| zsdcc | sm83 | 37.7 |
| zsdcc | z80 | 39.4 |

80cc switch-op and word-div pass on every CPU and preset in this run (32 cells). Both tasks are in the slice index, so those scores are counted. The numbers use the fixed compiler from https://github.com/z88dk/z88dk/pull/3418 branch fm/80cc-jt-wordpr commit 954628436c (`80cc - z80 family Crosscompiler   Version: 27871-0d2fc6b766-20261218 / (C) 1980-2026 Cain, Van Zandt, Hendrix, Yorston, z88dk`). That commit sits on the live-pointer fix and the IX/IY overlapping-home extension. Before those fixes both tasks were 80cc miscompilations, not harness faults: sccz80 shares the smallc ABI, the harness and the vendored helpers. In word-div the exit block stored the accumulator low byte through BC after the loop, where BC held the source end pointer, so `dst[0]` kept its complement prefill (seed `0x1357` left 199 there, the prefill value) while `dst[1]` got the accumulator high byte. In switch-op the jump-table arms read the accumulator through HL after HL had been loaded with the arm address (`dec hl` / `ld a,(hl)`), reading the byte before the arm instead of the accumulator slot. The same compiler includes the serial-out repair: measuring an inlined function's optimised cost cloned the body and freed that clone with `ir_func_free`, which released a `PortInfo` shared with the original, and the passes that follow read that port. serial-out (`__sfr`) hit the use-after-free. The clone is freed with `ir_free_cloned_func`, which leaves the shared port in place.

## Broken run

Kernel `src/kernels/byte_sum_broken.c` stores `src[0]` and drops the rest of the sum. Built as sccz80, z80, speed (`-O2 --opt-code-speed`), and checked as byte-sum.

Score: 0.0
- seed 0x1357: result 56 expected 21 checksum fail
- seed 0xace1: result 2 expected 50 checksum fail

## Reference candidates reviewed

Speed references are the fastest general sequence inside `max(4 * size_reference_bytes, size_reference_bytes + 64)` for that task, CPU and ABI that also satisfies the 5 percent entry rule at the scored n (byte-sum, isort, rle, hist-rmw and word-div by slope remainder; huffman by its timed n=0 entry run, because its per-symbol cost depends on the stream bits). This run has 780 measured cells, 50 absent rows, 2 oracle exceptions (830 rows in the compiler table) and 0 failures. `compilers.toml` was not retuned. A correct compiler cell faster than its reference is an oracle fault when the goal is size, or when the goal is speed and the kernel stays inside the budget. A correct speed-goal cell that beats the reference with kernel bytes over that budget is an oracle exception: reported, not a failure, and not a published score.

The speed body is correct for any uint16 n and for a buffer at any address. The proof sweep covers n = 1, 2, 7, 64, 255, 256, 257, 512 and 1024 on 2048-byte buffers at offset 1 mod 256. crc32 and frame-array also check n = 0 and the second seed. Size references for byte-sum, 8080/8085 screen-copy and serial-out keep the short page-aligned `inc l` loop. That loop sets the budget and is not the speed score. z80 screen-copy's size reference is `ldir`, so it is the speed reference as well. isort's size reference calls a shared key routine; its speed reference fills a 20-byte key table once and rewrites that sprite's key after each Y store. huffman and rle each use a shorter size body, and the speed body stays the faster sequence. switch-op and indirect use one sequence for both goals, and that sequence is general. crc32 keeps a shorter size body (an 8-trip bit loop) and a faster speed body inside the budget that size body sets. frame-array uses one general sequence for both goals on every CPU.

- byte-sum speed: `add a,(hl)` / `inc hl` and a 16-bit count. z80 is 26 T (`djnz`), 8080 and 8085 are 27 T (`dec b` / `jp nz`). The size loop stays `inc l` on the scored page. z80 smallc 6747 T / 63 bytes, remainder 325 (4.82 percent); 8080 smallc 6998 T / 69 bytes, remainder 329 (4.70 percent); 8085 smallc 6979 T / 64 bytes, remainder 310 (4.44 percent); sm83 smallc 4696 T / 102 bytes, remainder 3 (0.06 percent); z80 zsdcc 6747 T / 63 bytes; sm83 zsdcc 4696 T / 102 bytes; z80 sdcc1 6700 T / 57 bytes.
- screen-copy speed, z80: `ldir`, with n = 0 skipped because `ldir` of length 0 copies 65536 bytes. One `ldi` plus a jump is 26 T and loses to `ldir`. z80 smallc 5462 T / 26 bytes; 8080 smallc 6240 T / 112 bytes; 8085 smallc 5929 T / 96 bytes; sm83 smallc 6844 T / 92 bytes; z80 zsdcc 5462 T / 26 bytes; sm83 zsdcc 6844 T / 92 bytes; z80 sdcc1 5415 T / 20 bytes.
- screen-copy speed, 8080 and 8085: one odd byte, then two stack pairs per trip. The pair count is 16-bit, pointers use `inc hl` / `inc de`, and the caller's SP is saved and restored. 8085 stores with `ld (de),hl` (32 T per pair). 8080 stores a popped pair through HL (34 T per pair) because it has no `ld (de),hl` and no `ld sp,de`. A four-pair body does not fit the budget. The size loops stay the one-byte `inc l` / `inc e` B-counter.
- serial-out speed, z80: a non-zero high byte emits 256-byte `otir` pages. The low byte is an `outi` unroll of eight per trip on every ABI, then `otir` for the remainder. Eight because the budgets are now set by the smaller size entries (78 bytes on smallc from its 14-byte reference, 76 on sdcccall(1) from 12, 81 on zsdcc from its 17-byte reference; zsdcc once ran sixteen wide from a 27-byte entry that parked the count in memory, and its entry now keeps the count in a register). `outi` leaves DE alone, so sdcccall(1) keeps its return address there. z80 smallc 4646 T / 69 bytes; 8080 smallc 8286 T / 63 bytes; 8085 smallc 8036 T / 63 bytes; sm83 smallc 6080 T / 77 bytes; z80 zsdcc 4707 T / 79 bytes; sm83 zsdcc 6080 T / 77 bytes; z80 sdcc1 4583 T / 67 bytes.
- serial-out speed, 8080 and 8085: one odd byte, then one stack pair and two immediate OUTs per trip. A measured two-pair body (odd pair first, then two pairs per trip) is 95 bytes at 7168 T on 8080 and does not fit the 80-byte budget. The size loop stays `inc l` and `out (n),a`.
- isort speed: both probes load a key byte from a 20-byte table filled once before the n loop. Each Y store rewrites that sprite's key. C and B stay the inserted key and the shift index. The size body keeps the inlined `(stored + 32)` form, and that form sets the budget. Rebuilding the table inside every sort measured 2016779 T on z80 smallc and lost to the inlined body.
- Entry: smallc and zsdcc walk the argument block once (18 bytes). 8085 smallc uses LDSI / LHLX (13 bytes). sdcccall(1) stays the 10-byte entry. Caller-cleanup blocks that are popped are pushed back. Serial keeps its own per-ABI entry so the speed body can see both bytes of n.
- Harness: the destination is prefilled with the complement of the source, so a store skipped because the byte is 0xFF fails seed 0x1357 (that seed has 0xFF at index 39). The scored buffers are page-aligned and 256 bytes. The sweep buffers are 2048 bytes at offset 1 mod 256. Screen-copy skips n = 0. A low-byte B-counter is only the size reference, where the scored n fits in one byte.
- Runner: a speed reference whose kernel bytes exceed the budget fails the prove. A compiler speed-goal cell over that same budget is an oracle exception when its checksum passed and its ticks beat the reference; it is not a failure and it is not scored. `oracle_fault` is called for every scored cell and is self-tested at startup (faster, tie, slower, and the half-up boundaries). The budget exception is self-tested the same way, including that a None exception score is left out of the geometric mean and is not treated as 0.

Rejected as the speed score, kept only as an unbudgeted ceiling from the previous reference at n = 247:

- z80 screen-copy, 256 `ldi` entered by `add ix,bc` / `jp (ix)`: 4288 T / 547 bytes (smallc), 4241 T / 541 bytes (sdcc1). `ldir` is the speed reference.
- z80 serial-out, 256 `outi`: 4246 T / 539 bytes (smallc), 4292 / 543 (zsdcc), 4183 / 537 (sdcc1).
- 8085 screen-copy, 128 SHLX pairs and no loop-back: 4434 T / 576 bytes. 8080, 128 `pop bc` pairs: 4807 T / 738 bytes.
- 8080 serial-out, 128 pop pairs: 5410 T. 8085, the same shape: 5170 T.
- Byte-sum pair loop, both seeds correct, still outside the 5 percent rule: z80 4623 T (6.50 percent at 17.5 T/byte), 8080 5128 T (6.07 percent at 19.5 T/byte), 8085 4742 T (6.24 percent at 18 T/byte). A faster stack-pop sum has a smaller allowance for the same fixed entry. The speed reference stays one `inc hl` per byte.
- One `ldi` or `outi` plus a jump loses to `ldir` / `otir`. `pop af` as the zsdcc serial length parks the low byte in F.

## Review delta

The previous speed references for screen-copy and serial-out were the straight-line ceilings listed above. This run scores against the budgeted general sequences. The reference table has the new ticks and kernel bytes. Size ticks for the `inc l` loops are unchanged. z80 screen-copy size and speed are both `ldir`, with an n = 0 skip. Preset flags in `compilers.toml` were not retuned. This run's indexes are in the table above.

## isort, Huffman and RLE

The C is the stdcbench / libcvu function. `kernel()` fills runtime buffers and calls it. Huffman and RLE each use a shorter size body; the speed body stays the faster sequence. isort's size reference calls a shared key routine; its speed reference is the 20-byte key table. The previous four-task report had 128 measured cells, 24 absent rows and 152 compiler-table rows. Absent rows are missing compilers and CPUs.

isort is `spm_sort` of 20 `struct cvu_sprite` values, with the Coleco get/set clamp. The const `y_startpositions` tables are not linked. The kernel writes the sprite fields from the runtime page, writes the identity list, and runs the stdcbench update `n` times (`i % 20`, plus 30 when `i % 8 == 0`, plus 1, then the clamp). The checksum folds 40 bytes: 20 list indexes, then 20 Y values in sprite-index order. x, name and tag are stored with the struct but do not change the fold: in stdcbench they are never read by the sort and never validated either, and as external globals their stores cannot be deleted by a `-c` compiler without link-time optimisation (a kernel variant with those stores removed passes both seeds and saves only about 0.3 percent of the sccz80 speed ticks, 6375652 against 6394372, so the fold follows the stdcbench validation set). Huffman is `cvu_get_huffman_iterative`. The recursive walker is the same branches with a call and is not a measured task. The harness builds a 16-node tree in the Coleco node format; a 255-node tree does not fit the page. Symbol bytes and the bitstream stay LCG bytes. RLE is `cvu_get_rle`. The escape byte is loaded from src[0], where the harness writes `0x5A`. The stream takes the literal path and the escape-run path, and the count is never 0. Huffman and RLE are separate tasks so each measured kernel is one of those functions.

Reference speed at n = 247, both seeds passing: isort z80 smallc 1699002 T / 333 bytes; 8080 smallc 1714569 T / 328 bytes; 8085 smallc 1682834 T / 331 bytes; z80 sdcc1 1698955 T / 327 bytes. huffman z80 smallc 207080 T / 176 bytes; 8080 smallc 221268 T / 193 bytes; 8085 smallc 206912 T / 188 bytes; z80 sdcc1 207033 T / 170 bytes. rle z80 smallc 26148 T / 87 bytes; 8080 smallc 26486 T / 88 bytes; 8085 smallc 25487 T / 83 bytes; z80 sdcc1 26101 T / 81 bytes. zsdcc matches smallc on z80 because the body is the same and the prologue is the same length.

Two reference bodies moved in this round. The isort size body inlines the Y key at both sort sites, with the key in C and the shift index in B (the subroutine-plus-memory form measured 2278026 T on z80 smallc). The isort speed body keeps that register pair and loads both probes from a 20-byte key table, filled once before the n loop and rewritten after each Y store. The huffman stream pointer lives in a memory word loaded only at a refill, so node lookups need no HL push/pop (the HL-resident form measured 241534 T on z80 smallc).

spth's Coleco IY routines were translated to z88dk-z80asm and linked with this prologue on the same page. Both seeds matched. Huffman human kernel: 290597 T / 205 bytes (smallc and zsdcc), 290550 T / 199 bytes (sdcc1). The walker is 89 bytes and the input helper is 10. RLE human kernel: 103257 T / 176 bytes (smallc and zsdcc), 103210 T / 170 bytes (sdcc1). The walker is 76 bytes and the input helper is 10. Those kernels are slower and larger than the reference on every z80 ABI, so the reference keeps the portable sequence. 8080 and 8085 have no IY form. isort has no hand assembly in that set.

## crc32 and frame-array

crc32 is a reflected bit-serial CRC-32. The state starts at `0xFFFFFFFF` and each source byte is XORed in, then shifted right eight times, XORing `0xEDB88320` when the low bit was set. There is no table. The init is a constant the way word-div's accumulator starts at 1; the bytes are the runtime LCG, so the checksum is not folded. n = 0 stores that init. The harness folds the four little-endian state bytes. The size body is one step and an 8-trip counter, with the state in a register pair (DE:HL on z80, BC:DE on 8080, 8085 and sm83). 8080 and 8085 shift with `or a` / `rra` through A. sm83 uses `srl` / `rr`. The speed body is those eight steps unrolled in the kernel, inside the budget the size body sets.

frame-array fills a 16-byte local array with `0..15`, then for each source byte does `acc += loc[k]; loc[k]++` with `k = src[i] & 15`. The array does not escape. acc is an unsigned int. The harness folds acc low, acc high, `loc[15]` and `loc[0]`. The fill is a loop of stores, not a copied table and not a constant checksum. Both goals use the same general sequence: on z80 it forms `loc[k]` from SP under EXX, and every other body walks the same slots from SP. sm83 uses `ld hl,sp+d`. An IX form on z80 measured 44122 T against this body's 31671 T on smallc, so it is not the speed body. Neither task is on the 5 percent slope list: the CRC init and the 16-byte fill are fixed entry costs, and the prove does not require them under 5 percent of the published ticks.

Reference speed at n = 247, both seeds passing: crc32 z80 smallc 157839 T / 265 bytes; 8080 smallc 229742 T / 309 bytes; 8085 smallc 201106 T / 304 bytes; z80 sdcc1 157792 T / 259 bytes. frame-array z80 smallc 31671 T / 84 bytes; 8080 smallc 45488 T / 103 bytes; 8085 smallc 44484 T / 98 bytes; z80 sdcc1 31624 T / 78 bytes.

## switch-op, indirect, word-div, const-div, hist-rmw, stride-store, lib-memcpy

These seven are in the base index. Each one is one lowering: a dense switch, a call through a table, an unsigned divide by a runtime divisor in 1..16, an unsigned divide by the constant 10, a 16-bin histogram update, a data-dependent stride store, and a call to memcpy. The C is in `src/kernels`. The references are general for any uint16 n except the hist-rmw size loop, which keeps a page-aligned `inc l` body the way byte-sum's size loop does. That size loop sets the budget and is not swept.

switch-op and indirect share one body (`src/ref/op8.inc`), one compare-chain sequence for both goals on every CPU here. A jump-table dispatch was measured and rejected: on z80 smallc it ran 38372 T in 120 bytes against the chain's 30736 T in 100 bytes (8080 and 8085 lose the same way), because the table costs a push/pop and a word load per byte. The z80 chain jumps with `jr` where the target is in range (a not-taken `jr cc` is 7 T against `jp cc` at 10 T, and the chain is mostly not-taken branches). indirect's reference is that same devirtualised body: a compiler that keeps the eight calls scores below it. The checksum is the accumulator byte at `dst[0]`.

const-div and word-div are restoring dividers. Their size references call a 16-step helper in `code_lib` (`ref_div10` with the divisor baked into `cp 10`, `ref_divc` with the divisor in C); the sdcccall(1) word-div size body is a shorter loop around the same `ref_divc`, because the shared prologue plus two `jp` instructions was larger than llvm-z80 `-Oz`. Their speed references unroll the steps in the kernel, inside the budget the size reference sets: word-div runs all sixteen steps per byte with no call and no step counter, and const-div runs the thirteen steps that can change the result (the top three dividend bits become the initial remainder and a threefold shift of the dividend, in `src/ref/div10_steps.inc`, checked against every 16-bit dividend). The unrolled speed bodies measured 155930 T (word-div, z80 smallc) and 85409 T (const-div, z80 smallc) against the call bodies' 214812 T and 119057 T. const-div loads each little-endian word a byte at a time and divides `n >> 1` words, so an odd trailing byte stays the complement prefill and the fold length is `n` with the low bit cleared. word-div starts at 1, adds each byte, divides by `(byte & 15) + 1`, and folds the two accumulator bytes.

hist-rmw speed keeps the destination base in DE and does `inc (hl)` at `base + (byte & 15)`. The size body uses H as the page and L as the bin. The bins start as the complement prefill, and the fold is always 16 bytes. stride-store writes 0 at `dst`, `dst+stride`, ... while the index stays below n, with `stride = (src[0] & 7) + 1`. Untouched bytes stay the complement, and the fold is n bytes. Its size reference is the general end-pointer loop alone; its speed reference adds a counted stride-1 loop (`inc hl` / `dec bc`) behind one runtime compare, any other stride taking the general loop unchanged. lib-memcpy's size reference is a three-byte tail jump to `_memcpy` on every ABI: the kernel entry stack (or registers, for sdcccall(1)) is already `_memcpy`'s argument shape, so no shorter correct sequence exists. sdcccall(1) speed is the same tail jump (the inlined `ldir` prologue was larger and slower); the other z80 speed references are `ldir` with n = 0 skipped. 8080 and 8085 halve the count first so the shift carry is the odd byte, copy one leading byte when n is odd, then one stack pair per trip. The fold is the n destination bytes.

Reference speed at n = 247, both seeds passing: switch-op z80 smallc 30736 T / 100 bytes; 8080 smallc 33195 T / 117 bytes; 8085 smallc 29305 T / 112 bytes; z80 sdcc1 30689 T / 94 bytes. indirect z80 smallc 30736 T / 100 bytes; 8080 smallc 33195 T / 117 bytes; 8085 smallc 29305 T / 112 bytes; z80 sdcc1 30689 T / 94 bytes. word-div z80 smallc 155930 T / 166 bytes; 8080 smallc 149517 T / 182 bytes; 8085 smallc 144891 T / 177 bytes; z80 sdcc1 155883 T / 160 bytes. const-div z80 smallc 85409 T / 181 bytes; 8080 smallc 84776 T / 194 bytes; 8085 smallc 81661 T / 189 bytes; z80 sdcc1 85362 T / 175 bytes. hist-rmw z80 smallc 24489 T / 42 bytes; 8080 smallc 23991 T / 42 bytes; 8085 smallc 24225 T / 37 bytes; z80 sdcc1 24442 T / 36 bytes. stride-store z80 smallc 10500 T / 73 bytes; 8080 smallc 10257 T / 73 bytes; 8085 smallc 10482 T / 68 bytes; z80 sdcc1 10453 T / 67 bytes. lib-memcpy z80 smallc 5465 T / 27 bytes; 8080 smallc 8792 T / 66 bytes; 8085 smallc 7301 T / 58 bytes; z80 sdcc1 5397 T / 3 bytes.

switch-op, indirect and stride-store are not in the 5 percent slope check. The opcode and the stride change the per-byte cost, so one LOOP_COST does not describe them. The compute tasks checked by slope remainder are byte-sum, isort, rle, hist-rmw, word-div. A new task is on that list only when ticks(247) - slope * 247 on the published seed is at least 0 and under 5 percent.

## llvm-z80 and uc80

llvm-z80 is a prebuilt clang, taken from `OPTSHAPE_LLVM` or `LLVM_Z80_BIN` (a directory or the clang binary). A clang on `PATH` counts only when its version text says llvm-z80. This run's llvm-z80 text is `clang version 24.0.0git (https://github.com/llvm-z80/llvm-z80 959cca56d82f30bf055e155972c42c819266531a) / Target: unknown`. uc80 is a PyPI package, taken from `OPTSHAPE_UC80` or `PATH`. This run's uc80 text is `uc80 0.11.0, uc_core 0.5.0, upeepz80 0.2.8, um80 0.4.4 / PyPI wheel uc80-0.11.0-py3-none-any.whl`. The runner sets `PYTHONPATH` from the directory that contains that script. Neither compiler is built from source. `compilers.toml` was not retuned.

llvm-z80 does not accept `__sfr __at`. serial-out for that compiler is the inline `out (0xd0), a` noted on [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417). uc80 accepts `__sfr __at(0xD0)`. Both are linked with this harness rather than their own startup, so the cells are this slice's measurement, not a replay of another harness.

The comment on that issue published an llvm-z80 -O2 speed row and an -Os size row for the original nine tasks (byte-sum, isort, huffman, rle, lib-strlen, fadd, fdiv, screen-copy, serial-out), with indexes 37.2 and 65.0. lib-strlen, fadd and fdiv are not in this slice. The six that remain are compared below. A difference is a different reference or a different runtime adapter, and it is the number this prove measured.

| Task | #3417 speed -O2 | This speed | #3417 size -Os | This size |
| --- | --- | --- | --- | --- |
| byte-sum | 56.6 | 56.6 | 78.6 | 67.9 |
| isort | 48.7 | 47.6 | 74.0 | 67.1 |
| huffman | 28.3 | 28.3 | 48.4 | 39.9 |
| rle | 21.3 | 17.7 | 38.8 | 33.8 |
| screen-copy | 36.6 | 36.6 | 91.3 | 87.0 |
| serial-out | 32.4 | 32.1 | 57.1 | 57.1 |

The same comment also printed -Oz (size) and -O3 (speed) rows for reference. The comment does not state which llvm-z80 binary produced those rows (the z80-bench table marks llvm-z80 nightly). This run's llvm-z80 text is `clang version 24.0.0git (https://github.com/llvm-z80/llvm-z80 959cca56d82f30bf055e155972c42c819266531a) / Target: unknown`, and its aggressive preset is `-O3` from `compilers.toml`. #3417's -O3 row has isort 60.1, huffman 66.0 and rle 63.5; this run measures isort 60.1, huffman 66.0 and rle 52.8. Those comment numbers and this run's measurements are recorded here rather than chased.

## What this run does not claim

The rest of the catalogue (word-xor, long-shift, byte-mul, pred-count, field-churn, array-struct, lib-qsort, lib-sprintf, lib-ldiv, parallel-out, io-order) is not in this slice. vm1 and the z80-superset rows are not in this slice. sm83 is the gbz80 row: sccz80, 80cc and zsdcc are measured, and upstream sdcc, llvm-z80 and uc80 are absent on it. ez80-clang, fcc, hitech, dcc, gb-llvm and the sdcc 4.6.0 baseline are in the preset table and were not installed here, so they are absent rather than zero. sm83 serial-out is logged from the memory write at 0xFFD0 because that CPU has no OUT. The screen-copy deletion check is the complement prefill.


# optshape example results

This file is the proof run of the standalone example in `misc/optshape`.
The example implements the proposal in [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417).
The base slice is byte-sum, screen-copy, serial-out, lib-strlen, isort, huffman, rle, switch-op, indirect, word-div, const-div, hist-rmw, stride-store, lib-memcpy on z80, 8080, 8085 and sm83. fadd and fdiv are scored beside that index where a math32 product exists. sm83 is the gbz80 tool target (`zcc +gb`, `z80asm -mgbz80`, `ticks -mgbz80`); `+sm83` and `-msm83` are not tool spellings. This is not the full CPU catalogue.

## Command

```
make -C misc/optshape prove
```

That runs `python3 scripts/optshape.py prove`. The runner calls `zcc`, `z88dk-z80asm` and `z88dk-ticks` from `PATH`. It does not call a z88dk makefile.

A z80 sccz80 byte-sum speed cell is built and timed like this (paths under `build/`):

```
zcc +z80 -clib=classic -compiler=sccz80 -mz80 -O2 --opt-code-speed -c -o kernel.o src/kernels/byte_sum.c
z88dk-z80asm -mz80 -b -m -s -Obuild -oimage.bin -I src/ref -DABI_SMALLC=1 -DABI_ZSDCC=0 -DABI_SDCC1=0 -D__CPU_Z80=1 -DOPT_SPEED=1 -DSWEEP=0 -DTASK_BYTE_SUM=1 -DTASK_SCREEN=0 -DTASK_SERIAL=0 -DTASK_STRLEN=0 -DTASK_ISORT=0 -DTASK_HUFFMAN=0 -DTASK_RLE=0 -DTASK_FADD=0 -DTASK_FDIV=0 -DTASK_SWITCH=0 -DTASK_INDIRECT=0 -DTASK_WORDDIV=0 -DTASK_CONSTDIV=0 -DTASK_HIST=0 -DTASK_STRIDE=0 -DTASK_MEMCPY=0 src/harness.asm src/runtime.asm kernel.o
z88dk-ticks -mz80 -x image.map -pc 0 -start bench_begin -end bench_end -counter 999999999 image.1357.bin
z88dk-ticks -mz80 -x image.map -pc 0 -end bench_done -counter 999999999 -output seed.ram image.1357.bin
```

The second seed, `0xACE1`, is the same image with a different patched word and is checked, not published. Serial-out adds `-lua scripts/io_log.lua`. Upstream sdcc is `sdcc -mz80 -S` and the runner rewrites the assembly for `z88dk-z80asm`. llvm-z80 is `clang --target=z80 -S -ffreestanding` plus the same kind of rewrite. uc80 is `uc80 --entry kernel --no-embed-startup --no-embed-runtime` plus the preset flag, rewritten the same way. Float tasks pass `--math32` to `zcc` and link that CPU's `math32` library. llvm-z80's `___addsf3` / `___divsf3` and uc80's `__fadd` / `__fdiv` are adapters onto that same library. Every argv of this run is in `build/commands.txt`.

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

Reference revision: sha256 `4188b3bb40718d0b31c695a73b23f715445f0b27d7e0e43766d90459f514c6c8` of `src/ref`.
Worktree HEAD while this file was generated: `4df91951ccd20a2fa5eb4c574e031fe36a5db72e`.
When this report is committed together with those sources, that HEAD is the parent of the adding commit. The digest is the revision the table uses.
Published seed `0x1357` gives n = 247. Deletion seed `0xACE1` gives n = 225. Both are in 64..256.
Score is `100 * reference / measured`, rounded half up to one decimal. A checksum miss or a counter hit scores 0. A correct result better than the reference is an oracle fault and is not published as a score above 100.
Speed references are also run with `-DSWEEP=1`: 2048-byte buffers at offset 1 mod 256, seed `0x1357`, and n in 1, 2, 7, 64, 255, 256, 257, 512, 1024. A miss is a failure of this run. The short `inc l` size references are not swept. They set the speed budget and are scored on the page-aligned buffers only.

## Reference self-check

The reference program is patched and run on both seeds. Published ticks are seed `0x1357`. Kernel bytes are `__code_compiler_size`.

| Task | CPU | ABI | Goal | Ticks | Kernel bytes | Image bytes | Seeds |
| --- | --- | --- | --- | --- | --- | --- | --- |
| byte-sum | z80 | smallc | speed | 6747 | 63 | 1272 | pass |
| byte-sum | z80 | smallc | size | 6207 | 28 | 1237 | pass |
| byte-sum | 8080 | smallc | speed | 6998 | 69 | 1211 | pass |
| byte-sum | 8080 | smallc | size | 6950 | 30 | 1172 | pass |
| byte-sum | 8085 | smallc | speed | 6979 | 64 | 1244 | pass |
| byte-sum | 8085 | smallc | size | 6445 | 25 | 1205 | pass |
| byte-sum | sm83 | smallc | speed | 4708 | 107 | 1360 | pass |
| byte-sum | sm83 | smallc | size | 6284 | 27 | 1280 | pass |
| byte-sum | z80 | zsdcc | speed | 6747 | 63 | 1274 | pass |
| byte-sum | z80 | zsdcc | size | 6207 | 28 | 1239 | pass |
| byte-sum | sm83 | zsdcc | speed | 4708 | 107 | 1355 | pass |
| byte-sum | sm83 | zsdcc | size | 6284 | 27 | 1275 | pass |
| byte-sum | z80 | sdcc1 | speed | 6700 | 57 | 1244 | pass |
| byte-sum | z80 | sdcc1 | size | 6160 | 22 | 1209 | pass |
| screen-copy | z80 | smallc | speed | 5465 | 27 | 1236 | pass |
| screen-copy | z80 | smallc | size | 5465 | 27 | 1236 | pass |
| screen-copy | 8080 | smallc | speed | 6240 | 112 | 1259 | pass |
| screen-copy | 8080 | smallc | size | 9898 | 29 | 1171 | pass |
| screen-copy | 8085 | smallc | speed | 5929 | 96 | 1279 | pass |
| screen-copy | 8085 | smallc | size | 9147 | 24 | 1204 | pass |
| screen-copy | sm83 | smallc | speed | 6856 | 97 | 1355 | pass |
| screen-copy | sm83 | smallc | size | 9232 | 25 | 1278 | pass |
| screen-copy | z80 | zsdcc | speed | 5465 | 27 | 1238 | pass |
| screen-copy | z80 | zsdcc | size | 5465 | 27 | 1238 | pass |
| screen-copy | sm83 | zsdcc | speed | 6856 | 97 | 1350 | pass |
| screen-copy | sm83 | zsdcc | size | 9232 | 25 | 1273 | pass |
| screen-copy | z80 | sdcc1 | speed | 5418 | 21 | 1208 | pass |
| screen-copy | z80 | sdcc1 | size | 5418 | 21 | 1208 | pass |
| serial-out | z80 | smallc | speed | 4691 | 77 | 1287 | pass |
| serial-out | z80 | smallc | size | 8850 | 14 | 1223 | pass |
| serial-out | 8080 | smallc | speed | 8286 | 63 | 1207 | pass |
| serial-out | 8080 | smallc | size | 9350 | 16 | 1158 | pass |
| serial-out | 8085 | smallc | speed | 8036 | 63 | 1245 | pass |
| serial-out | 8085 | smallc | size | 8860 | 16 | 1196 | pass |
| serial-out | sm83 | smallc | speed | 6080 | 77 | 1330 | pass |
| serial-out | sm83 | smallc | size | 8180 | 18 | 1271 | pass |
| serial-out | z80 | zsdcc | speed | 4572 | 103 | 1317 | pass |
| serial-out | z80 | zsdcc | size | 8935 | 27 | 1240 | pass |
| serial-out | sm83 | zsdcc | speed | 6080 | 77 | 1325 | pass |
| serial-out | sm83 | zsdcc | size | 8180 | 18 | 1266 | pass |
| serial-out | z80 | sdcc1 | speed | 4628 | 75 | 1263 | pass |
| serial-out | z80 | sdcc1 | size | 8787 | 12 | 1199 | pass |
| lib-strlen | z80 | smallc | speed | 5518 | 36 | 1245 | pass |
| lib-strlen | z80 | smallc | size | 11007 | 22 | 1231 | pass |
| lib-strlen | 8080 | smallc | speed | 5990 | 85 | 1227 | pass |
| lib-strlen | 8080 | smallc | size | 10510 | 22 | 1164 | pass |
| lib-strlen | 8085 | smallc | speed | 5487 | 80 | 1260 | pass |
| lib-strlen | 8085 | smallc | size | 10193 | 16 | 1196 | pass |
| lib-strlen | sm83 | smallc | speed | 5280 | 29 | 1282 | pass |
| lib-strlen | sm83 | smallc | size | 9284 | 21 | 1274 | pass |
| lib-strlen | z80 | zsdcc | speed | 5518 | 36 | 1247 | pass |
| lib-strlen | z80 | zsdcc | size | 10961 | 19 | 1230 | pass |
| lib-strlen | sm83 | zsdcc | speed | 5280 | 29 | 1277 | pass |
| lib-strlen | sm83 | zsdcc | size | 9324 | 19 | 1267 | pass |
| lib-strlen | z80 | sdcc1 | speed | 5471 | 30 | 1217 | pass |
| lib-strlen | z80 | sdcc1 | size | 10816 | 12 | 1199 | pass |
| isort | z80 | smallc | speed | 1699002 | 333 | 1669 | pass |
| isort | z80 | smallc | size | 1845717 | 305 | 1621 | pass |
| isort | 8080 | smallc | speed | 1714849 | 336 | 1605 | pass |
| isort | 8080 | smallc | size | 1865723 | 308 | 1557 | pass |
| isort | 8085 | smallc | speed | 1682834 | 331 | 1638 | pass |
| isort | 8085 | smallc | size | 1829799 | 303 | 1590 | pass |
| isort | sm83 | smallc | speed | 1896620 | 333 | 1713 | pass |
| isort | sm83 | smallc | size | 2052408 | 305 | 1665 | pass |
| isort | z80 | zsdcc | speed | 1699002 | 333 | 1671 | pass |
| isort | z80 | zsdcc | size | 1845717 | 305 | 1623 | pass |
| isort | sm83 | zsdcc | speed | 1896620 | 333 | 1708 | pass |
| isort | sm83 | zsdcc | size | 2052408 | 305 | 1660 | pass |
| isort | z80 | sdcc1 | speed | 1698955 | 327 | 1641 | pass |
| isort | z80 | sdcc1 | size | 1845670 | 299 | 1593 | pass |
| huffman | z80 | smallc | speed | 207085 | 188 | 1578 | pass |
| huffman | z80 | smallc | size | 207085 | 188 | 1578 | pass |
| huffman | 8080 | smallc | speed | 221268 | 193 | 1834 | pass |
| huffman | 8080 | smallc | size | 221268 | 193 | 1834 | pass |
| huffman | 8085 | smallc | speed | 206912 | 188 | 1834 | pass |
| huffman | 8085 | smallc | size | 206912 | 188 | 1834 | pass |
| huffman | sm83 | smallc | speed | 241184 | 217 | 1834 | pass |
| huffman | sm83 | smallc | size | 241184 | 217 | 1834 | pass |
| huffman | z80 | zsdcc | speed | 207085 | 188 | 1578 | pass |
| huffman | z80 | zsdcc | size | 207085 | 188 | 1578 | pass |
| huffman | sm83 | zsdcc | speed | 241184 | 217 | 1834 | pass |
| huffman | sm83 | zsdcc | size | 241184 | 217 | 1834 | pass |
| huffman | z80 | sdcc1 | speed | 207038 | 182 | 1578 | pass |
| huffman | z80 | sdcc1 | size | 207038 | 182 | 1578 | pass |
| rle | z80 | smallc | speed | 31432 | 91 | 1559 | pass |
| rle | z80 | smallc | size | 31432 | 91 | 1559 | pass |
| rle | 8080 | smallc | speed | 32170 | 91 | 1492 | pass |
| rle | 8080 | smallc | size | 32170 | 91 | 1492 | pass |
| rle | 8085 | smallc | speed | 30972 | 86 | 1525 | pass |
| rle | 8085 | smallc | size | 30972 | 86 | 1525 | pass |
| rle | sm83 | smallc | speed | 25208 | 83 | 1595 | pass |
| rle | sm83 | smallc | size | 25208 | 83 | 1595 | pass |
| rle | z80 | zsdcc | speed | 31432 | 91 | 1561 | pass |
| rle | z80 | zsdcc | size | 31432 | 91 | 1561 | pass |
| rle | sm83 | zsdcc | speed | 25208 | 83 | 1590 | pass |
| rle | sm83 | zsdcc | size | 25208 | 83 | 1590 | pass |
| rle | z80 | sdcc1 | speed | 31385 | 85 | 1531 | pass |
| rle | z80 | sdcc1 | size | 31385 | 85 | 1531 | pass |
| switch-op | z80 | smallc | speed | 31905 | 117 | 1326 | pass |
| switch-op | z80 | smallc | size | 31905 | 117 | 1326 | pass |
| switch-op | 8080 | smallc | speed | 33195 | 117 | 1259 | pass |
| switch-op | 8080 | smallc | size | 33195 | 117 | 1259 | pass |
| switch-op | 8085 | smallc | speed | 29305 | 112 | 1292 | pass |
| switch-op | 8085 | smallc | size | 29305 | 112 | 1292 | pass |
| switch-op | sm83 | smallc | speed | 28492 | 97 | 1350 | pass |
| switch-op | sm83 | smallc | size | 28492 | 97 | 1350 | pass |
| switch-op | z80 | zsdcc | speed | 31905 | 117 | 1328 | pass |
| switch-op | z80 | zsdcc | size | 31905 | 117 | 1328 | pass |
| switch-op | sm83 | zsdcc | speed | 28492 | 97 | 1345 | pass |
| switch-op | sm83 | zsdcc | size | 28492 | 97 | 1345 | pass |
| switch-op | z80 | sdcc1 | speed | 31858 | 111 | 1298 | pass |
| switch-op | z80 | sdcc1 | size | 31858 | 111 | 1298 | pass |
| indirect | z80 | smallc | speed | 31905 | 117 | 1326 | pass |
| indirect | z80 | smallc | size | 31905 | 117 | 1326 | pass |
| indirect | 8080 | smallc | speed | 33195 | 117 | 1259 | pass |
| indirect | 8080 | smallc | size | 33195 | 117 | 1259 | pass |
| indirect | 8085 | smallc | speed | 29305 | 112 | 1292 | pass |
| indirect | 8085 | smallc | size | 29305 | 112 | 1292 | pass |
| indirect | sm83 | smallc | speed | 28492 | 97 | 1350 | pass |
| indirect | sm83 | smallc | size | 28492 | 97 | 1350 | pass |
| indirect | z80 | zsdcc | speed | 31905 | 117 | 1328 | pass |
| indirect | z80 | zsdcc | size | 31905 | 117 | 1328 | pass |
| indirect | sm83 | zsdcc | speed | 28492 | 97 | 1345 | pass |
| indirect | sm83 | zsdcc | size | 28492 | 97 | 1345 | pass |
| indirect | z80 | sdcc1 | speed | 31858 | 111 | 1298 | pass |
| indirect | z80 | sdcc1 | size | 31858 | 111 | 1298 | pass |
| word-div | z80 | smallc | speed | 155930 | 166 | 1389 | pass |
| word-div | z80 | smallc | size | 215057 | 58 | 1281 | pass |
| word-div | 8080 | smallc | speed | 149517 | 182 | 1340 | pass |
| word-div | 8080 | smallc | size | 222382 | 58 | 1216 | pass |
| word-div | 8085 | smallc | speed | 144891 | 177 | 1373 | pass |
| word-div | 8085 | smallc | size | 213557 | 53 | 1249 | pass |
| word-div | sm83 | smallc | speed | 131172 | 168 | 1435 | pass |
| word-div | sm83 | smallc | size | 186496 | 54 | 1321 | pass |
| word-div | z80 | zsdcc | speed | 155930 | 166 | 1391 | pass |
| word-div | z80 | zsdcc | size | 215057 | 58 | 1283 | pass |
| word-div | sm83 | zsdcc | speed | 131172 | 168 | 1430 | pass |
| word-div | sm83 | zsdcc | size | 186496 | 54 | 1316 | pass |
| word-div | z80 | sdcc1 | speed | 155883 | 160 | 1361 | pass |
| word-div | z80 | sdcc1 | size | 210553 | 44 | 1245 | pass |
| const-div | z80 | smallc | speed | 85409 | 181 | 1390 | pass |
| const-div | z80 | smallc | size | 119178 | 55 | 1280 | pass |
| const-div | 8080 | smallc | speed | 84776 | 194 | 1336 | pass |
| const-div | 8080 | smallc | size | 122291 | 55 | 1215 | pass |
| const-div | 8085 | smallc | speed | 81661 | 189 | 1369 | pass |
| const-div | 8085 | smallc | size | 117085 | 50 | 1248 | pass |
| const-div | sm83 | smallc | speed | 82020 | 181 | 1434 | pass |
| const-div | sm83 | smallc | size | 113012 | 51 | 1320 | pass |
| const-div | z80 | zsdcc | speed | 85409 | 181 | 1392 | pass |
| const-div | z80 | zsdcc | size | 119178 | 55 | 1282 | pass |
| const-div | sm83 | zsdcc | speed | 82020 | 181 | 1429 | pass |
| const-div | sm83 | zsdcc | size | 113012 | 51 | 1315 | pass |
| const-div | z80 | sdcc1 | speed | 85362 | 175 | 1362 | pass |
| const-div | z80 | sdcc1 | size | 119131 | 49 | 1252 | pass |
| hist-rmw | z80 | smallc | speed | 24489 | 42 | 1251 | pass |
| hist-rmw | z80 | smallc | size | 18295 | 32 | 1241 | pass |
| hist-rmw | 8080 | smallc | speed | 23991 | 42 | 1184 | pass |
| hist-rmw | 8080 | smallc | size | 18790 | 34 | 1176 | pass |
| hist-rmw | 8085 | smallc | speed | 24225 | 37 | 1217 | pass |
| hist-rmw | 8085 | smallc | size | 18533 | 29 | 1209 | pass |
| hist-rmw | sm83 | smallc | speed | 22116 | 57 | 1310 | pass |
| hist-rmw | sm83 | smallc | size | 21088 | 31 | 1284 | pass |
| hist-rmw | z80 | zsdcc | speed | 24489 | 42 | 1253 | pass |
| hist-rmw | z80 | zsdcc | size | 18295 | 32 | 1243 | pass |
| hist-rmw | sm83 | zsdcc | speed | 22116 | 57 | 1305 | pass |
| hist-rmw | sm83 | zsdcc | size | 21088 | 31 | 1279 | pass |
| hist-rmw | z80 | sdcc1 | speed | 24442 | 36 | 1223 | pass |
| hist-rmw | z80 | sdcc1 | size | 18248 | 26 | 1213 | pass |
| stride-store | z80 | smallc | speed | 10514 | 77 | 1286 | pass |
| stride-store | z80 | smallc | size | 18631 | 49 | 1258 | pass |
| stride-store | 8080 | smallc | speed | 10271 | 77 | 1219 | pass |
| stride-store | 8080 | smallc | size | 20113 | 49 | 1191 | pass |
| stride-store | 8085 | smallc | speed | 10497 | 72 | 1252 | pass |
| stride-store | 8085 | smallc | size | 17879 | 44 | 1224 | pass |
| stride-store | sm83 | smallc | speed | 11360 | 72 | 1325 | pass |
| stride-store | sm83 | smallc | size | 18212 | 45 | 1298 | pass |
| stride-store | z80 | zsdcc | speed | 10514 | 77 | 1288 | pass |
| stride-store | z80 | zsdcc | size | 18631 | 49 | 1260 | pass |
| stride-store | sm83 | zsdcc | speed | 11360 | 72 | 1320 | pass |
| stride-store | sm83 | zsdcc | size | 18212 | 45 | 1293 | pass |
| stride-store | z80 | sdcc1 | speed | 10467 | 71 | 1258 | pass |
| stride-store | z80 | sdcc1 | size | 18584 | 43 | 1230 | pass |
| lib-memcpy | z80 | smallc | speed | 5465 | 27 | 1236 | pass |
| lib-memcpy | z80 | smallc | size | 5485 | 3 | 1212 | pass |
| lib-memcpy | 8080 | smallc | speed | 8792 | 66 | 1210 | pass |
| lib-memcpy | 8080 | smallc | size | 12155 | 3 | 1145 | pass |
| lib-memcpy | 8085 | smallc | speed | 7301 | 58 | 1240 | pass |
| lib-memcpy | 8085 | smallc | size | 12652 | 3 | 1183 | pass |
| lib-memcpy | sm83 | smallc | speed | 7164 | 67 | 1322 | pass |
| lib-memcpy | sm83 | smallc | size | 14244 | 3 | 1256 | pass |
| lib-memcpy | z80 | zsdcc | speed | 5465 | 27 | 1238 | pass |
| lib-memcpy | z80 | zsdcc | size | 5496 | 3 | 1214 | pass |
| lib-memcpy | sm83 | zsdcc | speed | 7164 | 67 | 1317 | pass |
| lib-memcpy | sm83 | zsdcc | size | 14212 | 3 | 1251 | pass |
| lib-memcpy | z80 | sdcc1 | speed | 5397 | 3 | 1190 | pass |
| lib-memcpy | z80 | sdcc1 | size | 5397 | 3 | 1190 | pass |
| fadd | z80 | smallc | speed | 25190 | 97 | 2738 | pass |
| fadd | z80 | smallc | size | 25190 | 97 | 2738 | pass |
| fadd | 8080 | smallc | speed | 51588 | 98 | 2072 | pass |
| fadd | 8080 | smallc | size | 51588 | 98 | 2072 | pass |
| fadd | 8085 | smallc | speed | 48315 | 93 | 2031 | pass |
| fadd | 8085 | smallc | size | 48315 | 93 | 2031 | pass |
| fadd | sm83 | smallc | speed | 61812 | 139 | 2262 | pass |
| fadd | sm83 | smallc | size | 62636 | 102 | 2225 | pass |
| fadd | z80 | zsdcc | speed | 25190 | 97 | 2740 | pass |
| fadd | z80 | zsdcc | size | 25190 | 97 | 2740 | pass |
| fadd | sm83 | zsdcc | speed | 61812 | 139 | 2257 | pass |
| fadd | sm83 | zsdcc | size | 62636 | 102 | 2220 | pass |
| fadd | z80 | sdcc1 | speed | 25143 | 91 | 2710 | pass |
| fadd | z80 | sdcc1 | size | 25143 | 91 | 2710 | pass |
| fdiv | z80 | smallc | speed | 192542 | 97 | 2738 | pass |
| fdiv | z80 | smallc | size | 192542 | 97 | 2738 | pass |
| fdiv | 8080 | smallc | speed | 442633 | 98 | 2102 | pass |
| fdiv | 8080 | smallc | size | 442633 | 98 | 2102 | pass |
| fdiv | 8085 | smallc | speed | 382095 | 93 | 2046 | pass |
| fdiv | 8085 | smallc | size | 382095 | 93 | 2046 | pass |
| fdiv | sm83 | smallc | speed | 447232 | 139 | 2236 | pass |
| fdiv | sm83 | smallc | size | 448056 | 102 | 2199 | pass |
| fdiv | z80 | zsdcc | speed | 192542 | 97 | 2740 | pass |
| fdiv | z80 | zsdcc | size | 192542 | 97 | 2740 | pass |
| fdiv | sm83 | zsdcc | speed | 447232 | 139 | 2231 | pass |
| fdiv | sm83 | zsdcc | size | 448056 | 102 | 2194 | pass |
| fdiv | z80 | sdcc1 | speed | 192495 | 91 | 2710 | pass |
| fdiv | z80 | sdcc1 | size | 192495 | 91 | 2710 | pass |

A reference scored against itself is 100.0 whenever the seeds pass, because the measured ticks and the kernel bytes are the reference.

## Compiler cells

Presets come from `compilers.toml` (the z80-bench table). `minsize` and `size` score against the size reference. `speed` and `aggressive` score against the speed reference. 8080, 8085 and sm83 drop `-fframe-pointer`. zsdcc and uc80 use the zsdcc stack ABI. Upstream sdcc and llvm-z80 use sdcccall(1). sccz80 and 80cc use the smallc ABI. sccz80 and 80cc are built for every CPU. zsdcc is built for z80 and sm83. Upstream sdcc, llvm-z80 and uc80 are z80 only; their 8080, 8085 and sm83 rows are absent. gb-llvm is not a measured compiler.

| Compiler | CPU | Preset | Flags | Task | Checksum | Ref ticks | Ticks | Ref bytes | Kernel bytes | Image bytes | Score | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| sccz80 | z80 | minsize | `-O3` | byte-sum | pass | 6207 | 144366 | 28 | 93 | 1302 | 30.1 | pass |
| sccz80 | z80 | minsize | `-O3` | screen-copy | pass | 5465 | 157162 | 27 | 73 | 1282 | 37.0 | pass |
| sccz80 | z80 | minsize | `-O3` | serial-out | pass | 8850 | 108675 | 14 | 55 | 1264 | 25.5 | pass |
| sccz80 | z80 | minsize | `-O3` | lib-strlen | pass | 11007 | 11341 | 22 | 43 | 1252 | 51.2 | pass |
| sccz80 | z80 | minsize | `-O3` | isort | pass | 1845717 | 6462026 | 305 | 695 | 2004 | 43.9 | pass |
| sccz80 | z80 | minsize | `-O3` | huffman | pass | 207085 | 1346032 | 188 | 524 | 1735 | 35.9 | pass |
| sccz80 | z80 | minsize | `-O3` | rle | pass | 31432 | 267766 | 91 | 250 | 1717 | 36.4 | pass |
| sccz80 | z80 | minsize | `-O3` | switch-op | pass | 31905 | 263907 | 117 | 254 | 1463 | 46.1 | pass |
| sccz80 | z80 | minsize | `-O3` | indirect | pass | 31905 | 215238 | 117 | 207 | 1433 | 56.5 | pass |
| sccz80 | z80 | minsize | `-O3` | word-div | pass | 215057 | 495160 | 58 | 144 | 1353 | 40.3 | pass |
| sccz80 | z80 | minsize | `-O3` | const-div | pass | 119178 | 278149 | 55 | 146 | 1355 | 37.7 | pass |
| sccz80 | z80 | minsize | `-O3` | hist-rmw | pass | 18295 | 140198 | 32 | 52 | 1261 | 61.5 | pass |
| sccz80 | z80 | minsize | `-O3` | stride-store | pass | 18631 | 149514 | 49 | 71 | 1280 | 69.0 | pass |
| sccz80 | z80 | minsize | `-O3` | lib-memcpy | pass | 5485 | 5782 | 3 | 17 | 1226 | 17.6 | pass |
| sccz80 | z80 | minsize | `-O3` | fadd | pass | 25190 | 47655 | 97 | 116 | 2750 | 83.6 | pass |
| sccz80 | z80 | minsize | `-O3` | fdiv | pass | 192542 | 215007 | 97 | 116 | 2750 | 83.6 | pass |
| sccz80 | z80 | size | `-O2` | byte-sum | pass | 6207 | 144366 | 28 | 93 | 1302 | 30.1 | pass |
| sccz80 | z80 | size | `-O2` | screen-copy | pass | 5465 | 157150 | 27 | 74 | 1283 | 36.5 | pass |
| sccz80 | z80 | size | `-O2` | serial-out | pass | 8850 | 108675 | 14 | 55 | 1264 | 25.5 | pass |
| sccz80 | z80 | size | `-O2` | lib-strlen | pass | 11007 | 11341 | 22 | 43 | 1252 | 51.2 | pass |
| sccz80 | z80 | size | `-O2` | isort | pass | 1845717 | 6462014 | 305 | 696 | 2005 | 43.8 | pass |
| sccz80 | z80 | size | `-O2` | huffman | pass | 207085 | 1346020 | 188 | 525 | 1736 | 35.8 | pass |
| sccz80 | z80 | size | `-O2` | rle | pass | 31432 | 269459 | 91 | 255 | 1722 | 35.7 | pass |
| sccz80 | z80 | size | `-O2` | switch-op | pass | 31905 | 263907 | 117 | 254 | 1463 | 46.1 | pass |
| sccz80 | z80 | size | `-O2` | indirect | pass | 31905 | 215362 | 117 | 208 | 1434 | 56.3 | pass |
| sccz80 | z80 | size | `-O2` | word-div | pass | 215057 | 495148 | 58 | 145 | 1354 | 40.0 | pass |
| sccz80 | z80 | size | `-O2` | const-div | pass | 119178 | 268555 | 55 | 151 | 1360 | 36.4 | pass |
| sccz80 | z80 | size | `-O2` | hist-rmw | pass | 18295 | 140198 | 32 | 52 | 1261 | 61.5 | pass |
| sccz80 | z80 | size | `-O2` | stride-store | pass | 18631 | 149514 | 49 | 71 | 1280 | 69.0 | pass |
| sccz80 | z80 | size | `-O2` | lib-memcpy | pass | 5485 | 5782 | 3 | 17 | 1226 | 17.6 | pass |
| sccz80 | z80 | size | `-O2` | fadd | pass | 25190 | 47643 | 97 | 117 | 2751 | 82.9 | pass |
| sccz80 | z80 | size | `-O2` | fdiv | pass | 192542 | 214995 | 97 | 117 | 2751 | 82.9 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6747 | 110665 | 63 | 112 | 1321 | 6.1 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 5465 | 113336 | 27 | 94 | 1303 | 4.8 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | serial-out | pass | 4691 | 81657 | 77 | 71 | 1280 | 5.7 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5518 | 11219 | 36 | 61 | 1270 | 49.2 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | isort | pass | 1699002 | 6394372 | 333 | 814 | 2123 | 26.6 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | huffman | pass | 207085 | 1117726 | 188 | 613 | 1824 | 18.5 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | rle | pass | 31432 | 218256 | 91 | 316 | 1783 | 14.4 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | switch-op | pass | 31905 | 230206 | 117 | 273 | 1482 | 13.9 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | indirect | pass | 31905 | 164755 | 117 | 236 | 1462 | 19.4 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | word-div | pass | 155930 | 434484 | 166 | 186 | 1395 | 35.9 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | const-div | pass | 85409 | 231806 | 181 | 176 | 1385 | 36.8 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | hist-rmw | pass | 24489 | 116665 | 42 | 65 | 1274 | 21.0 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | stride-store | pass | 10514 | 105700 | 77 | 95 | 1304 | 9.9 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | lib-memcpy | pass | 5465 | 5755 | 27 | 22 | 1231 | 95.0 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | fadd | pass | 25190 | 41925 | 97 | 142 | 2776 | 60.1 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | fdiv | pass | 192542 | 209277 | 97 | 142 | 2776 | 92.0 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6747 | 110665 | 63 | 112 | 1321 | 6.1 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 5465 | 113336 | 27 | 94 | 1303 | 4.8 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 4691 | 81657 | 77 | 71 | 1280 | 5.7 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5518 | 11219 | 36 | 61 | 1270 | 49.2 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | isort | pass | 1699002 | 6394372 | 333 | 814 | 2123 | 26.6 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 207085 | 1117726 | 188 | 613 | 1824 | 18.5 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | rle | pass | 31432 | 216527 | 91 | 314 | 1781 | 14.5 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | switch-op | pass | 31905 | 230206 | 117 | 273 | 1482 | 13.9 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | indirect | pass | 31905 | 164755 | 117 | 236 | 1462 | 19.4 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | word-div | pass | 155930 | 434484 | 166 | 186 | 1395 | 35.9 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | const-div | pass | 85409 | 231806 | 181 | 176 | 1385 | 36.8 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | hist-rmw | pass | 24489 | 116665 | 42 | 65 | 1274 | 21.0 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | stride-store | pass | 10514 | 105700 | 77 | 95 | 1304 | 9.9 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | lib-memcpy | pass | 5465 | 5755 | 27 | 22 | 1231 | 95.0 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | fadd | pass | 25190 | 41925 | 97 | 142 | 2776 | 60.1 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | fdiv | pass | 192542 | 209277 | 97 | 142 | 2776 | 92.0 | pass |
| sccz80 | 8080 | minsize | `-O3` | byte-sum | pass | 6950 | 169543 | 30 | 95 | 1237 | 31.6 | pass |
| sccz80 | 8080 | minsize | `-O3` | screen-copy | pass | 9898 | 152457 | 29 | 73 | 1215 | 39.7 | pass |
| sccz80 | 8080 | minsize | `-O3` | serial-out | pass | 9350 | 105207 | 16 | 55 | 1197 | 29.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | lib-strlen | pass | 10510 | 10844 | 22 | 43 | 1185 | 51.2 | pass |
| sccz80 | 8080 | minsize | `-O3` | isort | pass | 1865723 | 6410062 | 308 | 698 | 1940 | 44.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | huffman | pass | 221268 | 1429350 | 193 | 528 | 1928 | 36.6 | pass |
| sccz80 | 8080 | minsize | `-O3` | rle | pass | 32170 | 282864 | 91 | 249 | 1649 | 36.5 | pass |
| sccz80 | 8080 | minsize | `-O3` | switch-op | pass | 33195 | 257392 | 117 | 254 | 1396 | 46.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | indirect | pass | 33195 | 209549 | 117 | 205 | 1364 | 57.1 | pass |
| sccz80 | 8080 | minsize | `-O3` | word-div | pass | 222382 | 519764 | 58 | 146 | 1288 | 39.7 | pass |
| sccz80 | 8080 | minsize | `-O3` | const-div | pass | 122291 | 291229 | 55 | 151 | 1293 | 36.4 | pass |
| sccz80 | 8080 | minsize | `-O3` | hist-rmw | pass | 18790 | 136978 | 34 | 52 | 1194 | 65.4 | pass |
| sccz80 | 8080 | minsize | `-O3` | stride-store | pass | 20113 | 145058 | 49 | 71 | 1213 | 69.0 | pass |
| sccz80 | 8080 | minsize | `-O3` | lib-memcpy | pass | 12155 | 12451 | 3 | 17 | 1159 | 17.6 | pass |
| sccz80 | 8080 | minsize | `-O3` | fadd | pass | 51588 | 73457 | 98 | 117 | 2084 | 83.8 | pass |
| sccz80 | 8080 | minsize | `-O3` | fdiv | pass | 442633 | 464502 | 98 | 117 | 2114 | 83.8 | pass |
| sccz80 | 8080 | size | `-O2` | byte-sum | pass | 6950 | 164356 | 30 | 96 | 1238 | 31.3 | pass |
| sccz80 | 8080 | size | `-O2` | screen-copy | pass | 9898 | 152447 | 29 | 74 | 1216 | 39.2 | pass |
| sccz80 | 8080 | size | `-O2` | serial-out | pass | 9350 | 105207 | 16 | 55 | 1197 | 29.1 | pass |
| sccz80 | 8080 | size | `-O2` | lib-strlen | pass | 10510 | 10844 | 22 | 43 | 1185 | 51.2 | pass |
| sccz80 | 8080 | size | `-O2` | isort | pass | 1865723 | 6410052 | 308 | 699 | 1941 | 44.1 | pass |
| sccz80 | 8080 | size | `-O2` | huffman | pass | 221268 | 1426850 | 193 | 531 | 1931 | 36.3 | pass |
| sccz80 | 8080 | size | `-O2` | rle | pass | 32170 | 282083 | 91 | 255 | 1655 | 35.7 | pass |
| sccz80 | 8080 | size | `-O2` | switch-op | pass | 33195 | 257392 | 117 | 254 | 1396 | 46.1 | pass |
| sccz80 | 8080 | size | `-O2` | indirect | pass | 33195 | 209704 | 117 | 206 | 1365 | 56.8 | pass |
| sccz80 | 8080 | size | `-O2` | word-div | pass | 222382 | 514567 | 58 | 148 | 1290 | 39.2 | pass |
| sccz80 | 8080 | size | `-O2` | const-div | pass | 122291 | 279790 | 55 | 157 | 1299 | 35.0 | pass |
| sccz80 | 8080 | size | `-O2` | hist-rmw | pass | 18790 | 136978 | 34 | 52 | 1194 | 65.4 | pass |
| sccz80 | 8080 | size | `-O2` | stride-store | pass | 20113 | 145058 | 49 | 71 | 1213 | 69.0 | pass |
| sccz80 | 8080 | size | `-O2` | lib-memcpy | pass | 12155 | 12451 | 3 | 17 | 1159 | 17.6 | pass |
| sccz80 | 8080 | size | `-O2` | fadd | pass | 51588 | 73437 | 98 | 119 | 2086 | 82.4 | pass |
| sccz80 | 8080 | size | `-O2` | fdiv | pass | 442633 | 464482 | 98 | 119 | 2116 | 82.4 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6998 | 117815 | 69 | 118 | 1260 | 5.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 6240 | 110117 | 112 | 94 | 1236 | 5.7 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | serial-out | pass | 8286 | 79179 | 63 | 71 | 1213 | 10.5 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5990 | 10724 | 85 | 61 | 1203 | 55.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | isort | pass | 1714849 | 6343373 | 336 | 817 | 2059 | 27.0 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | huffman | pass | 221268 | 1196029 | 193 | 620 | 2020 | 18.5 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | rle | pass | 32170 | 216444 | 91 | 321 | 1721 | 14.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | switch-op | pass | 33195 | 224683 | 117 | 273 | 1415 | 14.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | indirect | pass | 33195 | 160550 | 117 | 234 | 1393 | 20.7 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | word-div | pass | 149517 | 442049 | 182 | 192 | 1334 | 33.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | const-div | pass | 84776 | 236155 | 194 | 185 | 1327 | 35.9 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | hist-rmw | pass | 23991 | 113941 | 42 | 65 | 1207 | 21.1 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | stride-store | pass | 10271 | 102728 | 77 | 95 | 1237 | 10.0 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | lib-memcpy | pass | 8792 | 12424 | 66 | 22 | 1164 | 70.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | fadd | pass | 51588 | 67855 | 98 | 147 | 2114 | 76.0 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | fdiv | pass | 442633 | 458900 | 98 | 147 | 2144 | 96.5 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6998 | 117815 | 69 | 118 | 1260 | 5.9 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 6240 | 110117 | 112 | 94 | 1236 | 5.7 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 8286 | 79179 | 63 | 71 | 1213 | 10.5 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5990 | 10724 | 85 | 61 | 1203 | 55.9 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | isort | pass | 1714849 | 6343373 | 336 | 817 | 2059 | 27.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 221268 | 1196029 | 193 | 620 | 2020 | 18.5 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | rle | pass | 32170 | 214715 | 91 | 319 | 1719 | 15.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | switch-op | pass | 33195 | 224683 | 117 | 273 | 1415 | 14.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | indirect | pass | 33195 | 160550 | 117 | 234 | 1393 | 20.7 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | word-div | pass | 149517 | 442049 | 182 | 192 | 1334 | 33.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | const-div | pass | 84776 | 236155 | 194 | 185 | 1327 | 35.9 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | hist-rmw | pass | 23991 | 113941 | 42 | 65 | 1207 | 21.1 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | stride-store | pass | 10271 | 102728 | 77 | 95 | 1237 | 10.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | lib-memcpy | pass | 8792 | 12424 | 66 | 22 | 1164 | 70.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | fadd | pass | 51588 | 67855 | 98 | 147 | 2114 | 76.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | fdiv | pass | 442633 | 458900 | 98 | 147 | 2144 | 96.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 1262 | 30.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | screen-copy | pass | 9147 | 75723 | 24 | 62 | 1242 | 38.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | serial-out | pass | 8860 | 55855 | 16 | 44 | 1224 | 36.4 | pass |
| sccz80 | 8085 | minsize | `-O3` | lib-strlen | pass | 10193 | 10344 | 16 | 37 | 1217 | 43.2 | pass |
| sccz80 | 8085 | minsize | `-O3` | isort | pass | 1829799 | 5628110 | 303 | 672 | 1952 | 45.1 | pass |
| sccz80 | 8085 | minsize | `-O3` | huffman | pass | 206912 | 925858 | 188 | 486 | 1924 | 38.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | rle | pass | 30972 | 180028 | 86 | 228 | 1666 | 37.7 | pass |
| sccz80 | 8085 | minsize | `-O3` | switch-op | pass | 29305 | 196525 | 112 | 247 | 1427 | 45.3 | pass |
| sccz80 | 8085 | minsize | `-O3` | indirect | pass | 29305 | 124235 | 112 | 197 | 1394 | 56.9 | pass |
| sccz80 | 8085 | minsize | `-O3` | word-div | pass | 213557 | 360241 | 53 | 121 | 1301 | 43.8 | pass |
| sccz80 | 8085 | minsize | `-O3` | const-div | pass | 117085 | 185487 | 50 | 116 | 1296 | 43.1 | pass |
| sccz80 | 8085 | minsize | `-O3` | hist-rmw | pass | 18533 | 70428 | 29 | 51 | 1231 | 56.9 | pass |
| sccz80 | 8085 | minsize | `-O3` | stride-store | pass | 17879 | 68334 | 44 | 62 | 1242 | 71.0 | pass |
| sccz80 | 8085 | minsize | `-O3` | lib-memcpy | pass | 12652 | 12796 | 3 | 19 | 1199 | 15.8 | pass |
| sccz80 | 8085 | minsize | `-O3` | fadd | pass | 48315 | 59902 | 93 | 100 | 2031 | 93.0 | pass |
| sccz80 | 8085 | minsize | `-O3` | fdiv | pass | 382095 | 393682 | 93 | 100 | 2046 | 93.0 | pass |
| sccz80 | 8085 | size | `-O2` | byte-sum | pass | 6445 | 78461 | 25 | 82 | 1262 | 30.5 | pass |
| sccz80 | 8085 | size | `-O2` | screen-copy | pass | 9147 | 75723 | 24 | 62 | 1242 | 38.7 | pass |
| sccz80 | 8085 | size | `-O2` | serial-out | pass | 8860 | 55855 | 16 | 44 | 1224 | 36.4 | pass |
| sccz80 | 8085 | size | `-O2` | lib-strlen | pass | 10193 | 10344 | 16 | 37 | 1217 | 43.2 | pass |
| sccz80 | 8085 | size | `-O2` | isort | pass | 1829799 | 5628110 | 303 | 672 | 1952 | 45.1 | pass |
| sccz80 | 8085 | size | `-O2` | huffman | pass | 206912 | 925858 | 188 | 486 | 1924 | 38.7 | pass |
| sccz80 | 8085 | size | `-O2` | rle | pass | 30972 | 181757 | 86 | 230 | 1668 | 37.4 | pass |
| sccz80 | 8085 | size | `-O2` | switch-op | pass | 29305 | 196525 | 112 | 247 | 1427 | 45.3 | pass |
| sccz80 | 8085 | size | `-O2` | indirect | pass | 29305 | 124359 | 112 | 198 | 1395 | 56.6 | pass |
| sccz80 | 8085 | size | `-O2` | word-div | pass | 213557 | 360241 | 53 | 121 | 1301 | 43.8 | pass |
| sccz80 | 8085 | size | `-O2` | const-div | pass | 117085 | 185487 | 50 | 116 | 1296 | 43.1 | pass |
| sccz80 | 8085 | size | `-O2` | hist-rmw | pass | 18533 | 70428 | 29 | 51 | 1231 | 56.9 | pass |
| sccz80 | 8085 | size | `-O2` | stride-store | pass | 17879 | 68334 | 44 | 62 | 1242 | 71.0 | pass |
| sccz80 | 8085 | size | `-O2` | lib-memcpy | pass | 12652 | 12796 | 3 | 19 | 1199 | 15.8 | pass |
| sccz80 | 8085 | size | `-O2` | fadd | pass | 48315 | 59902 | 93 | 100 | 2031 | 93.0 | pass |
| sccz80 | 8085 | size | `-O2` | fdiv | pass | 382095 | 393682 | 93 | 100 | 2046 | 93.0 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6979 | 78461 | 64 | 82 | 1262 | 8.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 5929 | 75723 | 96 | 62 | 1242 | 7.8 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | serial-out | pass | 8036 | 55855 | 63 | 44 | 1224 | 14.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5487 | 10344 | 80 | 37 | 1217 | 53.0 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | isort | pass | 1682834 | 5628110 | 331 | 672 | 1952 | 29.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | huffman | pass | 206912 | 924514 | 188 | 484 | 1922 | 22.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | rle | pass | 30972 | 175380 | 86 | 234 | 1672 | 17.7 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | switch-op | pass | 29305 | 196525 | 112 | 247 | 1427 | 14.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | indirect | pass | 29305 | 124235 | 112 | 197 | 1394 | 23.6 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | word-div | pass | 144891 | 360241 | 177 | 121 | 1301 | 40.2 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | const-div | pass | 81661 | 185487 | 189 | 116 | 1296 | 44.0 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | hist-rmw | pass | 24225 | 70428 | 37 | 51 | 1231 | 34.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | stride-store | pass | 10497 | 68334 | 72 | 62 | 1242 | 15.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | lib-memcpy | pass | 7301 | 12796 | 58 | 19 | 1199 | 57.1 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | fadd | pass | 48315 | 59902 | 93 | 100 | 2031 | 80.7 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | fdiv | pass | 382095 | 393682 | 93 | 100 | 2046 | 97.1 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6979 | 78461 | 64 | 82 | 1262 | 8.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 5929 | 75723 | 96 | 62 | 1242 | 7.8 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 8036 | 55855 | 63 | 44 | 1224 | 14.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5487 | 10344 | 80 | 37 | 1217 | 53.0 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | isort | pass | 1682834 | 5628110 | 331 | 672 | 1952 | 29.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 206912 | 924514 | 188 | 484 | 1922 | 22.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | rle | pass | 30972 | 173651 | 86 | 232 | 1670 | 17.8 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | switch-op | pass | 29305 | 196525 | 112 | 247 | 1427 | 14.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | indirect | pass | 29305 | 124235 | 112 | 197 | 1394 | 23.6 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | word-div | pass | 144891 | 360241 | 177 | 121 | 1301 | 40.2 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | const-div | pass | 81661 | 185487 | 189 | 116 | 1296 | 44.0 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | hist-rmw | pass | 24225 | 70428 | 37 | 51 | 1231 | 34.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | stride-store | pass | 10497 | 68334 | 72 | 62 | 1242 | 15.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | lib-memcpy | pass | 7301 | 12796 | 58 | 19 | 1199 | 57.1 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | fadd | pass | 48315 | 59902 | 93 | 100 | 2031 | 80.7 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | fdiv | pass | 382095 | 393682 | 93 | 100 | 2046 | 97.1 | pass |
| sccz80 | sm83 | minsize | `-O3` | byte-sum | pass | 6284 | 85564 | 27 | 91 | 1344 | 29.7 | pass |
| sccz80 | sm83 | minsize | `-O3` | screen-copy | pass | 9232 | 108288 | 25 | 70 | 1323 | 35.7 | pass |
| sccz80 | sm83 | minsize | `-O3` | serial-out | pass | 8180 | 79464 | 18 | 46 | 1299 | 39.1 | pass |
| sccz80 | sm83 | minsize | `-O3` | lib-strlen | pass | 9284 | 9632 | 21 | 45 | 1298 | 46.7 | pass |
| sccz80 | sm83 | minsize | `-O3` | isort | pass | 2052408 | 7429944 | 305 | 733 | 2086 | 41.6 | pass |
| sccz80 | sm83 | minsize | `-O3` | huffman | pass | 241184 | 1249764 | 217 | 527 | 2038 | 41.2 | pass |
| sccz80 | sm83 | minsize | `-O3` | rle | pass | 25208 | 310724 | 83 | 283 | 1794 | 29.3 | pass |
| sccz80 | sm83 | minsize | `-O3` | switch-op | pass | 28492 | 269308 | 97 | 237 | 1490 | 40.9 | pass |
| sccz80 | sm83 | minsize | `-O3` | indirect | pass | 28492 | 161484 | 97 | 224 | 1494 | 43.3 | pass |
| sccz80 | sm83 | minsize | `-O3` | word-div | pass | 186496 | 431968 | 54 | 141 | 1394 | 38.3 | pass |
| sccz80 | sm83 | minsize | `-O3` | const-div | pass | 113012 | 275964 | 51 | 143 | 1396 | 35.7 | pass |
| sccz80 | sm83 | minsize | `-O3` | hist-rmw | pass | 21088 | 100212 | 31 | 58 | 1311 | 53.4 | pass |
| sccz80 | sm83 | minsize | `-O3` | stride-store | pass | 18212 | 114240 | 45 | 75 | 1328 | 60.0 | pass |
| sccz80 | sm83 | minsize | `-O3` | lib-memcpy | pass | 14244 | 14472 | 3 | 25 | 1278 | 12.0 | pass |
| sccz80 | sm83 | minsize | `-O3` | fadd | pass | 62636 | 76472 | 102 | 115 | 2231 | 88.7 | pass |
| sccz80 | sm83 | minsize | `-O3` | fdiv | pass | 448056 | 461892 | 102 | 115 | 2205 | 88.7 | pass |
| sccz80 | sm83 | size | `-O2` | byte-sum | pass | 6284 | 85476 | 27 | 89 | 1342 | 30.3 | pass |
| sccz80 | sm83 | size | `-O2` | screen-copy | pass | 9232 | 88396 | 25 | 66 | 1319 | 37.9 | pass |
| sccz80 | sm83 | size | `-O2` | serial-out | pass | 8180 | 59624 | 18 | 43 | 1296 | 41.9 | pass |
| sccz80 | sm83 | size | `-O2` | lib-strlen | pass | 9284 | 9500 | 21 | 41 | 1294 | 51.2 | pass |
| sccz80 | sm83 | size | `-O2` | isort | pass | 2052408 | 7361856 | 305 | 704 | 2057 | 43.3 | pass |
| sccz80 | sm83 | size | `-O2` | huffman | pass | 241184 | 1146968 | 217 | 518 | 2029 | 41.9 | pass |
| sccz80 | sm83 | size | `-O2` | rle | pass | 25208 | 235536 | 83 | 272 | 1783 | 30.5 | pass |
| sccz80 | sm83 | size | `-O2` | switch-op | pass | 28492 | 251452 | 97 | 236 | 1489 | 41.1 | pass |
| sccz80 | sm83 | size | `-O2` | indirect | pass | 28492 | 141644 | 97 | 221 | 1491 | 43.9 | pass |
| sccz80 | sm83 | size | `-O2` | word-div | pass | 186496 | 424860 | 54 | 135 | 1388 | 40.0 | pass |
| sccz80 | sm83 | size | `-O2` | const-div | pass | 113012 | 246304 | 51 | 137 | 1390 | 37.2 | pass |
| sccz80 | sm83 | size | `-O2` | hist-rmw | pass | 21088 | 80372 | 31 | 55 | 1308 | 56.4 | pass |
| sccz80 | sm83 | size | `-O2` | stride-store | pass | 18212 | 74588 | 45 | 68 | 1321 | 66.2 | pass |
| sccz80 | sm83 | size | `-O2` | lib-memcpy | pass | 14244 | 14420 | 3 | 24 | 1277 | 12.5 | pass |
| sccz80 | sm83 | size | `-O2` | fadd | pass | 62636 | 74656 | 102 | 113 | 2229 | 90.3 | pass |
| sccz80 | sm83 | size | `-O2` | fdiv | pass | 448056 | 460076 | 102 | 113 | 2203 | 90.3 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 4708 | 85476 | 107 | 89 | 1342 | 5.5 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 6856 | 88396 | 97 | 66 | 1319 | 7.8 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | serial-out | pass | 6080 | 59624 | 77 | 43 | 1296 | 10.2 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 5280 | 9500 | 29 | 41 | 1294 | 55.6 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | isort | pass | 1896620 | 7360788 | 333 | 702 | 2055 | 25.8 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | huffman | pass | 241184 | 1082048 | 217 | 552 | 2063 | 22.3 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | rle | pass | 25208 | 244504 | 83 | 296 | 1807 | 10.3 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | switch-op | pass | 28492 | 251452 | 97 | 236 | 1489 | 11.3 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | indirect | pass | 28492 | 141644 | 97 | 221 | 1491 | 20.1 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | word-div | pass | 131172 | 424856 | 168 | 134 | 1387 | 30.9 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | const-div | pass | 82020 | 264508 | 181 | 156 | 1409 | 31.0 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | hist-rmw | pass | 22116 | 80372 | 57 | 55 | 1308 | 27.5 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | stride-store | pass | 11360 | 74588 | 72 | 68 | 1321 | 15.2 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | lib-memcpy | pass | 7164 | 14420 | 67 | 24 | 1277 | 49.7 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | fadd | pass | 61812 | 74740 | 139 | 121 | 2237 | 82.7 | pass |
| sccz80 | sm83 | speed | `-O2 --opt-code-speed` | fdiv | pass | 447232 | 460160 | 139 | 121 | 2211 | 97.2 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 4708 | 85620 | 107 | 100 | 1353 | 5.5 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 6856 | 88396 | 97 | 66 | 1319 | 7.8 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 6080 | 59624 | 77 | 43 | 1296 | 10.2 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 5280 | 9528 | 29 | 43 | 1296 | 55.4 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | isort | pass | 1896620 | 7369760 | 333 | 709 | 2062 | 25.7 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | huffman | pass | 241184 | 1082068 | 217 | 552 | 2063 | 22.3 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | rle | pass | 25208 | 242528 | 83 | 294 | 1805 | 10.4 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | switch-op | pass | 28492 | 251452 | 97 | 236 | 1489 | 11.3 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | indirect | pass | 28492 | 141644 | 97 | 221 | 1491 | 20.1 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | word-div | pass | 131172 | 431916 | 168 | 147 | 1400 | 30.4 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | const-div | pass | 82020 | 268096 | 181 | 169 | 1422 | 30.6 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | hist-rmw | pass | 22116 | 80372 | 57 | 55 | 1308 | 27.5 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | stride-store | pass | 11360 | 74588 | 72 | 68 | 1321 | 15.2 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | lib-memcpy | pass | 7164 | 14420 | 67 | 24 | 1277 | 49.7 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | fadd | pass | 61812 | 74760 | 139 | 121 | 2237 | 82.7 | pass |
| sccz80 | sm83 | aggressive | `-O3 --opt-code-speed` | fdiv | pass | 447232 | 460180 | 139 | 121 | 2211 | 97.2 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6207 | 24528 | 28 | 61 | 1270 | 45.9 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 5465 | 21252 | 27 | 65 | 1274 | 41.5 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8850 | 21193 | 14 | 38 | 1247 | 36.8 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 11007 | 11031 | 22 | 28 | 1237 | 78.6 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | isort | pass | 1845717 | 3809683 | 305 | 498 | 1807 | 61.2 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | huffman | pass | 207085 | 519517 | 188 | 364 | 1575 | 51.6 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | rle | pass | 31432 | 112860 | 91 | 192 | 1659 | 47.4 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | switch-op | pass | 31905 | 63192 | 117 | 168 | 1377 | 69.6 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | indirect | pass | 31905 | 89107 | 117 | 178 | 1404 | 65.7 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | word-div | pass | 215057 | 310693 | 58 | 114 | 1323 | 50.9 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | const-div | pass | 119178 | 212029 | 55 | 90 | 1299 | 61.1 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | hist-rmw | pass | 18295 | 31913 | 32 | 58 | 1267 | 55.2 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | stride-store | pass | 18631 | 42691 | 49 | 73 | 1282 | 67.1 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | lib-memcpy | pass | 5485 | 5781 | 3 | 19 | 1228 | 15.8 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | fadd | pass | 25190 | 49005 | 97 | 126 | 2760 | 77.0 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | fdiv | pass | 192542 | 216357 | 97 | 126 | 2760 | 77.0 | pass |
| 80cc | z80 | size | `-O2` | byte-sum | pass | 6207 | 23966 | 28 | 70 | 1279 | 40.0 | pass |
| 80cc | z80 | size | `-O2` | screen-copy | pass | 5465 | 13365 | 27 | 67 | 1276 | 40.3 | pass |
| 80cc | z80 | size | `-O2` | serial-out | pass | 8850 | 20631 | 14 | 47 | 1256 | 29.8 | pass |
| 80cc | z80 | size | `-O2` | lib-strlen | pass | 11007 | 11004 | 22 | 33 | 1242 | 66.7 | pass |
| 80cc | z80 | size | `-O2` | isort | pass | 1845717 | 3790205 | 305 | 502 | 1811 | 60.8 | pass |
| 80cc | z80 | size | `-O2` | huffman | pass | 207085 | 515747 | 188 | 376 | 1587 | 50.0 | pass |
| 80cc | z80 | size | `-O2` | rle | pass | 31432 | 109733 | 91 | 197 | 1664 | 46.2 | pass |
| 80cc | z80 | size | `-O2` | switch-op | pass | 31905 | 62388 | 117 | 175 | 1384 | 66.9 | pass |
| 80cc | z80 | size | `-O2` | indirect | pass | 31905 | 88614 | 117 | 180 | 1406 | 65.0 | pass |
| 80cc | z80 | size | `-O2` | word-div | pass | 215057 | 308022 | 58 | 118 | 1327 | 49.2 | pass |
| 80cc | z80 | size | `-O2` | const-div | pass | 119178 | 182656 | 55 | 106 | 1315 | 51.9 | pass |
| 80cc | z80 | size | `-O2` | hist-rmw | pass | 18295 | 31351 | 32 | 67 | 1276 | 47.8 | pass |
| 80cc | z80 | size | `-O2` | stride-store | pass | 18631 | 42198 | 49 | 75 | 1284 | 65.3 | pass |
| 80cc | z80 | size | `-O2` | lib-memcpy | pass | 5485 | 5700 | 3 | 34 | 1243 | 8.8 | pass |
| 80cc | z80 | size | `-O2` | fadd | pass | 25190 | 41957 | 97 | 158 | 2792 | 61.4 | pass |
| 80cc | z80 | size | `-O2` | fdiv | pass | 192542 | 209309 | 97 | 158 | 2792 | 61.4 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | byte-sum | pass | 6747 | 23966 | 63 | 70 | 1279 | 28.2 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | screen-copy | pass | 5465 | 13365 | 27 | 67 | 1276 | 40.9 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | serial-out | pass | 4691 | 20631 | 77 | 47 | 1256 | 22.7 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | lib-strlen | pass | 5518 | 11004 | 36 | 33 | 1242 | 50.1 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | isort | pass | 1699002 | 3790205 | 333 | 502 | 1811 | 44.8 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | huffman | pass | 207085 | 515747 | 188 | 376 | 1587 | 40.2 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | rle | pass | 31432 | 109733 | 91 | 197 | 1664 | 28.6 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | switch-op | pass | 31905 | 62388 | 117 | 175 | 1384 | 51.1 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | indirect | pass | 31905 | 88614 | 117 | 180 | 1406 | 36.0 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | word-div | pass | 155930 | 308022 | 166 | 118 | 1327 | 50.6 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | const-div | pass | 85409 | 182656 | 181 | 106 | 1315 | 46.8 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | hist-rmw | pass | 24489 | 31351 | 42 | 67 | 1276 | 78.1 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | stride-store | pass | 10514 | 42198 | 77 | 75 | 1284 | 24.9 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | lib-memcpy | pass | 5465 | 5700 | 27 | 34 | 1243 | 95.9 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | fadd | pass | 25190 | 41957 | 97 | 158 | 2792 | 60.0 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | fdiv | pass | 192542 | 209309 | 97 | 158 | 2792 | 92.0 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | byte-sum | pass | 6747 | 23966 | 63 | 70 | 1279 | 28.2 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | screen-copy | pass | 5465 | 13365 | 27 | 67 | 1276 | 40.9 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | serial-out | pass | 4691 | 20631 | 77 | 47 | 1256 | 22.7 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | lib-strlen | pass | 5518 | 11004 | 36 | 33 | 1242 | 50.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | isort | pass | 1699002 | 3790205 | 333 | 502 | 1811 | 44.8 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | huffman | pass | 207085 | 515747 | 188 | 376 | 1587 | 40.2 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | rle | pass | 31432 | 109733 | 91 | 197 | 1664 | 28.6 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | switch-op | pass | 31905 | 62388 | 117 | 175 | 1384 | 51.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | indirect | pass | 31905 | 88614 | 117 | 180 | 1406 | 36.0 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | word-div | pass | 155930 | 308022 | 166 | 118 | 1327 | 50.6 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | const-div | pass | 85409 | 182656 | 181 | 106 | 1315 | 46.8 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | hist-rmw | pass | 24489 | 31351 | 42 | 67 | 1276 | 78.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | stride-store | pass | 10514 | 42198 | 77 | 75 | 1284 | 24.9 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | lib-memcpy | pass | 5465 | 5700 | 27 | 34 | 1243 | 95.9 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | fadd | pass | 25190 | 41957 | 97 | 158 | 2792 | 60.0 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | fdiv | pass | 192542 | 209309 | 97 | 158 | 2792 | 92.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6950 | 24029 | 30 | 63 | 1205 | 47.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9898 | 21141 | 29 | 72 | 1214 | 40.3 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | serial-out | pass | 9350 | 20946 | 16 | 40 | 1182 | 40.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 10510 | 10541 | 22 | 28 | 1170 | 78.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | isort | pass | 1865723 | 4070807 | 308 | 548 | 1790 | 56.2 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | huffman | pass | 221268 | 614769 | 193 | 477 | 1877 | 40.5 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | rle | pass | 32170 | 118274 | 91 | 228 | 1628 | 39.9 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | switch-op | pass | 33195 | 65983 | 117 | 181 | 1323 | 64.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | indirect | pass | 33195 | 101369 | 117 | 180 | 1339 | 65.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | word-div | pass | 222382 | 340794 | 58 | 141 | 1283 | 41.1 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | const-div | pass | 122291 | 212033 | 55 | 93 | 1235 | 59.1 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | hist-rmw | pass | 18790 | 42682 | 34 | 45 | 1187 | 75.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | stride-store | pass | 20113 | 66659 | 49 | 74 | 1216 | 66.2 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | lib-memcpy | pass | 12155 | 12448 | 3 | 19 | 1161 | 15.8 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | fadd | pass | 51588 | 74920 | 98 | 126 | 2093 | 77.8 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | fdiv | pass | 442633 | 465965 | 98 | 126 | 2123 | 77.8 | pass |
| 80cc | 8080 | size | `-O2` | byte-sum | pass | 6950 | 23960 | 30 | 70 | 1212 | 42.9 | pass |
| 80cc | 8080 | size | `-O2` | screen-copy | pass | 9898 | 13358 | 29 | 67 | 1209 | 43.3 | pass |
| 80cc | 8080 | size | `-O2` | serial-out | pass | 9350 | 20877 | 16 | 47 | 1189 | 34.0 | pass |
| 80cc | 8080 | size | `-O2` | lib-strlen | pass | 10510 | 10514 | 22 | 33 | 1175 | 66.7 | pass |
| 80cc | 8080 | size | `-O2` | isort | pass | 1865723 | 4053809 | 308 | 571 | 1813 | 53.9 | pass |
| 80cc | 8080 | size | `-O2` | huffman | pass | 221268 | 727291 | 193 | 593 | 1993 | 32.5 | pass |
| 80cc | 8080 | size | `-O2` | rle | pass | 32170 | 118274 | 91 | 228 | 1628 | 39.9 | pass |
| 80cc | 8080 | size | `-O2` | switch-op | pass | 33195 | 65914 | 117 | 188 | 1330 | 62.2 | pass |
| 80cc | 8080 | size | `-O2` | indirect | pass | 33195 | 93465 | 117 | 184 | 1343 | 63.6 | pass |
| 80cc | 8080 | size | `-O2` | word-div | pass | 222382 | 334125 | 58 | 146 | 1288 | 39.7 | pass |
| 80cc | 8080 | size | `-O2` | const-div | pass | 122291 | 194909 | 55 | 122 | 1264 | 45.1 | pass |
| 80cc | 8080 | size | `-O2` | hist-rmw | pass | 18790 | 35944 | 34 | 57 | 1199 | 59.6 | pass |
| 80cc | 8080 | size | `-O2` | stride-store | pass | 20113 | 66632 | 49 | 79 | 1221 | 62.0 | pass |
| 80cc | 8080 | size | `-O2` | lib-memcpy | pass | 12155 | 12367 | 3 | 34 | 1176 | 8.8 | pass |
| 80cc | 8080 | size | `-O2` | fadd | pass | 51588 | 68232 | 98 | 165 | 2132 | 59.4 | pass |
| 80cc | 8080 | size | `-O2` | fdiv | pass | 442633 | 459277 | 98 | 165 | 2162 | 59.4 | pass |
| 80cc | 8080 | speed | `-O2` | byte-sum | pass | 6998 | 23960 | 69 | 70 | 1212 | 29.2 | pass |
| 80cc | 8080 | speed | `-O2` | screen-copy | pass | 6240 | 13358 | 112 | 67 | 1209 | 46.7 | pass |
| 80cc | 8080 | speed | `-O2` | serial-out | pass | 8286 | 20877 | 63 | 47 | 1189 | 39.7 | pass |
| 80cc | 8080 | speed | `-O2` | lib-strlen | pass | 5990 | 10514 | 85 | 33 | 1175 | 57.0 | pass |
| 80cc | 8080 | speed | `-O2` | isort | pass | 1714849 | 4053809 | 336 | 571 | 1813 | 42.3 | pass |
| 80cc | 8080 | speed | `-O2` | huffman | pass | 221268 | 727291 | 193 | 593 | 1993 | 30.4 | pass |
| 80cc | 8080 | speed | `-O2` | rle | pass | 32170 | 118274 | 91 | 228 | 1628 | 27.2 | pass |
| 80cc | 8080 | speed | `-O2` | switch-op | pass | 33195 | 65914 | 117 | 188 | 1330 | 50.4 | pass |
| 80cc | 8080 | speed | `-O2` | indirect | pass | 33195 | 93465 | 117 | 184 | 1343 | 35.5 | pass |
| 80cc | 8080 | speed | `-O2` | word-div | pass | 149517 | 334125 | 182 | 146 | 1288 | 44.7 | pass |
| 80cc | 8080 | speed | `-O2` | const-div | pass | 84776 | 194909 | 194 | 122 | 1264 | 43.5 | pass |
| 80cc | 8080 | speed | `-O2` | hist-rmw | pass | 23991 | 35944 | 42 | 57 | 1199 | 66.7 | pass |
| 80cc | 8080 | speed | `-O2` | stride-store | pass | 10271 | 66632 | 77 | 79 | 1221 | 15.4 | pass |
| 80cc | 8080 | speed | `-O2` | lib-memcpy | pass | 8792 | 12367 | 66 | 34 | 1176 | 71.1 | pass |
| 80cc | 8080 | speed | `-O2` | fadd | pass | 51588 | 68232 | 98 | 165 | 2132 | 75.6 | pass |
| 80cc | 8080 | speed | `-O2` | fdiv | pass | 442633 | 459277 | 98 | 165 | 2162 | 96.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | byte-sum | pass | 6998 | 23960 | 69 | 70 | 1212 | 29.2 | pass |
| 80cc | 8080 | aggressive | `-O3` | screen-copy | pass | 6240 | 13358 | 112 | 67 | 1209 | 46.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | serial-out | pass | 8286 | 20877 | 63 | 47 | 1189 | 39.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | lib-strlen | pass | 5990 | 10514 | 85 | 33 | 1175 | 57.0 | pass |
| 80cc | 8080 | aggressive | `-O3` | isort | pass | 1714849 | 4053809 | 336 | 571 | 1813 | 42.3 | pass |
| 80cc | 8080 | aggressive | `-O3` | huffman | pass | 221268 | 727291 | 193 | 593 | 1993 | 30.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | rle | pass | 32170 | 118274 | 91 | 228 | 1628 | 27.2 | pass |
| 80cc | 8080 | aggressive | `-O3` | switch-op | pass | 33195 | 65914 | 117 | 188 | 1330 | 50.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | indirect | pass | 33195 | 93465 | 117 | 184 | 1343 | 35.5 | pass |
| 80cc | 8080 | aggressive | `-O3` | word-div | pass | 149517 | 334125 | 182 | 146 | 1288 | 44.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | const-div | pass | 84776 | 194909 | 194 | 122 | 1264 | 43.5 | pass |
| 80cc | 8080 | aggressive | `-O3` | hist-rmw | pass | 23991 | 35944 | 42 | 57 | 1199 | 66.7 | pass |
| 80cc | 8080 | aggressive | `-O3` | stride-store | pass | 10271 | 66632 | 77 | 79 | 1221 | 15.4 | pass |
| 80cc | 8080 | aggressive | `-O3` | lib-memcpy | pass | 8792 | 12367 | 66 | 34 | 1176 | 71.1 | pass |
| 80cc | 8080 | aggressive | `-O3` | fadd | pass | 51588 | 68232 | 98 | 165 | 2132 | 75.6 | pass |
| 80cc | 8080 | aggressive | `-O3` | fdiv | pass | 442633 | 459277 | 98 | 165 | 2162 | 96.4 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 1236 | 44.6 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9147 | 18771 | 24 | 57 | 1237 | 42.1 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8860 | 20605 | 16 | 39 | 1219 | 41.0 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 10193 | 10241 | 16 | 27 | 1207 | 59.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | isort | pass | 1829799 | 3598952 | 303 | 479 | 1759 | 63.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | huffman | pass | 206912 | 541739 | 188 | 384 | 1822 | 49.0 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | rle | pass | 30972 | 110726 | 86 | 200 | 1638 | 43.0 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | switch-op | pass | 29305 | 61491 | 112 | 168 | 1348 | 66.7 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | indirect | pass | 29305 | 82350 | 112 | 157 | 1354 | 71.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | word-div | pass | 213557 | 303998 | 53 | 115 | 1295 | 46.1 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | const-div | pass | 117085 | 164394 | 50 | 78 | 1258 | 64.1 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | hist-rmw | pass | 18533 | 35178 | 29 | 46 | 1226 | 63.0 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | stride-store | pass | 17879 | 52738 | 44 | 56 | 1236 | 78.6 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | lib-memcpy | pass | 12652 | 12796 | 3 | 19 | 1199 | 15.8 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | fadd | pass | 48315 | 67782 | 93 | 109 | 2040 | 85.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | fdiv | pass | 382095 | 401562 | 93 | 109 | 2055 | 85.3 | pass |
| 80cc | 8085 | size | `-O2` | byte-sum | pass | 6445 | 22441 | 25 | 56 | 1236 | 44.6 | pass |
| 80cc | 8085 | size | `-O2` | screen-copy | pass | 9147 | 13315 | 24 | 55 | 1235 | 43.6 | pass |
| 80cc | 8085 | size | `-O2` | serial-out | pass | 8860 | 20605 | 16 | 39 | 1219 | 41.0 | pass |
| 80cc | 8085 | size | `-O2` | lib-strlen | pass | 10193 | 10241 | 16 | 27 | 1207 | 59.3 | pass |
| 80cc | 8085 | size | `-O2` | isort | pass | 1829799 | 3622448 | 303 | 481 | 1761 | 63.0 | pass |
| 80cc | 8085 | size | `-O2` | huffman | pass | 206912 | 562096 | 188 | 414 | 1852 | 45.4 | pass |
| 80cc | 8085 | size | `-O2` | rle | pass | 30972 | 110726 | 86 | 200 | 1638 | 43.0 | pass |
| 80cc | 8085 | size | `-O2` | switch-op | pass | 29305 | 61491 | 112 | 168 | 1348 | 66.7 | pass |
| 80cc | 8085 | size | `-O2` | indirect | pass | 29305 | 82350 | 112 | 157 | 1354 | 71.3 | pass |
| 80cc | 8085 | size | `-O2` | word-div | pass | 213557 | 303998 | 53 | 115 | 1295 | 46.1 | pass |
| 80cc | 8085 | size | `-O2` | const-div | pass | 117085 | 164394 | 50 | 78 | 1258 | 64.1 | pass |
| 80cc | 8085 | size | `-O2` | hist-rmw | pass | 18533 | 35178 | 29 | 46 | 1226 | 63.0 | pass |
| 80cc | 8085 | size | `-O2` | stride-store | pass | 17879 | 52738 | 44 | 56 | 1236 | 78.6 | pass |
| 80cc | 8085 | size | `-O2` | lib-memcpy | pass | 12652 | 12796 | 3 | 19 | 1199 | 15.8 | pass |
| 80cc | 8085 | size | `-O2` | fadd | pass | 48315 | 60742 | 93 | 137 | 2068 | 67.9 | pass |
| 80cc | 8085 | size | `-O2` | fdiv | pass | 382095 | 394522 | 93 | 137 | 2083 | 67.9 | pass |
| 80cc | 8085 | speed | `-O2` | byte-sum | pass | 6979 | 22441 | 64 | 56 | 1236 | 31.1 | pass |
| 80cc | 8085 | speed | `-O2` | screen-copy | pass | 5929 | 13315 | 96 | 55 | 1235 | 44.5 | pass |
| 80cc | 8085 | speed | `-O2` | serial-out | pass | 8036 | 20605 | 63 | 39 | 1219 | 39.0 | pass |
| 80cc | 8085 | speed | `-O2` | lib-strlen | pass | 5487 | 10241 | 80 | 27 | 1207 | 53.6 | pass |
| 80cc | 8085 | speed | `-O2` | isort | pass | 1682834 | 3622448 | 331 | 481 | 1761 | 46.5 | pass |
| 80cc | 8085 | speed | `-O2` | huffman | pass | 206912 | 562096 | 188 | 414 | 1852 | 36.8 | pass |
| 80cc | 8085 | speed | `-O2` | rle | pass | 30972 | 110726 | 86 | 200 | 1638 | 28.0 | pass |
| 80cc | 8085 | speed | `-O2` | switch-op | pass | 29305 | 61491 | 112 | 168 | 1348 | 47.7 | pass |
| 80cc | 8085 | speed | `-O2` | indirect | pass | 29305 | 82350 | 112 | 157 | 1354 | 35.6 | pass |
| 80cc | 8085 | speed | `-O2` | word-div | pass | 144891 | 303998 | 177 | 115 | 1295 | 47.7 | pass |
| 80cc | 8085 | speed | `-O2` | const-div | pass | 81661 | 164394 | 189 | 78 | 1258 | 49.7 | pass |
| 80cc | 8085 | speed | `-O2` | hist-rmw | pass | 24225 | 35178 | 37 | 46 | 1226 | 68.9 | pass |
| 80cc | 8085 | speed | `-O2` | stride-store | pass | 10497 | 52738 | 72 | 56 | 1236 | 19.9 | pass |
| 80cc | 8085 | speed | `-O2` | lib-memcpy | pass | 7301 | 12796 | 58 | 19 | 1199 | 57.1 | pass |
| 80cc | 8085 | speed | `-O2` | fadd | pass | 48315 | 60742 | 93 | 137 | 2068 | 79.5 | pass |
| 80cc | 8085 | speed | `-O2` | fdiv | pass | 382095 | 394522 | 93 | 137 | 2083 | 96.9 | pass |
| 80cc | 8085 | aggressive | `-O3` | byte-sum | pass | 6979 | 22441 | 64 | 56 | 1236 | 31.1 | pass |
| 80cc | 8085 | aggressive | `-O3` | screen-copy | pass | 5929 | 13315 | 96 | 55 | 1235 | 44.5 | pass |
| 80cc | 8085 | aggressive | `-O3` | serial-out | pass | 8036 | 20605 | 63 | 39 | 1219 | 39.0 | pass |
| 80cc | 8085 | aggressive | `-O3` | lib-strlen | pass | 5487 | 10241 | 80 | 27 | 1207 | 53.6 | pass |
| 80cc | 8085 | aggressive | `-O3` | isort | pass | 1682834 | 3622448 | 331 | 481 | 1761 | 46.5 | pass |
| 80cc | 8085 | aggressive | `-O3` | huffman | pass | 206912 | 562096 | 188 | 414 | 1852 | 36.8 | pass |
| 80cc | 8085 | aggressive | `-O3` | rle | pass | 30972 | 110726 | 86 | 200 | 1638 | 28.0 | pass |
| 80cc | 8085 | aggressive | `-O3` | switch-op | pass | 29305 | 61491 | 112 | 168 | 1348 | 47.7 | pass |
| 80cc | 8085 | aggressive | `-O3` | indirect | pass | 29305 | 82350 | 112 | 157 | 1354 | 35.6 | pass |
| 80cc | 8085 | aggressive | `-O3` | word-div | pass | 144891 | 303998 | 177 | 115 | 1295 | 47.7 | pass |
| 80cc | 8085 | aggressive | `-O3` | const-div | pass | 81661 | 164394 | 189 | 78 | 1258 | 49.7 | pass |
| 80cc | 8085 | aggressive | `-O3` | hist-rmw | pass | 24225 | 35178 | 37 | 46 | 1226 | 68.9 | pass |
| 80cc | 8085 | aggressive | `-O3` | stride-store | pass | 10497 | 52738 | 72 | 56 | 1236 | 19.9 | pass |
| 80cc | 8085 | aggressive | `-O3` | lib-memcpy | pass | 7301 | 12796 | 58 | 19 | 1199 | 57.1 | pass |
| 80cc | 8085 | aggressive | `-O3` | fadd | pass | 48315 | 60742 | 93 | 137 | 2068 | 79.5 | pass |
| 80cc | 8085 | aggressive | `-O3` | fdiv | pass | 382095 | 394522 | 93 | 137 | 2083 | 96.9 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 6284 | 24236 | 27 | 58 | 1311 | 46.6 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9232 | 21336 | 25 | 63 | 1316 | 39.7 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8180 | 23152 | 18 | 39 | 1292 | 46.2 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 9284 | 9360 | 21 | 30 | 1283 | 70.0 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | isort | pass | 2052408 | 4443248 | 305 | 534 | 1887 | 57.1 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | huffman | pass | 241184 | 603176 | 217 | 413 | 1924 | 52.5 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | rle | pass | 25208 | 140192 | 83 | 225 | 1736 | 36.9 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | switch-op | pass | 28492 | 63572 | 97 | 152 | 1405 | 63.8 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | indirect | pass | 28492 | 92536 | 97 | 158 | 1428 | 61.4 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | word-div | pass | 186496 | 360616 | 54 | 112 | 1365 | 48.2 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | const-div | pass | 113012 | 203328 | 51 | 96 | 1349 | 53.1 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | hist-rmw | pass | 21088 | 35008 | 31 | 46 | 1299 | 67.4 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | stride-store | pass | 18212 | 82464 | 45 | 73 | 1326 | 61.6 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | lib-memcpy | pass | 14244 | 14412 | 3 | 24 | 1277 | 12.5 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | fadd | pass | 62636 | 74756 | 102 | 120 | 2236 | 85.0 | pass |
| 80cc | sm83 | minsize | `-O2 --opt-code-size` | fdiv | pass | 448056 | 460176 | 102 | 120 | 2210 | 85.0 | pass |
| 80cc | sm83 | size | `-O2` | byte-sum | pass | 6284 | 24236 | 27 | 58 | 1311 | 46.6 | pass |
| 80cc | sm83 | size | `-O2` | screen-copy | pass | 9232 | 14392 | 25 | 60 | 1313 | 41.7 | pass |
| 80cc | sm83 | size | `-O2` | serial-out | pass | 8180 | 23152 | 18 | 39 | 1292 | 46.2 | pass |
| 80cc | sm83 | size | `-O2` | lib-strlen | pass | 9284 | 9360 | 21 | 30 | 1283 | 70.0 | pass |
| 80cc | sm83 | size | `-O2` | isort | pass | 2052408 | 4450164 | 305 | 541 | 1894 | 56.4 | pass |
| 80cc | sm83 | size | `-O2` | huffman | pass | 241184 | 670996 | 217 | 474 | 1985 | 45.8 | pass |
| 80cc | sm83 | size | `-O2` | rle | pass | 25208 | 140192 | 83 | 225 | 1736 | 36.9 | pass |
| 80cc | sm83 | size | `-O2` | switch-op | pass | 28492 | 63572 | 97 | 152 | 1405 | 63.8 | pass |
| 80cc | sm83 | size | `-O2` | indirect | pass | 28492 | 92536 | 97 | 158 | 1428 | 61.4 | pass |
| 80cc | sm83 | size | `-O2` | word-div | pass | 186496 | 360616 | 54 | 112 | 1365 | 48.2 | pass |
| 80cc | sm83 | size | `-O2` | const-div | pass | 113012 | 203328 | 51 | 96 | 1349 | 53.1 | pass |
| 80cc | sm83 | size | `-O2` | hist-rmw | pass | 21088 | 35008 | 31 | 46 | 1299 | 67.4 | pass |
| 80cc | sm83 | size | `-O2` | stride-store | pass | 18212 | 82464 | 45 | 73 | 1326 | 61.6 | pass |
| 80cc | sm83 | size | `-O2` | lib-memcpy | pass | 14244 | 14412 | 3 | 24 | 1277 | 12.5 | pass |
| 80cc | sm83 | size | `-O2` | fadd | pass | 62636 | 69380 | 102 | 134 | 2250 | 76.1 | pass |
| 80cc | sm83 | size | `-O2` | fdiv | pass | 448056 | 454800 | 102 | 134 | 2224 | 76.1 | pass |
| 80cc | sm83 | speed | `-O2` | byte-sum | pass | 4708 | 24236 | 107 | 58 | 1311 | 19.4 | pass |
| 80cc | sm83 | speed | `-O2` | screen-copy | pass | 6856 | 14392 | 97 | 60 | 1313 | 47.6 | pass |
| 80cc | sm83 | speed | `-O2` | serial-out | pass | 6080 | 23152 | 77 | 39 | 1292 | 26.3 | pass |
| 80cc | sm83 | speed | `-O2` | lib-strlen | pass | 5280 | 9360 | 29 | 30 | 1283 | 56.4 | pass |
| 80cc | sm83 | speed | `-O2` | isort | pass | 1896620 | 4450164 | 333 | 541 | 1894 | 42.6 | pass |
| 80cc | sm83 | speed | `-O2` | huffman | pass | 241184 | 670996 | 217 | 474 | 1985 | 35.9 | pass |
| 80cc | sm83 | speed | `-O2` | rle | pass | 25208 | 140192 | 83 | 225 | 1736 | 18.0 | pass |
| 80cc | sm83 | speed | `-O2` | switch-op | pass | 28492 | 63572 | 97 | 152 | 1405 | 44.8 | pass |
| 80cc | sm83 | speed | `-O2` | indirect | pass | 28492 | 92536 | 97 | 158 | 1428 | 30.8 | pass |
| 80cc | sm83 | speed | `-O2` | word-div | pass | 131172 | 360616 | 168 | 112 | 1365 | 36.4 | pass |
| 80cc | sm83 | speed | `-O2` | const-div | pass | 82020 | 203328 | 181 | 96 | 1349 | 40.3 | pass |
| 80cc | sm83 | speed | `-O2` | hist-rmw | pass | 22116 | 35008 | 57 | 46 | 1299 | 63.2 | pass |
| 80cc | sm83 | speed | `-O2` | stride-store | pass | 11360 | 82464 | 72 | 73 | 1326 | 13.8 | pass |
| 80cc | sm83 | speed | `-O2` | lib-memcpy | pass | 7164 | 14412 | 67 | 24 | 1277 | 49.7 | pass |
| 80cc | sm83 | speed | `-O2` | fadd | pass | 61812 | 69380 | 139 | 134 | 2250 | 89.1 | pass |
| 80cc | sm83 | speed | `-O2` | fdiv | pass | 447232 | 454800 | 139 | 134 | 2224 | 98.3 | pass |
| 80cc | sm83 | aggressive | `-O3` | byte-sum | pass | 4708 | 24236 | 107 | 58 | 1311 | 19.4 | pass |
| 80cc | sm83 | aggressive | `-O3` | screen-copy | pass | 6856 | 14392 | 97 | 60 | 1313 | 47.6 | pass |
| 80cc | sm83 | aggressive | `-O3` | serial-out | pass | 6080 | 23152 | 77 | 39 | 1292 | 26.3 | pass |
| 80cc | sm83 | aggressive | `-O3` | lib-strlen | pass | 5280 | 9360 | 29 | 30 | 1283 | 56.4 | pass |
| 80cc | sm83 | aggressive | `-O3` | isort | pass | 1896620 | 4450164 | 333 | 541 | 1894 | 42.6 | pass |
| 80cc | sm83 | aggressive | `-O3` | huffman | pass | 241184 | 670996 | 217 | 474 | 1985 | 35.9 | pass |
| 80cc | sm83 | aggressive | `-O3` | rle | pass | 25208 | 140192 | 83 | 225 | 1736 | 18.0 | pass |
| 80cc | sm83 | aggressive | `-O3` | switch-op | pass | 28492 | 63572 | 97 | 152 | 1405 | 44.8 | pass |
| 80cc | sm83 | aggressive | `-O3` | indirect | pass | 28492 | 92536 | 97 | 158 | 1428 | 30.8 | pass |
| 80cc | sm83 | aggressive | `-O3` | word-div | pass | 131172 | 360616 | 168 | 112 | 1365 | 36.4 | pass |
| 80cc | sm83 | aggressive | `-O3` | const-div | pass | 82020 | 203328 | 181 | 96 | 1349 | 40.3 | pass |
| 80cc | sm83 | aggressive | `-O3` | hist-rmw | pass | 22116 | 35008 | 57 | 46 | 1299 | 63.2 | pass |
| 80cc | sm83 | aggressive | `-O3` | stride-store | pass | 11360 | 82464 | 72 | 73 | 1326 | 13.8 | pass |
| 80cc | sm83 | aggressive | `-O3` | lib-memcpy | pass | 7164 | 14412 | 67 | 24 | 1277 | 49.7 | pass |
| 80cc | sm83 | aggressive | `-O3` | fadd | pass | 61812 | 69380 | 139 | 134 | 2250 | 89.1 | pass |
| 80cc | sm83 | aggressive | `-O3` | fdiv | pass | 447232 | 454800 | 139 | 134 | 2224 | 98.3 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6207 | 33713 | 28 | 40 | 1251 | 70.0 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5465 | 46567 | 27 | 47 | 1258 | 57.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8935 | 34405 | 27 | 32 | 1243 | 84.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 10961 | 11061 | 19 | 28 | 1239 | 67.9 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 1845717 | 5213186 | 305 | 510 | 1821 | 59.8 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 207085 | 734105 | 188 | 420 | 1633 | 44.8 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 31432 | 196379 | 91 | 220 | 1689 | 41.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | switch-op | pass | 31905 | 86140 | 117 | 134 | 1345 | 87.3 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | indirect | pass | 31905 | 108178 | 117 | 179 | 1407 | 65.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | word-div | pass | 215057 | 328031 | 58 | 73 | 1284 | 79.5 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | const-div | pass | 119178 | 183206 | 55 | 123 | 1334 | 44.7 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | hist-rmw | pass | 18295 | 49225 | 32 | 43 | 1254 | 74.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | stride-store | pass | 18631 | 33980 | 49 | 49 | 1260 | 100.0 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-memcpy | pass | 5496 | 5798 | 3 | 33 | 1244 | 9.1 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | fadd | pass | 25190 | 48216 | 97 | 124 | 2788 | 78.2 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | fdiv | pass | 192542 | 215568 | 97 | 124 | 2788 | 78.2 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6207 | 33716 | 28 | 41 | 1252 | 68.3 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 5465 | 46852 | 27 | 55 | 1266 | 49.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8935 | 34405 | 27 | 32 | 1243 | 84.4 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 10961 | 11061 | 19 | 28 | 1239 | 67.9 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 1845717 | 5479558 | 305 | 513 | 1824 | 59.5 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 207085 | 787190 | 188 | 418 | 1631 | 45.0 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 31432 | 202342 | 91 | 223 | 1692 | 40.8 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | switch-op | pass | 31905 | 86143 | 117 | 135 | 1346 | 86.7 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | indirect | pass | 31905 | 111142 | 117 | 177 | 1405 | 66.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | word-div | pass | 215057 | 332724 | 58 | 76 | 1287 | 76.3 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | const-div | pass | 119178 | 185051 | 55 | 125 | 1336 | 44.0 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | hist-rmw | pass | 18295 | 49225 | 32 | 43 | 1254 | 74.4 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | stride-store | pass | 18631 | 33980 | 49 | 49 | 1260 | 100.0 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-memcpy | pass | 5496 | 5798 | 3 | 33 | 1244 | 9.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | fadd | pass | 25190 | 48861 | 97 | 141 | 2805 | 68.8 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | fdiv | pass | 192542 | 216213 | 97 | 141 | 2805 | 68.8 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6747 | 33666 | 63 | 46 | 1257 | 20.0 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 5465 | 46802 | 27 | 61 | 1272 | 11.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 4572 | 34355 | 103 | 37 | 1248 | 13.3 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5518 | 11011 | 36 | 33 | 1244 | 50.1 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 1699002 | 4884022 | 333 | 541 | 1852 | 34.8 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 207085 | 774790 | 188 | 428 | 1641 | 26.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 31432 | 168392 | 91 | 228 | 1697 | 18.7 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | switch-op | pass | 31905 | 80685 | 117 | 132 | 1343 | 39.5 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | indirect | pass | 31905 | 86056 | 117 | 180 | 1408 | 37.1 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | word-div | pass | 155930 | 330945 | 166 | 82 | 1293 | 47.1 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | const-div | pass | 85409 | 185001 | 181 | 130 | 1341 | 46.2 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | hist-rmw | pass | 24489 | 49175 | 42 | 48 | 1259 | 49.8 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | stride-store | pass | 10514 | 33930 | 77 | 54 | 1265 | 31.0 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-memcpy | pass | 5465 | 5745 | 27 | 40 | 1251 | 95.1 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | fadd | pass | 25190 | 43499 | 97 | 156 | 2820 | 57.9 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | fdiv | pass | 192542 | 210851 | 97 | 156 | 2820 | 91.3 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6747 | 33663 | 63 | 45 | 1256 | 20.0 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 5465 | 46517 | 27 | 53 | 1264 | 11.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 4572 | 34355 | 103 | 37 | 1248 | 13.3 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5518 | 11011 | 36 | 33 | 1244 | 50.1 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 1699002 | 4884022 | 333 | 541 | 1852 | 34.8 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 207085 | 721705 | 188 | 430 | 1643 | 28.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 31432 | 165812 | 91 | 229 | 1698 | 19.0 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | switch-op | pass | 31905 | 80682 | 117 | 131 | 1342 | 39.5 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | indirect | pass | 31905 | 86056 | 117 | 180 | 1408 | 37.1 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | word-div | pass | 155930 | 330945 | 166 | 82 | 1293 | 47.1 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | const-div | pass | 85409 | 183156 | 181 | 128 | 1339 | 46.6 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | hist-rmw | pass | 24489 | 49175 | 42 | 48 | 1259 | 49.8 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | stride-store | pass | 10514 | 33930 | 77 | 54 | 1265 | 31.0 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-memcpy | pass | 5465 | 5745 | 27 | 40 | 1251 | 95.1 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | fadd | pass | 25190 | 43499 | 97 | 156 | 2820 | 57.9 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | fdiv | pass | 192542 | 210851 | 97 | 156 | 2820 | 91.3 | pass |
| zsdcc | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6284 | 36920 | 27 | 43 | 1291 | 62.8 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 9232 | 62624 | 25 | 56 | 1304 | 44.6 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8180 | 32864 | 18 | 25 | 1273 | 72.0 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 9324 | 9300 | 19 | 20 | 1268 | 95.0 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 2052408 | 5142056 | 305 | 556 | 1904 | 54.9 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 241184 | 1031256 | 217 | 466 | 1972 | 46.6 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 25208 | 234448 | 83 | 234 | 1740 | 35.5 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | switch-op | pass | 28492 | 116700 | 97 | 149 | 1397 | 65.1 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | indirect | pass | 28492 | 111700 | 97 | 154 | 1419 | 63.0 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | word-div | pass | 186496 | 390052 | 54 | 84 | 1332 | 64.3 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | const-div | pass | 113012 | 202532 | 51 | 99 | 1347 | 51.5 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | hist-rmw | pass | 21088 | 49660 | 31 | 37 | 1285 | 83.8 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | stride-store | pass | 18212 | 35964 | 45 | 51 | 1299 | 88.2 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-memcpy | pass | 14212 | 14404 | 3 | 23 | 1271 | 13.0 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | fadd | pass | 62636 | 82860 | 102 | 183 | 2294 | 55.7 | pass |
| zsdcc | sm83 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | fdiv | pass | 448056 | 468280 | 102 | 183 | 2268 | 55.7 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 6284 | 36920 | 27 | 43 | 1291 | 62.8 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 9232 | 62624 | 25 | 56 | 1304 | 44.6 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 8180 | 32864 | 18 | 25 | 1273 | 72.0 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 9324 | 9300 | 19 | 20 | 1268 | 95.0 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | isort | pass | 2052408 | 5142056 | 305 | 556 | 1904 | 54.9 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | huffman | pass | 241184 | 1031256 | 217 | 466 | 1972 | 46.6 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | rle | pass | 25208 | 234448 | 83 | 234 | 1740 | 35.5 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | switch-op | pass | 28492 | 116700 | 97 | 149 | 1397 | 65.1 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | indirect | pass | 28492 | 111700 | 97 | 154 | 1419 | 63.0 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | word-div | pass | 186496 | 390052 | 54 | 84 | 1332 | 64.3 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | const-div | pass | 113012 | 202532 | 51 | 99 | 1347 | 51.5 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | hist-rmw | pass | 21088 | 49660 | 31 | 37 | 1285 | 83.8 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | stride-store | pass | 18212 | 35964 | 45 | 51 | 1299 | 88.2 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-memcpy | pass | 14212 | 14404 | 3 | 23 | 1271 | 13.0 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | fadd | pass | 62636 | 82860 | 102 | 183 | 2294 | 55.7 | pass |
| zsdcc | sm83 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | fdiv | pass | 448056 | 468280 | 102 | 183 | 2268 | 55.7 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 4708 | 36920 | 107 | 43 | 1291 | 12.8 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 6856 | 58672 | 97 | 58 | 1306 | 11.7 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 6080 | 32864 | 77 | 25 | 1273 | 18.5 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5280 | 9276 | 29 | 21 | 1269 | 56.9 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 1896620 | 4897144 | 333 | 563 | 1911 | 38.7 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 241184 | 1002652 | 217 | 463 | 1969 | 24.1 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 25208 | 178440 | 83 | 235 | 1741 | 14.1 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | switch-op | pass | 28492 | 114972 | 97 | 141 | 1389 | 24.8 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | indirect | pass | 28492 | 111700 | 97 | 154 | 1419 | 25.5 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | word-div | pass | 131172 | 390052 | 168 | 84 | 1332 | 33.6 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | const-div | pass | 82020 | 202532 | 181 | 99 | 1347 | 40.5 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | hist-rmw | pass | 22116 | 49660 | 57 | 37 | 1285 | 44.5 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | stride-store | pass | 11360 | 35964 | 72 | 51 | 1299 | 31.6 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-memcpy | pass | 7164 | 14380 | 67 | 24 | 1272 | 49.8 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | fadd | pass | 61812 | 82860 | 139 | 183 | 2294 | 74.6 | pass |
| zsdcc | sm83 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | fdiv | pass | 447232 | 468280 | 139 | 183 | 2268 | 95.5 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 4708 | 36920 | 107 | 43 | 1291 | 12.8 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 6856 | 58672 | 97 | 58 | 1306 | 11.7 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 6080 | 32864 | 77 | 25 | 1273 | 18.5 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 5280 | 9276 | 29 | 21 | 1269 | 56.9 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | isort | pass | 1896620 | 4897144 | 333 | 563 | 1911 | 38.7 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | huffman | pass | 241184 | 1002652 | 217 | 463 | 1969 | 24.1 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | rle | pass | 25208 | 178440 | 83 | 235 | 1741 | 14.1 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | switch-op | pass | 28492 | 114972 | 97 | 141 | 1389 | 24.8 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | indirect | pass | 28492 | 111700 | 97 | 154 | 1419 | 25.5 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | word-div | pass | 131172 | 390052 | 168 | 84 | 1332 | 33.6 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | const-div | pass | 82020 | 202532 | 181 | 99 | 1347 | 40.5 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | hist-rmw | pass | 22116 | 49660 | 57 | 37 | 1285 | 44.5 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | stride-store | pass | 11360 | 35964 | 72 | 51 | 1299 | 31.6 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-memcpy | pass | 7164 | 14380 | 67 | 24 | 1272 | 49.8 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | fadd | pass | 61812 | 82860 | 139 | 183 | 2294 | 74.6 | pass |
| zsdcc | sm83 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | fdiv | pass | 447232 | 468280 | 139 | 183 | 2268 | 95.5 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 6160 | 33718 | 22 | 54 | 1241 | 40.7 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5418 | 52657 | 21 | 53 | 1240 | 39.6 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8787 | 26937 | 12 | 35 | 1222 | 34.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 10816 | 10874 | 12 | 22 | 1209 | 54.5 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | isort | pass | 1845670 | 3636523 | 299 | 446 | 1733 | 67.0 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | huffman | pass | 207038 | 751218 | 182 | 420 | 1609 | 43.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | rle | pass | 31385 | 161370 | 85 | 193 | 1638 | 44.0 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | switch-op | pass | 31858 | 107731 | 111 | 185 | 1372 | 60.0 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | indirect | pass | 31858 | 83145 | 111 | 170 | 1358 | 65.3 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | word-div | pass | 210553 | 315241 | 44 | 87 | 1274 | 50.6 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | const-div | pass | 119131 | 177220 | 49 | 123 | 1310 | 39.8 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | hist-rmw | pass | 18248 | 41778 | 26 | 48 | 1235 | 54.2 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | stride-store | pass | 18584 | 35140 | 43 | 50 | 1237 | 86.0 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | lib-memcpy | pass | 5397 | 5535 | 3 | 23 | 1210 | 13.0 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | fadd | pass | 25143 | 49315 | 91 | 135 | 2747 | 67.4 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | fdiv | pass | 192495 | 216763 | 91 | 135 | 2747 | 67.4 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 6160 | 33718 | 22 | 54 | 1241 | 40.7 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 5418 | 52657 | 21 | 53 | 1240 | 39.6 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8787 | 26937 | 12 | 35 | 1222 | 34.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 10816 | 10874 | 12 | 22 | 1209 | 54.5 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | isort | pass | 1845670 | 3636523 | 299 | 446 | 1733 | 67.0 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | huffman | pass | 207038 | 751218 | 182 | 420 | 1609 | 43.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | rle | pass | 31385 | 161370 | 85 | 193 | 1638 | 44.0 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | switch-op | pass | 31858 | 107731 | 111 | 185 | 1372 | 60.0 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | indirect | pass | 31858 | 83145 | 111 | 170 | 1358 | 65.3 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | word-div | pass | 210553 | 315241 | 44 | 87 | 1274 | 50.6 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | const-div | pass | 119131 | 177220 | 49 | 123 | 1310 | 39.8 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | hist-rmw | pass | 18248 | 41778 | 26 | 48 | 1235 | 54.2 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | stride-store | pass | 18584 | 35140 | 43 | 50 | 1237 | 86.0 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | lib-memcpy | pass | 5397 | 5535 | 3 | 23 | 1210 | 13.0 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | fadd | pass | 25143 | 49315 | 91 | 135 | 2747 | 67.4 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | fdiv | pass | 192495 | 216763 | 91 | 135 | 2747 | 67.4 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6700 | 33224 | 57 | 55 | 1242 | 20.2 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 5418 | 46292 | 21 | 60 | 1247 | 11.7 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 4628 | 26443 | 75 | 36 | 1223 | 17.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 5471 | 10874 | 30 | 22 | 1209 | 50.3 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | isort | pass | 1698955 | 3574697 | 327 | 456 | 1743 | 47.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | huffman | pass | 207038 | 749362 | 182 | 424 | 1613 | 27.6 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | rle | pass | 31385 | 145296 | 85 | 193 | 1638 | 21.6 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | switch-op | pass | 31858 | 85752 | 111 | 167 | 1354 | 37.2 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | indirect | pass | 31858 | 68598 | 111 | 169 | 1357 | 46.4 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | word-div | pass | 155883 | 314747 | 160 | 88 | 1275 | 49.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | const-div | pass | 85362 | 177220 | 175 | 124 | 1311 | 48.2 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | hist-rmw | pass | 24442 | 41284 | 36 | 50 | 1237 | 59.2 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | stride-store | pass | 10467 | 30229 | 71 | 56 | 1243 | 34.6 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | lib-memcpy | pass | 5397 | 5535 | 3 | 23 | 1210 | 97.5 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | fadd | pass | 25143 | 49315 | 91 | 135 | 2747 | 51.0 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | fdiv | pass | 192495 | 216763 | 91 | 135 | 2747 | 88.8 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6700 | 33224 | 57 | 55 | 1242 | 20.2 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 5418 | 46292 | 21 | 60 | 1247 | 11.7 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 4628 | 26443 | 75 | 36 | 1223 | 17.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 5471 | 10874 | 30 | 22 | 1209 | 50.3 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | isort | pass | 1698955 | 3574697 | 327 | 456 | 1743 | 47.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | huffman | pass | 207038 | 749362 | 182 | 424 | 1613 | 27.6 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | rle | pass | 31385 | 145296 | 85 | 193 | 1638 | 21.6 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | switch-op | pass | 31858 | 85752 | 111 | 167 | 1354 | 37.2 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | indirect | pass | 31858 | 68598 | 111 | 169 | 1357 | 46.4 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | word-div | pass | 155883 | 314747 | 160 | 88 | 1275 | 49.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | const-div | pass | 85362 | 177220 | 175 | 124 | 1311 | 48.2 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | hist-rmw | pass | 24442 | 41284 | 36 | 50 | 1237 | 59.2 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | stride-store | pass | 10467 | 30229 | 71 | 56 | 1243 | 34.6 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | lib-memcpy | pass | 5397 | 5535 | 3 | 23 | 1210 | 97.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | fadd | pass | 25143 | 49315 | 91 | 135 | 2747 | 51.0 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | fdiv | pass | 192495 | 216763 | 91 | 135 | 2747 | 88.8 | pass |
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
| llvm-z80 | z80 | minsize | `-Oz` | byte-sum | pass | 6160 | 13573 | 22 | 27 | 1214 | 81.5 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | screen-copy | pass | 5418 | 14790 | 21 | 23 | 1210 | 91.3 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | serial-out | pass | 8787 | 14275 | 12 | 21 | 1208 | 57.1 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | lib-strlen | pass | 10816 | 10824 | 12 | 14 | 1201 | 85.7 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | isort | pass | 1845670 | 3795267 | 299 | 399 | 1697 | 74.9 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | huffman | pass | 207038 | 775919 | 182 | 354 | 1543 | 51.4 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | rle | pass | 31385 | 148054 | 85 | 213 | 1658 | 39.9 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | switch-op | pass | 31858 | 53215 | 111 | 121 | 1309 | 91.7 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | indirect | pass | 31858 | 52967 | 111 | 119 | 1307 | 93.3 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | word-div | pass | 210553 | 289840 | 44 | 49 | 1236 | 89.8 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | const-div | pass | 119131 | 153549 | 49 | 52 | 1241 | 94.2 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | hist-rmw | pass | 18248 | 36274 | 26 | 40 | 1229 | 65.0 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | stride-store | pass | 18584 | 36078 | 43 | 43 | 1232 | 100.0 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | lib-memcpy | pass | 5397 | 5397 | 3 | 3 | 1190 | 100.0 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | fadd | pass | 25143 | 42731 | 91 | 105 | 2724 | 86.7 | pass |
| llvm-z80 | z80 | minsize | `-Oz` | fdiv | pass | 192495 | 210179 | 91 | 105 | 2724 | 86.7 | pass |
| llvm-z80 | z80 | size | `-Os` | byte-sum | pass | 6160 | 13573 | 22 | 28 | 1215 | 78.6 | pass |
| llvm-z80 | z80 | size | `-Os` | screen-copy | pass | 5418 | 14790 | 21 | 23 | 1210 | 91.3 | pass |
| llvm-z80 | z80 | size | `-Os` | serial-out | pass | 8787 | 14275 | 12 | 21 | 1208 | 57.1 | pass |
| llvm-z80 | z80 | size | `-Os` | lib-strlen | pass | 10816 | 10824 | 12 | 14 | 1201 | 85.7 | pass |
| llvm-z80 | z80 | size | `-Os` | isort | pass | 1845670 | 3599004 | 299 | 404 | 1706 | 74.0 | pass |
| llvm-z80 | z80 | size | `-Os` | huffman | pass | 207038 | 732219 | 182 | 376 | 1565 | 48.4 | pass |
| llvm-z80 | z80 | size | `-Os` | rle | pass | 31385 | 147186 | 85 | 219 | 1664 | 38.8 | pass |
| llvm-z80 | z80 | size | `-Os` | switch-op | pass | 31858 | 57908 | 111 | 128 | 1318 | 86.7 | pass |
| llvm-z80 | z80 | size | `-Os` | indirect | pass | 31858 | 57660 | 111 | 126 | 1316 | 88.1 | pass |
| llvm-z80 | z80 | size | `-Os` | word-div | pass | 210553 | 289840 | 44 | 50 | 1237 | 88.0 | pass |
| llvm-z80 | z80 | size | `-Os` | const-div | pass | 119131 | 155886 | 49 | 58 | 1249 | 84.5 | pass |
| llvm-z80 | z80 | size | `-Os` | hist-rmw | pass | 18248 | 35791 | 26 | 42 | 1231 | 61.9 | pass |
| llvm-z80 | z80 | size | `-Os` | stride-store | pass | 18584 | 28205 | 43 | 57 | 1248 | 75.4 | pass |
| llvm-z80 | z80 | size | `-Os` | lib-memcpy | pass | 5397 | 5397 | 3 | 3 | 1190 | 100.0 | pass |
| llvm-z80 | z80 | size | `-Os` | fadd | pass | 25143 | 42994 | 91 | 105 | 2724 | 86.7 | pass |
| llvm-z80 | z80 | size | `-Os` | fdiv | pass | 192495 | 210442 | 91 | 105 | 2724 | 86.7 | pass |
| llvm-z80 | z80 | speed | `-O2` | byte-sum | pass | 6700 | 11834 | 57 | 29 | 1216 | 56.6 | pass |
| llvm-z80 | z80 | speed | `-O2` | screen-copy | pass | 5418 | 14790 | 21 | 23 | 1210 | 36.6 | pass |
| llvm-z80 | z80 | speed | `-O2` | serial-out | pass | 4628 | 14275 | 75 | 21 | 1208 | 32.4 | pass |
| llvm-z80 | z80 | speed | `-O2` | lib-strlen | pass | 5471 | 10824 | 30 | 14 | 1201 | 50.5 | pass |
| llvm-z80 | z80 | speed | `-O2` | isort | pass | 1698955 | 3567984 | 327 | 600 | 1902 | 47.6 | pass |
| llvm-z80 | z80 | speed | `-O2` | huffman | pass | 207038 | 730451 | 182 | 377 | 1566 | 28.3 | pass |
| llvm-z80 | z80 | speed | `-O2` | rle | pass | 31385 | 147186 | 85 | 219 | 1664 | 21.3 | pass |
| llvm-z80 | z80 | speed | `-O2` | switch-op | pass | 31858 | 54956 | 111 | 128 | 1318 | 58.0 | pass |
| llvm-z80 | z80 | speed | `-O2` | indirect | pass | 31858 | 54708 | 111 | 126 | 1316 | 58.2 | pass |
| llvm-z80 | z80 | speed | `-O2` | word-div | pass | 155883 | 288101 | 160 | 51 | 1238 | 54.1 | pass |
| llvm-z80 | z80 | speed | `-O2` | const-div | pass | 85362 | 155886 | 175 | 58 | 1249 | 54.8 | pass |
| llvm-z80 | z80 | speed | `-O2` | hist-rmw | pass | 24442 | 35791 | 36 | 42 | 1231 | 68.3 | pass |
| llvm-z80 | z80 | speed | `-O2` | stride-store | pass | 10467 | 28205 | 71 | 57 | 1248 | 37.1 | pass |
| llvm-z80 | z80 | speed | `-O2` | lib-memcpy | pass | 5397 | 5397 | 3 | 3 | 1190 | 100.0 | pass |
| llvm-z80 | z80 | speed | `-O2` | fadd | pass | 25143 | 42994 | 91 | 105 | 2724 | 58.5 | pass |
| llvm-z80 | z80 | speed | `-O2` | fdiv | pass | 192495 | 210442 | 91 | 105 | 2724 | 91.5 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | byte-sum | pass | 6700 | 11834 | 57 | 29 | 1216 | 56.6 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | screen-copy | pass | 5418 | 13051 | 21 | 25 | 1212 | 41.5 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | serial-out | pass | 4628 | 12536 | 75 | 23 | 1210 | 36.9 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | lib-strlen | pass | 5471 | 10824 | 30 | 14 | 1201 | 50.5 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | isort | pass | 1698955 | 2826403 | 327 | 776 | 2073 | 60.1 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | huffman | pass | 207038 | 313524 | 182 | 426 | 1626 | 66.0 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | rle | pass | 31385 | 49454 | 85 | 104 | 1551 | 63.5 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | switch-op | pass | 31858 | 54956 | 111 | 128 | 1318 | 58.0 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | indirect | pass | 31858 | 54708 | 111 | 126 | 1316 | 58.2 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | word-div | pass | 155883 | 288101 | 160 | 51 | 1238 | 54.1 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | const-div | pass | 85362 | 155015 | 175 | 60 | 1251 | 55.1 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | hist-rmw | pass | 24442 | 35791 | 36 | 42 | 1231 | 68.3 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | stride-store | pass | 10467 | 28205 | 71 | 57 | 1248 | 37.1 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | lib-memcpy | pass | 5397 | 5397 | 3 | 3 | 1190 | 100.0 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | fadd | pass | 25143 | 42994 | 91 | 105 | 2724 | 58.5 | pass |
| llvm-z80 | z80 | aggressive | `-O3` | fdiv | pass | 192495 | 210442 | 91 | 105 | 2724 | 91.5 | pass |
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
| uc80 | z80 | minsize | `--opt-code-size` | byte-sum | pass | 6207 | 44831 | 28 | 77 | 1291 | 36.4 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | screen-copy | pass | 5465 | 56666 | 27 | 79 | 1294 | 34.2 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | serial-out | pass | 8935 | 56232 | 27 | 87 | 1298 | 31.0 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | lib-strlen | pass | 10961 | 11139 | 19 | 56 | 1269 | 33.9 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | isort | pass | 1845717 | 3766172 | 305 | 510 | 1842 | 59.8 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | huffman | pass | 207085 | 425248 | 188 | 346 | 1559 | 54.3 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | rle | pass | 31432 | 139561 | 91 | 209 | 1678 | 43.5 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | switch-op | pass | 31905 | 78401 | 117 | 174 | 1389 | 67.2 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | indirect | pass | 31905 | 140125 | 117 | 316 | 1528 | 37.0 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | word-div | pass | 215057 | 355260 | 58 | 118 | 1335 | 49.2 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | const-div | pass | 119178 | 213824 | 55 | 146 | 1363 | 37.7 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | hist-rmw | pass | 18295 | 56612 | 32 | 69 | 1282 | 46.4 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | stride-store | pass | 18631 | 44347 | 49 | 77 | 1292 | 63.6 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | lib-memcpy | pass | 5496 | 5748 | 3 | 38 | 1249 | 7.9 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | fadd | pass | 25190 | 36080 | 97 | 124 | 2766 | 78.2 | pass |
| uc80 | z80 | minsize | `--opt-code-size` | fdiv | pass | 192542 | 203432 | 97 | 124 | 2766 | 78.2 | pass |
| uc80 | z80 | size | `--opt-code-size` | byte-sum | pass | 6207 | 44831 | 28 | 77 | 1291 | 36.4 | pass |
| uc80 | z80 | size | `--opt-code-size` | screen-copy | pass | 5465 | 56666 | 27 | 79 | 1294 | 34.2 | pass |
| uc80 | z80 | size | `--opt-code-size` | serial-out | pass | 8935 | 56232 | 27 | 87 | 1298 | 31.0 | pass |
| uc80 | z80 | size | `--opt-code-size` | lib-strlen | pass | 10961 | 11139 | 19 | 56 | 1269 | 33.9 | pass |
| uc80 | z80 | size | `--opt-code-size` | isort | pass | 1845717 | 3766172 | 305 | 510 | 1842 | 59.8 | pass |
| uc80 | z80 | size | `--opt-code-size` | huffman | pass | 207085 | 425248 | 188 | 346 | 1559 | 54.3 | pass |
| uc80 | z80 | size | `--opt-code-size` | rle | pass | 31432 | 139561 | 91 | 209 | 1678 | 43.5 | pass |
| uc80 | z80 | size | `--opt-code-size` | switch-op | pass | 31905 | 78401 | 117 | 174 | 1389 | 67.2 | pass |
| uc80 | z80 | size | `--opt-code-size` | indirect | pass | 31905 | 140125 | 117 | 316 | 1528 | 37.0 | pass |
| uc80 | z80 | size | `--opt-code-size` | word-div | pass | 215057 | 355260 | 58 | 118 | 1335 | 49.2 | pass |
| uc80 | z80 | size | `--opt-code-size` | const-div | pass | 119178 | 213824 | 55 | 146 | 1363 | 37.7 | pass |
| uc80 | z80 | size | `--opt-code-size` | hist-rmw | pass | 18295 | 56612 | 32 | 69 | 1282 | 46.4 | pass |
| uc80 | z80 | size | `--opt-code-size` | stride-store | pass | 18631 | 44347 | 49 | 77 | 1292 | 63.6 | pass |
| uc80 | z80 | size | `--opt-code-size` | lib-memcpy | pass | 5496 | 5748 | 3 | 38 | 1249 | 7.9 | pass |
| uc80 | z80 | size | `--opt-code-size` | fadd | pass | 25190 | 36080 | 97 | 124 | 2766 | 78.2 | pass |
| uc80 | z80 | size | `--opt-code-size` | fdiv | pass | 192542 | 203432 | 97 | 124 | 2766 | 78.2 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | byte-sum | pass | 6747 | 44815 | 63 | 74 | 1288 | 15.1 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | screen-copy | pass | 5465 | 56650 | 27 | 76 | 1291 | 9.6 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | serial-out | pass | 4572 | 56232 | 103 | 87 | 1298 | 8.1 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | lib-strlen | pass | 5518 | 11139 | 36 | 56 | 1269 | 49.5 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | isort | pass | 1699002 | 3142967 | 333 | 475 | 1807 | 54.1 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | huffman | pass | 207085 | 422491 | 188 | 344 | 1557 | 49.0 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | rle | pass | 31432 | 136096 | 91 | 208 | 1677 | 23.1 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | switch-op | pass | 31905 | 74433 | 117 | 171 | 1386 | 42.9 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | indirect | pass | 31905 | 140125 | 117 | 316 | 1528 | 22.8 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | word-div | pass | 155930 | 351292 | 166 | 115 | 1332 | 44.4 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | const-div | pass | 85409 | 211840 | 181 | 143 | 1360 | 40.3 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | hist-rmw | pass | 24489 | 56596 | 42 | 66 | 1279 | 43.3 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | stride-store | pass | 10514 | 44347 | 77 | 77 | 1292 | 23.7 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | lib-memcpy | pass | 5465 | 5748 | 27 | 38 | 1249 | 95.1 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | fadd | pass | 25190 | 36080 | 97 | 124 | 2766 | 69.8 | pass |
| uc80 | z80 | speed | `--opt-code-speed` | fdiv | pass | 192542 | 203432 | 97 | 124 | 2766 | 94.6 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | byte-sum | pass | 6747 | 44815 | 63 | 74 | 1288 | 15.1 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | screen-copy | pass | 5465 | 56650 | 27 | 76 | 1291 | 9.6 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | serial-out | pass | 4572 | 56232 | 103 | 87 | 1298 | 8.1 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | lib-strlen | pass | 5518 | 11139 | 36 | 56 | 1269 | 49.5 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | isort | pass | 1699002 | 3142967 | 333 | 475 | 1807 | 54.1 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | huffman | pass | 207085 | 422491 | 188 | 344 | 1557 | 49.0 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | rle | pass | 31432 | 136096 | 91 | 208 | 1677 | 23.1 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | switch-op | pass | 31905 | 74433 | 117 | 171 | 1386 | 42.9 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | indirect | pass | 31905 | 140125 | 117 | 316 | 1528 | 22.8 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | word-div | pass | 155930 | 351292 | 166 | 115 | 1332 | 44.4 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | const-div | pass | 85409 | 211840 | 181 | 143 | 1360 | 40.3 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | hist-rmw | pass | 24489 | 56596 | 42 | 66 | 1279 | 43.3 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | stride-store | pass | 10514 | 44347 | 77 | 77 | 1292 | 23.7 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | lib-memcpy | pass | 5465 | 5748 | 27 | 38 | 1249 | 95.1 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | fadd | pass | 25190 | 36080 | 97 | 124 | 2766 | 69.8 | pass |
| uc80 | z80 | aggressive | `--opt-code-speed` | fdiv | pass | 192542 | 203432 | 97 | 124 | 2766 | 94.6 | pass |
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

Geometric mean of the 14 base task scores for the speed preset and the size preset. fadd and fdiv are not in this index. This is the slice index, not the 24-task base index from the proposal. Balanced is the geometric mean of those two indexes.

| Compiler | CPU | Preset | Index | Note |
| --- | --- | --- | --- | --- |
| 80cc | 8080 | size | 42.7 | lowest lib-memcpy 8.8 |
| 80cc | 8080 | speed | 40.1 | lowest stride-store 15.4 |
| 80cc | 8085 | size | 50.2 | lowest lib-memcpy 15.8 |
| 80cc | 8085 | speed | 41.4 | lowest stride-store 19.9 |
| 80cc | sm83 | size | 47.7 | lowest lib-memcpy 12.5 |
| 80cc | sm83 | speed | 34.4 | lowest stride-store 13.8 |
| 80cc | z80 | size | 44.9 | lowest lib-memcpy 8.8 |
| 80cc | z80 | speed | 42.1 | lowest serial-out 22.7 |
| llvm-z80 | z80 | size | 73.3 | lowest rle 38.8 |
| llvm-z80 | z80 | speed | 46.9 | lowest rle 21.3 |
| sccz80 | 8080 | size | 40.3 | lowest lib-memcpy 17.6 |
| sccz80 | 8080 | speed | 19.0 | lowest screen-copy 5.7 |
| sccz80 | 8085 | size | 41.0 | lowest lib-memcpy 15.8 |
| sccz80 | 8085 | speed | 23.0 | lowest screen-copy 7.8 |
| sccz80 | sm83 | size | 38.7 | lowest lib-memcpy 12.5 |
| sccz80 | sm83 | speed | 18.7 | lowest byte-sum 5.5 |
| sccz80 | z80 | size | 39.5 | lowest lib-memcpy 17.6 |
| sccz80 | z80 | speed | 18.1 | lowest screen-copy 4.8 |
| sdcc | z80 | size | 45.9 | lowest lib-memcpy 13.0 |
| sdcc | z80 | speed | 35.4 | lowest screen-copy 11.7 |
| uc80 | z80 | size | 39.1 | lowest lib-memcpy 7.9 |
| uc80 | z80 | speed | 30.5 | lowest serial-out 8.1 |
| zsdcc | sm83 | size | 54.9 | lowest lib-memcpy 13.0 |
| zsdcc | sm83 | speed | 27.3 | lowest screen-copy 11.7 |
| zsdcc | z80 | size | 55.7 | lowest lib-memcpy 9.1 |
| zsdcc | z80 | speed | 32.2 | lowest screen-copy 11.7 |

| Compiler | CPU | Balanced |
| --- | --- | --- |
| 80cc | 8080 | 41.4 |
| 80cc | 8085 | 45.6 |
| 80cc | sm83 | 40.5 |
| 80cc | z80 | 43.5 |
| llvm-z80 | z80 | 58.6 |
| sccz80 | 8080 | 27.7 |
| sccz80 | 8085 | 30.7 |
| sccz80 | sm83 | 26.9 |
| sccz80 | z80 | 26.8 |
| sdcc | z80 | 40.3 |
| uc80 | z80 | 34.6 |
| zsdcc | sm83 | 38.7 |
| zsdcc | z80 | 42.3 |

80cc switch-op and word-div pass on every CPU and preset in this run (32 cells). Both tasks are in the slice index, so those scores are counted. The numbers use the fixed compiler from https://github.com/z88dk/z88dk/pull/3418 branch fm/80cc-jt-wordpr commit 954628436c (`80cc - z80 family Crosscompiler   Version: 27871-0d2fc6b766-20261218 / (C) 1980-2026 Cain, Van Zandt, Hendrix, Yorston, z88dk`). That commit sits on the live-pointer fix and the IX/IY overlapping-home extension. Before those fixes both tasks were 80cc miscompilations, not harness faults: sccz80 shares the smallc ABI, the harness and the vendored helpers. In word-div the exit block stored the accumulator low byte through BC after the loop, where BC held the source end pointer, so `dst[0]` kept its complement prefill (seed `0x1357` left 199 there, the prefill value) while `dst[1]` got the accumulator high byte. In switch-op the jump-table arms read the accumulator through HL after HL had been loaded with the arm address (`dec hl` / `ld a,(hl)`), reading the byte before the arm instead of the accumulator slot. The same compiler includes the serial-out repair: measuring an inlined function's optimised cost cloned the body and freed that clone with `ir_func_free`, which released a `PortInfo` shared with the original, and the passes that follow read that port. serial-out (`__sfr`) hit the use-after-free. The clone is freed with `ir_free_cloned_func`, which leaves the shared port in place.

## Float index

Geometric mean of the fadd and fdiv scores. Published only where both tasks were scored. A CPU with no math32 product is `no float` in the compiler table and is not a zero in this index.

| Compiler | CPU | Preset | Index | Note |
| --- | --- | --- | --- | --- |
| 80cc | 8080 | size | 59.4 | lowest fadd 59.4 |
| 80cc | 8080 | speed | 85.4 | lowest fadd 75.6 |
| 80cc | 8085 | size | 67.9 | lowest fadd 67.9 |
| 80cc | 8085 | speed | 87.8 | lowest fadd 79.5 |
| 80cc | sm83 | size | 76.1 | lowest fadd 76.1 |
| 80cc | sm83 | speed | 93.6 | lowest fadd 89.1 |
| 80cc | z80 | size | 61.4 | lowest fadd 61.4 |
| 80cc | z80 | speed | 74.3 | lowest fadd 60.0 |
| llvm-z80 | z80 | size | 86.7 | lowest fadd 86.7 |
| llvm-z80 | z80 | speed | 73.2 | lowest fadd 58.5 |
| sccz80 | 8080 | size | 82.4 | lowest fadd 82.4 |
| sccz80 | 8080 | speed | 85.6 | lowest fadd 76.0 |
| sccz80 | 8085 | size | 93.0 | lowest fadd 93.0 |
| sccz80 | 8085 | speed | 88.5 | lowest fadd 80.7 |
| sccz80 | sm83 | size | 90.3 | lowest fadd 90.3 |
| sccz80 | sm83 | speed | 89.7 | lowest fadd 82.7 |
| sccz80 | z80 | size | 82.9 | lowest fadd 82.9 |
| sccz80 | z80 | speed | 74.4 | lowest fadd 60.1 |
| sdcc | z80 | size | 67.4 | lowest fadd 67.4 |
| sdcc | z80 | speed | 67.3 | lowest fadd 51.0 |
| uc80 | z80 | size | 78.2 | lowest fadd 78.2 |
| uc80 | z80 | speed | 81.3 | lowest fadd 69.8 |
| zsdcc | sm83 | size | 55.7 | lowest fadd 55.7 |
| zsdcc | sm83 | speed | 84.4 | lowest fadd 74.6 |
| zsdcc | z80 | size | 68.8 | lowest fadd 68.8 |
| zsdcc | z80 | speed | 72.7 | lowest fadd 57.9 |

| Compiler | CPU | Balanced |
| --- | --- | --- |
| 80cc | 8080 | 71.2 |
| 80cc | 8085 | 77.2 |
| 80cc | sm83 | 84.4 |
| 80cc | z80 | 67.5 |
| llvm-z80 | z80 | 79.6 |
| sccz80 | 8080 | 84.0 |
| sccz80 | 8085 | 90.7 |
| sccz80 | sm83 | 90.0 |
| sccz80 | z80 | 78.5 |
| sdcc | z80 | 67.3 |
| uc80 | z80 | 79.7 |
| zsdcc | sm83 | 68.6 |
| zsdcc | z80 | 70.7 |

## Broken run

Kernel `src/kernels/byte_sum_broken.c` stores `src[0]` and drops the rest of the sum. Built as sccz80, z80, speed (`-O2 --opt-code-speed`), and checked as byte-sum.

Score: 0.0
- seed 0x1357: result 56 expected 21 checksum fail
- seed 0xace1: result 2 expected 50 checksum fail

## Reference candidates reviewed

Speed references are the fastest general sequence inside `max(4 * size_reference_bytes, size_reference_bytes + 64)` for that task, CPU and ABI that also satisfies the 5 percent entry rule at the scored n (byte-sum, isort, rle, hist-rmw and word-div by slope remainder; huffman by its timed n=0 entry run, because its per-symbol cost depends on the stream bits). This run has 832 measured cells, 50 absent rows and 0 no-float rows (882 rows in the compiler table) and 0 failures. `compilers.toml` was not retuned. A correct compiler cell faster than its reference is an oracle fault.

The speed body is correct for any uint16 n and for a buffer at any address. The proof sweep covers n = 1, 2, 7, 64, 255, 256, 257, 512 and 1024 on 2048-byte buffers at offset 1 mod 256. Size references for byte-sum, 8080/8085 screen-copy and serial-out keep the short page-aligned `inc l` loop. That loop sets the budget and is not the speed score. z80 screen-copy's size reference is `ldir`, so it is the speed reference as well. isort's size reference inlines the Coleco key; its speed reference fills a 20-byte key table once and rewrites that sprite's key after each Y store. huffman, rle, switch-op and indirect use one sequence for both goals, and that sequence is general. fadd and fdiv do too on z80, 8080 and 8085. On sm83 the speed body keeps the absolute-pointer walk and the size body is the shorter stack walk; both call the math32 callee.

- byte-sum speed: `add a,(hl)` / `inc hl` and a 16-bit count. z80 is 26 T (`djnz`), 8080 and 8085 are 27 T (`dec b` / `jp nz`). The size loop stays `inc l` on the scored page. z80 smallc 6747 T / 63 bytes, remainder 325 (4.82 percent); 8080 smallc 6998 T / 69 bytes, remainder 329 (4.70 percent); 8085 smallc 6979 T / 64 bytes, remainder 310 (4.44 percent); sm83 smallc 4708 T / 107 bytes, remainder 15 (0.32 percent); z80 zsdcc 6747 T / 63 bytes; sm83 zsdcc 4708 T / 107 bytes; z80 sdcc1 6700 T / 57 bytes.
- screen-copy speed, z80: `ldir`, with n = 0 skipped because `ldir` of length 0 copies 65536 bytes. One `ldi` plus a jump is 26 T and loses to `ldir`. z80 smallc 5465 T / 27 bytes; 8080 smallc 6240 T / 112 bytes; 8085 smallc 5929 T / 96 bytes; sm83 smallc 6856 T / 97 bytes; z80 zsdcc 5465 T / 27 bytes; sm83 zsdcc 6856 T / 97 bytes; z80 sdcc1 5418 T / 21 bytes.
- screen-copy speed, 8080 and 8085: one odd byte, then two stack pairs per trip. The pair count is 16-bit, pointers use `inc hl` / `inc de`, and the caller's SP is saved and restored. 8085 stores with `ld (de),hl` (32 T per pair). 8080 stores a popped pair through HL (34 T per pair) because it has no `ld (de),hl` and no `ld sp,de`. A four-pair body does not fit the budget. The size loops stay the one-byte `inc l` / `inc e` B-counter.
- serial-out speed, z80: a non-zero high byte emits 256-byte `otir` pages. The low byte is an `outi` unroll filling each ABI budget (eight per trip on smallc and sdcccall(1), sixteen on zsdcc, whose 27-byte size reference allows 108 bytes), then `otir` for the remainder. `outi` leaves DE alone, so sdcccall(1) keeps its return address there. z80 smallc 4691 T / 77 bytes; 8080 smallc 8286 T / 63 bytes; 8085 smallc 8036 T / 63 bytes; sm83 smallc 6080 T / 77 bytes; z80 zsdcc 4572 T / 103 bytes; sm83 zsdcc 6080 T / 77 bytes; z80 sdcc1 4628 T / 75 bytes.
- serial-out speed, 8080 and 8085: one odd byte, then one stack pair and two immediate OUTs per trip. A measured two-pair body (odd pair first, then two pairs per trip) is 95 bytes at 7168 T on 8080 and does not fit the 80-byte budget. The size loop stays `inc l` and `out (n),a`.
- lib-strlen speed: z80 keeps `cpir` (non-match 21 T, match 16 T), which already has no page-alignment assumption. 8080 and 8085 use ten `cp (hl)` / `jp z` / `inc hl` and then jump back, the widest unroll inside each budget (twelve compares are 95 bytes on 8080 and 90 on 8085). The matching compare does not increment, and the length is the pointer difference. A 256-step `inc l` chain does not fit the budget. z80 smallc 5518 T / 36 bytes; 8080 smallc 5990 T / 85 bytes; 8085 smallc 5487 T / 80 bytes; sm83 smallc 5280 T / 29 bytes; z80 zsdcc 5518 T / 36 bytes; sm83 zsdcc 5280 T / 29 bytes; z80 sdcc1 5471 T / 30 bytes.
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

The previous speed references for screen-copy, serial-out and 8080/8085 lib-strlen were the straight-line ceilings listed above. This run scores against the budgeted general sequences. The reference table has the new ticks and kernel bytes. Size ticks for the `inc l` loops are unchanged. z80 screen-copy size and speed are both `ldir`, with an n = 0 skip. Preset flags in `compilers.toml` were not retuned. This run's indexes are in the table above.

## isort, Huffman and RLE

The C is the stdcbench / libcvu function. `kernel()` fills runtime buffers and calls it. Huffman and RLE use one sequence for both goals. isort's size reference inlines the Coleco key; its speed reference is the 20-byte key table. The previous four-task report had 128 measured cells, 24 absent rows and 152 compiler-table rows. Absent rows are missing compilers and CPUs.

isort is `spm_sort` of 20 `struct cvu_sprite` values, with the Coleco get/set clamp. The const `y_startpositions` tables are not linked. The kernel writes the sprite fields from the runtime page, writes the identity list, and runs the stdcbench update `n` times (`i % 20`, plus 30 when `i % 8 == 0`, plus 1, then the clamp). The checksum folds 40 bytes: 20 list indexes, then 20 Y values in sprite-index order. x, name and tag are stored with the struct but do not change the fold: in stdcbench they are never read by the sort and never validated either, and as external globals their stores cannot be deleted by a `-c` compiler without link-time optimisation (a kernel variant with those stores removed passes both seeds and saves only about 0.3 percent of the sccz80 speed ticks, 6375652 against 6394372, so the fold follows the stdcbench validation set). Huffman is `cvu_get_huffman_iterative`. The recursive walker is the same branches with a call and is not a measured task. The harness builds a 16-node tree in the Coleco node format; a 255-node tree does not fit the page. Symbol bytes and the bitstream stay LCG bytes. RLE is `cvu_get_rle`. The escape byte is loaded from src[0], where the harness writes `0x5A`. The stream takes the literal path and the escape-run path, and the count is never 0. Huffman and RLE are separate tasks so each measured kernel is one of those functions.

Reference speed at n = 247, both seeds passing: isort z80 smallc 1699002 T / 333 bytes; 8080 smallc 1714849 T / 336 bytes; 8085 smallc 1682834 T / 331 bytes; z80 sdcc1 1698955 T / 327 bytes. huffman z80 smallc 207085 T / 188 bytes; 8080 smallc 221268 T / 193 bytes; 8085 smallc 206912 T / 188 bytes; z80 sdcc1 207038 T / 182 bytes. rle z80 smallc 31432 T / 91 bytes; 8080 smallc 32170 T / 91 bytes; 8085 smallc 30972 T / 86 bytes; z80 sdcc1 31385 T / 85 bytes. zsdcc matches smallc on z80 because the body is the same and the prologue is the same length.

Two reference bodies moved in this round. The isort size body inlines the Y key at both sort sites, with the key in C and the shift index in B (the subroutine-plus-memory form measured 2278026 T on z80 smallc). The isort speed body keeps that register pair and loads both probes from a 20-byte key table, filled once before the n loop and rewritten after each Y store. The huffman stream pointer lives in a memory word loaded only at a refill, so node lookups need no HL push/pop (the HL-resident form measured 241534 T on z80 smallc).

spth's Coleco IY routines were translated to z88dk-z80asm and linked with this prologue on the same page. Both seeds matched. Huffman human kernel: 290597 T / 205 bytes (smallc and zsdcc), 290550 T / 199 bytes (sdcc1). The walker is 89 bytes and the input helper is 10. RLE human kernel: 103257 T / 176 bytes (smallc and zsdcc), 103210 T / 170 bytes (sdcc1). The walker is 76 bytes and the input helper is 10. Those kernels are slower and larger than the reference on every z80 ABI, so the reference keeps the portable sequence. 8080 and 8085 have no IY form. isort has no hand assembly in that set.

## fadd and fdiv

Each kernel does 32 binary32 operations on the runtime page: `s[i] + s[32 + i]` and `s[i] / s[32 + i]`. `n` is not the iteration count. The harness clears the sign and sets exponent 127 on all 64 floats before the call, and the checksum folds the 128 result bytes. The divisor is not zero. fadd and fdiv stay out of the slice index. On the earlier nine-task slice they clustered: every compiler was paying for the same math32 call, and the library dwarfs the setup, so fdiv in particular barely separates anyone. They stay as the float index, the geometric mean of the two, so a float regression is still visible. The integer, memory and memcpy tasks are what separates the compilers.

The reference calls `m32_fsadd_callee` or `m32_fsdiv_callee` with the right-hand value in DEHL and the left-hand value under the return address. That is the body of `l_f32_add` / `l_f32_div` and of the zsdcc callee entry. One sequence is both goals. The library section is `code_fp_math32`, so it is not kernel bytes. The timed region does not call `printf` (the runner fails the prove if a float image map references `printf`). The reference map must show the callee symbol; compiler builds are judged by the checksum, so a compiler with its own soft-float runtime scores normally instead of failing the prove. A CPU with no math32 product (neither its `newlibfiles_<cpu>.lst` nor a built `math32*.lib`) is `no float`, not 0. z80, 8080 and 8085 each have a product in this tree, and the three products agreed on both seeds. The host add is math32's jam-sticky add. The host divide is binary32 round-ties-even. fadd and fdiv are not in the 5 percent check: the loop runs 32 times, and one math32 call dwarfs the back-edge.

Reference speed, both seeds passing: fadd z80 smallc 25190 T / 97 bytes; 8080 smallc 51588 T / 98 bytes; 8085 smallc 48315 T / 93 bytes; z80 sdcc1 25143 T / 91 bytes. fdiv z80 smallc 192542 T / 97 bytes; 8080 smallc 442633 T / 98 bytes; 8085 smallc 382095 T / 93 bytes; z80 sdcc1 192495 T / 91 bytes. zsdcc matches smallc on z80 when the prologue is the same length.

Upstream sdcc 4.6 sdcccall(1) passes the left float with DE holding the low word and the right float on the stack. z88dk's `___fsadd` expects both operands on the stack and the other register order. `runtime.asm` supplies `___fsadd` and `___fsdiv` that adapt the sdcc call and jump into `m32_fsadd_callee` / `m32_fsdiv_callee`. zsdcc calls the callee symbols in the math32 library directly. The previous report, before these two tasks, had 224 measured cells, 24 absent rows and 248 compiler-table rows.

## switch-op, indirect, word-div, const-div, hist-rmw, stride-store, lib-memcpy

These seven joined the base index. Each one is a lowering the float tasks do not exercise: a dense switch, a call through a table, an unsigned divide by a runtime divisor in 1..16, an unsigned divide by the constant 10, a 16-bin histogram update, a data-dependent stride store, and a call to memcpy. The C is in `src/kernels`. The references are general for any uint16 n except the hist-rmw size loop, which keeps a page-aligned `inc l` body the way byte-sum's size loop does. That size loop sets the budget and is not swept.

switch-op and indirect share one body (`src/ref/op8.inc`), one compare-chain sequence for both goals on every CPU here. A jump-table dispatch was measured and rejected: on z80 smallc it ran 38372 T in 120 bytes against the chain's 31905 T in 117 bytes (8080 and 8085 lose the same way), because the table costs a push/pop and a word load per byte. indirect's reference is that same devirtualised body: a compiler that keeps the eight calls scores below it. The checksum is the accumulator byte at `dst[0]`.

const-div and word-div are restoring dividers. Their size references call a 16-step helper in `code_lib` (`ref_div10` with the divisor baked into `cp 10`, `ref_divc` with the divisor in C); the sdcccall(1) word-div size body is a shorter loop around the same `ref_divc`, because the shared prologue plus two `jp` instructions was larger than llvm-z80 `-Oz`. Their speed references unroll the steps in the kernel, inside the budget the size reference sets: word-div runs all sixteen steps per byte with no call and no step counter, and const-div runs the thirteen steps that can change the result (the top three dividend bits become the initial remainder and a threefold shift of the dividend, in `src/ref/div10_steps.inc`, checked against every 16-bit dividend). The unrolled speed bodies measured 155930 T (word-div, z80 smallc) and 85409 T (const-div, z80 smallc) against the call bodies' 215057 T and 119178 T. const-div loads each little-endian word a byte at a time and divides `n >> 1` words, so an odd trailing byte stays the complement prefill and the fold length is `n` with the low bit cleared. word-div starts at 1, adds each byte, divides by `(byte & 15) + 1`, and folds the two accumulator bytes.

hist-rmw speed keeps the destination base in DE and does `inc (hl)` at `base + (byte & 15)`. The size body uses H as the page and L as the bin. The bins start as the complement prefill, and the fold is always 16 bytes. stride-store writes 0 at `dst`, `dst+stride`, ... while the index stays below n, with `stride = (src[0] & 7) + 1`. Untouched bytes stay the complement, and the fold is n bytes. Its size reference is the general end-pointer loop alone; its speed reference adds a counted stride-1 loop (`inc hl` / `dec bc`) behind one runtime compare, any other stride taking the general loop unchanged. lib-memcpy's size reference is a three-byte tail jump to `_memcpy` on every ABI: the kernel entry stack (or registers, for sdcccall(1)) is already `_memcpy`'s argument shape, so no shorter correct sequence exists. sdcccall(1) speed is the same tail jump (the inlined `ldir` prologue was larger and slower); the other z80 speed references are `ldir` with n = 0 skipped. 8080 and 8085 halve the count first so the shift carry is the odd byte, copy one leading byte when n is odd, then one stack pair per trip. The fold is the n destination bytes.

Reference speed at n = 247, both seeds passing: switch-op z80 smallc 31905 T / 117 bytes; 8080 smallc 33195 T / 117 bytes; 8085 smallc 29305 T / 112 bytes; z80 sdcc1 31858 T / 111 bytes. indirect z80 smallc 31905 T / 117 bytes; 8080 smallc 33195 T / 117 bytes; 8085 smallc 29305 T / 112 bytes; z80 sdcc1 31858 T / 111 bytes. word-div z80 smallc 155930 T / 166 bytes; 8080 smallc 149517 T / 182 bytes; 8085 smallc 144891 T / 177 bytes; z80 sdcc1 155883 T / 160 bytes. const-div z80 smallc 85409 T / 181 bytes; 8080 smallc 84776 T / 194 bytes; 8085 smallc 81661 T / 189 bytes; z80 sdcc1 85362 T / 175 bytes. hist-rmw z80 smallc 24489 T / 42 bytes; 8080 smallc 23991 T / 42 bytes; 8085 smallc 24225 T / 37 bytes; z80 sdcc1 24442 T / 36 bytes. stride-store z80 smallc 10514 T / 77 bytes; 8080 smallc 10271 T / 77 bytes; 8085 smallc 10497 T / 72 bytes; z80 sdcc1 10467 T / 71 bytes. lib-memcpy z80 smallc 5465 T / 27 bytes; 8080 smallc 8792 T / 66 bytes; 8085 smallc 7301 T / 58 bytes; z80 sdcc1 5397 T / 3 bytes.

switch-op, indirect and stride-store are not in the 5 percent slope check. The opcode and the stride change the per-byte cost, so one LOOP_COST does not describe them. The compute tasks checked by slope remainder are byte-sum, isort, rle, hist-rmw, word-div. A new task is on that list only when ticks(247) - slope * 247 on the published seed is at least 0 and under 5 percent.

## llvm-z80 and uc80

llvm-z80 is a prebuilt clang, taken from `OPTSHAPE_LLVM` or `LLVM_Z80_BIN` (a directory or the clang binary). A clang on `PATH` counts only when its version text says llvm-z80. This run's llvm-z80 text is `clang version 24.0.0git (https://github.com/llvm-z80/llvm-z80 959cca56d82f30bf055e155972c42c819266531a) / Target: unknown`. uc80 is a PyPI package, taken from `OPTSHAPE_UC80` or `PATH`. This run's uc80 text is `uc80 0.11.0, uc_core 0.5.0, upeepz80 0.2.8, um80 0.4.4 / PyPI wheel uc80-0.11.0-py3-none-any.whl`. The runner sets `PYTHONPATH` from the directory that contains that script. Neither compiler is built from source. `compilers.toml` was not retuned.

llvm-z80 does not accept `__sfr __at`. serial-out for that compiler is the inline `out (0xd0), a` noted on [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417). uc80 accepts `__sfr __at(0xD0)`. Both are linked with this harness rather than their own startup, so the cells are this slice's measurement, not a replay of another harness.

The comment on that issue published an llvm-z80 -O2 speed row and an -Os size row for the original nine tasks (byte-sum, isort, huffman, rle, lib-strlen, fadd, fdiv, screen-copy, serial-out), with indexes 37.2 and 65.0. Those nine are still in this slice, so the cells below are the same tasks on this tree. A difference is a different reference or a different runtime adapter, and it is the number this prove measured.

| Task | #3417 speed -O2 | This speed | #3417 size -Os | This size |
| --- | --- | --- | --- | --- |
| byte-sum | 56.6 | 56.6 | 78.6 | 78.6 |
| isort | 48.7 | 47.6 | 74.0 | 74.0 |
| huffman | 28.3 | 28.3 | 48.4 | 48.4 |
| rle | 21.3 | 21.3 | 38.8 | 38.8 |
| lib-strlen | 50.5 | 50.5 | 85.7 | 85.7 |
| fadd | 58.5 | 58.5 | 86.7 | 86.7 |
| fdiv | 91.5 | 91.5 | 86.7 | 86.7 |
| screen-copy | 36.6 | 36.6 | 91.3 | 91.3 |
| serial-out | 32.4 | 32.4 | 57.1 | 57.1 |

The same comment also printed -Oz (size) and -O3 (speed) rows for reference. The comment does not state which llvm-z80 binary produced those rows (the z80-bench table marks llvm-z80 nightly). This run's llvm-z80 text is `clang version 24.0.0git (https://github.com/llvm-z80/llvm-z80 959cca56d82f30bf055e155972c42c819266531a) / Target: unknown`, and its aggressive preset is `-O3` from `compilers.toml`. #3417's -O3 row has isort 60.1, huffman 66.0 and rle 63.5; this run measures isort 60.1, huffman 66.0 and rle 63.5. Those comment numbers and this run's measurements are recorded here rather than chased.

## What this run does not claim

The rest of the catalogue (word-xor, long-shift, byte-mul, pred-count, field-churn, array-struct, frame-array, lib-qsort, lib-sprintf, lib-ldiv, parallel-out, io-order) is not in this slice. vm1 and the z80-superset rows are not in this slice. sm83 is the gbz80 row: sccz80, 80cc and zsdcc are measured, and upstream sdcc, llvm-z80 and uc80 are absent on it. ez80-clang, fcc, hitech, dcc, gb-llvm and the sdcc 4.6.0 baseline are in the preset table and were not installed here, so they are absent rather than zero. sm83 serial-out is logged from the memory write at 0xFFD0 because that CPU has no OUT. The screen-copy deletion check is the complement prefill.


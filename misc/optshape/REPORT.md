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
z88dk-z80asm -mz80 -b -m -s -Obuild -oimage.bin -I src/ref -DABI_SMALLC=1 -DABI_ZSDCC=0 -DABI_SDCC1=0 -D__CPU_Z80=1 -DTASK_BYTE_SUM=1 -DTASK_SCREEN=0 -DTASK_SERIAL=0 -DTASK_STRLEN=0 src/harness.asm src/runtime.asm kernel.o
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

Reference revision: sha256 `f3dea34e76ccd0ea8605e530d7c722f1a37d7ff5c1ff1600595d51825a79e654` of `src/ref`.
Worktree HEAD while this file was generated: `8472fb71725a79a8e3d60088c73c856bcc0cf9c9`.
When this report is committed together with those sources, that HEAD is the parent of the adding commit. The digest is the revision the table uses.
Published seed `0x1357` gives n = 151. Deletion seed `0xACE1` gives n = 161. Both are in 64..256.
Score is `100 * reference / measured`, rounded half up to one decimal. A checksum miss or a counter hit scores 0. A correct result better than the reference is an oracle fault and is not published as a score above 100.

## Reference self-check

The reference program is patched and run on both seeds. Published ticks are seed `0x1357`. Kernel bytes are `__code_compiler_size`.

| Task | CPU | ABI | Goal | Ticks | Kernel bytes | Image bytes | Seeds |
| --- | --- | --- | --- | --- | --- | --- | --- |
| byte-sum | z80 | smallc | speed | 7100 | 38 | 790 | pass |
| byte-sum | z80 | smallc | size | 7100 | 38 | 790 | pass |
| byte-sum | 8080 | smallc | speed | 7094 | 38 | 782 | pass |
| byte-sum | 8080 | smallc | size | 7094 | 38 | 782 | pass |
| byte-sum | 8085 | smallc | speed | 7100 | 38 | 782 | pass |
| byte-sum | 8085 | smallc | size | 7100 | 38 | 782 | pass |
| byte-sum | z80 | zsdcc | speed | 7100 | 38 | 790 | pass |
| byte-sum | z80 | zsdcc | size | 7100 | 38 | 790 | pass |
| byte-sum | z80 | sdcc1 | speed | 7027 | 27 | 768 | pass |
| byte-sum | z80 | sdcc1 | size | 7027 | 27 | 768 | pass |
| screen-copy | z80 | smallc | speed | 3457 | 27 | 802 | pass |
| screen-copy | z80 | smallc | size | 3457 | 27 | 802 | pass |
| screen-copy | 8080 | smallc | speed | 7533 | 35 | 805 | pass |
| screen-copy | 8080 | smallc | size | 7533 | 35 | 805 | pass |
| screen-copy | 8085 | smallc | speed | 7841 | 35 | 805 | pass |
| screen-copy | 8085 | smallc | size | 7841 | 35 | 805 | pass |
| screen-copy | z80 | zsdcc | speed | 3457 | 27 | 802 | pass |
| screen-copy | z80 | zsdcc | size | 3457 | 27 | 802 | pass |
| screen-copy | z80 | sdcc1 | speed | 3384 | 16 | 780 | pass |
| screen-copy | z80 | sdcc1 | size | 3384 | 16 | 780 | pass |
| serial-out | z80 | smallc | speed | 7477 | 26 | 775 | pass |
| serial-out | z80 | smallc | size | 7477 | 26 | 775 | pass |
| serial-out | 8080 | smallc | speed | 7172 | 26 | 767 | pass |
| serial-out | 8080 | smallc | size | 7172 | 26 | 767 | pass |
| serial-out | 8085 | smallc | speed | 7326 | 26 | 767 | pass |
| serial-out | 8085 | smallc | size | 7326 | 26 | 767 | pass |
| serial-out | z80 | zsdcc | speed | 7477 | 26 | 775 | pass |
| serial-out | z80 | zsdcc | size | 7477 | 26 | 775 | pass |
| serial-out | z80 | sdcc1 | speed | 7391 | 15 | 753 | pass |
| serial-out | z80 | sdcc1 | size | 7391 | 15 | 753 | pass |
| lib-strlen | z80 | smallc | speed | 6792 | 41 | 814 | pass |
| lib-strlen | z80 | smallc | size | 6879 | 22 | 795 | pass |
| lib-strlen | 8080 | smallc | speed | 6485 | 41 | 809 | pass |
| lib-strlen | 8080 | smallc | size | 6574 | 22 | 790 | pass |
| lib-strlen | 8085 | smallc | speed | 6345 | 41 | 809 | pass |
| lib-strlen | 8085 | smallc | size | 6435 | 22 | 790 | pass |
| lib-strlen | z80 | zsdcc | speed | 6792 | 41 | 814 | pass |
| lib-strlen | z80 | zsdcc | size | 6933 | 28 | 801 | pass |
| lib-strlen | z80 | sdcc1 | speed | 6719 | 30 | 792 | pass |
| lib-strlen | z80 | sdcc1 | size | 6746 | 20 | 782 | pass |

A reference scored against itself is 100.0 whenever the seeds pass, because the measured ticks and the kernel bytes are the reference.

## Compiler cells

Presets come from `compilers.toml` (the z80-bench table). `minsize` and `size` score against the size reference. `speed` and `aggressive` score against the speed reference. 8080 and 8085 drop `-fframe-pointer`. zsdcc uses the zsdcc stack ABI. Upstream sdcc uses sdcccall(1). sccz80 and 80cc use the smallc ABI.

| Compiler | CPU | Preset | Flags | Task | Checksum | Ref ticks | Ticks | Ref bytes | Kernel bytes | Image bytes | Score | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| sccz80 | z80 | minsize | `-O3` | byte-sum | pass | 7100 | 88494 | 38 | 93 | 845 | 40.9 | pass |
| sccz80 | z80 | minsize | `-O3` | screen-copy | pass | 3457 | 96298 | 27 | 73 | 848 | 37.0 | pass |
| sccz80 | z80 | minsize | `-O3` | serial-out | pass | 7477 | 66627 | 26 | 55 | 804 | 47.3 | pass |
| sccz80 | z80 | minsize | `-O3` | lib-strlen | pass | 6879 | 7213 | 22 | 43 | 816 | 51.2 | pass |
| sccz80 | z80 | size | `-O2` | byte-sum | pass | 7100 | 88494 | 38 | 93 | 845 | 40.9 | pass |
| sccz80 | z80 | size | `-O2` | screen-copy | pass | 3457 | 96286 | 27 | 74 | 849 | 36.5 | pass |
| sccz80 | z80 | size | `-O2` | serial-out | pass | 7477 | 66627 | 26 | 55 | 804 | 47.3 | pass |
| sccz80 | z80 | size | `-O2` | lib-strlen | pass | 6879 | 7213 | 22 | 43 | 816 | 51.2 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 7100 | 67849 | 38 | 112 | 864 | 10.5 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 3457 | 69464 | 27 | 94 | 869 | 5.0 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | serial-out | pass | 7477 | 50073 | 26 | 71 | 820 | 14.9 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 6792 | 7091 | 41 | 61 | 834 | 95.8 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 7100 | 67849 | 38 | 112 | 864 | 10.5 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 3457 | 69464 | 27 | 94 | 869 | 5.0 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 7477 | 50073 | 26 | 71 | 820 | 14.9 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 6792 | 7091 | 41 | 61 | 834 | 95.8 | pass |
| sccz80 | 8080 | minsize | `-O3` | byte-sum | pass | 7094 | 103879 | 38 | 95 | 839 | 40.0 | pass |
| sccz80 | 8080 | minsize | `-O3` | screen-copy | pass | 7533 | 93417 | 35 | 73 | 843 | 47.9 | pass |
| sccz80 | 8080 | minsize | `-O3` | serial-out | pass | 7172 | 64503 | 26 | 55 | 796 | 47.3 | pass |
| sccz80 | 8080 | minsize | `-O3` | lib-strlen | pass | 6574 | 6908 | 22 | 43 | 811 | 51.2 | pass |
| sccz80 | 8080 | size | `-O2` | byte-sum | pass | 7094 | 100708 | 38 | 96 | 840 | 39.6 | pass |
| sccz80 | 8080 | size | `-O2` | screen-copy | pass | 7533 | 93407 | 35 | 74 | 844 | 47.3 | pass |
| sccz80 | 8080 | size | `-O2` | serial-out | pass | 7172 | 64503 | 26 | 55 | 796 | 47.3 | pass |
| sccz80 | 8080 | size | `-O2` | lib-strlen | pass | 6574 | 6908 | 22 | 43 | 811 | 51.2 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 7094 | 72215 | 38 | 118 | 862 | 9.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 7533 | 67493 | 35 | 94 | 864 | 11.2 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | serial-out | pass | 7172 | 48555 | 26 | 71 | 812 | 14.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 6485 | 6788 | 41 | 61 | 829 | 95.5 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 7094 | 72215 | 38 | 118 | 862 | 9.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 7533 | 67493 | 35 | 94 | 864 | 11.2 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 7172 | 48555 | 26 | 71 | 812 | 14.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 6485 | 6788 | 41 | 61 | 829 | 95.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | byte-sum | pass | 7100 | 48125 | 38 | 82 | 826 | 46.3 | pass |
| sccz80 | 8085 | minsize | `-O3` | screen-copy | pass | 7841 | 46443 | 35 | 62 | 832 | 56.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | serial-out | pass | 7326 | 34255 | 26 | 44 | 785 | 59.1 | pass |
| sccz80 | 8085 | minsize | `-O3` | lib-strlen | pass | 6435 | 6504 | 22 | 37 | 805 | 59.5 | pass |
| sccz80 | 8085 | size | `-O2` | byte-sum | pass | 7100 | 48125 | 38 | 82 | 826 | 46.3 | pass |
| sccz80 | 8085 | size | `-O2` | screen-copy | pass | 7841 | 46443 | 35 | 62 | 832 | 56.5 | pass |
| sccz80 | 8085 | size | `-O2` | serial-out | pass | 7326 | 34255 | 26 | 44 | 785 | 59.1 | pass |
| sccz80 | 8085 | size | `-O2` | lib-strlen | pass | 6435 | 6504 | 22 | 37 | 805 | 59.5 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 7100 | 48125 | 38 | 82 | 826 | 14.8 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 7841 | 46443 | 35 | 62 | 832 | 16.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | serial-out | pass | 7326 | 34255 | 26 | 44 | 785 | 21.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 6345 | 6504 | 41 | 37 | 805 | 97.6 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 7100 | 48125 | 38 | 82 | 826 | 14.8 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 7841 | 46443 | 35 | 62 | 832 | 16.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 7326 | 34255 | 26 | 44 | 785 | 21.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 6345 | 6504 | 41 | 37 | 805 | 97.6 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 7100 | 15216 | 38 | 61 | 813 | 62.3 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 3457 | 13188 | 27 | 65 | 840 | 41.5 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | serial-out | pass | 7477 | 13129 | 26 | 38 | 787 | 68.4 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 6879 | 6903 | 22 | 28 | 801 | 78.6 | pass |
| 80cc | z80 | size | `-O2` | byte-sum | pass | 7100 | 14846 | 38 | 70 | 822 | 54.3 | pass |
| 80cc | z80 | size | `-O2` | screen-copy | pass | 3457 | 8373 | 27 | 67 | 842 | 40.3 | pass |
| 80cc | z80 | size | `-O2` | serial-out | pass | 7477 | 12759 | 26 | 47 | 796 | 55.3 | pass |
| 80cc | z80 | size | `-O2` | lib-strlen | pass | 6879 | 6876 | 22 | 33 | 806 | 66.7 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | byte-sum | pass | 7100 | 14846 | 38 | 70 | 822 | 47.8 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | screen-copy | pass | 3457 | 8373 | 27 | 67 | 842 | 41.3 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | serial-out | pass | 7477 | 12759 | 26 | 47 | 796 | 58.6 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | lib-strlen | pass | 6792 | 6876 | 41 | 33 | 806 | 98.8 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | byte-sum | pass | 7100 | 14846 | 38 | 70 | 822 | 47.8 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | screen-copy | pass | 3457 | 8373 | 27 | 67 | 842 | 41.3 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | serial-out | pass | 7477 | 12759 | 26 | 47 | 796 | 58.6 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | lib-strlen | pass | 6792 | 6876 | 41 | 33 | 806 | 98.8 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 7094 | 14909 | 38 | 63 | 807 | 60.3 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 7533 | 13173 | 35 | 72 | 842 | 48.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | serial-out | pass | 7172 | 12978 | 26 | 40 | 781 | 65.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 6574 | 6605 | 22 | 28 | 796 | 78.6 | pass |
| 80cc | 8080 | size | `-O2` | byte-sum | pass | 7094 | 14840 | 38 | 70 | 814 | 54.3 | pass |
| 80cc | 8080 | size | `-O2` | screen-copy | pass | 7533 | 8366 | 35 | 67 | 837 | 52.2 | pass |
| 80cc | 8080 | size | `-O2` | serial-out | pass | 7172 | 12909 | 26 | 47 | 788 | 55.3 | pass |
| 80cc | 8080 | size | `-O2` | lib-strlen | pass | 6574 | 6578 | 22 | 33 | 801 | 66.7 | pass |
| 80cc | 8080 | speed | `-O2` | byte-sum | pass | 7094 | 14840 | 38 | 70 | 814 | 47.8 | pass |
| 80cc | 8080 | speed | `-O2` | screen-copy | pass | 7533 | 8366 | 35 | 67 | 837 | 90.0 | pass |
| 80cc | 8080 | speed | `-O2` | serial-out | pass | 7172 | 12909 | 26 | 47 | 788 | 55.6 | pass |
| 80cc | 8080 | speed | `-O2` | lib-strlen | pass | 6485 | 6578 | 41 | 33 | 801 | 98.6 | pass |
| 80cc | 8080 | aggressive | `-O3` | byte-sum | pass | 7094 | 14840 | 38 | 70 | 814 | 47.8 | pass |
| 80cc | 8080 | aggressive | `-O3` | screen-copy | pass | 7533 | 8366 | 35 | 67 | 837 | 90.0 | pass |
| 80cc | 8080 | aggressive | `-O3` | serial-out | pass | 7172 | 12909 | 26 | 47 | 788 | 55.6 | pass |
| 80cc | 8080 | aggressive | `-O3` | lib-strlen | pass | 6485 | 6578 | 41 | 33 | 801 | 98.6 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 7100 | 13897 | 38 | 56 | 800 | 67.9 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 7841 | 11667 | 35 | 57 | 827 | 61.4 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | serial-out | pass | 7326 | 12733 | 26 | 39 | 780 | 66.7 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 6435 | 6401 | 22 | 27 | 795 | 81.5 | pass |
| 80cc | 8085 | size | `-O2` | byte-sum | pass | 7100 | 13897 | 38 | 56 | 800 | 67.9 | pass |
| 80cc | 8085 | size | `-O2` | screen-copy | pass | 7841 | 8323 | 35 | 55 | 825 | 63.6 | pass |
| 80cc | 8085 | size | `-O2` | serial-out | pass | 7326 | 12733 | 26 | 39 | 780 | 66.7 | pass |
| 80cc | 8085 | size | `-O2` | lib-strlen | pass | 6435 | 6401 | 22 | 27 | 795 | 81.5 | pass |
| 80cc | 8085 | speed | `-O2` | byte-sum | pass | 7100 | 13897 | 38 | 56 | 800 | 51.1 | pass |
| 80cc | 8085 | speed | `-O2` | screen-copy | pass | 7841 | 8323 | 35 | 55 | 825 | 94.2 | pass |
| 80cc | 8085 | speed | `-O2` | serial-out | pass | 7326 | 12733 | 26 | 39 | 780 | 57.5 | pass |
| 80cc | 8085 | speed | `-O2` | lib-strlen | pass | 6345 | 6401 | 41 | 27 | 795 | 99.1 | pass |
| 80cc | 8085 | aggressive | `-O3` | byte-sum | pass | 7100 | 13897 | 38 | 56 | 800 | 51.1 | pass |
| 80cc | 8085 | aggressive | `-O3` | screen-copy | pass | 7841 | 8323 | 35 | 55 | 825 | 94.2 | pass |
| 80cc | 8085 | aggressive | `-O3` | serial-out | pass | 7326 | 12733 | 26 | 39 | 780 | 57.5 | pass |
| 80cc | 8085 | aggressive | `-O3` | lib-strlen | pass | 6345 | 6401 | 41 | 27 | 795 | 99.1 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 7100 | 20753 | 38 | 40 | 792 | 95.0 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 3457 | 28615 | 27 | 47 | 822 | 57.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 7477 | 21157 | 26 | 32 | 781 | 81.3 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 6933 | 6933 | 28 | 28 | 801 | 100.0 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 7100 | 20756 | 38 | 41 | 793 | 92.7 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 3457 | 28804 | 27 | 55 | 830 | 49.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 7477 | 21157 | 26 | 32 | 781 | 81.3 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 6933 | 6933 | 28 | 28 | 801 | 100.0 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 7100 | 20706 | 38 | 46 | 798 | 34.3 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 3457 | 28754 | 27 | 61 | 836 | 12.0 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 7477 | 21107 | 26 | 37 | 786 | 35.4 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 6792 | 6883 | 41 | 33 | 806 | 98.7 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 7100 | 20703 | 38 | 45 | 797 | 34.3 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 3457 | 28565 | 27 | 53 | 828 | 12.1 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 7477 | 21107 | 26 | 37 | 786 | 35.4 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 6792 | 6883 | 41 | 33 | 806 | 98.7 | pass |
| zsdcc | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 7027 | 20758 | 27 | 54 | 795 | 50.0 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 3384 | 32305 | 16 | 53 | 817 | 30.2 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 7391 | 16569 | 15 | 35 | 773 | 42.9 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 6746 | 6746 | 20 | 22 | 784 | 90.9 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 7027 | 20758 | 27 | 54 | 795 | 50.0 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 3384 | 32305 | 16 | 53 | 817 | 30.2 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 7391 | 16569 | 15 | 35 | 773 | 42.9 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 6746 | 6746 | 20 | 22 | 784 | 90.9 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 7027 | 20456 | 27 | 55 | 796 | 34.4 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 3384 | 28436 | 16 | 60 | 824 | 11.9 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 7391 | 16267 | 15 | 36 | 774 | 45.4 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 6719 | 6746 | 30 | 22 | 784 | 99.6 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 7027 | 20456 | 27 | 55 | 796 | 34.4 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 3384 | 28436 | 16 | 60 | 824 | 11.9 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 7391 | 16267 | 15 | 36 | 774 | 45.4 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 6719 | 6746 | 30 | 22 | 784 | 99.6 | pass |
| sdcc | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| llvm-z80 | - | - |  | - |  |  |  |  |  |  |  | absent: compiler not on PATH |
| ez80-clang | - | - |  | - |  |  |  |  |  |  |  | absent: compiler not on PATH |
| fcc | - | - |  | - |  |  |  |  |  |  |  | absent: compiler not on PATH |
| hitech | - | - |  | - |  |  |  |  |  |  |  | absent: compiler not on PATH |
| uc80 | - | - |  | - |  |  |  |  |  |  |  | absent: compiler not on PATH |
| dcc | - | - |  | - |  |  |  |  |  |  |  | absent: compiler not on PATH |
| gb-llvm | - | - |  | - |  |  |  |  |  |  |  | absent: gb-llvm is an SM83 compiler; this slice has no SM83 row |
| sdcc-4.6.0 | - | - |  | - |  |  |  |  |  |  |  | absent: this tree does not pin the SDCC 4.6.0 baseline binary; the stashed sdcc is scored as sdcc |

## Slice index

Geometric mean of the four task scores for the speed preset and the size preset. This is the slice index, not the 24-task base index from the proposal. Balanced is the geometric mean of those two indexes.

| Compiler | CPU | Preset | Index | Note |
| --- | --- | --- | --- | --- |
| 80cc | 8080 | size | 56.9 | lowest screen-copy 52.2 |
| 80cc | 8080 | speed | 69.7 | lowest byte-sum 47.8 |
| 80cc | 8085 | size | 69.6 | lowest screen-copy 63.6 |
| 80cc | 8085 | speed | 72.4 | lowest byte-sum 51.1 |
| 80cc | z80 | size | 53.3 | lowest screen-copy 40.3 |
| 80cc | z80 | speed | 58.1 | lowest screen-copy 41.3 |
| sccz80 | 8080 | size | 46.2 | lowest byte-sum 39.6 |
| sccz80 | 8080 | speed | 19.8 | lowest byte-sum 9.8 |
| sccz80 | 8085 | size | 55.1 | lowest byte-sum 46.3 |
| sccz80 | 8085 | speed | 26.9 | lowest byte-sum 14.8 |
| sccz80 | z80 | size | 43.6 | lowest screen-copy 36.5 |
| sccz80 | z80 | speed | 16.5 | lowest screen-copy 5.0 |
| sdcc | z80 | size | 49.3 | lowest screen-copy 30.2 |
| sdcc | z80 | speed | 36.9 | lowest screen-copy 11.9 |
| zsdcc | z80 | size | 78.0 | lowest screen-copy 49.1 |
| zsdcc | z80 | speed | 34.6 | lowest screen-copy 12.0 |

| Compiler | CPU | Balanced |
| --- | --- | --- |
| 80cc | 8080 | 62.9 |
| 80cc | 8085 | 71.0 |
| 80cc | z80 | 55.7 |
| sccz80 | 8080 | 30.3 |
| sccz80 | 8085 | 38.5 |
| sccz80 | z80 | 26.9 |
| sdcc | z80 | 42.6 |
| zsdcc | z80 | 52.0 |

## Broken run

Kernel `src/kernels/byte_sum_broken.c` stores `src[0]` and drops the rest of the sum. Built as sccz80, z80, speed (`-O2 --opt-code-speed`), and checked as byte-sum.

Score: 0.0
- seed 0x1357: result 56 expected 165 checksum fail
- seed 0xace1: result 2 expected 146 checksum fail

## What this run does not claim

The other catalogue tasks (word-xor, library memcpy, float, io-order, and the rest) are not in this slice. vm1, gbz80 and the z80-superset rows are not in this slice; 8085 is the non-main row. llvm-z80, ez80-clang, fcc, hitech, uc80, dcc and gb-llvm are in the preset table and were not installed here, so they are absent rather than zero.


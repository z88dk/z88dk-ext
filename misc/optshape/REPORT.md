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

Reference revision: sha256 `304577725e6c6cc9ce09d429682771e923b5e2284d5f9bdc9049c8a9fc074804` of `src/ref`.
Worktree HEAD while this file was generated: `882775e10926770c3d19eb66bebfd2906a588327`.
When this report is committed together with those sources, that HEAD is the parent of the adding commit. The digest is the revision the table uses.
Published seed `0x1357` gives n = 183. Deletion seed `0xACE1` gives n = 193. Both are in 64..256.
Score is `100 * reference / measured`, rounded half up to one decimal. A checksum miss or a counter hit scores 0. A correct result better than the reference is an oracle fault and is not published as a score above 100.

## Reference self-check

The reference program is patched and run on both seeds. Published ticks are seed `0x1357`. Kernel bytes are `__code_compiler_size`.

| Task | CPU | ABI | Goal | Ticks | Kernel bytes | Image bytes | Seeds |
| --- | --- | --- | --- | --- | --- | --- | --- |
| byte-sum | z80 | smallc | speed | 6905 | 54 | 806 | pass |
| byte-sum | z80 | smallc | size | 8540 | 38 | 790 | pass |
| byte-sum | 8080 | smallc | speed | 6808 | 54 | 798 | pass |
| byte-sum | 8080 | smallc | size | 8534 | 38 | 782 | pass |
| byte-sum | 8085 | smallc | speed | 6902 | 54 | 798 | pass |
| byte-sum | 8085 | smallc | size | 8540 | 38 | 782 | pass |
| byte-sum | z80 | zsdcc | speed | 6905 | 54 | 806 | pass |
| byte-sum | z80 | zsdcc | size | 8540 | 38 | 790 | pass |
| byte-sum | z80 | sdcc1 | speed | 6832 | 43 | 784 | pass |
| byte-sum | z80 | sdcc1 | size | 8467 | 27 | 768 | pass |
| screen-copy | z80 | smallc | speed | 4129 | 27 | 802 | pass |
| screen-copy | z80 | smallc | size | 4129 | 27 | 802 | pass |
| screen-copy | 8080 | smallc | speed | 7343 | 51 | 821 | pass |
| screen-copy | 8080 | smallc | size | 9069 | 35 | 805 | pass |
| screen-copy | 8085 | smallc | speed | 7803 | 51 | 821 | pass |
| screen-copy | 8085 | smallc | size | 9441 | 35 | 805 | pass |
| screen-copy | z80 | zsdcc | speed | 4129 | 27 | 802 | pass |
| screen-copy | z80 | zsdcc | size | 4129 | 27 | 802 | pass |
| screen-copy | z80 | sdcc1 | speed | 4056 | 16 | 780 | pass |
| screen-copy | z80 | sdcc1 | size | 4056 | 16 | 780 | pass |
| serial-out | z80 | smallc | speed | 7388 | 45 | 794 | pass |
| serial-out | z80 | smallc | size | 9013 | 26 | 775 | pass |
| serial-out | 8080 | smallc | speed | 6928 | 45 | 786 | pass |
| serial-out | 8080 | smallc | size | 8644 | 26 | 767 | pass |
| serial-out | 8085 | smallc | speed | 7202 | 45 | 786 | pass |
| serial-out | 8085 | smallc | size | 8830 | 26 | 767 | pass |
| serial-out | z80 | zsdcc | speed | 7388 | 45 | 794 | pass |
| serial-out | z80 | zsdcc | size | 9013 | 26 | 775 | pass |
| serial-out | z80 | sdcc1 | speed | 7302 | 34 | 772 | pass |
| serial-out | z80 | sdcc1 | size | 8927 | 15 | 753 | pass |
| lib-strlen | z80 | smallc | speed | 7258 | 48 | 821 | pass |
| lib-strlen | z80 | smallc | size | 8255 | 22 | 795 | pass |
| lib-strlen | 8080 | smallc | speed | 6887 | 48 | 816 | pass |
| lib-strlen | 8080 | smallc | size | 7886 | 22 | 790 | pass |
| lib-strlen | 8085 | smallc | speed | 6715 | 48 | 816 | pass |
| lib-strlen | 8085 | smallc | size | 7715 | 22 | 790 | pass |
| lib-strlen | z80 | zsdcc | speed | 7258 | 48 | 821 | pass |
| lib-strlen | z80 | zsdcc | size | 8309 | 28 | 801 | pass |
| lib-strlen | z80 | sdcc1 | speed | 7185 | 37 | 799 | pass |
| lib-strlen | z80 | sdcc1 | size | 8122 | 20 | 782 | pass |

A reference scored against itself is 100.0 whenever the seeds pass, because the measured ticks and the kernel bytes are the reference.

## Compiler cells

Presets come from `compilers.toml` (the z80-bench table). `minsize` and `size` score against the size reference. `speed` and `aggressive` score against the speed reference. 8080 and 8085 drop `-fframe-pointer`. zsdcc uses the zsdcc stack ABI. Upstream sdcc uses sdcccall(1). sccz80 and 80cc use the smallc ABI.

| Compiler | CPU | Preset | Flags | Task | Checksum | Ref ticks | Ticks | Ref bytes | Kernel bytes | Image bytes | Score | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| sccz80 | z80 | minsize | `-O3` | byte-sum | pass | 8540 | 107118 | 38 | 93 | 845 | 40.9 | pass |
| sccz80 | z80 | minsize | `-O3` | screen-copy | pass | 4129 | 116586 | 27 | 73 | 848 | 37.0 | pass |
| sccz80 | z80 | minsize | `-O3` | serial-out | pass | 9013 | 80643 | 26 | 55 | 804 | 47.3 | pass |
| sccz80 | z80 | minsize | `-O3` | lib-strlen | pass | 8255 | 8589 | 22 | 43 | 816 | 51.2 | pass |
| sccz80 | z80 | size | `-O2` | byte-sum | pass | 8540 | 107118 | 38 | 93 | 845 | 40.9 | pass |
| sccz80 | z80 | size | `-O2` | screen-copy | pass | 4129 | 116574 | 27 | 74 | 849 | 36.5 | pass |
| sccz80 | z80 | size | `-O2` | serial-out | pass | 9013 | 80643 | 26 | 55 | 804 | 47.3 | pass |
| sccz80 | z80 | size | `-O2` | lib-strlen | pass | 8255 | 8589 | 22 | 43 | 816 | 51.2 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6905 | 82121 | 54 | 112 | 864 | 8.4 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 4129 | 84088 | 27 | 94 | 869 | 4.9 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | serial-out | pass | 7388 | 60601 | 45 | 71 | 820 | 12.2 | pass |
| sccz80 | z80 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 7258 | 8467 | 48 | 61 | 834 | 85.7 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6905 | 82121 | 54 | 112 | 864 | 8.4 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 4129 | 84088 | 27 | 94 | 869 | 4.9 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 7388 | 60601 | 45 | 71 | 820 | 12.2 | pass |
| sccz80 | z80 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 7258 | 8467 | 48 | 61 | 834 | 85.7 | pass |
| sccz80 | 8080 | minsize | `-O3` | byte-sum | pass | 8534 | 125767 | 38 | 95 | 839 | 40.0 | pass |
| sccz80 | 8080 | minsize | `-O3` | screen-copy | pass | 9069 | 113097 | 35 | 73 | 843 | 47.9 | pass |
| sccz80 | 8080 | minsize | `-O3` | serial-out | pass | 8644 | 78071 | 26 | 55 | 796 | 47.3 | pass |
| sccz80 | 8080 | minsize | `-O3` | lib-strlen | pass | 7886 | 8220 | 22 | 43 | 811 | 51.2 | pass |
| sccz80 | 8080 | size | `-O2` | byte-sum | pass | 8534 | 121924 | 38 | 96 | 840 | 39.6 | pass |
| sccz80 | 8080 | size | `-O2` | screen-copy | pass | 9069 | 113087 | 35 | 74 | 844 | 47.3 | pass |
| sccz80 | 8080 | size | `-O2` | serial-out | pass | 8644 | 78071 | 26 | 55 | 796 | 47.3 | pass |
| sccz80 | 8080 | size | `-O2` | lib-strlen | pass | 7886 | 8220 | 22 | 43 | 811 | 51.2 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6808 | 87415 | 54 | 118 | 862 | 7.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 7343 | 81701 | 51 | 94 | 864 | 9.0 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | serial-out | pass | 6928 | 58763 | 45 | 71 | 812 | 11.8 | pass |
| sccz80 | 8080 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 6887 | 8100 | 48 | 61 | 829 | 85.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6808 | 87415 | 54 | 118 | 862 | 7.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 7343 | 81701 | 51 | 94 | 864 | 9.0 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 6928 | 58763 | 45 | 71 | 812 | 11.8 | pass |
| sccz80 | 8080 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 6887 | 8100 | 48 | 61 | 829 | 85.0 | pass |
| sccz80 | 8085 | minsize | `-O3` | byte-sum | pass | 8540 | 58237 | 38 | 82 | 826 | 46.3 | pass |
| sccz80 | 8085 | minsize | `-O3` | screen-copy | pass | 9441 | 56203 | 35 | 62 | 832 | 56.5 | pass |
| sccz80 | 8085 | minsize | `-O3` | serial-out | pass | 8830 | 41455 | 26 | 44 | 785 | 59.1 | pass |
| sccz80 | 8085 | minsize | `-O3` | lib-strlen | pass | 7715 | 7784 | 22 | 37 | 805 | 59.5 | pass |
| sccz80 | 8085 | size | `-O2` | byte-sum | pass | 8540 | 58237 | 38 | 82 | 826 | 46.3 | pass |
| sccz80 | 8085 | size | `-O2` | screen-copy | pass | 9441 | 56203 | 35 | 62 | 832 | 56.5 | pass |
| sccz80 | 8085 | size | `-O2` | serial-out | pass | 8830 | 41455 | 26 | 44 | 785 | 59.1 | pass |
| sccz80 | 8085 | size | `-O2` | lib-strlen | pass | 7715 | 7784 | 22 | 37 | 805 | 59.5 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | byte-sum | pass | 6902 | 58237 | 54 | 82 | 826 | 11.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | screen-copy | pass | 7803 | 56203 | 51 | 62 | 832 | 13.9 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | serial-out | pass | 7202 | 41455 | 45 | 44 | 785 | 17.4 | pass |
| sccz80 | 8085 | speed | `-O2 --opt-code-speed` | lib-strlen | pass | 6715 | 7784 | 48 | 37 | 805 | 86.3 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | byte-sum | pass | 6902 | 58237 | 54 | 82 | 826 | 11.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | screen-copy | pass | 7803 | 56203 | 51 | 62 | 832 | 13.9 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | serial-out | pass | 7202 | 41455 | 45 | 44 | 785 | 17.4 | pass |
| sccz80 | 8085 | aggressive | `-O3 --opt-code-speed` | lib-strlen | pass | 6715 | 7784 | 48 | 37 | 805 | 86.3 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 8540 | 18320 | 38 | 61 | 813 | 62.3 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 4129 | 15876 | 27 | 65 | 840 | 41.5 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | serial-out | pass | 9013 | 15817 | 26 | 38 | 787 | 68.4 | pass |
| 80cc | z80 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 8255 | 8279 | 22 | 28 | 801 | 78.6 | pass |
| 80cc | z80 | size | `-O2` | byte-sum | pass | 8540 | 17886 | 38 | 70 | 822 | 54.3 | pass |
| 80cc | z80 | size | `-O2` | screen-copy | pass | 4129 | 10037 | 27 | 67 | 842 | 40.3 | pass |
| 80cc | z80 | size | `-O2` | serial-out | pass | 9013 | 15383 | 26 | 47 | 796 | 55.3 | pass |
| 80cc | z80 | size | `-O2` | lib-strlen | pass | 8255 | 8252 | 22 | 33 | 806 | 66.7 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | byte-sum | pass | 6905 | 17886 | 54 | 70 | 822 | 38.6 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | screen-copy | pass | 4129 | 10037 | 27 | 67 | 842 | 41.1 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | serial-out | pass | 7388 | 15383 | 45 | 47 | 796 | 48.0 | pass |
| 80cc | z80 | speed | `-O2 -fframe-pointer` | lib-strlen | pass | 7258 | 8252 | 48 | 33 | 806 | 88.0 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | byte-sum | pass | 6905 | 17886 | 54 | 70 | 822 | 38.6 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | screen-copy | pass | 4129 | 10037 | 27 | 67 | 842 | 41.1 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | serial-out | pass | 7388 | 15383 | 45 | 47 | 796 | 48.0 | pass |
| 80cc | z80 | aggressive | `-O3 -fframe-pointer` | lib-strlen | pass | 7258 | 8252 | 48 | 33 | 806 | 88.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 8534 | 17949 | 38 | 63 | 807 | 60.3 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9069 | 15829 | 35 | 72 | 842 | 48.6 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8644 | 15634 | 26 | 40 | 781 | 65.0 | pass |
| 80cc | 8080 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 7886 | 7917 | 22 | 28 | 796 | 78.6 | pass |
| 80cc | 8080 | size | `-O2` | byte-sum | pass | 8534 | 17880 | 38 | 70 | 814 | 54.3 | pass |
| 80cc | 8080 | size | `-O2` | screen-copy | pass | 9069 | 10030 | 35 | 67 | 837 | 52.2 | pass |
| 80cc | 8080 | size | `-O2` | serial-out | pass | 8644 | 15565 | 26 | 47 | 788 | 55.3 | pass |
| 80cc | 8080 | size | `-O2` | lib-strlen | pass | 7886 | 7890 | 22 | 33 | 801 | 66.7 | pass |
| 80cc | 8080 | speed | `-O2` | byte-sum | pass | 6808 | 17880 | 54 | 70 | 814 | 38.1 | pass |
| 80cc | 8080 | speed | `-O2` | screen-copy | pass | 7343 | 10030 | 51 | 67 | 837 | 73.2 | pass |
| 80cc | 8080 | speed | `-O2` | serial-out | pass | 6928 | 15565 | 45 | 47 | 788 | 44.5 | pass |
| 80cc | 8080 | speed | `-O2` | lib-strlen | pass | 6887 | 7890 | 48 | 33 | 801 | 87.3 | pass |
| 80cc | 8080 | aggressive | `-O3` | byte-sum | pass | 6808 | 17880 | 54 | 70 | 814 | 38.1 | pass |
| 80cc | 8080 | aggressive | `-O3` | screen-copy | pass | 7343 | 10030 | 51 | 67 | 837 | 73.2 | pass |
| 80cc | 8080 | aggressive | `-O3` | serial-out | pass | 6928 | 15565 | 45 | 47 | 788 | 44.5 | pass |
| 80cc | 8080 | aggressive | `-O3` | lib-strlen | pass | 6887 | 7890 | 48 | 33 | 801 | 87.3 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | byte-sum | pass | 8540 | 16745 | 38 | 56 | 800 | 67.9 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | screen-copy | pass | 9441 | 14035 | 35 | 57 | 827 | 61.4 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | serial-out | pass | 8830 | 15357 | 26 | 39 | 780 | 66.7 | pass |
| 80cc | 8085 | minsize | `-O2 --opt-code-size` | lib-strlen | pass | 7715 | 7681 | 22 | 27 | 795 | 81.5 | pass |
| 80cc | 8085 | size | `-O2` | byte-sum | pass | 8540 | 16745 | 38 | 56 | 800 | 67.9 | pass |
| 80cc | 8085 | size | `-O2` | screen-copy | pass | 9441 | 9987 | 35 | 55 | 825 | 63.6 | pass |
| 80cc | 8085 | size | `-O2` | serial-out | pass | 8830 | 15357 | 26 | 39 | 780 | 66.7 | pass |
| 80cc | 8085 | size | `-O2` | lib-strlen | pass | 7715 | 7681 | 22 | 27 | 795 | 81.5 | pass |
| 80cc | 8085 | speed | `-O2` | byte-sum | pass | 6902 | 16745 | 54 | 56 | 800 | 41.2 | pass |
| 80cc | 8085 | speed | `-O2` | screen-copy | pass | 7803 | 9987 | 51 | 55 | 825 | 78.1 | pass |
| 80cc | 8085 | speed | `-O2` | serial-out | pass | 7202 | 15357 | 45 | 39 | 780 | 46.9 | pass |
| 80cc | 8085 | speed | `-O2` | lib-strlen | pass | 6715 | 7681 | 48 | 27 | 795 | 87.4 | pass |
| 80cc | 8085 | aggressive | `-O3` | byte-sum | pass | 6902 | 16745 | 54 | 56 | 800 | 41.2 | pass |
| 80cc | 8085 | aggressive | `-O3` | screen-copy | pass | 7803 | 9987 | 51 | 55 | 825 | 78.1 | pass |
| 80cc | 8085 | aggressive | `-O3` | serial-out | pass | 7202 | 15357 | 45 | 39 | 780 | 46.9 | pass |
| 80cc | 8085 | aggressive | `-O3` | lib-strlen | pass | 6715 | 7681 | 48 | 27 | 795 | 87.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 8540 | 25073 | 38 | 40 | 792 | 95.0 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 4129 | 34599 | 27 | 47 | 822 | 57.4 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 9013 | 25573 | 26 | 32 | 781 | 81.3 | pass |
| zsdcc | z80 | minsize | `-SO3 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 8309 | 8309 | 28 | 28 | 801 | 100.0 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | byte-sum | pass | 8540 | 25076 | 38 | 41 | 793 | 92.7 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | screen-copy | pass | 4129 | 34820 | 27 | 55 | 830 | 49.1 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | serial-out | pass | 9013 | 25573 | 26 | 32 | 781 | 81.3 | pass |
| zsdcc | z80 | size | `-SO2 --max-allocs-per-node200000 --opt-code-size` | lib-strlen | pass | 8309 | 8309 | 28 | 28 | 801 | 100.0 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6905 | 25026 | 54 | 46 | 798 | 27.6 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 4129 | 34770 | 27 | 61 | 836 | 11.9 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 7388 | 25523 | 45 | 37 | 786 | 28.9 | pass |
| zsdcc | z80 | speed | `-SO2 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 7258 | 8259 | 48 | 33 | 806 | 87.9 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | byte-sum | pass | 6905 | 25023 | 54 | 45 | 797 | 27.6 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | screen-copy | pass | 4129 | 34549 | 27 | 53 | 828 | 12.0 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | serial-out | pass | 7388 | 25523 | 45 | 37 | 786 | 28.9 | pass |
| zsdcc | z80 | aggressive | `-SO3 --max-allocs-per-node200000 --opt-code-speed` | lib-strlen | pass | 7258 | 8259 | 48 | 33 | 806 | 87.9 | pass |
| zsdcc | 8080 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8080 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | minsize |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | size |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | speed |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| zsdcc | 8085 | aggressive |  | - |  |  |  |  |  |  |  | absent: compiler does not target this CPU |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 8467 | 25078 | 27 | 54 | 795 | 50.0 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 4056 | 39089 | 16 | 53 | 817 | 30.2 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8927 | 20025 | 15 | 35 | 773 | 42.9 | pass |
| sdcc | z80 | minsize | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 8122 | 8122 | 20 | 22 | 784 | 90.9 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | byte-sum | pass | 8467 | 25078 | 27 | 54 | 795 | 50.0 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | screen-copy | pass | 4056 | 39089 | 16 | 53 | 817 | 30.2 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | serial-out | pass | 8927 | 20025 | 15 | 35 | 773 | 42.9 | pass |
| sdcc | z80 | size | `--opt-code-size --max-allocs-per-node 200000` | lib-strlen | pass | 8122 | 8122 | 20 | 22 | 784 | 90.9 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6832 | 24712 | 43 | 55 | 796 | 27.6 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 4056 | 34388 | 16 | 60 | 824 | 11.8 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 7302 | 19659 | 34 | 36 | 774 | 37.1 | pass |
| sdcc | z80 | speed | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 7185 | 8122 | 37 | 22 | 784 | 88.5 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | byte-sum | pass | 6832 | 24712 | 43 | 55 | 796 | 27.6 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | screen-copy | pass | 4056 | 34388 | 16 | 60 | 824 | 11.8 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | serial-out | pass | 7302 | 19659 | 34 | 36 | 774 | 37.1 | pass |
| sdcc | z80 | aggressive | `--opt-code-speed --max-allocs-per-node 200000` | lib-strlen | pass | 7185 | 8122 | 37 | 22 | 784 | 88.5 | pass |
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
| 80cc | 8080 | speed | 57.4 | lowest byte-sum 38.1 |
| 80cc | 8085 | size | 69.6 | lowest screen-copy 63.6 |
| 80cc | 8085 | speed | 60.3 | lowest byte-sum 41.2 |
| 80cc | z80 | size | 53.3 | lowest screen-copy 40.3 |
| 80cc | z80 | speed | 50.9 | lowest byte-sum 38.6 |
| sccz80 | 8080 | size | 46.2 | lowest byte-sum 39.6 |
| sccz80 | 8080 | speed | 16.3 | lowest byte-sum 7.8 |
| sccz80 | 8085 | size | 55.1 | lowest byte-sum 46.3 |
| sccz80 | 8085 | speed | 22.3 | lowest byte-sum 11.9 |
| sccz80 | z80 | size | 43.6 | lowest screen-copy 36.5 |
| sccz80 | z80 | speed | 14.4 | lowest screen-copy 4.9 |
| sdcc | z80 | size | 49.3 | lowest screen-copy 30.2 |
| sdcc | z80 | speed | 32.2 | lowest screen-copy 11.8 |
| zsdcc | z80 | size | 78.0 | lowest screen-copy 49.1 |
| zsdcc | z80 | speed | 30.2 | lowest screen-copy 11.9 |

| Compiler | CPU | Balanced |
| --- | --- | --- |
| 80cc | 8080 | 57.1 |
| 80cc | 8085 | 64.8 |
| 80cc | z80 | 52.1 |
| sccz80 | 8080 | 27.4 |
| sccz80 | 8085 | 35.1 |
| sccz80 | z80 | 25.1 |
| sdcc | z80 | 39.8 |
| zsdcc | z80 | 48.6 |

## Broken run

Kernel `src/kernels/byte_sum_broken.c` stores `src[0]` and drops the rest of the sum. Built as sccz80, z80, speed (`-O2 --opt-code-speed`), and checked as byte-sum.

Score: 0.0
- seed 0x1357: result 56 expected 117 checksum fail
- seed 0xace1: result 2 expected 226 checksum fail

## Reference candidates reviewed

The speed references were re-examined by hand. Every accepted change below passes both seeds against the host checksum and produces no oracle fault. The size references are unchanged: single-byte loops and the library call are the shortest correct sequences found.

Accepted:

- byte-sum: two bytes per trip. 72 T per pair on z80 and 8085, 71 T on 8080, plus a 27/26 T leading byte for odd n. The 45 T single-byte loop stays as the size reference because it is shorter.
- screen-copy: z80 keeps `ldir` (21 T/byte, 2 bytes of opcode). 8080 and 8085 unroll to two bytes per trip; the short byte loop stays as the size reference.
- serial-out: two OUTs per trip with one leading byte for odd n. The short loop stays as the size reference.
- lib-strlen: two scanned bytes per trip with one shared zero exit. `call _strlen` stays as the size reference.

Rejected:

- A `djnz` byte-sum loop: smaller and 13 T taken, but it counts only B, so n would be capped at 255. The proposal allows n up to 256, so the reference must read the full 16-bit length.
- Accumulating byte-sum in A with `add a,(hl)`: it frees E but destroys A, which the 16-bit trip test needs (`ld a,b; or c`). A per-trip stack save costs more than it saves.
- `ldi` or `ld (hl+),a` copy loops on z80: 16 T plus loop overhead loses to `ldir` at 21 T/byte. 8080 and 8085 have no `ldir`.
- `out (c),a` on z80: 12 T against 11 T for `out (n),a` on this ticks model.
- Popping the argument block in the prologue: it leaves SP wrong for the caller-cleanup ABIs, and restoring it costs more than the current entry.
- Computing strlen from n instead of scanning: n is not an argument of a library call, and skipping the scan would fail the deletion check.

## Review delta

Before this review the proof used n = 151 / 161 and the speed references were the size loops. Raising the seeded length to n = 183 / 193 keeps the 5 percent byte-sum entry rule after the speed loops got faster. At the new n, the like-for-like old-to-new speed ticks are byte-sum z80 8540 -> 6905, screen-copy 8080 9069 -> 7343, serial-out z80 9013 -> 7388 and lib-strlen z80 8255 -> 7258. Size references and all size scores are unchanged; speed slice indexes fall, for example 80cc z80 58.1 -> 50.9 and zsdcc z80 34.6 -> 30.2.

## What this run does not claim

The other catalogue tasks (word-xor, library memcpy, float, io-order, and the rest) are not in this slice. vm1, gbz80 and the z80-superset rows are not in this slice; 8085 is the non-main row. llvm-z80, ez80-clang, fcc, hitech, uc80, dcc and gb-llvm are in the preset table and were not installed here, so they are absent rather than zero.


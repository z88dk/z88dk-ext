# z88dk-ext
Extra External programs

Contributions (via pull requests) are welcome, given that:
* Applications are compilable or assembleable through zcc and use z88dk libraries where possible and relevant.
* Applications should have example zcc incantations in comments in the source, or in a separate readme, to make the chance of success close to 100%.
* There needs to be a licence file or licence header associated with each application.

See also this repository:   https://github.com/deanthecoder/ZXSpeculator/blob/main/Experiments/

NOTE FOR LINUX/xBSD DISTRIBUTION OR PACKAGE MAINTAINERS:  This repository should be put in packages marked as "non-free", please verify the single file headers for details!

## optshape

`misc/optshape` measures how z80 compilers lower a fixed set of kernels. The design is [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417). `make -C misc/optshape prove` rebuilds `misc/optshape/REPORT.md`, the speed and minsize radars in `misc/optshape/optshape.svg`, and the z80-only pair in `misc/optshape/optshape-z80.svg`. The 80cc cells use the fixed compiler from [z88dk/z88dk#3418](https://github.com/z88dk/z88dk/pull/3418), branch `fm/80cc-jt-wordpr` at `954628436c`: switch-op and word-div pass, and the slice index counts them.

![optshape speed and minsize](misc/optshape/optshape.svg)

![optshape z80 speed and size](misc/optshape/optshape-z80.svg)

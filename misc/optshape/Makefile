# Standalone optshape example. This Makefile is not a z88dk makefile:
# it only runs the Python runner, which calls zcc, z88dk-z80asm and
# z88dk-ticks from PATH.

HERE := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))

.PHONY: prove run
prove:
	python3 "$(HERE)/scripts/optshape.py" prove

run: prove

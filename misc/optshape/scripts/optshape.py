#!/usr/bin/env python3
"""optshape runner.

Builds the reference and the compiler kernels, patches a seed into the
linked image, times the marker window with z88dk-ticks, and scores
100 * reference / measured. The z88dk makefiles are not used.
"""

from __future__ import annotations

import hashlib
import math
import os
import re
import shlex
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "src"
REF = SRC / "ref"
KERNELS = SRC / "kernels"
BUILD = ROOT / "build"
# The example is standalone: it never writes to a hard-coded personal path.
# Set OPTSHAPE_PROOF to keep a copy of the report and argv log elsewhere.
PROOF = Path(os.environ.get("OPTSHAPE_PROOF", BUILD / "proof"))

SEEDS = (0x1357, 0xACE1)
PUBLISHED_SEED = 0x1357
# Proof-only lengths. Buffers for these runs are 2048 bytes at offset 1 mod 256.
SWEEP_NS = (1, 2, 7, 64, 255, 256, 257, 512, 1024)
SWEEP_FILL = 2048
SWEEP_SEED = 0x1357
COUNTER = 999999999
PORT = 0xD0
PRESETS = ("minsize", "size", "speed", "aggressive")
GOAL_OF = {
    "minsize": "size",
    "size": "size",
    "speed": "speed",
    "aggressive": "speed",
}
CPUS = ("z80", "8080", "8085", "sm83")
BASE_TASKS = (
    # name, c file, asm define, speed ref, size ref
    ("byte-sum", "byte_sum.c", "TASK_BYTE_SUM", "byte_sum.asm", "byte_sum.asm"),
    ("screen-copy", "screen_copy.c", "TASK_SCREEN", "screen.asm", "screen.asm"),
    ("serial-out", "serial_out.c", "TASK_SERIAL", "serial.asm", "serial.asm"),
    ("lib-strlen", "lib_strlen.c", "TASK_STRLEN", "strlen_speed.asm", "strlen_size.asm"),
    ("isort", "isort.c", "TASK_ISORT", "isort.asm", "isort.asm"),
    ("huffman", "huffman.c", "TASK_HUFFMAN", "huffman.asm", "huffman.asm"),
    ("rle", "rle.c", "TASK_RLE", "rle.asm", "rle.asm"),
    ("switch-op", "switch_op.c", "TASK_SWITCH", "switch.asm", "switch.asm"),
    ("indirect", "indirect.c", "TASK_INDIRECT", "indirect.asm", "indirect.asm"),
    ("word-div", "word_div.c", "TASK_WORDDIV", "word_div.asm", "word_div.asm"),
    ("const-div", "const_div.c", "TASK_CONSTDIV", "const_div.asm", "const_div.asm"),
    ("hist-rmw", "hist_rmw.c", "TASK_HIST", "hist.asm", "hist.asm"),
    ("stride-store", "stride_store.c", "TASK_STRIDE", "stride.asm", "stride.asm"),
    ("lib-memcpy", "lib_memcpy.c", "TASK_MEMCPY", "memcpy.asm", "memcpy.asm"),
)
FLOAT_TASKS = (
    ("fadd", "fadd.c", "TASK_FADD", "fadd.asm", "fadd.asm"),
    ("fdiv", "fdiv.c", "TASK_FDIV", "fdiv.asm", "fdiv.asm"),
)
TASKS = BASE_TASKS + FLOAT_TASKS
BASE_NAMES = {item[0] for item in BASE_TASKS}
FLOAT_NAMES = {item[0] for item in FLOAT_TASKS}
TASK_DEFS = (
    "TASK_BYTE_SUM",
    "TASK_SCREEN",
    "TASK_SERIAL",
    "TASK_STRLEN",
    "TASK_ISORT",
    "TASK_HUFFMAN",
    "TASK_RLE",
    "TASK_FADD",
    "TASK_FDIV",
    "TASK_SWITCH",
    "TASK_INDIRECT",
    "TASK_WORDDIV",
    "TASK_CONSTDIV",
    "TASK_HIST",
    "TASK_STRIDE",
    "TASK_MEMCPY",
)
# Effective per-byte cost of the SPEED reference, in the ticks model,
# for the 5 percent entry note. ticks - LOOP_COST * n at n=247 must sit
# in [0, 0.05 * ticks). Costs are the measured (ticks(247)-ticks(225))/22
# slope, rounded down onto an integer that still leaves a positive
# remainder under 5 percent. Byte-sum is the single-byte inc hl loop:
# z80 add/inc hl/djnz = 26, 8080 and 8085 add/inc hl/dec b/jp nz = 27.
LOOP_COST = {
    ("byte-sum", "z80"): 26.0,
    ("byte-sum", "8080"): 27.0,
    ("byte-sum", "8085"): 27.0,
    # isort speed marginal between n=225 and n=247. z80 6639.64,
    # 8080 6702.14, 8085 6581.36 (key table, key/j in BC).
    ("isort", "z80"): 6639.0,
    ("isort", "8080"): 6702.0,
    ("isort", "8085"): 6581.0,
    # rle inc hl / inc de, 16-bit count, escape compared in place
    # with cp (hl). Slope 103.73 / 105.27 / 101.27 (was 123.27 /
    # 126.27 / 121.55 with the push bc park on the literal path).
    ("rle", "z80"): 103.0,
    ("rle", "8080"): 105.0,
    ("rle", "8085"): 101.0,
    # hist-rmw speed, inc (hl) at base+(byte & 15). Slope 98 / 96 / 97.
    ("hist-rmw", "z80"): 98.0,
    ("hist-rmw", "8080"): 96.0,
    ("hist-rmw", "8085"): 97.0,
    # word-div, sixteen unrolled restoring steps per byte. Slope
    # 628.82 / 600.45 / 583.36 (ticks 247 vs 225, speed reference).
    ("word-div", "z80"): 628.0,
    ("word-div", "8080"): 600.0,
    ("word-div", "8085"): 583.0,
    # sm83 costs are the measured (ticks(247)-ticks(225))/22 slope,
    # rounded down so ticks(247) - cost*247 stays in [0, 0.05*ticks).
    # byte-sum 19.636 -> 19 (remainder 15). isort 7389.636 -> 7389
    # (was 7552.545 before the cold jumps went jr on gbz80).
    # rle 100.364 -> 100. hist-rmw 88 exactly. word-div 529.091 -> 529.
    ("byte-sum", "sm83"): 19.0,
    ("isort", "sm83"): 7389.0,
    ("rle", "sm83"): 100.0,
    ("hist-rmw", "sm83"): 88.0,
    ("word-div", "sm83"): 529.0,
}
# Compute tasks whose speed reference must keep entry/exit under 5 percent
# of the published ticks, measured as ticks(247) - LOOP_COST * 247.
# huffman is not here: its per-symbol cost depends on the stream bits,
# so no fixed slope describes it (the marginal slope over n=225..247
# extrapolates to a negative intercept). Its entry is checked directly
# instead: the timed n=0 run in the sweep must also stay under 5 percent.
# fadd and fdiv run 32 library calls, not n byte steps, so the n-based
# remainder does not describe them either.
COMPUTE_TASKS = ("byte-sum", "isort", "rle", "hist-rmw", "word-div")
# 16-node tree in the Coleco node format. None keeps the LCG byte (a symbol).
HUFF_TREE = (
    (1, 2),
    (3, 4),
    (5, 6),
    (7, 8),
    (12, 13),
    (14, 15),
    (9, 10),
    (11, 12),
    (None, 12),
    (None, 13),
    (None, 14),
    (None, 15),
    (None, None),
    (None, None),
    (12, None),
    (13, None),
)
HUFF_ROOT, HUFF_LS, HUFF_BS, HUFF_RS = 0, 8, 12, 14
RLE_ESCAPE = 0x5A

COMMANDS: list[str] = []
FAILURES: list[str] = []


def log_cmd(argv: list[str]) -> None:
    COMMANDS.append(shlex.join(argv))


def run(argv: list[str], cwd: Path | None = None, env: dict | None = None) -> subprocess.CompletedProcess[str]:
    log_cmd(argv)
    merged = os.environ.copy()
    if env:
        merged.update(env)
    return subprocess.run(
        argv, cwd=cwd, env=merged, text=True, capture_output=True
    )


def fail(msg: str) -> None:
    FAILURES.append(msg)
    print(f"FAIL: {msg.splitlines()[0][:500]}", flush=True)


def parse_toml(text: str) -> dict:
    data: dict = {}
    section = None
    for raw in text.splitlines():
        line = raw.split("#", 1)[0].strip()
        if not line:
            continue
        if line.startswith("["):
            section = line.strip("[]").strip().strip('"')
            data[section] = {}
            continue
        if section is None or "=" not in line:
            continue
        key, value = line.split("=", 1)
        data[section][key.strip()] = parse_value(value.strip())
    return data


def parse_value(value: str):
    if value.startswith("["):
        return re.findall(r'"([^"]*)"', value)
    if value.startswith('"') and value.endswith('"'):
        return value[1:-1]
    if value == "true":
        return True
    if value == "false":
        return False
    return value


def step_lcg(state: int) -> int:
    return ((state * 33) + 1) & 0xFFFF


def fold_bytes(data: list[int]) -> int:
    total = 0
    for value in data:
        total = (total + value) & 0xFFFF
        total = ((total << 1) | (total >> 15)) & 0xFFFF
    return total


def f32_bits(data: list[int]) -> int:
    return data[0] | (data[1] << 8) | (data[2] << 16) | (data[3] << 24)


def f32_bytes(bits: int) -> list[int]:
    return [bits & 0xFF, (bits >> 8) & 0xFF, (bits >> 16) & 0xFF, (bits >> 24) & 0xFF]


def f32_decode(bits: int) -> tuple[int, int, int]:
    return (bits >> 31) & 1, (bits >> 23) & 0xFF, bits & 0x7FFFFF


def f32_pack(sign: int, exp: int, man: int) -> int:
    return ((sign & 1) << 31) | ((exp & 0xFF) << 23) | (man & 0x7FFFFF)


def encode_f32(buf: list[int]) -> list[int]:
    """Positive binary32, exponent 127. Mantissa bytes stay the LCG fill."""
    out = buf[:]
    for index in range(64):
        offset = index * 4
        out[offset + 2] = (out[offset + 2] & 0x7F) | 0x80
        out[offset + 3] = 0x3F
    return out


def f32_add(left: int, right: int) -> int:
    """math32 jam-sticky add. Checked against the z80, 8080 and 8085 products."""
    sign_l, exp_l, man_l = f32_decode(left)
    sign_r, exp_r, man_r = f32_decode(right)
    if exp_l == 0:
        return right if exp_r else f32_pack(sign_l, 0, 0)
    if exp_r == 0:
        return left
    if exp_l == 255 or exp_r == 255:
        return 0x7FC00000
    man_l |= 0x800000
    man_r |= 0x800000
    if exp_l < exp_r:
        sign_l, exp_l, man_l, sign_r, exp_r, man_r = (
            sign_r, exp_r, man_r, sign_l, exp_l, man_l,
        )
    shift = exp_l - exp_r
    lost = 0
    if shift >= 24:
        lost = 1 if man_r else 0
        man_r = 0
    elif shift:
        lost = 1 if (man_r & ((1 << shift) - 1)) else 0
        man_r >>= shift
    if lost:
        man_r |= 1
    if sign_l == sign_r:
        total = man_l + man_r
        sign = sign_l
    elif man_l >= man_r:
        total = man_l - man_r
        sign = sign_l
    else:
        total = man_r - man_l
        sign = sign_r
    if total == 0:
        return f32_pack(0, 0, 0)
    if total & 0x1000000:
        lost_bit = total & 1
        total >>= 1
        exp_l += 1
        if lost_bit:
            total |= 1
    else:
        while total and not (total & 0x800000):
            total <<= 1
            exp_l -= 1
            if exp_l <= 0:
                return f32_pack(sign, 0, 0)
    if exp_l >= 255:
        return f32_pack(sign, 255, 0)
    if exp_l <= 0:
        return f32_pack(sign, 0, 0)
    return f32_pack(sign, exp_l, total & 0x7FFFFF)


def f32_div(left: int, right: int) -> int:
    """binary32 division, round ties to even. Matches math32 on the encoded page."""
    sign_l, exp_l, man_l = f32_decode(left)
    sign_r, exp_r, man_r = f32_decode(right)
    sign = sign_l ^ sign_r
    if exp_r == 0:
        return f32_pack(sign, 255, 0)
    if exp_l == 0:
        return f32_pack(sign, 0, 0)
    if exp_l == 255 or exp_r == 255:
        return 0x7FC00000
    man_l |= 0x800000
    man_r |= 0x800000
    exp = exp_l - exp_r + 127
    numer = man_l << 32
    quot = numer // man_r
    rem = numer % man_r
    while quot and not (quot & (1 << 32)):
        quot <<= 1
        rem <<= 1
        if rem >= man_r:
            quot |= 1
            rem -= man_r
        exp -= 1
    while quot & (1 << 33):
        rem = (rem >> 1) | ((quot & 1) << 60)
        quot >>= 1
        exp += 1
    guard_shift = 8
    mant = (quot >> (guard_shift + 1)) & 0x7FFFFF
    guard = (quot >> guard_shift) & 1
    sticky = 1 if (quot & ((1 << guard_shift) - 1)) or rem else 0
    if guard and (sticky or (mant & 1)):
        mant += 1
        if mant == 0x800000:
            mant = 0
            exp += 1
    if exp >= 255:
        return f32_pack(sign, 255, 0)
    if exp <= 0:
        return f32_pack(sign, 0, 0)
    return f32_pack(sign, exp, mant)


def float_output(buf: list[int], op) -> list[int]:
    out: list[int] = []
    for index in range(32):
        left = f32_bits(buf[index * 4 : index * 4 + 4])
        right = f32_bits(buf[128 + index * 4 : 132 + index * 4])
        out.extend(f32_bytes(op(left, right)))
    return out


def patch_huffman(buf: list[int]) -> None:
    for index, (left, right) in enumerate(HUFF_TREE):
        if left is not None:
            buf[index * 2] = left
        if right is not None:
            buf[index * 2 + 1] = right
    buf[32] = HUFF_ROOT
    buf[33] = HUFF_LS
    buf[34] = HUFF_BS
    buf[35] = HUFF_RS


def huffman_structural() -> set[int]:
    slots = {32, 33, 34, 35}
    for index, (left, right) in enumerate(HUFF_TREE):
        if left is not None:
            slots.add(index * 2)
        if right is not None:
            slots.add(index * 2 + 1)
    return slots


def decode_huffman(buf: list[int], n: int, limit: int | None = None) -> tuple[list[int], int]:
    """cvu_get_huffman_iterative, n times. Returns symbols and the stream end."""
    bit = 8
    buffer = 0
    ip = 36
    out = []
    for _ in range(n):
        current = buf[32]
        steps = 0
        while True:
            steps += 1
            if steps > 64:
                raise SystemExit("huffman walk did not terminate")
            buffer = (buffer >> 1) & 0xFF
            if bit == 8:
                if ip >= (len(buf) if limit is None else limit):
                    raise SystemExit("huffman stream left the page")
                buffer = buf[ip]
                ip += 1
                bit = 0
            bit += 1
            if (buffer & 0x01) == 0:
                if current >= buf[33] and current < buf[35]:
                    out.append(buf[current * 2])
                    break
                current = buf[current * 2]
            else:
                if current >= buf[34]:
                    out.append(buf[current * 2 + 1])
                    break
                current = buf[current * 2 + 1]
    return out, ip


def encode_rle(lcg: list[int], n: int, limit: int = 256) -> tuple[list[int], int]:
    """Harness RLE stream. Returns the source page and how many LCG bytes were used."""
    out = lcg[:]
    scratch = lcg[:]
    out[0] = RLE_ESCAPE
    ip = 1
    sp = 0
    produced = 0
    while produced < n:
        value = scratch[sp]
        sp += 1
        if value == RLE_ESCAPE:
            value ^= 1
        if (produced & 15) == 0 and produced + 4 <= n:
            if ip + 3 > limit:
                raise SystemExit("rle stream left the page")
            out[ip] = RLE_ESCAPE
            out[ip + 1] = 4
            out[ip + 2] = value
            ip += 3
            produced += 4
        else:
            if ip >= limit:
                raise SystemExit("rle stream left the page")
            out[ip] = value
            ip += 1
            produced += 1
    return out, sp


def decode_rle(buf: list[int], n: int, limit: int | None = None) -> list[int]:
    escape = buf[0]
    ip = 1
    left = 0
    buffer = 0
    out = []
    for _ in range(n):
        if left:
            left = (left - 1) & 0xFF
            out.append(buffer)
            continue
        if ip >= (len(buf) if limit is None else limit):
            raise SystemExit("rle read left the page")
        nxt = buf[ip]
        ip += 1
        if nxt != escape:
            out.append(nxt)
            continue
        if ip + 1 >= (len(buf) if limit is None else limit):
            raise SystemExit("rle run left the page")
        left = buf[ip]
        buffer = buf[ip + 1]
        ip += 2
        left = (left - 1) & 0xFF
        out.append(buffer)
    return out


def coleco_get(stored: int) -> int:
    if stored > 223:
        return stored - 256
    return stored


def coleco_set(y: int) -> int:
    if y > 207:
        y = 207
    if y < -32:
        y = -32
    if y < 0:
        y += 256
    return y & 0xFF


def isort_output(buf: list[int], n: int) -> list[int]:
    sprites = [buf[i * 4] for i in range(20)]
    order = list(range(20))
    for i in range(n):
        idx = i % 20
        y = coleco_get(sprites[idx])
        if i % 8 == 0:
            y += 30
        y += 1
        sprites[idx] = coleco_set(y)
        for slot in range(1, 20):
            j = slot
            temp = order[j]
            key = coleco_get(sprites[temp])
            while j and key < coleco_get(sprites[order[j - 1]]):
                order[j] = order[j - 1]
                j -= 1
            order[j] = temp
    return order + sprites


def prepare_host(seed: int, task: str, n_override: int | None = None, fill: int = 256) -> tuple[int, list[int]]:
    n = 224 + (seed & 0x1F) if n_override is None else n_override
    state = seed & 0xFFFF
    buf = [0] * fill
    for i in range(fill):
        state = step_lcg(state)
        buf[i] = state & 0xFF
    if task == "lib-strlen":
        for i in range(n - 1):
            if buf[i] == 0:
                buf[i] = 1
        buf[n - 1] = 0
    elif task == "huffman":
        patch_huffman(buf)
    elif task == "rle":
        buf, _used = encode_rle(buf, n, limit=fill)
    elif task in FLOAT_NAMES:
        buf = encode_f32(buf)
    return n, buf


def apply_op(acc: int, op: int) -> int:
    sel = op & 7
    if sel == 0:
        return (acc + 1) & 0xFF
    if sel == 1:
        return (acc + op) & 0xFF
    if sel == 2:
        return acc ^ 0x5A
    if sel == 3:
        return (acc << 1) & 0xFF
    if sel == 4:
        return (acc - 7) & 0xFF
    if sel == 5:
        return acc | 0x01
    if sel == 6:
        return acc & 0xF0
    return (acc + 3) & 0xFF


def op_acc(buf: list[int], n: int) -> int:
    acc = 0
    for i in range(n):
        acc = apply_op(acc, buf[i])
    return acc


def expect_result(task: str, n: int, buf: list[int]) -> int:
    if task == "byte-sum":
        total = 0
        for i in range(n):
            total = (total + buf[i]) & 0xFF
        return total
    if task in ("screen-copy", "huffman", "rle", "isort"):
        if task == "huffman":
            data, _ip = decode_huffman(buf, n)
        elif task == "rle":
            data = decode_rle(buf, n)
        elif task == "isort":
            data = isort_output(buf, n)
        else:
            data = buf[:n]
        return fold_bytes(data)
    if task == "serial-out":
        return n
    if task == "lib-strlen":
        return n - 1
    if task == "fadd":
        return fold_bytes(float_output(buf, f32_add))
    if task == "fdiv":
        return fold_bytes(float_output(buf, f32_div))
    if task in ("switch-op", "indirect"):
        # The harness stores the accumulator byte, not a rotated fold.
        return op_acc(buf, n)
    if task == "hist-rmw":
        bins = [(~buf[i]) & 0xFF for i in range(16)]
        for i in range(n):
            slot = buf[i] & 15
            bins[slot] = (bins[slot] + 1) & 0xFF
        return fold_bytes(bins)
    if task == "const-div":
        out = []
        for i in range(n >> 1):
            word = buf[2 * i] | (buf[2 * i + 1] << 8)
            quot = word // 10
            out.append(quot & 0xFF)
            out.append((quot >> 8) & 0xFF)
        return fold_bytes(out)
    if task == "word-div":
        acc = 1
        for i in range(n):
            byte = buf[i]
            acc = (acc + byte) & 0xFFFF
            acc //= (byte & 15) + 1
        return fold_bytes([acc & 0xFF, (acc >> 8) & 0xFF])
    if task == "stride-store":
        dest = [(~buf[i]) & 0xFF for i in range(n)]
        if n:
            stride = (buf[0] & 7) + 1
            k = 0
            while k < n:
                dest[k] = 0
                k += stride
        return fold_bytes(dest)
    if task == "lib-memcpy":
        return fold_bytes(buf[:n])
    raise SystemExit(f"unknown task {task}")


def oracle_fault(reference: int, measured: int) -> bool:
    """True when a correct result is strictly better than the reference.

    Faster ticks, or fewer kernel bytes, are the direct case. A half-up
    score above 100 is the same fault when the division rounds up.
    """
    if measured < reference:
        return True
    return percent(reference, measured) > 100.0


def self_test() -> None:
    checks = (
        (percent(10, 10), 100.0, "tie"),
        (percent(1, 3), 33.3, "one third"),
        (percent(2, 3), 66.7, "two thirds"),
    )
    for got, want, name in checks:
        if got != want:
            raise SystemExit(f"self-test percent {name}: {got} != {want}")
    if not oracle_fault(100, 99):
        raise SystemExit("self-test: a faster result was not an oracle fault")
    if oracle_fault(100, 100) or oracle_fault(100, 101):
        raise SystemExit("self-test: a tie or a slower result was an oracle fault")
    if percent(1000, 1000) > 100.0 or percent(1000, 1001) > 100.0:
        raise SystemExit("self-test: percent rounded a non-faster result above 100")
    passed = eightycc_note([
        {"compiler": "80cc", "cpu": "z80", "preset": "speed", "task": "switch-op", "checksum": "pass", "score": 40.0},
        {"compiler": "80cc", "cpu": "z80", "preset": "speed", "task": "word-div", "checksum": "pass", "score": 50.0},
    ], "Version: 27863-954628436c-20261218")
    if "954628436c" not in passed or "pass" not in passed or "zeroes its slice index" in passed:
        raise SystemExit("self-test: passing 80cc note")
    if "ir_free_cloned_func" not in passed or "serial-out" not in passed:
        raise SystemExit("self-test: 80cc note omitted the serial-out repair")
    failed = eightycc_note([
        {"compiler": "80cc", "cpu": "8080", "preset": "minsize", "task": "word-div", "checksum": "fail", "score": 0.0},
    ], "Version: 27863-954628436c-20261218")
    if "zeroes its slice index" not in failed or "8080 minsize word-div" not in failed:
        raise SystemExit("self-test: failing 80cc note")
    task_self_test()


def task_self_test() -> None:
    structural = huffman_structural()
    for seed in SEEDS:
        n, raw = prepare_host(seed, "byte-sum")
        patched = raw[:]
        patch_huffman(patched)
        symbols, ip = decode_huffman(patched, n)
        if len(symbols) != n or ip > 256:
            raise SystemExit(f"self-test huffman seed {seed:#x} length")
        base = fold_bytes(symbols)
        for index in range(36, ip):
            if index in structural:
                continue
            trial = patched[:]
            trial[index] ^= 0xFF
            if fold_bytes(decode_huffman(trial, n)[0]) == base:
                raise SystemExit(f"self-test huffman byte {index} is dead")
        for index, (left, right) in enumerate(HUFF_TREE):
            for sel, child in ((0, left), (1, right)):
                if child is not None:
                    continue
                slot = index * 2 + sel
                trial = patched[:]
                trial[slot] ^= 0xFF
                if fold_bytes(decode_huffman(trial, n)[0]) == base:
                    raise SystemExit(f"self-test huffman symbol {slot} is dead")
        encoded, used = encode_rle(raw, n)
        decoded = decode_rle(encoded, n)
        if len(decoded) != n:
            raise SystemExit(f"self-test rle seed {seed:#x} length")
        if not any(encoded[i] == RLE_ESCAPE and encoded[i + 1] == 4 for i in range(1, 200)):
            raise SystemExit("self-test rle never took the run path")
        if not any(encoded[i] != RLE_ESCAPE for i in range(1, used)):
            raise SystemExit("self-test rle never took the literal path")
        rbase = fold_bytes(decoded)
        for index in range(used):
            trial = raw[:]
            trial[index] ^= 0xFF
            again, _used = encode_rle(trial, n)
            if fold_bytes(decode_rle(again, n)) == rbase:
                raise SystemExit(f"self-test rle lcg byte {index} is dead")
        order = isort_output(raw, n)
        perm = order[:20]
        if sorted(perm) != list(range(20)):
            raise SystemExit("self-test isort list is not a permutation")
        ys = order[20:]
        keys = [coleco_get(ys[i]) for i in perm]
        if keys != sorted(keys):
            raise SystemExit("self-test isort is not ordered by Coleco Y")
        flipped = raw[:]
        for i in range(20):
            flipped[i * 4] ^= 0xFF
        if fold_bytes(isort_output(flipped, n)) == fold_bytes(order):
            raise SystemExit("self-test isort ignored the Y bytes")
        for task, op in (("fadd", f32_add), ("fdiv", f32_div)):
            _n, page = prepare_host(seed, task)
            out = float_output(page, op)
            if len(out) != 128:
                raise SystemExit(f"self-test {task} width")
            base = fold_bytes(out)
            for index in range(256):
                trial = page[:]
                trial[index] ^= 0xFF
                if fold_bytes(float_output(trial, op)) == base:
                    raise SystemExit(f"self-test {task} byte {index} is dead")
            for index in range(32):
                divisor = f32_bits(page[128 + index * 4 : 132 + index * 4])
                if ((divisor >> 23) & 0xFF) == 0:
                    raise SystemExit(f"self-test {task} divisor {index} is zero")
        shaped = (
            "switch-op",
            "indirect",
            "word-div",
            "const-div",
            "hist-rmw",
            "stride-store",
            "lib-memcpy",
        )
        for task in shaped:
            n, page = prepare_host(seed, task)
            base = expect_result(task, n, page)
            other_n, other = prepare_host(0xACE1 if seed == PUBLISHED_SEED else PUBLISHED_SEED, task)
            if expect_result(task, other_n, other) == base:
                raise SystemExit(f"self-test {task} seeds match")
            live = False
            for index in (0, 1, n // 2, n - 1):
                trial = page[:]
                trial[index] ^= 0xFF
                if expect_result(task, n, trial) != base:
                    live = True
                    break
            if not live:
                raise SystemExit(f"self-test {task} ignored the probed bytes")
    if has_math32("no-such-cpu"):
        raise SystemExit("self-test: an unknown CPU looked like it had math32")


def percent(reference: int, measured: int) -> float:
    # Half-up to one decimal: floor(1000*ref/measured + 0.5) / 10.
    # Written as (2000*ref + measured) // (2*measured) so an odd
    # measured value does not truncate the half step.
    tenths = (2000 * reference + measured) // (2 * measured)
    return tenths / 10.0


def fmt_num(value: float) -> str:
    return f"{value:.1f}"


def z88dk_root() -> Path | None:
    zcc = shutil.which("zcc")
    if not zcc:
        return None
    return Path(zcc).resolve().parents[1]


def asm_cpu(cpu: str) -> str:
    """Roster name sm83 is the gbz80 tool CPU. +sm83 and -msm83 do not exist."""
    return "gbz80" if cpu == "sm83" else cpu


def math_cpu(cpu: str) -> str:
    """math32 ships as math32_gbz80, not math32_sm83."""
    return "gbz80" if cpu == "sm83" else cpu


def cpus_for(abi: str) -> tuple[str, ...]:
    if abi == "smallc":
        return CPUS
    # zsdcc's +gb path is z88dk-zsdcc -msm83. sdcccall(1) is not built
    # on sm83: upstream sdcc rejects -msm83, and llvm-z80's sm83
    # backend uses a different calling convention (BC=src, DE=dst),
    # so no sdcccall(1) reference exists for it there.
    if abi == "zsdcc":
        return ("z80", "sm83")
    return ("z80",)


def math32_lib(cpu: str) -> Path | None:
    root = z88dk_root()
    if root is None:
        return None
    product = math_cpu(cpu)
    name = "math32" if product == "z80" else f"math32_{product}"
    return root / "lib" / "clibs" / f"{name}.lib"


def has_math32(cpu: str) -> bool:
    """True when this z88dk ships a math32 product for this CPU.

    The product list in libsrc is the proposal's source; an installed
    tree may ship the built library without libsrc, so the linkable
    product itself also counts. Either way the float tasks link it.
    """
    root = z88dk_root()
    if root is None:
        return False
    listed = root / "libsrc" / "math" / "float" / "math32" / f"newlibfiles_{math_cpu(cpu)}.lst"
    if listed.is_file():
        return True
    lib = math32_lib(cpu)
    return lib is not None and lib.is_file()


def math32_link_args(cpu: str) -> list[str]:
    root = z88dk_root()
    if root is None:
        raise RuntimeError("zcc is not on PATH, so math32 cannot be linked")
    product = math_cpu(cpu)
    name = "math32" if product == "z80" else f"math32_{product}"
    lib = root / "lib" / "clibs" / f"{name}.lib"
    if not lib.is_file():
        raise RuntimeError(f"math32 product exists but {lib} does not")
    return [f"-L{lib.parent}", f"-l{name}"]


def find_sdcc() -> str | None:
    env = os.environ.get("OPTSHAPE_SDCC")
    if env and Path(env).is_file():
        return env
    found = shutil.which("sdcc")
    if found:
        return found
    stash = Path.home() / "src/sdcc/bin/sdcc"
    if stash.is_file():
        return str(stash)
    return None


def find_llvm() -> str | None:
    """llvm-z80 clang, not the host's system clang.

    OPTSHAPE_LLVM or LLVM_Z80_BIN is the clang binary or the bin
    directory of the LLVM-Z80 release. A clang on PATH counts only
    when it identifies itself as llvm-z80.
    """
    env = os.environ.get("OPTSHAPE_LLVM") or os.environ.get("LLVM_Z80_BIN")
    if env:
        cand = Path(env)
        if cand.is_dir():
            cand = cand / "clang"
        if cand.is_file():
            return str(cand)
    found = shutil.which("clang")
    if not found:
        return None
    proc = subprocess.run([found, "--version"], text=True, capture_output=True)
    text = (proc.stdout or "") + (proc.stderr or "")
    if "llvm-z80" in text:
        return found
    return None


def find_uc80() -> str | None:
    env = os.environ.get("OPTSHAPE_UC80")
    if env and Path(env).is_file():
        return env
    return shutil.which("uc80")


def compiler_available() -> dict[str, str | None]:
    """Name -> executable or toolchain tag. None means absent."""
    out: dict[str, str | None] = {}
    zcc = shutil.which("zcc")
    for name in ("sccz80", "80cc", "zsdcc"):
        out[name] = zcc
    out["sdcc"] = find_sdcc()
    out["llvm-z80"] = find_llvm()
    out["uc80"] = find_uc80()
    for name in ("ez80-clang", "fcc", "hitech", "dcc", "gb-llvm", "sdcc-4.6.0"):
        out[name] = None
    return out


def abi_of(compiler: str) -> str:
    if compiler in ("sccz80", "80cc"):
        return "smallc"
    if compiler in ("zsdcc", "uc80"):
        return "zsdcc"
    if compiler in ("sdcc", "llvm-z80"):
        return "sdcc1"
    raise SystemExit(compiler)


# sm83 rows in compilers.toml are copied from the sister suite. Only
# these three are invoked: zcc +gb -compiler=sccz80|80cc, and zcc +gb
# -compiler=sdcc which is zsdcc -msm83. sdcc, llvm-z80 and gb-llvm have
# sm83 rows that this runner does not use. Upstream sdcc rejects
# -msm83. llvm-z80's clang accepts --target=sm83 but emits a non-
# sdcccall(1) convention (BC=src, DE=dst), so its cells would need a
# reference ABI of their own. gb-llvm is not a measured compiler.
SM83_MEASURED = ("sccz80", "80cc", "zsdcc")


def flags_for(table: dict, compiler: str, cpu: str, preset: str) -> list[str] | None:
    if cpu == "sm83":
        if compiler not in SM83_MEASURED:
            return None
        key = f"sm83.{preset}"
    else:
        if compiler in ("zsdcc", "sdcc", "sdcc-4.6.0", "llvm-z80", "uc80") and cpu != "z80":
            return None
        key = f"z80.{preset}"
    if compiler not in table or key not in table[compiler]:
        return None
    flags = list(table[compiler][key])
    if compiler == "80cc" and cpu in ("8080", "8085", "sm83"):
        flags = [flag for flag in flags if flag != "-fframe-pointer"]
    return flags


def defines_for(abi: str, task_def: str, cpu: str, goal: str = "size", sweep: bool = False) -> dict[str, int]:
    defs = {
        "ABI_SMALLC": 1 if abi == "smallc" else 0,
        "ABI_ZSDCC": 1 if abi == "zsdcc" else 0,
        "ABI_SDCC1": 1 if abi == "sdcc1" else 0,
        "__CPU_Z80": 1 if cpu == "z80" else 0,
        # Speed and size references may be different sequences in one file.
        "OPT_SPEED": 1 if goal == "speed" else 0,
        # Proof image: patched n, 2048-byte buffers at offset 1 mod 256.
        "SWEEP": 1 if sweep else 0,
    }
    for name in TASK_DEFS:
        defs[name] = 1 if name == task_def else 0
    return defs


def parse_map(path: Path) -> dict[str, int]:
    syms = {}
    for line in path.read_text(errors="replace").splitlines():
        match = re.match(r"(\S+)\s+=\s+\$([0-9A-Fa-f]+)", line)
        if match:
            syms[match.group(1)] = int(match.group(2), 16)
    return syms


def load_image(image_bin: Path, syms: dict[str, int]) -> bytearray:
    stem = image_bin.name[:-4] if image_bin.name.endswith(".bin") else image_bin.name
    pieces = []
    end = 0
    for path in sorted(image_bin.parent.glob(stem + "_*.bin")):
        data = path.read_bytes()
        if not data:
            continue
        section = path.name[len(stem) + 1 : -4]
        head = syms.get(f"__{section}_head", 0 if section == "code" else None)
        if head is None:
            fail(f"no map head for section {section} in {path}")
            head = 0
        pieces.append((head, data))
        end = max(end, head + len(data))
    for key, value in syms.items():
        if key.endswith("_tail"):
            end = max(end, value)
    image = bytearray(end)
    for head, data in pieces:
        image[head : head + len(data)] = data
    return image


def convert_sdcc(text: str) -> str:
    """Rewrite sdcc -S into z88dk-z80asm.

    A .globl is PUBLIC when this file defines the label, and EXTERN when
    sdcc only calls it. Local labels are per-function in sdcc (`00102$`
    repeats in every function), so each one is prefixed with the current
    global name. `<(_sym)` / `>(_sym)` become the low and high byte.
    `_DATA` / `.ds` land in bss_compiler, not in the kernel-byte section.
    A call to a helper that sdcc did not .globl (___moduint,
    ___sdcc_enter_ix, ___sdcc_call_hl) is emitted as EXTERN.
    `.dw` and `.db` stay in the code section. A switch jump table is
    those words; dropping them makes `jp (hl)` leave the image, and the
    wrap back through `bench_begin` resets the tick counter so -counter
    never fires.
    """
    raw_lines = [raw.strip() for raw in text.splitlines()]
    defined = set()
    for line in raw_lines:
        match = re.match(r"^([A-Za-z_.][A-Za-z0-9_]*)::?$", line)
        if match:
            defined.add(match.group(1))
    out = [
        "; Converted from sdcc -S into z88dk-z80asm syntax.",
        "    SECTION code_compiler",
    ]
    area = None
    current_fn = "_sdcc"
    for line in raw_lines:
        if not line:
            continue
        if line.startswith(";"):
            if area == "code":
                out.append(";" + line[1:])
            continue
        if line.startswith(".area"):
            if re.search(r"\b_CODE\b", line):
                area = "code"
                out.append("    SECTION code_compiler")
            elif re.search(r"\b_DATA\b", line):
                area = "bss"
                out.append("    SECTION bss_compiler")
            else:
                area = None
            continue
        if line.startswith(".globl"):
            name = line.split()[1]
            kind = "PUBLIC" if name in defined else "EXTERN"
            out.append(f"    {kind} {name}")
            continue
        if line.startswith(".ds"):
            if area == "bss":
                out.append("    defs " + line.split()[1])
            continue
        data = re.match(r"^\.(dw|db)\b(.*)$", line)
        if data:
            if area == "code":
                kind = "defw" if data.group(1) == "dw" else "defb"
                payload = data.group(2).strip()
                payload = re.sub(
                    r"(\d+)\$",
                    lambda m, fn=current_fn: f"{fn}_L{m.group(1)}",
                    payload,
                )
                payload = payload.replace("#", "")
                out.append(f"    {kind} {payload}")
            continue
        if line.startswith("."):
            continue
        assign = re.match(r"^([A-Za-z_.][A-Za-z0-9_]*)\s*=\s*(.+)$", line)
        if assign and not line.endswith(":"):
            # SFR equates sit above any .area. A defc keeps out (_SERIAL), a
            # from becoming an undefined symbol.
            out.append(f"    defc {assign.group(1)} = {assign.group(2)}")
            continue
        glob = re.match(r"^([A-Za-z_.][A-Za-z0-9_]*)::?$", line)
        if glob:
            current_fn = glob.group(1)
        if area not in ("code", "bss"):
            continue
        if area == "bss" and not line.endswith(":"):
            continue
        line = re.sub(
            r"(\d+)\$",
            lambda m, fn=current_fn: f"{fn}_L{m.group(1)}",
            line,
        )
        line = re.sub(r"^([A-Za-z_.][A-Za-z0-9_]*)::$", r"\1:", line)
        line = re.sub(
            r"(-?)(\d+)\s+\((ix|iy)\)",
            lambda m: (
                f"({m.group(3)}-{m.group(2)})"
                if m.group(1)
                else f"({m.group(3)}+{m.group(2)})"
            ),
            line,
        )
        # No outer parentheses: z80asm treats (expr) as an indirect
        # operand. `_sym & 255` is the low byte, `_sym / 256` the high.
        line = re.sub(r"#<\(([^)]+)\)", r"\1 & 255", line)
        line = re.sub(r"#>\(([^)]+)\)", r"\1 / 256", line)
        line = line.replace("#", "")
        if line.endswith(":"):
            out.append(line)
        else:
            out.append("    " + line)
    body = "\n".join(out)
    defined_labels = set(re.findall(r"(?m)^([A-Za-z_.][A-Za-z0-9_]*):\s*$", body))
    defined_const = set(re.findall(r"(?m)^\s*defc\s+([A-Za-z_.][A-Za-z0-9_]*)\s*=", body))
    declared = set(re.findall(r"(?m)^\s*(?:PUBLIC|EXTERN)\s+(\S+)\s*$", body))
    referenced = set(re.findall(r"\b(_[A-Za-z0-9_]+)\b", body))
    missing = sorted(referenced - defined_labels - defined_const - declared)
    if missing:
        externs = [f"    EXTERN {name}" for name in missing]
        out = out[:2] + externs + out[2:]
    out.append("")
    return "\n".join(out)


def _asm_line(text: str) -> str:
    """Drop a trailing comment and the whitespace around the instruction."""
    return text.split(";", 1)[0].strip()


def convert_llvm(text: str) -> str:
    """Rewrite llvm-z80 `clang -S` into z88dk-z80asm.

    Code and the rodata jump tables stay in code_compiler, so a table
    counts as kernel bytes. BSS and .comm do not. Dots in labels become
    underscores (`.LBB0_1` and `L_kernel.frame`).
    """
    out = [
        "; Converted from llvm-z80 clang -S into z88dk-z80asm syntax.",
        "    SECTION code_compiler",
    ]
    for raw in text.splitlines():
        line = _asm_line(raw)
        if not line:
            continue
        # `.LBB0_1:` is a label. A directive never ends at the colon.
        dotted = re.match(r"^(\.[A-Za-z0-9_.]+):$", line)
        if dotted:
            out.append(dotted.group(1).replace(".", "_") + ":")
            continue
        if line.startswith("."):
            if line.startswith(".globl"):
                name = line.split()[1].replace(".", "_")
                out.append(f"    PUBLIC {name}")
            elif line.startswith(".comm"):
                match = re.match(r"\.comm\s+([^,\s]+)\s*,\s*(\d+)", line)
                if match:
                    out.append("    SECTION bss_compiler")
                    out.append(f"{match.group(1).replace('.', '_')}:")
                    out.append(f"    defs {match.group(2)}")
            elif line.startswith(".bss"):
                out.append("    SECTION bss_compiler")
            elif line.startswith(".text") or (line.startswith(".section") and "rodata" in line):
                out.append("    SECTION code_compiler")
            elif line.startswith(".zero"):
                out.append(f"    defs {line.split()[1]}")
            elif line.startswith(".short"):
                target = line.split()[1].replace(".", "_")
                out.append(f"    defw {target}")
            continue
        if re.match(r"^[A-Za-z_][A-Za-z0-9_.]*\s*=\s*[A-Za-z_][A-Za-z0-9_.]*$", line):
            left, right = [part.strip().replace(".", "_") for part in line.split("=", 1)]
            out.append(f"    defc {left} = {right}")
            continue
        line = line.replace(".", "_")
        if line.endswith(":"):
            out.append(line)
        else:
            out.append("    " + line)
    # z80asm rejects a call that is not defined or EXTERN in this file.
    # Helpers (__call_iy, ___udivhi3, _memcpy) live in runtime.asm.
    body = "\n".join(out)
    defined_labels = set(re.findall(r"(?m)^([A-Za-z_.][A-Za-z0-9_]*):\s*$", body))
    defined_const = set(re.findall(r"(?m)^\s*defc\s+([A-Za-z_.][A-Za-z0-9_]*)\s*=", body))
    declared = set(re.findall(r"(?m)^\s*(?:PUBLIC|EXTERN)\s+(\S+)\s*$", body))
    referenced = set(re.findall(r"\b(_[A-Za-z0-9_]+)\b", body))
    missing = sorted(referenced - defined_labels - defined_const - declared)
    if missing:
        externs = [f"    EXTERN {name}" for name in missing]
        out = out[:2] + externs + out[2:]
    out.append("")
    return "\n".join(out)


def convert_uc80(text: str) -> str:
    """Rewrite uc80 MACRO-80 into z88dk-z80asm.

    Initialised data (the indirect-call table included) stays in
    code_compiler so those bytes count. COMMON / ??AUTO is bss.
    """
    out = [
        "; Converted from uc80 into z88dk-z80asm syntax.",
        "    SECTION code_compiler",
    ]
    seen: set[str] = set()
    for raw in text.splitlines():
        line = _asm_line(raw)
        if not line:
            continue
        low = line.lower()
        if low in {".z80", "end"} or low.startswith("end "):
            continue
        head = low.split()[0]
        if head == "public":
            out.append("    PUBLIC " + line.split()[1])
            continue
        if head == "extrn":
            name = line.split()[1]
            if name not in seen:
                seen.add(name)
                out.append("    EXTERN " + name)
            continue
        if head == "cseg":
            out.append("    SECTION code_compiler")
            continue
        if head == "dseg":
            # The table is part of the kernel the size score should see.
            out.append("    SECTION code_compiler")
            continue
        if head == "common":
            out.append("    SECTION bss_compiler")
            continue
        line = line.replace("??AUTO", "uc_auto")
        line = re.sub(r"@([A-Za-z0-9_]+)", r"ucat_\1", line)
        # MACRO-80 LOW (sym) / HIGH (sym). Parentheses would make z80asm
        # read the operand as an indirect address.
        line = re.sub(
            r"\bLOW\s*\(\s*([^)]+?)\s*\)",
            lambda m: f"{m.group(1).strip()} & 255",
            line,
            flags=re.I,
        )
        line = re.sub(
            r"\bHIGH\s*\(\s*([^)]+?)\s*\)",
            lambda m: f"{m.group(1).strip()} / 256",
            line,
            flags=re.I,
        )
        low = line.lower()
        if low.startswith("ds ") or low.startswith("ds\t"):
            out.append("    defs " + line.split()[1])
            continue
        if low.startswith("dw ") or low.startswith("db "):
            op = "defw" if low.startswith("dw") else "defb"
            out.append(f"    {op} {line.split(None, 1)[1]}")
            continue
        if line.endswith(":"):
            out.append(line)
        else:
            out.append("    " + line)
    out.append("")
    return "\n".join(out)


def assemble_kernel(asm_path: Path, obj: Path) -> None:
    proc = run(
        ["z88dk-z80asm", "-mz80", "-o" + str(obj), str(asm_path)],
        cwd=asm_path.parent,
    )
    if proc.returncode != 0 or not obj.is_file():
        raise RuntimeError(
            f"asm rejected {asm_path}\n{asm_path.read_text(errors='replace')}\n{proc.stdout}\n{proc.stderr}"
        )


def compile_llvm(clang: str, flags: list[str], src: Path, asm_out: Path) -> None:
    argv = [clang, "--target=z80", "-S", "-ffreestanding", *flags, "-o", str(asm_out), str(src)]
    proc = run(argv, cwd=asm_out.parent)
    if proc.returncode != 0 or not asm_out.is_file():
        raise RuntimeError(f"clang failed {' '.join(argv)}\n{proc.stdout}\n{proc.stderr}")
    dest = asm_out.with_suffix(".z80asm")
    dest.write_text(convert_llvm(asm_out.read_text(errors="replace")))
    assemble_kernel(dest, asm_out.with_suffix(".o"))


def uc80_env(exe: str) -> dict[str, str]:
    """The PyPI install lives next to its script. Point Python at it."""
    root = str(Path(exe).resolve().parent.parent)
    prev = os.environ.get("PYTHONPATH", "")
    return {"PYTHONPATH": root + (os.pathsep + prev if prev else "")}


def compile_uc80(uc80: str, flags: list[str], src: Path, mac_out: Path) -> None:
    # --entry keeps kernel on the stack convention (the same shape as
    # zsdcc) while still letting uc80 pick registers for functions it
    # can see. The runtime and crt0 stay out of this file; runtime.asm
    # supplies the helpers the EXTRNs name.
    argv = [
        uc80,
        "--entry",
        "kernel",
        "--no-embed-startup",
        "--no-embed-runtime",
        *flags,
        "-o",
        str(mac_out),
        str(src),
    ]
    proc = run(argv, cwd=mac_out.parent, env=uc80_env(uc80))
    if proc.returncode != 0 or not mac_out.is_file():
        raise RuntimeError(f"uc80 failed {' '.join(argv)}\n{proc.stdout}\n{proc.stderr}")
    dest = mac_out.with_suffix(".z80asm")
    dest.write_text(convert_uc80(mac_out.read_text(errors="replace")))
    assemble_kernel(dest, mac_out.with_suffix(".o"))


def link_image(name: str, cpu: str, abi: str, task_def: str, units: list[Path], goal: str = "size", math32: bool = False, sweep: bool = False) -> tuple[Path, dict[str, int], bytearray]:
    work = BUILD / name
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True)
    image_bin = work / "image.bin"
    argv = [
        "z88dk-z80asm",
        f"-m{asm_cpu(cpu)}",
        "-b",
        "-m",
        "-s",
        # Objects land next to the sources unless -O is set. Keep src/ clean.
        f"-O{work}",
        f"-o{image_bin}",
        f"-I{REF}",
    ]
    for key, value in defines_for(abi, task_def, cpu, goal, sweep).items():
        argv.append(f"-D{key}={value}")
    if math32:
        argv.extend(math32_link_args(cpu))
    if cpu == "sm83":
        # sub hl,bc in compiler output is a call to __z80asm__sub_hl_bc.
        # ex (sp),hl is open-coded instead: that helper is not in the lib.
        root = z88dk_root()
        if root is not None:
            lib = root / "lib" / "z88dk-z80asm.lib"
            if lib.is_file():
                argv.append(f"-l{lib}")
    argv.extend(str(unit) for unit in units)
    proc = run(argv, cwd=work)
    if proc.returncode != 0:
        raise RuntimeError(
            f"link failed {name}\n{proc.stdout}\n{proc.stderr}"
        )
    map_path = work / "image.map"
    syms = parse_map(map_path)
    image = load_image(image_bin, syms)
    if "_bench_seed" not in syms:
        raise RuntimeError(f"{name} map has no _bench_seed")
    return work, syms, image


def compile_zcc(compiler: str, cpu: str, flags: list[str], src: Path, obj: Path, math32: bool = False) -> None:
    if cpu == "sm83":
        # +gb is the config. There is no classic clib and no -msm83.
        argv = ["zcc", "+gb"]
        if compiler in ("sccz80", "80cc"):
            argv.append(f"-compiler={compiler}")
        elif compiler == "zsdcc":
            argv.append("-compiler=sdcc")
        else:
            raise SystemExit(compiler)
        argv.extend(flags)
    else:
        argv = ["zcc", "+z80"]
        if compiler in ("sccz80", "80cc"):
            argv.extend(["-clib=classic", f"-compiler={compiler}"])
        elif compiler == "zsdcc":
            argv.extend(["-compiler=sdcc"])
        else:
            raise SystemExit(compiler)
        argv.extend([f"-m{cpu}", *flags])
    # compilers.toml is not retuned. Float tasks ask zcc for math32 here.
    if math32:
        argv.append("--math32")
    argv.extend(["-c", "-o", str(obj), str(src)])
    proc = run(argv, cwd=obj.parent)
    if proc.returncode != 0 or not obj.is_file():
        raise RuntimeError(
            f"zcc failed {' '.join(argv)}\n{proc.stdout}\n{proc.stderr}"
        )


def compile_sdcc(sdcc: str, flags: list[str], src: Path, asm_out: Path) -> None:
    argv = [sdcc, "-mz80", "-S", *flags, "-o", str(asm_out), str(src)]
    proc = run(argv, cwd=asm_out.parent)
    if proc.returncode != 0 or not asm_out.is_file():
        raise RuntimeError(
            f"sdcc failed {' '.join(argv)}\n{proc.stdout}\n{proc.stderr}"
        )
    converted = convert_sdcc(asm_out.read_text(errors="replace"))
    dest = asm_out.with_suffix(".z80asm")
    dest.write_text(converted)
    # Assemble just the kernel so a syntax error names this file.
    obj = asm_out.with_suffix(".o")
    proc = run(
        ["z88dk-z80asm", "-mz80", "-o" + str(obj), str(dest)],
        cwd=asm_out.parent,
    )
    if proc.returncode != 0:
        raise RuntimeError(
            f"sdcc asm rejected\n{converted}\n{proc.stdout}\n{proc.stderr}"
        )


def ticks(cpu: str, image: Path, map_path: Path, end: str, ram: Path | None, log_path: Path | None) -> tuple[int | None, str]:
    argv = [
        "z88dk-ticks",
        f"-m{asm_cpu(cpu)}",
        "-x",
        str(map_path),
        "-pc",
        "0",
        "-end",
        end,
        "-counter",
        str(COUNTER),
    ]
    if end == "bench_end":
        argv[6:6] = ["-start", "bench_begin"]
    env = None
    if log_path is not None:
        argv.extend(["-lua", str(ROOT / "scripts" / "io_log.lua")])
        env = {"OPTSHAPE_IO_LOG": str(log_path)}
    if ram is not None:
        argv.extend(["-output", str(ram)])
    argv.append(str(image))
    # A jump off the image can wrap through bench_begin, which zeroes the
    # tick counter, so -counter never fires. Bound the wall clock too.
    log_cmd(argv)
    merged = os.environ.copy()
    if env:
        merged.update(env)
    try:
        proc = subprocess.run(
            argv, env=merged, text=True, capture_output=True, timeout=60
        )
    except subprocess.TimeoutExpired as exc:
        raise RuntimeError(f"ticks timed out after 60s {' '.join(argv)}") from exc
    text = (proc.stdout or "") + (proc.stderr or "")
    if "counter limit" in text:
        return None, "counter"
    nums = re.findall(r"(?m)^\s*(\d+)\s*$", text)
    if not nums:
        return None, text.strip() or f"ticks exit {proc.returncode}"
    return int(nums[-1]), text.strip()


def read_word(ram: Path, addr: int) -> int:
    data = ram.read_bytes()
    return data[addr] | (data[addr + 1] << 8)


def read_log(path: Path) -> list[tuple[int, int]]:
    rows = []
    if not path.is_file():
        return rows
    for line in path.read_text().splitlines():
        if not line.strip():
            continue
        port, value = line.split()
        rows.append((int(port), int(value)))
    return rows


def patch_and_run(cpu: str, work: Path, syms: dict[str, int], image: bytearray, seed: int, task: str, timed: bool, n_override: int | None = None, fill: int = 256) -> dict:
    patched = bytearray(image)
    addr = syms["_bench_seed"]
    patched[addr] = seed & 0xFF
    patched[addr + 1] = (seed >> 8) & 0xFF
    if n_override is not None:
        naddr = syms["_bench_n"]
        patched[naddr] = n_override & 0xFF
        patched[naddr + 1] = (n_override >> 8) & 0xFF
    tag = f"{seed:04x}" if n_override is None else f"{seed:04x}_n{n_override}"
    blob = work / f"seed_{tag}.bin"
    blob.write_bytes(patched)
    ram = work / f"seed_{tag}.ram"
    log_path = work / f"seed_{tag}.log" if task == "serial-out" else None
    if log_path is not None and log_path.exists():
        log_path.unlink()
    ticks_n = None
    ticks_note = ""
    if timed:
        ticks_n, ticks_note = ticks(cpu, blob, work / "image.map", "bench_end", None, None)
    # The check run stops at bench_done, after the checksum has stored.
    _, check_note = ticks(
        cpu, blob, work / "image.map", "bench_done", ram, log_path
    )
    result = None
    if ram.is_file() and ram.stat().st_size >= syms["_bench_result"] + 2:
        result = read_word(ram, syms["_bench_result"])
    n, buf = prepare_host(seed, task, n_override, fill)
    expected = expect_result(task, n, buf)
    log_ok = True
    if task == "serial-out":
        # ticks reports the 16-bit port. Immediate OUT (n), A puts A on
        # the high byte; OUTI / OTIR put the post-decrement B there.
        # The programmed port is the low 8 bits. The value is the byte
        # that was sent, in order.
        got = read_log(log_path) if log_path else []
        log_ok = len(got) == n and all(
            (port & 0xFF) == PORT and value == buf[i]
            for i, (port, value) in enumerate(got)
        )
    ok = result == expected and log_ok and check_note != "counter"
    return {
        "ticks": ticks_n,
        "ticks_note": ticks_note,
        "result": result,
        "expected": expected,
        "ok": ok,
        "log_ok": log_ok,
        "n": n,
        "counter": ticks_note == "counter" or check_note == "counter",
    }


def kernel_bytes(syms: dict[str, int]) -> int:
    return syms.get("__code_compiler_size", 0)


def uc80_version(exe: str) -> str:
    code = (
        "import importlib.metadata as m\n"
        "uc80_ver = m.version(\"uc80\")\n"
        "parts = [f'uc80 {uc80_ver}']\n"
        "for name in ('uc_core', 'upeepz80', 'um80'):\n"
        "    parts.append(f'{name} {m.version(name)}')\n"
        "print(', '.join(parts))\n"
        "print(f'PyPI wheel uc80-{uc80_ver}-py3-none-any.whl')\n"
    )
    proc = run([sys.executable, "-c", code], env=uc80_env(exe))
    text = (proc.stdout or "") + (proc.stderr or "")
    lines = [line.strip() for line in text.splitlines() if line.strip()]
    return " / ".join(lines[:2]) if lines else "uc80 (no version text)"


def tool_text(argv: list[str]) -> str:
    # A missing optional probe must not abort prove. The daily runner
    # reaches sccz80, 80cc and zsdcc only through the zcc shim.
    if not argv or shutil.which(argv[0]) is None:
        return "(not found)"
    proc = subprocess.run(argv, text=True, capture_output=True)
    text = (proc.stdout or "") + (proc.stderr or "")
    lines = [line.strip() for line in text.splitlines() if line.strip()]
    return " / ".join(lines[:2]) if lines else "(no version text)"


def ref_digest() -> str:
    hasher = hashlib.sha256()
    for path in sorted(REF.rglob("*")):
        if path.is_file():
            hasher.update(path.name.encode())
            hasher.update(b"\0")
            hasher.update(path.read_bytes())
    return hasher.hexdigest()


def geometric(scores: list[float]) -> float:
    if any(score <= 0 for score in scores):
        return 0.0
    return math.exp(sum(math.log(score) for score in scores) / len(scores))


def math32_symbol(task_name: str) -> str | None:
    if task_name == "fadd":
        return "m32_fsadd_callee"
    if task_name == "fdiv":
        return "m32_fsdiv_callee"
    return None


def check_float_map(task_name: str, syms: dict[str, int], where: str, require_symbol: bool = False) -> None:
    # The reference must call the shipped callee (the proposal's float
    # check). A compiler build is judged by its checksum instead: a
    # compiler with its own soft-float runtime is a score, not a prove
    # failure. printf must stay out of every float image either way.
    symbol = math32_symbol(task_name)
    if symbol is None:
        return
    if require_symbol and symbol not in syms:
        fail(f"{where} map has no {symbol}")
    if "_printf" in syms or "printf" in syms:
        fail(f"{where} map references printf")


def build_reference(task_name: str, task_def: str, cpu: str, abi: str, asm_name: str, goal: str, sweep: bool = False) -> dict:
    slug = f"ref_{task_name}_{cpu}_{abi}_{Path(asm_name).stem}_{goal}"
    if sweep:
        slug += "_sweep"
    units = [SRC / "harness.asm", SRC / "runtime.asm", REF / asm_name]
    work, syms, image = link_image(
        slug, cpu, abi, task_def, units, goal, math32=task_name in FLOAT_NAMES, sweep=sweep
    )
    check_float_map(task_name, syms, f"reference {task_name} {cpu} {abi} {goal}", require_symbol=True)
    # A sweep image does not derive n. The unpatched word is 0, and a
    # strlen plant of 65535 steps would walk off the buffer. The caller
    # patches every proof length itself.
    runs = {}
    if not sweep:
        for seed in SEEDS:
            runs[seed] = patch_and_run(
                cpu, work, syms, image, seed, task_name, timed=(seed == PUBLISHED_SEED)
            )
    return {
        "work": work,
        "syms": syms,
        "image_bytes": len(image),
        "kernel_bytes": kernel_bytes(syms),
        "runs": runs,
    }


def build_compiler(compiler: str, exe: str | None, cpu: str, flags: list[str], task_name: str, c_name: str, task_def: str, abi: str) -> dict:
    # c_name is part of the slug: the deliberate broken kernel is scored as
    # byte-sum but must not overwrite the real byte-sum build directory.
    slug = f"{compiler}_{cpu}_{task_name}_{Path(c_name).stem}_{'-'.join(flags) or 'noflags'}"
    slug = re.sub(r"[^A-Za-z0-9._-]+", "_", slug)[:120]
    work_src = BUILD / "obj" / slug
    work_src.mkdir(parents=True, exist_ok=True)
    math32 = task_name in FLOAT_NAMES
    if compiler == "sdcc":
        assert exe is not None
        asm = work_src / "kernel.asm"
        compile_sdcc(exe, flags, KERNELS / c_name, asm)
        units = [SRC / "harness.asm", SRC / "runtime.asm", asm.with_suffix(".o")]
    elif compiler == "llvm-z80":
        assert exe is not None
        asm = work_src / "kernel.s"
        compile_llvm(exe, flags, KERNELS / c_name, asm)
        units = [SRC / "harness.asm", SRC / "runtime.asm", asm.with_suffix(".o")]
    elif compiler == "uc80":
        assert exe is not None
        mac = work_src / "kernel.mac"
        compile_uc80(exe, flags, KERNELS / c_name, mac)
        units = [SRC / "harness.asm", SRC / "runtime.asm", mac.with_suffix(".o")]
    else:
        obj = work_src / "kernel.o"
        compile_zcc(compiler, cpu, flags, KERNELS / c_name, obj, math32=math32)
        units = [SRC / "harness.asm", SRC / "runtime.asm", obj]
    work, syms, image = link_image(slug, cpu, abi, task_def, units, math32=math32)
    check_float_map(task_name, syms, f"{compiler} {cpu} {task_name}")
    runs = {}
    for seed in SEEDS:
        runs[seed] = patch_and_run(
            cpu, work, syms, image, seed, task_name, timed=(seed == PUBLISHED_SEED)
        )
    return {
        "kernel_bytes": kernel_bytes(syms),
        "image_bytes": len(image),
        "runs": runs,
    }


def main() -> int:
    if len(sys.argv) != 2 or sys.argv[1] != "prove":
        print("usage: optshape.py prove", file=sys.stderr)
        return 2
    self_test()
    if shutil.which("zcc") is None or shutil.which("z88dk-z80asm") is None or shutil.which("z88dk-ticks") is None:
        print("zcc, z88dk-z80asm and z88dk-ticks must be on PATH", file=sys.stderr)
        return 2
    if BUILD.exists():
        shutil.rmtree(BUILD)
    BUILD.mkdir(parents=True)
    PROOF.mkdir(parents=True, exist_ok=True)

    table = parse_toml((ROOT / "compilers.toml").read_text())
    available = compiler_available()
    sdcc = available["sdcc"]
    llvm = available["llvm-z80"]
    uc80 = available["uc80"]
    # ROOT is misc/optshape. parents[0] is misc, parents[1] is the repo.
    repo = ROOT.parents[1]
    head = subprocess.run(
        ["git", "-C", str(repo), "rev-parse", "HEAD"],
        capture_output=True, text=True,
    )
    git_head = head.stdout.strip() or "unknown"

    versions = {
        "zcc": tool_text(["zcc", "+z80"]),
        "z88dk-z80asm": tool_text(["z88dk-z80asm"]),
        "z88dk-ticks": tool_text(["z88dk-ticks"]),
        "sccz80": tool_text(["z88dk-sccz80"]),
        "80cc": tool_text(["z88dk-80cc"]),
        "zsdcc": tool_text(["z88dk-zsdcc", "--version"]),
        "sdcc": tool_text([sdcc, "--version"]) if sdcc else "not found",
        "llvm-z80": tool_text([llvm, "--version"]) if llvm else "not found",
        "uc80": uc80_version(uc80) if uc80 else "not found",
    }

    # Reference cache: (task, cpu, abi, asm) -> record
    references: dict[tuple, dict] = {}
    ref_rows = []
    for task_name, _c_name, task_def, speed_asm, size_asm in TASKS:
        abis = ("smallc", "zsdcc", "sdcc1")
        for abi in abis:
            cpus = cpus_for(abi)
            for cpu in cpus:
                if task_name in FLOAT_NAMES and not has_math32(cpu):
                    continue
                for goal, asm_name in (("speed", speed_asm), ("size", size_asm)):
                    key = (task_name, cpu, abi, asm_name, goal)
                    if key not in references:
                        print(f"reference {task_name} {cpu} {abi} {asm_name} {goal}", flush=True)
                        try:
                            references[key] = build_reference(task_name, task_def, cpu, abi, asm_name, goal)
                        except RuntimeError as exc:
                            fail(str(exc))
                            references[key] = {}
                            continue
                    rec = references[key]
                    if not rec:
                        continue
                    published = rec["runs"][PUBLISHED_SEED]
                    other = rec["runs"][0xACE1]
                    if not published["ok"] or not other["ok"]:
                        fail(
                            f"reference {task_name} {cpu} {abi} {goal} "
                            f"seed {PUBLISHED_SEED:#x} got {published['result']} "
                            f"expected {published['expected']} ok={published['ok']}; "
                            f"seed 0xACE1 got {other['result']} expected {other['expected']} "
                            f"ok={other['ok']} log={published['log_ok']}/{other['log_ok']}"
                        )
                    ref_rows.append((task_name, cpu, abi, goal, rec, published))
                    if task_name in COMPUTE_TASKS and goal == "speed" and published["ticks"]:
                        cost = LOOP_COST[(task_name, cpu)] * published["n"]
                        remainder = published["ticks"] - cost
                        if remainder < 0 or remainder >= 0.05 * published["ticks"]:
                            fail(
                                f"{task_name} {cpu} {abi} remainder {remainder} "
                                f"of {published['ticks']} is outside the 5 percent rule"
                            )

    size_bytes: dict[tuple, int] = {}
    speed_bytes: dict[tuple, int] = {}
    for task_name, cpu, abi, goal, rec, _published in ref_rows:
        slot = size_bytes if goal == "size" else speed_bytes
        slot[(task_name, cpu, abi)] = rec["kernel_bytes"]
    for key, nbytes in sorted(speed_bytes.items()):
        base = size_bytes.get(key)
        if not base:
            continue
        cap = max(4 * base, base + 64)
        if nbytes > cap:
            fail(
                f"speed budget {key[0]} {key[1]} {key[2]}: "
                f"{nbytes} bytes > {cap} (size reference {base})"
            )

    print("reference sweep", flush=True)
    for task_name, _c_name, task_def, speed_asm, _size_asm in TASKS:
        for abi in ("smallc", "zsdcc", "sdcc1"):
            cpus = cpus_for(abi)
            for cpu in cpus:
                if task_name in FLOAT_NAMES and not has_math32(cpu):
                    continue
                print(f"sweep {task_name} {cpu} {abi}", flush=True)
                try:
                    swept = build_reference(
                        task_name, task_def, cpu, abi, speed_asm, "speed", sweep=True
                    )
                except RuntimeError as exc:
                    fail(str(exc))
                    continue
                # build_reference does not return the image. An unpatched
                # sweep word is n=0; the caller loads the blob and patches
                # each proof length itself.
                image = load_image(swept["work"] / "image.bin", swept["syms"])
                for n_len in SWEEP_NS:
                    run_s = patch_and_run(
                        cpu, swept["work"], swept["syms"], image,
                        SWEEP_SEED, task_name, False, n_len, SWEEP_FILL,
                    )
                    if not run_s["ok"]:
                        fail(
                            f"sweep {task_name} {cpu} {abi} n={n_len} "
                            f"got {run_s['result']} expected {run_s['expected']} "
                            f"log={run_s['log_ok']}"
                        )
                if task_name == "huffman":
                    # Entry check replacing the slope remainder: a timed
                    # n=0 run is pure entry/exit/setup. It must stay
                    # under 5 percent of the published n=247 ticks, and
                    # the n=0 checksum must fold to the empty fold.
                    pub = (references.get((task_name, cpu, abi, speed_asm, "speed")) or {}).get("runs", {}).get(PUBLISHED_SEED, {})
                    entry = patch_and_run(
                        cpu, swept["work"], swept["syms"], image,
                        SWEEP_SEED, task_name, True, 0, SWEEP_FILL,
                    )
                    if not entry["ok"] or entry["ticks"] is None:
                        fail(
                            f"huffman {cpu} {abi} n=0 entry run "
                            f"got {entry['result']} expected {entry['expected']}"
                        )
                    elif pub.get("ticks") and entry["ticks"] >= 0.05 * pub["ticks"]:
                        fail(
                            f"huffman {cpu} {abi} n=0 entry {entry['ticks']} "
                            f"is not under 5 percent of {pub['ticks']}"
                        )

    rows = []
    seen_build: set[tuple] = set()
    for compiler, exe in available.items():
        if compiler == "sdcc-4.6.0":
            rows.append({
                "compiler": compiler,
                "cpu": "-",
                "preset": "-",
                "task": "-",
                "note": "absent: this tree does not pin the SDCC 4.6.0 baseline binary; the stashed sdcc is scored as sdcc",
            })
            continue
        if exe is None:
            reason = "absent: compiler toolchain not installed here"
            if compiler == "gb-llvm":
                reason = "absent: gb-llvm is not installed and is not one of the measured compilers"
            rows.append({
                "compiler": compiler,
                "cpu": "-",
                "preset": "-",
                "task": "-",
                "note": reason,
            })
            continue
        for cpu in CPUS:
            for preset in PRESETS:
                flags = flags_for(table, compiler, cpu, preset)
                if flags is None:
                    if cpu == "sm83" and compiler == "sdcc":
                        note = "absent: this sdcc is z80-only and rejects -msm83"
                    elif cpu == "sm83" and compiler == "llvm-z80":
                        note = "absent: llvm-z80 sm83 uses a non-sdcccall(1) convention; no reference ABI for it"
                    elif cpu == "sm83" and compiler == "uc80":
                        note = "absent: uc80 is not installed and has no sm83 preset"
                    else:
                        note = "absent: compiler does not target this CPU"
                    rows.append({
                        "compiler": compiler,
                        "cpu": cpu,
                        "preset": preset,
                        "task": "-",
                        "note": note,
                    })
                    continue
                goal = GOAL_OF[preset]
                abi = abi_of(compiler)
                for task_name, c_name, task_def, speed_asm, size_asm in TASKS:
                    if task_name in FLOAT_NAMES and not has_math32(cpu):
                        rows.append({
                            "compiler": compiler,
                            "cpu": cpu,
                            "preset": preset,
                            "flags": " ".join(flags),
                            "task": task_name,
                            "note": "no float",
                        })
                        continue
                    asm_name = speed_asm if goal == "speed" else size_asm
                    ref = references.get((task_name, cpu, abi, asm_name, goal)) or {}
                    print(f"{compiler} {cpu} {preset} {task_name}", flush=True)
                    try:
                        built = build_compiler(
                            compiler, exe, cpu, flags, task_name, c_name, task_def, abi
                        )
                    except RuntimeError as exc:
                        fail(f"build {compiler} {cpu} {preset} {task_name}: {exc}")
                        rows.append({
                            "compiler": compiler,
                            "cpu": cpu,
                            "preset": preset,
                            "flags": " ".join(flags),
                            "task": task_name,
                            "note": "build failed",
                        })
                        continue
                    published = built["runs"][PUBLISHED_SEED]
                    other = built["runs"][0xACE1]
                    both_ok = published["ok"] and other["ok"]
                    ref_pub = (ref.get("runs") or {}).get(PUBLISHED_SEED, {})
                    ref_ticks = ref_pub.get("ticks")
                    ref_bytes = ref.get("kernel_bytes")
                    measured = published["ticks"] if goal == "speed" else built["kernel_bytes"]
                    reference_value = ref_ticks if goal == "speed" else ref_bytes
                    score = None
                    note = "pass" if both_ok else "checksum fail"
                    if published.get("counter"):
                        note = "counter"
                    if not both_ok:
                        score = 0.0
                    elif reference_value is None or measured is None:
                        note = "no measurement"
                        score = 0.0
                    elif oracle_fault(reference_value, measured):
                        note = "oracle fault"
                        score = None
                        fail(
                            f"oracle fault {compiler} {cpu} {preset} {task_name}: "
                            f"measured {measured} better than reference {reference_value}"
                        )
                    else:
                        score = percent(reference_value, measured)
                    rows.append({
                        "compiler": compiler,
                        "cpu": cpu,
                        "preset": preset,
                        "flags": " ".join(flags),
                        "abi": abi,
                        "task": task_name,
                        "goal": goal,
                        "checksum": "pass" if both_ok else "fail",
                        "ref_ticks": ref_ticks,
                        "ticks": published["ticks"],
                        "ref_bytes": ref_bytes,
                        "kernel_bytes": built["kernel_bytes"],
                        "image_bytes": built["image_bytes"],
                        "score": score,
                        "note": note,
                        "seed_n": published["n"],
                    })
                    seen_build.add((compiler, cpu, task_name))

    # Deliberately broken kernel. Both seeds must fail, and the score is 0.
    print("broken byte-sum", flush=True)
    broken_notes = []
    try:
        flags = flags_for(table, "sccz80", "z80", "speed") or []
        built = build_compiler(
            "sccz80", None, "z80", flags, "byte-sum", "byte_sum_broken.c",
            "TASK_BYTE_SUM", "smallc",
        )
        # build_compiler names the task byte-sum for the host expect, so
        # the broken kernel is scored as byte-sum.
        for seed in SEEDS:
            run_s = built["runs"][seed]
            if run_s["ok"]:
                fail(f"broken kernel unexpectedly passed seed {seed:#x}")
            broken_notes.append(
                f"seed {seed:#x}: result {run_s['result']} expected {run_s['expected']} "
                f"checksum {'pass' if run_s['ok'] else 'fail'}"
            )
        broken_score = 0.0
    except RuntimeError as exc:
        fail(f"broken build: {exc}")
        broken_score = None

    # Slice indexes for the canonical speed and size presets.
    indexes = []
    grouped: dict[tuple, list] = {}
    for row in rows:
        if row.get("task") in ("-", None) or "score" not in row:
            continue
        if row["preset"] not in ("speed", "size"):
            continue
        grouped.setdefault((row["compiler"], row["cpu"], row["preset"]), []).append(row)
    float_indexes = []
    for key, group in sorted(grouped.items()):
        base = [item for item in group if item["task"] in BASE_NAMES]
        floated = [item for item in group if item["task"] in FLOAT_NAMES]
        if len(base) == len(BASE_TASKS):
            if any(item.get("note") == "oracle fault" for item in base):
                indexes.append((key, None, "oracle fault"))
            elif any(item["score"] is None for item in base):
                indexes.append((key, None, "incomplete"))
            else:
                low = min(base, key=lambda item: item["score"])
                indexes.append((key, geometric([item["score"] for item in base]), f"lowest {low['task']} {fmt_num(low['score'])}"))
        if len(floated) == len(FLOAT_TASKS):
            if any(item.get("note") == "oracle fault" for item in floated):
                float_indexes.append((key, None, "oracle fault"))
            elif any(item["score"] is None for item in floated):
                float_indexes.append((key, None, "incomplete"))
            else:
                low = min(floated, key=lambda item: item["score"])
                float_indexes.append((key, geometric([item["score"] for item in floated]), f"lowest {low['task']} {fmt_num(low['score'])}"))

    scored = [
        row["score"] for row in rows
        if isinstance(row.get("score"), float)
    ]
    if not any(0.0 < score < 100.0 for score in scored):
        fail("no compiler score strictly between 0 and 100")

    write_report(versions, git_head, ref_rows, rows, indexes, float_indexes, broken_notes, broken_score)
    web = run([sys.executable, str(ROOT / "scripts" / "make_web.py")])
    if web.returncode != 0:
        fail(f"make_web failed\n{web.stdout}\n{web.stderr}")
    log_path = BUILD / "commands.txt"
    log_path.write_text("\n".join(COMMANDS) + "\n")
    shutil.copyfile(ROOT / "REPORT.md", PROOF / "REPORT.md")
    shutil.copyfile(log_path, PROOF / "commands.txt")
    absent = sum(1 for row in rows if row.get("task") in ("-", None))
    no_float = sum(1 for row in rows if row.get("note") == "no float")
    measured_cells = len(rows) - absent - no_float
    print(
        f"cells {measured_cells} measured, {absent} absent, "
        f"{no_float} no float, {len(rows)} rows, failures {len(FAILURES)}"
    )
    for item in FAILURES:
        print("FAIL:", item[:500])
    return 1 if FAILURES else 0


def eightycc_note(rows: list, version: str) -> str:
    """Say what this run's 80cc switch-op and word-div cells actually did.

    The compiler line is the fixed 80cc that keeps the live pointer across a
    jump-table dispatch and a loop exit, extends the overlapping-home resolver
    to IX/IY word and half homes, and frees an inline cost clone without
    releasing the PortInfo it shares with the original function.
    """
    cells = [
        row for row in rows
        if row.get("compiler") == "80cc" and row.get("task") in ("switch-op", "word-div") and "checksum" in row
    ]
    version_bit = f" (`{version}`)" if version else ""
    compiler = (
        "The numbers use the fixed compiler from "
        "https://github.com/z88dk/z88dk/pull/3418 "
        "branch fm/80cc-jt-wordpr commit 954628436c"
        f"{version_bit}. That commit sits on the live-pointer fix and the IX/IY "
        "overlapping-home extension. Before those fixes both tasks were 80cc "
        "miscompilations, not harness faults: sccz80 shares the smallc ABI, the "
        "harness and the vendored helpers. In word-div the exit block stored the "
        "accumulator low byte through BC after the loop, where BC held the source "
        "end pointer, so `dst[0]` kept its complement prefill (seed `0x1357` left "
        "199 there, the prefill value) while `dst[1]` got the accumulator high byte. "
        "In switch-op the jump-table arms read the accumulator through HL after HL "
        "had been loaded with the arm address (`dec hl` / `ld a,(hl)`), reading the "
        "byte before the arm instead of the accumulator slot. The same compiler "
        "includes the serial-out repair: measuring an inlined function's optimised "
        "cost cloned the body and freed that clone with `ir_func_free`, which "
        "released a `PortInfo` shared with the original, and the passes that follow "
        "read that port. serial-out (`__sfr`) hit the use-after-free. The clone is "
        "freed with `ir_free_cloned_func`, which leaves the shared port in place."
    )
    if not cells:
        return (
            "This run has no scored 80cc switch-op or word-div cell, so those tasks "
            "do not contribute to an 80cc slice index. " + compiler
        )
    bad = []
    for row in cells:
        score = row.get("score")
        if row.get("checksum") != "pass" or not isinstance(score, float) or score <= 0.0:
            shown = fmt_num(score) if isinstance(score, float) else "none"
            bad.append(
                f"{row.get('cpu')} {row.get('preset')} {row.get('task')} "
                f"checksum {row.get('checksum')} score {shown}"
            )
    if bad:
        return (
            f"80cc switch-op and word-div: {len(cells) - len(bad)} of {len(cells)} cells pass. "
            + "; ".join(bad)
            + ". A checksum fail scores 0, which zeroes its slice index. "
            + compiler
        )
    return (
        f"80cc switch-op and word-div pass on every CPU and preset in this run "
        f"({len(cells)} cells). Both tasks are in the slice index, so those scores "
        f"are counted. " + compiler
    )


def write_report(versions, git_head, ref_rows, rows, indexes, float_indexes, broken_notes, broken_score) -> None:
    n_pub, _ = prepare_host(PUBLISHED_SEED, "byte-sum")
    n_alt, _ = prepare_host(0xACE1, "byte-sum")
    lines = []
    a = lines.append
    a("# optshape example results")
    a("")
    a("This file is the proof run of the standalone example in `misc/optshape`.")
    a("The example implements the proposal in [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417).")
    a(
        "The base slice is "
        + ", ".join(name for name, *_rest in BASE_TASKS)
        + " on z80, 8080, 8085 and sm83. fadd and fdiv are scored beside that index where a math32 product exists. sm83 is the gbz80 tool target (`zcc +gb`, `z80asm -mgbz80`, `ticks -mgbz80`); `+sm83` and `-msm83` are not tool spellings. This is not the full CPU catalogue."
    )
    a("")
    a("## Command")
    a("")
    a("```")
    a("make -C misc/optshape prove")
    a("```")
    a("")
    a("That runs `python3 scripts/optshape.py prove`. The runner calls `zcc`, `z88dk-z80asm` and `z88dk-ticks` from `PATH`. It does not call a z88dk makefile.")
    a("")
    a("A z80 sccz80 byte-sum speed cell is built and timed like this (paths under `build/`):")
    a("")
    a("```")
    a("zcc +z80 -clib=classic -compiler=sccz80 -mz80 -O2 --opt-code-speed -c -o kernel.o src/kernels/byte_sum.c")
    a(
        "z88dk-z80asm -mz80 -b -m -s -Obuild -oimage.bin -I src/ref "
        + " ".join(f"-D{key}={value}" for key, value in defines_for("smallc", "TASK_BYTE_SUM", "z80", "speed").items())
        + " src/harness.asm src/runtime.asm kernel.o"
    )
    a("z88dk-ticks -mz80 -x image.map -pc 0 -start bench_begin -end bench_end -counter 999999999 image.1357.bin")
    a("z88dk-ticks -mz80 -x image.map -pc 0 -end bench_done -counter 999999999 -output seed.ram image.1357.bin")
    a("```")
    a("")
    a("The second seed, `0xACE1`, is the same image with a different patched word and is checked, not published. Serial-out adds `-lua scripts/io_log.lua`. Upstream sdcc is `sdcc -mz80 -S` and the runner rewrites the assembly for `z88dk-z80asm`. llvm-z80 is `clang --target=z80 -S -ffreestanding` plus the same kind of rewrite. uc80 is `uc80 --entry kernel --no-embed-startup --no-embed-runtime` plus the preset flag, rewritten the same way. Float tasks pass `--math32` to `zcc` and link that CPU's `math32` library. llvm-z80's `___addsf3` / `___divsf3` and uc80's `__fadd` / `__fdiv` are adapters onto that same library. Every argv of this run is in `build/commands.txt`.")
    a("")
    a("## Tools")
    a("")
    for name, text in versions.items():
        a(f"- `{name}`: {text}")
    a("")
    a(f"Reference revision: sha256 `{ref_digest()}` of `src/ref`.")
    a(f"Worktree HEAD while this file was generated: `{git_head}`.")
    a("When this report is committed together with those sources, that HEAD is the parent of the adding commit. The digest is the revision the table uses.")
    a(f"Published seed `0x1357` gives n = {n_pub}. Deletion seed `0xACE1` gives n = {n_alt}. Both are in 64..256.")
    a("Score is `100 * reference / measured`, rounded half up to one decimal. A checksum miss or a counter hit scores 0. A correct result better than the reference is an oracle fault and is not published as a score above 100.")
    a("Speed references are also run with `-DSWEEP=1`: 2048-byte buffers at offset 1 mod 256, seed `0x1357`, and n in 1, 2, 7, 64, 255, 256, 257, 512, 1024. A miss is a failure of this run. The short `inc l` size references are not swept. They set the speed budget and are scored on the page-aligned buffers only.")
    a("")
    a("## Reference self-check")
    a("")
    a("The reference program is patched and run on both seeds. Published ticks are seed `0x1357`. Kernel bytes are `__code_compiler_size`.")
    a("")
    a("| Task | CPU | ABI | Goal | Ticks | Kernel bytes | Image bytes | Seeds |")
    a("| --- | --- | --- | --- | --- | --- | --- | --- |")
    for task_name, cpu, abi, goal, rec, published in ref_rows:
        other = rec["runs"][0xACE1]
        seeds = "pass" if published["ok"] and other["ok"] else "FAIL"
        ticks_s = published["ticks"] if published["ticks"] is not None else "-"
        a(
            f"| {task_name} | {cpu} | {abi} | {goal} | {ticks_s} | "
            f"{rec['kernel_bytes']} | {rec['image_bytes']} | {seeds} |"
        )
    a("")
    a("A reference scored against itself is 100.0 whenever the seeds pass, because the measured ticks and the kernel bytes are the reference.")
    a("")
    a("## Compiler cells")
    a("")
    a("Presets come from `compilers.toml` (the z80-bench table). `minsize` and `size` score against the size reference. `speed` and `aggressive` score against the speed reference. 8080, 8085 and sm83 drop `-fframe-pointer`. zsdcc and uc80 use the zsdcc stack ABI. Upstream sdcc and llvm-z80 use sdcccall(1). sccz80 and 80cc use the smallc ABI. sccz80 and 80cc are built for every CPU. zsdcc is built for z80 and sm83. Upstream sdcc, llvm-z80 and uc80 are z80 only; their 8080, 8085 and sm83 rows are absent. gb-llvm is not a measured compiler.")
    a("")
    a("| Compiler | CPU | Preset | Flags | Task | Checksum | Ref ticks | Ticks | Ref bytes | Kernel bytes | Image bytes | Score | Note |")
    a("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    for row in rows:
        if row.get("task") in ("-", None) and "flags" not in row:
            a(f"| {row['compiler']} | {row['cpu']} | {row['preset']} |  | {row['task']} |  |  |  |  |  |  |  | {row['note']} |")
            continue
        score = row.get("score")
        score_s = fmt_num(score) if isinstance(score, float) else ""
        a(
            f"| {row['compiler']} | {row.get('cpu','')} | {row.get('preset','')} | "
            f"`{row.get('flags','')}` | {row.get('task','')} | {row.get('checksum','')} | "
            f"{row.get('ref_ticks','')} | {row.get('ticks','')} | {row.get('ref_bytes','')} | "
            f"{row.get('kernel_bytes','')} | {row.get('image_bytes','')} | {score_s} | {row.get('note','')} |"
        )
    a("")
    a("## Slice index")
    a("")
    a(f"Geometric mean of the {len(BASE_TASKS)} base task scores for the speed preset and the size preset. fadd and fdiv are not in this index. This is the slice index, not the 24-task base index from the proposal. Balanced is the geometric mean of those two indexes.")
    a("")
    a("| Compiler | CPU | Preset | Index | Note |")
    a("| --- | --- | --- | --- | --- |")
    by_pair: dict[tuple, dict] = {}
    for key, index, note in indexes:
        compiler, cpu, preset = key
        by_pair.setdefault((compiler, cpu), {})[preset] = (index, note)
        shown = fmt_num(index) if isinstance(index, float) else ""
        a(f"| {compiler} | {cpu} | {preset} | {shown} | {note} |")
    a("")
    a("| Compiler | CPU | Balanced |")
    a("| --- | --- | --- |")
    for (compiler, cpu), presets in sorted(by_pair.items()):
        if "speed" in presets and "size" in presets:
            sp, sz = presets["speed"][0], presets["size"][0]
            if isinstance(sp, float) and isinstance(sz, float):
                bal = geometric([sp, sz])
                a(f"| {compiler} | {cpu} | {fmt_num(bal)} |")
    a("")
    a(eightycc_note(rows, versions.get("80cc", "")))
    a("")
    a("## Float index")
    a("")
    a("Geometric mean of the fadd and fdiv scores. Published only where both tasks were scored. A CPU with no math32 product is `no float` in the compiler table and is not a zero in this index.")
    a("")
    a("| Compiler | CPU | Preset | Index | Note |")
    a("| --- | --- | --- | --- | --- |")
    float_pair: dict[tuple, dict] = {}
    for key, index, note in float_indexes:
        compiler, cpu, preset = key
        float_pair.setdefault((compiler, cpu), {})[preset] = (index, note)
        shown = fmt_num(index) if isinstance(index, float) else ""
        a(f"| {compiler} | {cpu} | {preset} | {shown} | {note} |")
    a("")
    a("| Compiler | CPU | Balanced |")
    a("| --- | --- | --- |")
    for (compiler, cpu), presets in sorted(float_pair.items()):
        if "speed" in presets and "size" in presets:
            sp, sz = presets["speed"][0], presets["size"][0]
            if isinstance(sp, float) and isinstance(sz, float):
                a(f"| {compiler} | {cpu} | {fmt_num(geometric([sp, sz]))} |")
    a("")
    a("## Broken run")
    a("")
    a("Kernel `src/kernels/byte_sum_broken.c` stores `src[0]` and drops the rest of the sum. Built as sccz80, z80, speed (`-O2 --opt-code-speed`), and checked as byte-sum.")
    a("")
    if broken_score is None:
        a("The broken kernel did not build.")
    else:
        a(f"Score: {fmt_num(broken_score)}")
        for note in broken_notes:
            a(f"- {note}")
    a("")
    absent = sum(1 for row in rows if row.get("task") in ("-", None))
    no_float = sum(1 for row in rows if row.get("note") == "no float")
    measured_cells = len(rows) - absent - no_float
    a("## Reference candidates reviewed")
    a("")
    def ref_cell(task: str, cpu: str, abi: str, goal: str) -> tuple[int | None, int | None]:
        for task_name, cpu_r, abi_r, goal_r, rec, published in ref_rows:
            if (task_name, cpu_r, abi_r, goal_r) == (task, cpu, abi, goal) and published.get("ticks"):
                return published["ticks"], rec["kernel_bytes"]
        return None, None

    def speed_bits(task: str) -> str:
        parts = []
        for cpu, abi in (("z80", "smallc"), ("8080", "smallc"), ("8085", "smallc"), ("sm83", "smallc"), ("z80", "zsdcc"), ("sm83", "zsdcc"), ("z80", "sdcc1")):
            ticks_n, nbytes = ref_cell(task, cpu, abi, "speed")
            if ticks_n is None:
                continue
            extra = ""
            if task in COMPUTE_TASKS and abi == "smallc":
                remainder = ticks_n - LOOP_COST[(task, cpu)] * n_pub
                extra = f", remainder {remainder:.0f} ({100 * remainder / ticks_n:.2f} percent)"
            parts.append(f"{cpu} {abi} {ticks_n} T / {nbytes} bytes{extra}")
        return "; ".join(parts)

    a(f"Speed references are the fastest general sequence inside `max(4 * size_reference_bytes, size_reference_bytes + 64)` for that task, CPU and ABI that also satisfies the 5 percent entry rule at the scored n (byte-sum, isort, rle, hist-rmw and word-div by slope remainder; huffman by its timed n=0 entry run, because its per-symbol cost depends on the stream bits). This run has {measured_cells} measured cells, {absent} absent rows and {no_float} no-float rows ({len(rows)} rows in the compiler table) and {len(FAILURES)} failures. `compilers.toml` was not retuned. A correct compiler cell faster than its reference is an oracle fault.")
    a("")
    a("The speed body is correct for any uint16 n and for a buffer at any address. The proof sweep covers n = 1, 2, 7, 64, 255, 256, 257, 512 and 1024 on 2048-byte buffers at offset 1 mod 256. Size references for byte-sum, 8080/8085 screen-copy and serial-out keep the short page-aligned `inc l` loop. That loop sets the budget and is not the speed score. z80 screen-copy's size reference is `ldir`, so it is the speed reference as well. isort's size reference calls a shared key routine; its speed reference fills a 20-byte key table once and rewrites that sprite's key after each Y store. huffman and rle each use a shorter size body, and the speed body stays the faster sequence. switch-op and indirect use one sequence for both goals, and that sequence is general. fadd and fdiv do too on z80, 8080 and 8085. On sm83 the speed body keeps the absolute-pointer walk and the size body is the shorter stack walk; both call the math32 callee.")
    a("")
    a(f"- byte-sum speed: `add a,(hl)` / `inc hl` and a 16-bit count. z80 is 26 T (`djnz`), 8080 and 8085 are 27 T (`dec b` / `jp nz`). The size loop stays `inc l` on the scored page. {speed_bits('byte-sum')}.")
    a("- screen-copy speed, z80: `ldir`, with n = 0 skipped because `ldir` of length 0 copies 65536 bytes. One `ldi` plus a jump is 26 T and loses to `ldir`. " + speed_bits("screen-copy") + ".")
    a("- screen-copy speed, 8080 and 8085: one odd byte, then two stack pairs per trip. The pair count is 16-bit, pointers use `inc hl` / `inc de`, and the caller's SP is saved and restored. 8085 stores with `ld (de),hl` (32 T per pair). 8080 stores a popped pair through HL (34 T per pair) because it has no `ld (de),hl` and no `ld sp,de`. A four-pair body does not fit the budget. The size loops stay the one-byte `inc l` / `inc e` B-counter.")
    a("- serial-out speed, z80: a non-zero high byte emits 256-byte `otir` pages. The low byte is an `outi` unroll of eight per trip on every ABI, then `otir` for the remainder. Eight because the budgets are now set by the smaller size entries (78 bytes on smallc from its 14-byte reference, 76 on sdcccall(1) from 12, 81 on zsdcc from its 17-byte reference; zsdcc once ran sixteen wide from a 27-byte entry that parked the count in memory, and its entry now keeps the count in a register). `outi` leaves DE alone, so sdcccall(1) keeps its return address there. " + speed_bits("serial-out") + ".")
    a("- serial-out speed, 8080 and 8085: one odd byte, then one stack pair and two immediate OUTs per trip. A measured two-pair body (odd pair first, then two pairs per trip) is 95 bytes at 7168 T on 8080 and does not fit the 80-byte budget. The size loop stays `inc l` and `out (n),a`.")
    a("- lib-strlen speed: z80 keeps `cpir` (non-match 21 T, match 16 T), which already has no page-alignment assumption. 8080 and 8085 use ten `cp (hl)` / `jp z` / `inc hl` and then jump back, the widest unroll inside each budget (twelve compares are 93 bytes on 8080 and 85 on 8085, over their 88-byte and 79-byte caps). The matching compare does not increment, and the length is the pointer difference. A 256-step `inc l` chain does not fit the budget. " + speed_bits("lib-strlen") + ".")
    a("- lib-strlen size: `call _strlen` in `src/runtime.asm`. The body stays in `code_lib`, so it is not kernel bytes. The runtime scan uses `inc hl`.")
    a("- isort speed: both probes load a key byte from a 20-byte table filled once before the n loop. Each Y store rewrites that sprite's key. C and B stay the inserted key and the shift index. The size body keeps the inlined `(stored + 32)` form, and that form sets the budget. Rebuilding the table inside every sort measured 2016779 T on z80 smallc and lost to the inlined body.")
    a("- Entry: smallc and zsdcc walk the argument block once (18 bytes). 8085 smallc uses LDSI / LHLX (13 bytes). sdcccall(1) stays the 10-byte entry. Caller-cleanup blocks that are popped are pushed back. Serial keeps its own per-ABI entry so the speed body can see both bytes of n.")
    a("- Harness: the destination is prefilled with the complement of the source, so a store skipped because the byte is 0xFF fails seed 0x1357 (that seed has 0xFF at index 39). The scored buffers are page-aligned and 256 bytes. The sweep buffers are 2048 bytes at offset 1 mod 256. Screen-copy skips n = 0. A low-byte B-counter is only the size reference, where the scored n fits in one byte.")
    a("- Runner: speed kernel bytes above the budget fail the prove. `oracle_fault` is called for every scored cell and is self-tested at startup (faster, tie, slower, and the half-up boundaries).")
    a("")
    a("Rejected as the speed score, kept only as an unbudgeted ceiling from the previous reference at n = 247:")
    a("")
    a("- z80 screen-copy, 256 `ldi` entered by `add ix,bc` / `jp (ix)`: 4288 T / 547 bytes (smallc), 4241 T / 541 bytes (sdcc1). `ldir` is the speed reference.")
    a("- z80 serial-out, 256 `outi`: 4246 T / 539 bytes (smallc), 4292 / 543 (zsdcc), 4183 / 537 (sdcc1).")
    a("- 8085 screen-copy, 128 SHLX pairs and no loop-back: 4434 T / 576 bytes. 8080, 128 `pop bc` pairs: 4807 T / 738 bytes.")
    a("- 8080 serial-out, 128 pop pairs: 5410 T. 8085, the same shape: 5170 T.")
    a("- 8080 lib-strlen, 256 `cp (hl)` / `jp z` / `inc l`: 5750 T / 1312 bytes. 8085: 4755 T / 1307 bytes.")
    a("- Byte-sum pair loop, both seeds correct, still outside the 5 percent rule: z80 4623 T (6.50 percent at 17.5 T/byte), 8080 5128 T (6.07 percent at 19.5 T/byte), 8085 4742 T (6.24 percent at 18 T/byte). A faster stack-pop sum has a smaller allowance for the same fixed entry. The speed reference stays one `inc hl` per byte.")
    a("- One `ldi` or `outi` plus a jump loses to `ldir` / `otir`. `cpir` is not an 8080 instruction. Computing strlen from n stays rejected. `pop af` as the zsdcc serial length parks the low byte in F.")
    a("")
    a("## Review delta")
    a("")
    a("The previous speed references for screen-copy, serial-out and 8080/8085 lib-strlen were the straight-line ceilings listed above. This run scores against the budgeted general sequences. The reference table has the new ticks and kernel bytes. Size ticks for the `inc l` loops are unchanged. z80 screen-copy size and speed are both `ldir`, with an n = 0 skip. Preset flags in `compilers.toml` were not retuned. This run's indexes are in the table above.")
    a("")
    a("## isort, Huffman and RLE")
    a("")
    a("The C is the stdcbench / libcvu function. `kernel()` fills runtime buffers and calls it. Huffman and RLE each use a shorter size body; the speed body stays the faster sequence. isort's size reference calls a shared key routine; its speed reference is the 20-byte key table. The previous four-task report had 128 measured cells, 24 absent rows and 152 compiler-table rows. Absent rows are missing compilers and CPUs.")
    a("")
    a("isort is `spm_sort` of 20 `struct cvu_sprite` values, with the Coleco get/set clamp. The const `y_startpositions` tables are not linked. The kernel writes the sprite fields from the runtime page, writes the identity list, and runs the stdcbench update `n` times (`i % 20`, plus 30 when `i % 8 == 0`, plus 1, then the clamp). The checksum folds 40 bytes: 20 list indexes, then 20 Y values in sprite-index order. x, name and tag are stored with the struct but do not change the fold: in stdcbench they are never read by the sort and never validated either, and as external globals their stores cannot be deleted by a `-c` compiler without link-time optimisation (a kernel variant with those stores removed passes both seeds and saves only about 0.3 percent of the sccz80 speed ticks, 6375652 against 6394372, so the fold follows the stdcbench validation set). Huffman is `cvu_get_huffman_iterative`. The recursive walker is the same branches with a call and is not a measured task. The harness builds a 16-node tree in the Coleco node format; a 255-node tree does not fit the page. Symbol bytes and the bitstream stay LCG bytes. RLE is `cvu_get_rle`. The escape byte is loaded from src[0], where the harness writes `0x5A`. The stream takes the literal path and the escape-run path, and the count is never 0. Huffman and RLE are separate tasks so each measured kernel is one of those functions.")
    a("")

    def ref_speed(task: str, cpu: str, abi: str) -> tuple[int | None, int | None]:
        for task_name, cpu_r, abi_r, goal_r, rec, published in ref_rows:
            if (task_name, cpu_r, abi_r, goal_r) == (task, cpu, abi, "speed") and published.get("ticks"):
                return published["ticks"], rec["kernel_bytes"]
        return None, None

    def ref_text(task: str) -> str:
        parts = []
        for cpu, abi in (("z80", "smallc"), ("8080", "smallc"), ("8085", "smallc"), ("z80", "sdcc1")):
            ticks_n, nbytes = ref_speed(task, cpu, abi)
            if ticks_n is None:
                continue
            parts.append(f"{cpu} {abi} {ticks_n} T / {nbytes} bytes")
        return "; ".join(parts)

    a(f"Reference speed at n = 247, both seeds passing: isort {ref_text('isort')}. huffman {ref_text('huffman')}. rle {ref_text('rle')}. zsdcc matches smallc on z80 because the body is the same and the prologue is the same length.")
    a("")
    a("Two reference bodies moved in this round. The isort size body inlines the Y key at both sort sites, with the key in C and the shift index in B (the subroutine-plus-memory form measured 2278026 T on z80 smallc). The isort speed body keeps that register pair and loads both probes from a 20-byte key table, filled once before the n loop and rewritten after each Y store. The huffman stream pointer lives in a memory word loaded only at a refill, so node lookups need no HL push/pop (the HL-resident form measured 241534 T on z80 smallc).")
    a("")
    a("spth's Coleco IY routines were translated to z88dk-z80asm and linked with this prologue on the same page. Both seeds matched. Huffman human kernel: 290597 T / 205 bytes (smallc and zsdcc), 290550 T / 199 bytes (sdcc1). The walker is 89 bytes and the input helper is 10. RLE human kernel: 103257 T / 176 bytes (smallc and zsdcc), 103210 T / 170 bytes (sdcc1). The walker is 76 bytes and the input helper is 10. Those kernels are slower and larger than the reference on every z80 ABI, so the reference keeps the portable sequence. 8080 and 8085 have no IY form. isort has no hand assembly in that set.")
    a("")
    a("## fadd and fdiv")
    a("")
    a("Each kernel does 32 binary32 operations on the runtime page: `s[i] + s[32 + i]` and `s[i] / s[32 + i]`. `n` is not the iteration count. The harness clears the sign and sets exponent 127 on all 64 floats before the call, and the checksum folds the 128 result bytes. The divisor is not zero. fadd and fdiv stay out of the slice index. On the earlier nine-task slice they clustered: every compiler was paying for the same math32 call, and the library dwarfs the setup, so fdiv in particular barely separates anyone. They stay as the float index, the geometric mean of the two, so a float regression is still visible. The integer, memory and memcpy tasks are what separates the compilers.")
    a("")
    a("The reference calls `m32_fsadd_callee` or `m32_fsdiv_callee` with the right-hand value in DEHL and the left-hand value under the return address. That is the body of `l_f32_add` / `l_f32_div` and of the zsdcc callee entry. One sequence is both goals. The library section is `code_fp_math32`, so it is not kernel bytes. The timed region does not call `printf` (the runner fails the prove if a float image map references `printf`). The reference map must show the callee symbol; compiler builds are judged by the checksum, so a compiler with its own soft-float runtime scores normally instead of failing the prove. A CPU with no math32 product (neither its `newlibfiles_<cpu>.lst` nor a built `math32*.lib`) is `no float`, not 0. z80, 8080 and 8085 each have a product in this tree, and the three products agreed on both seeds. The host add is math32's jam-sticky add. The host divide is binary32 round-ties-even. fadd and fdiv are not in the 5 percent check: the loop runs 32 times, and one math32 call dwarfs the back-edge.")
    a("")
    a(f"Reference speed, both seeds passing: fadd {ref_text('fadd')}. fdiv {ref_text('fdiv')}. zsdcc matches smallc on z80 when the prologue is the same length.")
    a("")
    a("Upstream sdcc 4.6 sdcccall(1) passes the left float with DE holding the low word and the right float on the stack. z88dk's `___fsadd` expects both operands on the stack and the other register order. `runtime.asm` supplies `___fsadd` and `___fsdiv` that adapt the sdcc call and jump into `m32_fsadd_callee` / `m32_fsdiv_callee`. zsdcc calls the callee symbols in the math32 library directly. The previous report, before these two tasks, had 224 measured cells, 24 absent rows and 248 compiler-table rows.")
    a("")
    a("## switch-op, indirect, word-div, const-div, hist-rmw, stride-store, lib-memcpy")
    a("")
    a("These seven joined the base index. Each one is a lowering the float tasks do not exercise: a dense switch, a call through a table, an unsigned divide by a runtime divisor in 1..16, an unsigned divide by the constant 10, a 16-bin histogram update, a data-dependent stride store, and a call to memcpy. The C is in `src/kernels`. The references are general for any uint16 n except the hist-rmw size loop, which keeps a page-aligned `inc l` body the way byte-sum's size loop does. That size loop sets the budget and is not swept.")
    a("")
    a("switch-op and indirect share one body (`src/ref/op8.inc`), one compare-chain sequence for both goals on every CPU here. A jump-table dispatch was measured and rejected: on z80 smallc it ran 38372 T in 120 bytes against the chain's 30736 T in 100 bytes (8080 and 8085 lose the same way), because the table costs a push/pop and a word load per byte. The z80 chain jumps with `jr` where the target is in range (a not-taken `jr cc` is 7 T against `jp cc` at 10 T, and the chain is mostly not-taken branches). indirect's reference is that same devirtualised body: a compiler that keeps the eight calls scores below it. The checksum is the accumulator byte at `dst[0]`.")
    a("")
    a("const-div and word-div are restoring dividers. Their size references call a 16-step helper in `code_lib` (`ref_div10` with the divisor baked into `cp 10`, `ref_divc` with the divisor in C); the sdcccall(1) word-div size body is a shorter loop around the same `ref_divc`, because the shared prologue plus two `jp` instructions was larger than llvm-z80 `-Oz`. Their speed references unroll the steps in the kernel, inside the budget the size reference sets: word-div runs all sixteen steps per byte with no call and no step counter, and const-div runs the thirteen steps that can change the result (the top three dividend bits become the initial remainder and a threefold shift of the dividend, in `src/ref/div10_steps.inc`, checked against every 16-bit dividend). The unrolled speed bodies measured 155930 T (word-div, z80 smallc) and 85409 T (const-div, z80 smallc) against the call bodies' 214812 T and 119057 T. const-div loads each little-endian word a byte at a time and divides `n >> 1` words, so an odd trailing byte stays the complement prefill and the fold length is `n` with the low bit cleared. word-div starts at 1, adds each byte, divides by `(byte & 15) + 1`, and folds the two accumulator bytes.")
    a("")
    a("hist-rmw speed keeps the destination base in DE and does `inc (hl)` at `base + (byte & 15)`. The size body uses H as the page and L as the bin. The bins start as the complement prefill, and the fold is always 16 bytes. stride-store writes 0 at `dst`, `dst+stride`, ... while the index stays below n, with `stride = (src[0] & 7) + 1`. Untouched bytes stay the complement, and the fold is n bytes. Its size reference is the general end-pointer loop alone; its speed reference adds a counted stride-1 loop (`inc hl` / `dec bc`) behind one runtime compare, any other stride taking the general loop unchanged. lib-memcpy's size reference is a three-byte tail jump to `_memcpy` on every ABI: the kernel entry stack (or registers, for sdcccall(1)) is already `_memcpy`'s argument shape, so no shorter correct sequence exists. sdcccall(1) speed is the same tail jump (the inlined `ldir` prologue was larger and slower); the other z80 speed references are `ldir` with n = 0 skipped. 8080 and 8085 halve the count first so the shift carry is the odd byte, copy one leading byte when n is odd, then one stack pair per trip. The fold is the n destination bytes.")
    a("")
    a(f"Reference speed at n = {n_pub}, both seeds passing: switch-op {ref_text('switch-op')}. indirect {ref_text('indirect')}. word-div {ref_text('word-div')}. const-div {ref_text('const-div')}. hist-rmw {ref_text('hist-rmw')}. stride-store {ref_text('stride-store')}. lib-memcpy {ref_text('lib-memcpy')}.")
    a("")
    a(
        "switch-op, indirect and stride-store are not in the 5 percent slope check. The opcode and the stride change the per-byte cost, so one LOOP_COST does not describe them. "
        + "The compute tasks checked by slope remainder are "
        + ", ".join(COMPUTE_TASKS)
        + ". A new task is on that list only when ticks(247) - slope * 247 on the published seed is at least 0 and under 5 percent."
    )
    a("")
    a("## llvm-z80 and uc80")
    a("")
    a(
        "llvm-z80 is a prebuilt clang, taken from `OPTSHAPE_LLVM` or `LLVM_Z80_BIN` (a directory or the clang binary). A clang on `PATH` counts only when its version text says llvm-z80. "
        f"This run's llvm-z80 text is `{versions.get('llvm-z80', 'not found')}`. "
        "uc80 is a PyPI package, taken from `OPTSHAPE_UC80` or `PATH`. "
        f"This run's uc80 text is `{versions.get('uc80', 'not found')}`. "
        "The runner sets `PYTHONPATH` from the directory that contains that script. Neither compiler is built from source. `compilers.toml` was not retuned."
    )
    a("")
    a("llvm-z80 does not accept `__sfr __at`. serial-out for that compiler is the inline `out (0xd0), a` noted on [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417). uc80 accepts `__sfr __at(0xD0)`. Both are linked with this harness rather than their own startup, so the cells are this slice's measurement, not a replay of another harness.")
    a("")
    a("The comment on that issue published an llvm-z80 -O2 speed row and an -Os size row for the original nine tasks (byte-sum, isort, huffman, rle, lib-strlen, fadd, fdiv, screen-copy, serial-out), with indexes 37.2 and 65.0. Those nine are still in this slice, so the cells below are the same tasks on this tree. A difference is a different reference or a different runtime adapter, and it is the number this prove measured.")
    a("")
    published_speed = {
        "byte-sum": 56.6, "isort": 48.7, "huffman": 28.3, "rle": 21.3,
        "lib-strlen": 50.5, "fadd": 58.5, "fdiv": 91.5, "screen-copy": 36.6, "serial-out": 32.4,
    }
    published_size = {
        "byte-sum": 78.6, "isort": 74.0, "huffman": 48.4, "rle": 38.8,
        "lib-strlen": 85.7, "fadd": 86.7, "fdiv": 86.7, "screen-copy": 91.3, "serial-out": 57.1,
    }
    a("| Task | #3417 speed -O2 | This speed | #3417 size -Os | This size |")
    a("| --- | --- | --- | --- | --- |")

    def cell_score(preset: str, task: str) -> str:
        for row in rows:
            if row.get("compiler") == "llvm-z80" and row.get("cpu") == "z80" and row.get("preset") == preset and row.get("task") == task:
                score = row.get("score")
                if isinstance(score, float):
                    return fmt_num(score)
                return row.get("note") or ""
        return ""

    for task_name, published in published_speed.items():
        a(
            f"| {task_name} | {fmt_num(published)} | {cell_score('speed', task_name)} | "
            f"{fmt_num(published_size[task_name])} | {cell_score('size', task_name)} |"
        )
    a("")
    a(
        "The same comment also printed -Oz (size) and -O3 (speed) rows for reference. "
        "The comment does not state which llvm-z80 binary produced those rows (the z80-bench table marks llvm-z80 nightly). "
        f"This run's llvm-z80 text is `{versions.get('llvm-z80', 'not found')}`, and its aggressive preset is `-O3` from `compilers.toml`. "
        f"#3417's -O3 row has isort 60.1, huffman 66.0 and rle 63.5; this run measures isort {cell_score('aggressive', 'isort')}, huffman {cell_score('aggressive', 'huffman')} and rle {cell_score('aggressive', 'rle')}. "
        "Those comment numbers and this run's measurements are recorded here rather than chased."
    )
    a("")
    a("## What this run does not claim")
    a("")
    a("The rest of the catalogue (word-xor, long-shift, byte-mul, pred-count, field-churn, array-struct, frame-array, lib-qsort, lib-sprintf, lib-ldiv, parallel-out, io-order) is not in this slice. vm1 and the z80-superset rows are not in this slice. sm83 is the gbz80 row: sccz80, 80cc and zsdcc are measured, and upstream sdcc, llvm-z80 and uc80 are absent on it. ez80-clang, fcc, hitech, dcc, gb-llvm and the sdcc 4.6.0 baseline are in the preset table and were not installed here, so they are absent rather than zero. sm83 serial-out is logged from the memory write at 0xFFD0 because that CPU has no OUT. The screen-copy deletion check is the complement prefill.")
    a("")
    (ROOT / "REPORT.md").write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    sys.exit(main())

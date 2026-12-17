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
COUNTER = 999999999
PORT = 0xD0
PRESETS = ("minsize", "size", "speed", "aggressive")
GOAL_OF = {
    "minsize": "size",
    "size": "size",
    "speed": "speed",
    "aggressive": "speed",
}
CPUS = ("z80", "8080", "8085")
BASE_TASKS = (
    # name, c file, asm define, speed ref, size ref
    ("byte-sum", "byte_sum.c", "TASK_BYTE_SUM", "byte_sum.asm", "byte_sum.asm"),
    ("screen-copy", "screen_copy.c", "TASK_SCREEN", "screen.asm", "screen.asm"),
    ("serial-out", "serial_out.c", "TASK_SERIAL", "serial.asm", "serial.asm"),
    ("lib-strlen", "lib_strlen.c", "TASK_STRLEN", "strlen_speed.asm", "strlen_size.asm"),
    ("isort", "isort.c", "TASK_ISORT", "isort.asm", "isort.asm"),
    ("huffman", "huffman.c", "TASK_HUFFMAN", "huffman.asm", "huffman.asm"),
    ("rle", "rle.c", "TASK_RLE", "rle.asm", "rle.asm"),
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
)
# Effective per-byte cost of the SPEED reference loop, in the ticks model,
# for the 5 percent entry note. The accepted byte-sum loop is the single
# B-counter loop (add a,(hl) / inc l / djnz on z80, dec b / jp nz on
# 8080 and 8085). bench_src is page-aligned, so inc l is 24 T per taken
# byte on z80, 27 T on 8080 (inc r costs the same as inc hl there) and
# 25 T on 8085. The last trip is a few T cheaper, which this effective
# cost absorbs the same way the earlier reviews did.
LOOP_COST = {
    # inc l B-counter: z80 add a,(hl)/inc l/djnz = 24,
    # 8080 keeps 27 (inc r costs the same as inc hl),
    # 8085 add a,(hl)/inc l/dec b/jp nz = 25.
    ("byte-sum", "z80"): 24.0,
    ("byte-sum", "8080"): 27.0,
    ("byte-sum", "8085"): 25.0,
    # Per-iteration payload of the speed reference, filled once the
    # reference ticks are known. The 5 percent check is
    # ticks - LOOP_COST * n, so this is the inner update, not the entry.
    # isort: measured cost of one more iteration between n=225 and n=247.
    # The residual (entry, plus iterations that cost less than that) is under
    # 5 percent: z80 88076/2278966, 8080 87771/2280143, 8085 86600/2271809.
    ("isort", "z80"): 8870.0,
    ("isort", "8080"): 8876.0,
    ("isort", "8085"): 8847.0,
    # huffman and rle: average payload leaving a few hundred T for entry.
    # huffman residuals at n=247: z80 637/225901, 8080 538/242104, 8085 560/227306.
    # rle residuals: z80 1041/30434, 8080 1008/32130, 8085 1078/29236.
    ("huffman", "z80"): 912.0,
    ("huffman", "8080"): 978.0,
    ("huffman", "8085"): 918.0,
    ("rle", "z80"): 119.0,
    ("rle", "8080"): 126.0,
    ("rle", "8085"): 114.0,
}
# Compute tasks whose speed reference must keep entry/exit under 5 percent.
# fadd and fdiv run 32 library calls, not n byte steps, so the n-based
# remainder does not describe them.
COMPUTE_TASKS = ("byte-sum", "isort", "huffman", "rle")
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


def decode_huffman(buf: list[int], n: int) -> tuple[list[int], int]:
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
                if ip >= 256:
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


def encode_rle(lcg: list[int], n: int) -> tuple[list[int], int]:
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
            if ip + 3 > 256:
                raise SystemExit("rle stream left the page")
            out[ip] = RLE_ESCAPE
            out[ip + 1] = 4
            out[ip + 2] = value
            ip += 3
            produced += 4
        else:
            if ip >= 256:
                raise SystemExit("rle stream left the page")
            out[ip] = value
            ip += 1
            produced += 1
    return out, sp


def decode_rle(buf: list[int], n: int) -> list[int]:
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
        if ip >= 256:
            raise SystemExit("rle read left the page")
        nxt = buf[ip]
        ip += 1
        if nxt != escape:
            out.append(nxt)
            continue
        if ip + 1 >= 256:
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


def prepare_host(seed: int, task: str) -> tuple[int, list[int]]:
    n = 224 + (seed & 0x1F)
    state = seed & 0xFFFF
    buf = [0] * 256
    for i in range(256):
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
        buf, _used = encode_rle(buf, n)
    elif task in FLOAT_NAMES:
        buf = encode_f32(buf)
    return n, buf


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


def has_math32(cpu: str) -> bool:
    """True when libsrc ships a math32 product list for this CPU."""
    root = z88dk_root()
    if root is None:
        return False
    listed = root / "libsrc" / "math" / "float" / "math32" / f"newlibfiles_{cpu}.lst"
    return listed.is_file()


def math32_link_args(cpu: str) -> list[str]:
    root = z88dk_root()
    if root is None:
        raise RuntimeError("zcc is not on PATH, so math32 cannot be linked")
    name = "math32" if cpu == "z80" else f"math32_{cpu}"
    lib = root / "lib" / "clibs" / f"{name}.lib"
    if not lib.is_file():
        raise RuntimeError(f"math32 product list exists but {lib} does not")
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


def compiler_available() -> dict[str, str | None]:
    """Name -> executable or toolchain tag. None means absent."""
    out: dict[str, str | None] = {}
    zcc = shutil.which("zcc")
    for name in ("sccz80", "80cc", "zsdcc"):
        out[name] = zcc
    out["sdcc"] = find_sdcc()
    for name in ("llvm-z80", "ez80-clang", "fcc", "hitech", "uc80", "dcc", "gb-llvm", "sdcc-4.6.0"):
        out[name] = None
    return out


def abi_of(compiler: str) -> str:
    if compiler in ("sccz80", "80cc"):
        return "smallc"
    if compiler == "zsdcc":
        return "zsdcc"
    if compiler == "sdcc":
        return "sdcc1"
    raise SystemExit(compiler)


def flags_for(table: dict, compiler: str, cpu: str, preset: str) -> list[str] | None:
    if compiler in ("zsdcc", "sdcc", "sdcc-4.6.0") and cpu != "z80":
        return None
    if compiler not in table or f"z80.{preset}" not in table[compiler]:
        return None
    flags = list(table[compiler][f"z80.{preset}"])
    if compiler == "80cc" and cpu in ("8080", "8085"):
        flags = [flag for flag in flags if flag != "-fframe-pointer"]
    return flags


def defines_for(abi: str, task_def: str, cpu: str, goal: str = "size") -> dict[str, int]:
    defs = {
        "ABI_SMALLC": 1 if abi == "smallc" else 0,
        "ABI_ZSDCC": 1 if abi == "zsdcc" else 0,
        "ABI_SDCC1": 1 if abi == "sdcc1" else 0,
        "__CPU_Z80": 1 if cpu == "z80" else 0,
        # Speed and size references may be different sequences in one file.
        "OPT_SPEED": 1 if goal == "speed" else 0,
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
            r"(-?)(\d+)\s+\(ix\)",
            lambda m: f"(ix-{m.group(2)})" if m.group(1) else f"(ix+{m.group(2)})",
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


def link_image(name: str, cpu: str, abi: str, task_def: str, units: list[Path], goal: str = "size", math32: bool = False) -> tuple[Path, dict[str, int], bytearray]:
    work = BUILD / name
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True)
    image_bin = work / "image.bin"
    argv = [
        "z88dk-z80asm",
        f"-m{cpu}",
        "-b",
        "-m",
        "-s",
        # Objects land next to the sources unless -O is set. Keep src/ clean.
        f"-O{work}",
        f"-o{image_bin}",
        f"-I{REF}",
    ]
    for key, value in defines_for(abi, task_def, cpu, goal).items():
        argv.append(f"-D{key}={value}")
    if math32:
        argv.extend(math32_link_args(cpu))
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
        f"-m{cpu}",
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
    proc = run(argv, env=env)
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


def patch_and_run(cpu: str, work: Path, syms: dict[str, int], image: bytearray, seed: int, task: str, timed: bool) -> dict:
    patched = bytearray(image)
    addr = syms["_bench_seed"]
    patched[addr] = seed & 0xFF
    patched[addr + 1] = (seed >> 8) & 0xFF
    blob = work / f"seed_{seed:04x}.bin"
    blob.write_bytes(patched)
    ram = work / f"seed_{seed:04x}.ram"
    log_path = work / f"seed_{seed:04x}.log" if task == "serial-out" else None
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
    n, buf = prepare_host(seed, task)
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


def tool_text(argv: list[str]) -> str:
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


def check_float_map(task_name: str, syms: dict[str, int], where: str) -> None:
    symbol = math32_symbol(task_name)
    if symbol is None:
        return
    if symbol not in syms:
        fail(f"{where} map has no {symbol}")
    if "_printf" in syms or "printf" in syms:
        fail(f"{where} map references printf")


def build_reference(task_name: str, task_def: str, cpu: str, abi: str, asm_name: str, goal: str) -> dict:
    slug = f"ref_{task_name}_{cpu}_{abi}_{Path(asm_name).stem}_{goal}"
    units = [SRC / "harness.asm", SRC / "runtime.asm", REF / asm_name]
    work, syms, image = link_image(
        slug, cpu, abi, task_def, units, goal, math32=task_name in FLOAT_NAMES
    )
    check_float_map(task_name, syms, f"reference {task_name} {cpu} {abi} {goal}")
    runs = {}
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


def build_compiler(compiler: str, sdcc: str | None, cpu: str, flags: list[str], task_name: str, c_name: str, task_def: str, abi: str) -> dict:
    # c_name is part of the slug: the deliberate broken kernel is scored as
    # byte-sum but must not overwrite the real byte-sum build directory.
    slug = f"{compiler}_{cpu}_{task_name}_{Path(c_name).stem}_{'-'.join(flags) or 'noflags'}"
    slug = re.sub(r"[^A-Za-z0-9._-]+", "_", slug)[:120]
    work_src = BUILD / "obj" / slug
    work_src.mkdir(parents=True, exist_ok=True)
    math32 = task_name in FLOAT_NAMES
    if compiler == "sdcc":
        assert sdcc is not None
        asm = work_src / "kernel.asm"
        compile_sdcc(sdcc, flags, KERNELS / c_name, asm)
        units = [SRC / "harness.asm", SRC / "runtime.asm", asm.with_suffix(".o")]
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
    }

    # Reference cache: (task, cpu, abi, asm) -> record
    references: dict[tuple, dict] = {}
    ref_rows = []
    for task_name, _c_name, task_def, speed_asm, size_asm in TASKS:
        abis = ("smallc", "zsdcc", "sdcc1")
        for abi in abis:
            cpus = CPUS if abi == "smallc" else ("z80",)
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
                reason = "absent: gb-llvm is an SM83 compiler; this slice has no SM83 row"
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
                    rows.append({
                        "compiler": compiler,
                        "cpu": cpu,
                        "preset": preset,
                        "task": "-",
                        "note": "absent: compiler does not target this CPU",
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
                            compiler, sdcc, cpu, flags, task_name, c_name, task_def, abi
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
        # build_compiler names the task byte-sum for the host expect, which
        # is what we want: the broken kernel is scored as byte-sum.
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


def write_report(versions, git_head, ref_rows, rows, indexes, float_indexes, broken_notes, broken_score) -> None:
    n_pub, _ = prepare_host(PUBLISHED_SEED, "byte-sum")
    n_alt, _ = prepare_host(0xACE1, "byte-sum")
    lines = []
    a = lines.append
    a("# optshape example results")
    a("")
    a("This file is the proof run of the standalone example in `misc/optshape`.")
    a("The example implements the proposal in [z88dk/z88dk#3417](https://github.com/z88dk/z88dk/issues/3417).")
    a("The base slice is byte-sum, screen-copy, serial-out, lib-strlen, isort, huffman and rle on z80, 8080 and 8085. fadd and fdiv are scored beside that index where a math32 product exists. This is not the full CPU catalogue.")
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
    a("z88dk-z80asm -mz80 -b -m -s -Obuild -oimage.bin -I src/ref -DABI_SMALLC=1 -DABI_ZSDCC=0 -DABI_SDCC1=0 -D__CPU_Z80=1 -DOPT_SPEED=1 -DTASK_BYTE_SUM=1 -DTASK_SCREEN=0 -DTASK_SERIAL=0 -DTASK_STRLEN=0 -DTASK_ISORT=0 -DTASK_HUFFMAN=0 -DTASK_RLE=0 -DTASK_FADD=0 -DTASK_FDIV=0 src/harness.asm src/runtime.asm kernel.o")
    a("z88dk-ticks -mz80 -x image.map -pc 0 -start bench_begin -end bench_end -counter 999999999 image.1357.bin")
    a("z88dk-ticks -mz80 -x image.map -pc 0 -end bench_done -counter 999999999 -output seed.ram image.1357.bin")
    a("```")
    a("")
    a("The second seed, `0xACE1`, is the same image with a different patched word and is checked, not published. Serial-out adds `-lua scripts/io_log.lua`. Upstream sdcc is `sdcc -mz80 -S` and the runner rewrites the assembly for `z88dk-z80asm`. Float tasks pass `--math32` to `zcc` and link that CPU's `math32` library. Every argv of this run is in `build/commands.txt`.")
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
    a("Presets come from `compilers.toml` (the z80-bench table). `minsize` and `size` score against the size reference. `speed` and `aggressive` score against the speed reference. 8080 and 8085 drop `-fframe-pointer`. zsdcc uses the zsdcc stack ABI. Upstream sdcc uses sdcccall(1). sccz80 and 80cc use the smallc ABI.")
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
    a("Geometric mean of the seven base task scores for the speed preset and the size preset. fadd and fdiv are not in this index. This is the slice index, not the 24-task base index from the proposal. Balanced is the geometric mean of those two indexes.")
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
    a(f"Third review. Accepted sequences below passed both seeds on z88dk-ticks. This run has {measured_cells} measured cells, {absent} absent rows and {no_float} no-float rows ({len(rows)} rows in the compiler table) and {len(FAILURES)} failures. The second review's published baseline at n = 247 is the comparison point. `compilers.toml` was checked against the z80-bench preset copy and left unchanged: a tighter reference lowers compiler scores, and a compiler that beat one would be an oracle fault.")
    a("")
    a("Accepted, smallc at n = 247 unless another ABI is named. Ticks are the speed reference, then the size reference.")
    a("")
    a("- Entry: smallc and zsdcc walk the argument block once (18 bytes; the three-walk entry was 23). 8085 smallc uses `ld de,sp+*` / `ld hl,(de)` / `ex (sp),hl` (13 bytes, LDSI and LHLX at 10 T). sdcccall(1) stays the 10-byte entry. Caller-cleanup blocks that are popped are pushed back.")
    a("- byte-sum, both goals: `add a,(hl)` / `inc l` / `djnz` on z80 (24 T, 6 byte loop) and `dec b` / `jp nz` on 8080 (27 T, `inc r` costs the same as `inc hl`) and 8085 (25 T). Page-aligned `bench_src` keeps `inc l` inside the 256-byte buffer for n = 1..256. z80 6207 T / 28 bytes, remainder 279 (4.49 percent), was 6727 / 33. 8080 6950 / 30, remainder 281 (4.04 percent), was 6975 / 35. 8085 6445 / 25, remainder 270 (4.19 percent), was 6979 / 35. sdcc1 6160 / 22, remainder 232 (3.77 percent), was 6654 / 22.")
    a("- screen-copy, z80: size stays `ldir` (21 T, 2 bytes) at 5447 T / 22 bytes, was 5473 / 27, the difference being the shorter prologue. sdcc1 size is unchanged at 5400 / 16. Speed is a chain of 256 `ldi` (2 bytes, 16 T), entered with `add ix,bc` / `jp (ix)`. A low byte of 0 runs all 256, which is n = 256. smallc 4288 T, was 5473. sdcc1 4241 T, was 5400. One `ldi` plus a jump is 26 T and still loses.")
    a("- screen-copy, 8085 speed: one odd byte, then 128 `pop hl` / `ld (de),hl` / `inc de` / `inc de` pairs (4 bytes, 32 T, 16 T/byte) and no loop-back. `jp (hl)` enters the chain. The caller's SP is saved in the code section and restored before the return. 4434 T / 576 bytes, was 7773 / 78. 8080 has no SHLX. Its chain is `pop bc` / `ld (hl),c` / `inc hl` / `ld (hl),b` / `inc hl` (5 bytes, 34 T, 17 T/byte). `jp (hl)` is the only computed jump and the chain needs HL as the destination, so the entry patches one `jp`. 4807 T / 738 bytes, was 7355 / 78. n = 0 copies nothing; n = 256 is 128 pairs. Size loops are the one-byte B counter with `inc l` / `inc e`: 8080 9898 T / 29 bytes (was 9923 / 34), 8085 9147 / 24 (was 10175 / 34).")
    a("- serial-out, z80 speed: a chain of 256 `outi` (2 bytes, 16 T). C is loaded with 0xD0 after `add ix,bc`. `outi` leaves DE alone, so sdcccall(1) can keep the return address there. smallc 4246 T, was 5450 (`otir` at 21 T). zsdcc 4292 T. sdcc1 4183 T, was 5364. `otir` puts the post-decrement B on the high address byte; immediate `out (n),a` puts A there. The checker compares the low 8 bits.")
    a("- serial-out, 8080 and 8085 speed: one odd byte, then 128 `pop bc` / `ld a,c` / `out (0xD0),a` / `ld a,b` / `out (0xD0),a` pairs (7 bytes). 8080 is 40 T (20 T/byte), 5410 T, was 6831. 8085 is 38 T (19 T/byte), 5170 T, was 6995. A byte loop of `ld a,(hl)` / `out` / `inc l` is 22 T on 8080 and 21 T on 8085. Size is that byte loop with a pop/push entry: z80 smallc 8850 T / 14 bytes (was 9367 / 23), zsdcc 8892 / 17 (was 9367 / 23), sdcc1 8787 / 12 (was 9281 / 12). 8080 9350 / 16 (was 9370 / 25). 8085 8860 / 16 (was 9372 / 25).")
    a("- lib-strlen speed: z80 keeps `cpir` (non-match 21 T, match 16 T). A `cp` / `jp` / `inc l` unroll is also 21 T per continuing byte and loses the 16 T match. smallc 5518 T / 36 bytes, was 5544 / 41. sdcc1 stays 5471 / 30. 8080 and 8085 have no `cpir`. One `xor a`, then 256 copies of `cp (hl)` / `jp z` / `inc l` (5 bytes, A stays 0). 8080 is 22 T, 5750 T / 1312 bytes, was 7369 / 63. 8085 is 18 T, 4755 / 1307, was 6881 / 63. The length is still the pointer difference, not n - 1.")
    a("- lib-strlen size: `call _strlen`, body in `code_lib`. 8085 smallc is LDSI / LHLX / SHLX, 10193 T / 16 bytes, was 10275 / 22. z80 and 8080 smallc stay on `l_gint6sp` at 22 bytes (11007 and 10510 T). zsdcc pops the caller-cleanup block, pushes it back, and calls, 10961 T / 19 bytes, was 11061 / 28. sdcc1 drops the unused length load, 10816 T / 12 bytes, was 10874 / 20, and still pops n.")
    a("- Harness: the destination is prefilled with the complement of the source, so a store skipped because the byte is 0xFF fails seed 0x1357 (that seed has 0xFF at index 39; a constant 0xFF prefill did not). 0xACE1 has no 0xFF in range, so a skip-0xFF kernel is correct for that input and still passes it; the cell fails because both seeds are required. `bench_src` and `bench_dst` are page-aligned. The old 8080/8085 quad `rar` chain reloaded the original high byte and yielded 192 quads at n = 256; it is gone. The new speed chains were checked at n = 1, 2, 3, 4, 128, 224, 254, 255 and 256. The screen checksum is a do-while, so n = 0 is not a meaningful empty-copy test. Low-byte B counters and the z80 chains treat a low byte of 0 as 256, which is n = 256 and not n = 0.")
    a("- Runner: the summary prints measured cells and absent rows separately. `oracle_fault` is called for every scored cell and is self-tested at startup (faster, tie, slower, and the half-up boundaries).")
    a("")
    a("Rejected:")
    a("")
    a("- Byte-sum pair loop, remeasured with this prologue at n = 247, both seeds correct: z80 4623 T (remainder 6.50 percent at 17.5 T/byte), 8080 5128 T (6.07 percent at 19.5 T/byte), 8085 4742 T (6.24 percent at 18 T/byte). The 5 percent rule still fails. A faster stack-pop sum has a smaller allowance for the same fixed entry, so it fails too; it was not re-timed. The second review's quad and eight-byte naive unrolls stay rejected on that rule. The chains accepted above are `ldi`, `outi`, SHLX and `pop`, not a longer copy of the naive byte body.")
    a("- One `ldi` or `outi` plus a jump (16 + 10) loses to `ldir` / `otir` (21) and to the straight chains (16). `cpir` on 8080 stays rejected: it is not an 8080 instruction, and the second review measured it slower than the pointer scan. `otir` as the z80 serial size reference stays larger than the 14-byte size loop. Guarded n = 0 B-counter loops stay larger than the unguarded 1..256 form. Computing strlen from n stays rejected. Popping a caller-cleanup block and not pushing it back stays rejected; the size entries that pop also push.")
    a("- `pop af` as the zsdcc serial length does not work. The low byte of n lands in F, and `push af` rebuilds flags, so the stacked word is not preserved and the counter is the high byte. `ex (sp),hl` reads the low byte and passed both seeds. An 8085 `ld hl,(de)` word scan was not timed: the load is 10 T and each byte still needs a zero test, which does not beat `cp (hl)` at 7 T.")
    a("")
    a("## Review delta")
    a("")
    a("Baseline is the second review at 586468b, n = 247 / 225. Same-length speed ticks, smallc: byte-sum z80 6727 -> 6207, 8080 6975 -> 6950, 8085 6979 -> 6445; screen-copy z80 5473 -> 4288, 8080 7355 -> 4807, 8085 7773 -> 4434; serial-out z80 5450 -> 4246, 8080 6831 -> 5410, 8085 6995 -> 5170; lib-strlen z80 5544 -> 5518, 8080 7369 -> 5750, 8085 6881 -> 4755. Size kernel bytes shrink where the entry or the call shrank (byte-sum z80 33 -> 28, serial-out z80 23 -> 14, lib-strlen zsdcc 28 -> 19, sdcc1 20 -> 12, 8085 smallc 22 -> 16). An intermediate 16-bit fix of the old quad shift added 8 to 10 T at n = 247 and was replaced by the chains above. Second-review slice indexes for scale: 80cc z80 size 49.9 speed 35.2, 8080 size 54.8 speed 43.8, 8085 size 67.0 speed 45.1; zsdcc z80 size 73.0 speed 20.8. This run's indexes are in the table above.")
    a("")
    a("## isort, Huffman and RLE")
    a("")
    a("The C is the stdcbench / libcvu function. `kernel()` fills runtime buffers and calls it. One sequence is both the speed reference and the size reference. The previous four-task report had 128 measured cells, 24 absent rows and 152 compiler-table rows. Absent rows are missing compilers and CPUs.")
    a("")
    a("isort is `spm_sort` of 20 `struct cvu_sprite` values, with the Coleco get/set clamp. The const `y_startpositions` tables are not linked. The kernel writes the sprite fields from the runtime page, writes the identity list, and runs the stdcbench update `n` times (`i % 20`, plus 30 when `i % 8 == 0`, plus 1, then the clamp). The checksum folds 40 bytes: 20 list indexes, then 20 Y values in sprite-index order. x, name and tag are stored with the struct. Huffman is `cvu_get_huffman_iterative`. The recursive walker is the same branches with a call and is not a measured task. The harness builds a 16-node tree in the Coleco node format; a 255-node tree does not fit the page. Symbol bytes and the bitstream stay LCG bytes. RLE is `cvu_get_rle`. The escape byte is loaded from src[0], where the harness writes `0x5A`. The stream takes the literal path and the escape-run path, and the count is never 0. Huffman and RLE are separate tasks so each measured kernel is one of those functions.")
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
    a("spth's Coleco IY routines were translated to z88dk-z80asm and linked with this prologue on the same page. Both seeds matched. Huffman human kernel: 290597 T / 205 bytes (smallc and zsdcc), 290550 T / 199 bytes (sdcc1). The walker is 89 bytes and the input helper is 10. RLE human kernel: 103257 T / 176 bytes (smallc and zsdcc), 103210 T / 170 bytes (sdcc1). The walker is 76 bytes and the input helper is 10. Those kernels are slower and larger than the reference on every z80 ABI, so the reference keeps the portable sequence. 8080 and 8085 have no IY form. isort has no hand assembly in that set.")
    a("")
    a("## fadd and fdiv")
    a("")
    a("Each kernel does 32 binary32 operations on the runtime page: `s[i] + s[32 + i]` and `s[i] / s[32 + i]`. `n` is not the iteration count. The harness clears the sign and sets exponent 127 on all 64 floats before the call, and the checksum folds the 128 result bytes. The divisor is not zero. The seven-task slice index does not include these scores. The float index beside it is the geometric mean of the two, for compilers and CPUs that have both.")
    a("")
    a("The reference calls `m32_fsadd_callee` or `m32_fsdiv_callee` with the right-hand value in DEHL and the left-hand value under the return address. That is the body of `l_f32_add` / `l_f32_div` and of the zsdcc callee entry. One sequence is both goals. The library section is `code_fp_math32`, so it is not kernel bytes. The timed region does not call `printf`. A CPU whose `newlibfiles_<cpu>.lst` is missing is `no float`, not 0. z80, 8080 and 8085 each have a product in this tree, and the three products agreed on both seeds. The host add is math32's jam-sticky add. The host divide is binary32 round-ties-even. fadd and fdiv are not in the 5 percent check: the loop runs 32 times, and one math32 call dwarfs the back-edge.")
    a("")
    a(f"Reference speed, both seeds passing: fadd {ref_text('fadd')}. fdiv {ref_text('fdiv')}. zsdcc matches smallc on z80 when the prologue is the same length.")
    a("")
    a("Upstream sdcc 4.6 sdcccall(1) passes the left float with DE holding the low word and the right float on the stack. z88dk's `___fsadd` expects both operands on the stack and the other register order. `runtime.asm` supplies `___fsadd` and `___fsdiv` that adapt the sdcc call and jump into `m32_fsadd_callee` / `m32_fsdiv_callee`. zsdcc calls the callee symbols in the math32 library directly. The previous report, before these two tasks, had 224 measured cells, 24 absent rows and 248 compiler-table rows.")
    a("")
    a("## What this run does not claim")
    a("")
    a("The other catalogue tasks (word-xor, library memcpy, io-order, and the rest) are not in this slice. The benchmark runner in z88dk and the wiki diagram are not in this slice. vm1, gbz80 and the z80-superset rows are not in this slice; 8085 is the non-main row. llvm-z80, ez80-clang, fcc, hitech, uc80, dcc and gb-llvm are in the preset table and were not installed here, so they are absent rather than zero. No `memory_write` log is collected; the screen-copy deletion check is the complement prefill.")
    a("")
    (ROOT / "REPORT.md").write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    sys.exit(main())

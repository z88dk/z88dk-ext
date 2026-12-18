#!/usr/bin/env python3
"""Render the wiki Optshape.md from REPORT.md and the in-repo template.

Each CPU is its own section. Compilers are the columns. A compiler with
no target for that CPU is omitted. A missing task score is an em dash.
Speed scores are the speed preset. Size scores are the minsize preset.
The size index is the slice index of the preset named size.
"""

from __future__ import annotations

import argparse
import importlib.util
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPORT = ROOT / "REPORT.md"
TEMPLATE = ROOT / "wiki" / "Optshape.template.md"

ORDER = ("sccz80", "80cc", "zsdcc", "sdcc", "llvm-z80", "uc80")
# z80 first: it is the CPU every measured compiler targets. 8080 and 8085
# follow, then sm83 (the gbz80 row).
CPUS = ("z80", "8080", "8085", "sm83")
BASE_TASKS = (
    "byte-sum",
    "screen-copy",
    "serial-out",
    "lib-strlen",
    "isort",
    "huffman",
    "rle",
    "switch-op",
    "indirect",
    "word-div",
    "const-div",
    "hist-rmw",
    "stride-store",
    "lib-memcpy",
)
FLOAT_TASKS = ("fadd", "fdiv")
TASKS = BASE_TASKS + FLOAT_TASKS
DASH = "\u2014"
TOKENS = ("@STAMP@", "@CPU_SECTIONS@")


def split_row(line: str) -> list[str]:
    return [part.strip() for part in line.strip().strip("|").split("|")]


def cell_rows(text: str) -> list[dict]:
    """Compiler-cell rows, the same table make_web.cells() reads."""
    rows = []
    for line in text.splitlines():
        if not line.startswith("|"):
            continue
        parts = split_row(line)
        if len(parts) < 12 or parts[0] in {"Compiler", "---"} or parts[0].startswith("---"):
            continue
        compiler, cpu, preset, _flags, task, checksum = parts[:6]
        score = parts[11]
        if task in {"-", ""} or score == "":
            continue
        try:
            float(score)
        except ValueError:
            continue
        rows.append(
            {
                "compiler": compiler,
                "cpu": cpu,
                "preset": preset,
                "task": task,
                "checksum": checksum,
                "score": score,
            }
        )
    return rows


def checksum_fails(text: str) -> int:
    return sum(1 for row in cell_rows(text) if row["checksum"] == "fail")


def section_body(text: str, start: str, end: str) -> str:
    lines = text.splitlines()
    start_at = None
    for index, line in enumerate(lines):
        if line.startswith(start):
            start_at = index + 1
            break
    if start_at is None:
        raise SystemExit(f"REPORT.md has no {start!r} heading")
    end_at = len(lines)
    for index in range(start_at, len(lines)):
        if lines[index].startswith(end):
            end_at = index
            break
    return "\n".join(lines[start_at:end_at])


def parse_indexes(body: str) -> tuple[dict[tuple[str, str, str], str], dict[tuple[str, str], str]]:
    preset: dict[tuple[str, str, str], str] = {}
    balanced: dict[tuple[str, str], str] = {}
    mode = None
    for line in body.splitlines():
        if not line.startswith("|"):
            continue
        parts = split_row(line)
        if not parts or parts[0].startswith("---"):
            continue
        if parts[0] == "Compiler":
            if len(parts) >= 3 and parts[2] == "Balanced":
                mode = "balanced"
            elif len(parts) >= 4 and parts[2] == "Preset":
                mode = "preset"
            else:
                mode = None
            continue
        if mode == "preset" and len(parts) >= 4:
            preset[(parts[0], parts[1], parts[2])] = parts[3]
        elif mode == "balanced" and len(parts) >= 3:
            balanced[(parts[0], parts[1])] = parts[2]
    return preset, balanced


def score_map(rows: list[dict]) -> dict[tuple[str, str, str, str], str]:
    return {(row["compiler"], row["cpu"], row["preset"], row["task"]): row["score"] for row in rows}


def render_table(header: list[str], rows: list[list[str]], numeric_from: int) -> str:
    separator = ["---:" if index >= numeric_from else "---" for index in range(len(header))]
    lines = [
        "| " + " | ".join(header) + " |",
        "| " + " | ".join(separator) + " |",
    ]
    for row in rows:
        if len(row) != len(header):
            raise SystemExit("wiki table row does not match its header")
        lines.append("| " + " | ".join(row) + " |")
    return "\n".join(lines)


def index_maps(text: str) -> tuple[dict, dict, dict, dict]:
    slice_body = section_body(text, "## Slice index", "## Float index")
    float_body = section_body(text, "## Float index", "## ")
    slice_preset, slice_balanced = parse_indexes(slice_body)
    float_preset, float_balanced = parse_indexes(float_body)
    return slice_preset, slice_balanced, float_preset, float_balanced


def compilers_for(
    cpu: str,
    scores: dict[tuple[str, str, str, str], str],
    slice_preset: dict,
    slice_balanced: dict,
) -> list[str]:
    """Compilers that measured this CPU. A compiler with no target is omitted."""
    found = []
    for compiler in ORDER:
        if (compiler, cpu) in slice_balanced:
            found.append(compiler)
            continue
        if any((compiler, cpu, preset) in slice_preset for preset in ("speed", "size")):
            found.append(compiler)
            continue
        if any((compiler, cpu, preset, task) in scores for preset in ("speed", "minsize", "size") for task in TASKS):
            found.append(compiler)
    return found


def has_float(cpu: str, compilers: list[str], scores: dict, float_preset: dict, float_balanced: dict) -> bool:
    if any((compiler, cpu) in float_balanced for compiler in compilers):
        return True
    if any((compiler, cpu, preset) in float_preset for compiler in compilers for preset in ("speed", "size")):
        return True
    return any(
        (compiler, cpu, preset, task) in scores
        for compiler in compilers
        for preset in ("speed", "minsize")
        for task in FLOAT_TASKS
    )


def show(value: str | None) -> str:
    return value if value else DASH


def task_table(compilers: list[str], cpu: str, preset: str, tasks: tuple[str, ...], scores: dict) -> str:
    header = ["Task", *compilers]
    rows = []
    for task in tasks:
        rows.append([task, *[show(scores.get((compiler, cpu, preset, task))) for compiler in compilers]])
    return render_table(header, rows, 1)


def cpu_sections(text: str, scores: dict[tuple[str, str, str, str], str]) -> str:
    slice_preset, slice_balanced, float_preset, float_balanced = index_maps(text)
    blocks = []
    for cpu in CPUS:
        compilers = compilers_for(cpu, scores, slice_preset, slice_balanced)
        if not compilers:
            continue
        floats = has_float(cpu, compilers, scores, float_preset, float_balanced)
        tasks = BASE_TASKS + (FLOAT_TASKS if floats else ())
        lines = [f"## {cpu}", ""]
        if cpu == "sm83":
            lines.append(
                "sm83 is the gbz80 row. Measured cells use `zcc +gb`, `z80asm -mgbz80` and `ticks -mgbz80`."
            )
            lines.append("")
        lines.append("### Indexes")
        lines.append("")
        header = ["Compiler", "Speed index", "Size index", "Balanced"]
        if floats:
            header.extend(["Float speed", "Float size", "Float balanced"])
        rows = []
        for compiler in compilers:
            row = [
                compiler,
                show(slice_preset.get((compiler, cpu, "speed"))),
                show(slice_preset.get((compiler, cpu, "size"))),
                show(slice_balanced.get((compiler, cpu))),
            ]
            if floats:
                row.extend(
                    [
                        show(float_preset.get((compiler, cpu, "speed"))),
                        show(float_preset.get((compiler, cpu, "size"))),
                        show(float_balanced.get((compiler, cpu))),
                    ]
                )
            rows.append(row)
        lines.append(render_table(header, rows, 1))
        lines.append("")
        lines.append("### Speed preset")
        lines.append("")
        lines.append(task_table(compilers, cpu, "speed", tasks, scores))
        lines.append("")
        lines.append("### Size preset")
        lines.append("")
        lines.append("Minsize scores. The size index above is the size preset, not minsize.")
        lines.append("")
        lines.append(task_table(compilers, cpu, "minsize", tasks, scores))
        blocks.append("\n".join(lines))
    if not blocks:
        raise SystemExit("REPORT.md produced no per-CPU wiki sections")
    return "\n\n".join(blocks)


def stamp_label(data: dict) -> str:
    path = ROOT / "tools" / "stamps.py"
    spec = importlib.util.spec_from_file_location("optshape_stamps", path)
    if spec is None or spec.loader is None:
        raise SystemExit(f"cannot load {path}")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.short_stamps(data)


def stamp_line(date: str, stamps_path: Path | None) -> str:
    if stamps_path is None:
        return f"Generated {date} UTC from REPORT.md. No versions file was passed."
    import json

    data = json.loads(stamps_path.read_text())
    if not isinstance(data, dict):
        raise SystemExit(f"{stamps_path} is not a stamps object")
    return f"Generated {date} UTC. {stamp_label(data)}."


def render(report_text: str, template: str, date: str, stamps_path: Path | None) -> str:
    for token in TOKENS:
        if token not in template:
            raise SystemExit(f"template is missing {token}")
    scores = score_map(cell_rows(report_text))
    page = template
    page = page.replace("@STAMP@", stamp_line(date, stamps_path))
    page = page.replace("@CPU_SECTIONS@", cpu_sections(report_text, scores))
    leftover = [token for token in TOKENS if token in page]
    if leftover:
        raise SystemExit(f"unreplaced template tokens: {', '.join(leftover)}")
    if not page.endswith("\n"):
        page += "\n"
    return page


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Render the optshape wiki page.")
    parser.add_argument("--report", type=Path, default=REPORT)
    parser.add_argument("--template", type=Path, default=TEMPLATE)
    parser.add_argument("--stamps", type=Path)
    parser.add_argument("--date", help="UTC date YYYY-MM-DD. Default: today.")
    parser.add_argument("--output", type=Path, help="write the page here (default: stdout)")
    parser.add_argument("--count-checksum-fails", action="store_true")
    args = parser.parse_args(argv)

    if not args.report.is_file():
        raise SystemExit(f"no {args.report}")
    report_text = args.report.read_text()
    if args.count_checksum_fails:
        print(checksum_fails(report_text))
        return 0
    if not args.template.is_file():
        raise SystemExit(f"no {args.template}")
    date = args.date or datetime.now(timezone.utc).strftime("%Y-%m-%d")
    page = render(report_text, args.template.read_text(), date, args.stamps)
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(page)
        print(f"wrote {args.output}")
    else:
        sys.stdout.write(page)
    return 0


if __name__ == "__main__":
    sys.exit(main())

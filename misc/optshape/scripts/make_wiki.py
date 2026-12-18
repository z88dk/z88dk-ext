#!/usr/bin/env python3
"""Render the wiki Optshape.md from REPORT.md and the in-repo template.

The score grids follow the current wiki page: speed scores are the speed
preset, and the size-score grid is the minsize preset (the radar's size
row). The size index column is the slice index of the preset named size,
which is the column the wiki already publishes.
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
CPUS = ("z80", "8080", "8085")
TASKS = (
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
    "fadd",
    "fdiv",
)
TOKENS = ("@STAMP@", "@SUMMARY_TABLE@", "@SPEED_TABLE@", "@SIZE_TABLE@")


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


def summary_table(text: str) -> str:
    slice_body = section_body(text, "## Slice index", "## Float index")
    float_body = section_body(text, "## Float index", "## ")
    slice_preset, slice_balanced = parse_indexes(slice_body)
    float_preset, float_balanced = parse_indexes(float_body)
    header = [
        "Compiler",
        "CPU",
        "Speed index",
        "Size index",
        "Balanced",
        "Float speed",
        "Float size",
        "Float balanced",
    ]
    rows = []
    for compiler in ORDER:
        for cpu in CPUS:
            speed = slice_preset.get((compiler, cpu, "speed"))
            size = slice_preset.get((compiler, cpu, "size"))
            if speed is None and size is None:
                continue
            rows.append(
                [
                    compiler,
                    cpu,
                    speed or "",
                    size or "",
                    slice_balanced.get((compiler, cpu), ""),
                    float_preset.get((compiler, cpu, "speed"), ""),
                    float_preset.get((compiler, cpu, "size"), ""),
                    float_balanced.get((compiler, cpu), ""),
                ]
            )
    if not rows:
        raise SystemExit("REPORT.md slice index produced no wiki rows")
    return render_table(header, rows, 2)


def score_table(scores: dict[tuple[str, str, str, str], str], preset: str) -> str:
    header = ["Compiler", "CPU", *TASKS]
    rows = []
    for compiler in ORDER:
        for cpu in CPUS:
            if not any((compiler, cpu, preset, task) in scores for task in TASKS):
                continue
            rows.append([compiler, cpu, *[scores.get((compiler, cpu, preset, task), "") for task in TASKS]])
    if not rows:
        raise SystemExit(f"REPORT.md has no {preset} scores")
    return render_table(header, rows, 2)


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
    page = page.replace("@SUMMARY_TABLE@", summary_table(report_text))
    page = page.replace("@SPEED_TABLE@", score_table(scores, "speed"))
    page = page.replace("@SIZE_TABLE@", score_table(scores, "minsize"))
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

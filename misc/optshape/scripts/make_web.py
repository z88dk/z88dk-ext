#!/usr/bin/env python3
"""Draw the optshape radar from REPORT.md.

The speed row is the speed preset. The size row is the minsize preset,
which is the row the wiki diagram uses. Scores are percent of the
hand-lowered reference. A missing cell is not drawn.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPORT = ROOT / "REPORT.md"
SVG = ROOT / "optshape.svg"
SVG_Z80 = ROOT / "optshape-z80.svg"

COLOURS = {
    "sccz80": "#d1242f",
    "80cc": "#0969da",
    "zsdcc": "#8250df",
    "sdcc": "#1a7f37",
    "llvm-z80": "#bf8700",
    "uc80": "#0a7ea4",
}
ORDER = ("sccz80", "80cc", "zsdcc", "sdcc", "llvm-z80", "uc80")
CPUS = ("z80", "8080", "8085", "sm83")
PANELS = (("speed", "speed preset"), ("minsize", "minsize preset"))


def cells(text: str) -> tuple[list[str], dict[tuple[str, str, str], dict[str, float]]]:
    """Task order, then (compiler, cpu, preset) -> task -> score."""
    tasks: list[str] = []
    seen: set[str] = set()
    out: dict[tuple[str, str, str], dict[str, float]] = {}
    for line in text.splitlines():
        if not line.startswith("|"):
            continue
        parts = [part.strip() for part in line.strip().strip("|").split("|")]
        if len(parts) < 12 or parts[0] in {"Compiler", "---"}:
            continue
        compiler, cpu, preset, _flags, task = parts[:5]
        score = parts[11]
        if task in {"-", ""} or not score:
            continue
        try:
            value = float(score)
        except ValueError:
            continue
        if task not in seen:
            seen.add(task)
            tasks.append(task)
        out.setdefault((compiler, cpu, preset), {})[task] = value
    return tasks, out


def polar(cx: float, cy: float, radius: float, index: int, count: int) -> tuple[float, float]:
    angle = -math.pi / 2 + (2 * math.pi * index / count)
    return cx + radius * math.cos(angle), cy + radius * math.sin(angle)


def fmt(x: float, y: float) -> str:
    return f"{x:.1f},{y:.1f}"


def radar(parts: list[str], cx: float, cy: float, radius: float, tasks: list[str], series: list[tuple[str, dict[str, float]]]) -> None:
    count = len(tasks)
    rings = (0.25, 0.5, 0.75, 1.0)
    for scale in rings:
        points = [fmt(*polar(cx, cy, radius * scale, i, count)) for i in range(count)]
        stroke = "#b0b0b0" if scale == 1 else "#e4e4e4"
        width = "1.5" if scale == 1 else "1"
        parts.append(
            f'<polygon points="{" ".join(points)}" fill="none" stroke="{stroke}" stroke-width="{width}"/>'
        )
    for i, task in enumerate(tasks):
        x, y = polar(cx, cy, radius, i, count)
        parts.append(f'<line x1="{cx:.0f}" y1="{cy:.0f}" x2="{x:.1f}" y2="{y:.1f}" stroke="#d4d4d4" stroke-width="1"/>')
        lx, ly = polar(cx, cy, radius + 18, i, count)
        anchor = "start" if lx > cx + 4 else "end" if lx < cx - 4 else "middle"
        parts.append(
            f'<text x="{lx:.1f}" y="{ly:.1f}" text-anchor="{anchor}" font-size="9" fill="#444">{task}</text>'
        )
    for name, scores in series:
        # A missing score (an oracle exception) is a hole in this
        # series' polygon, not a reason to drop the whole series.
        # Points keep their spoke index, so the hole stays in place.
        points = []
        for i, task in enumerate(tasks):
            if task not in scores:
                continue
            reach = max(0.0, min(100.0, scores[task])) / 100.0
            points.append(polar(cx, cy, radius * reach, i, count))
        if not points:
            continue
        colour = COLOURS.get(name, "#555555")
        parts.append(
            f'<polygon points="{" ".join(fmt(x, y) for x, y in points)}" '
            f'fill="{colour}" fill-opacity="0.06" stroke="{colour}" stroke-width="1.8" stroke-linejoin="round"/>'
        )
        for x, y in points:
            parts.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="2.2" fill="{colour}"/>')


def legend(parts: list[str], table: dict, x: int, y: int) -> None:
    legend_x = x
    for name in ORDER:
        if not any(key[0] == name for key in table):
            continue
        colour = COLOURS[name]
        parts.append(
            f'<rect x="{legend_x}" y="{y}" width="14" height="14" fill="{colour}" fill-opacity="0.2" stroke="{colour}" stroke-width="2"/>'
        )
        parts.append(f'<text x="{legend_x + 20}" y="{y + 12}" font-size="13" fill="#1c1c1c">{name}</text>')
        legend_x += 150


def open_svg(width: int, height: int) -> list[str]:
    return [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}" font-family="Helvetica, Arial, sans-serif">',
        f'<rect width="{width}" height="{height}" fill="#ffffff"/>',
    ]


def panel(parts: list[str], cx: float, cy: float, radius: float, tasks: list[str], table: dict, cpu: str, preset: str, title: str) -> None:
    parts.append(
        f'<text x="{cx:.0f}" y="{cy - radius - 36:.0f}" text-anchor="middle" font-size="16" font-weight="bold" fill="#1c1c1c">{title}</text>'
    )
    series = []
    for name in ORDER:
        scores = table.get((name, cpu, preset))
        if scores:
            series.append((name, scores))
    radar(parts, cx, cy, radius, tasks, series)


def render(report: Path, dest: Path) -> None:
    tasks, table = cells(report.read_text())
    if not tasks:
        raise SystemExit(f"{report} has no scored cells")
    # Four CPUs on a 600-pixel pitch. The last centre is origin_x + 3*pitch,
    # and a spoke label needs about 110 pixels past the ring.
    width, height = 2460, 1240
    pitch_x, pitch_y = 600, 520
    # Centres sit below the caption and the legend so spoke labels do not
    # cross either line.
    origin_x, origin_y = 310, 340
    radius = 150
    title_x = width // 2
    parts = open_svg(width, height)
    parts.extend([
        f'<text x="{title_x}" y="32" text-anchor="middle" font-size="21" font-weight="bold" fill="#1c1c1c">optshape: compiler lowering score, percent of the hand-lowered optimum</text>',
        f'<text x="{title_x}" y="54" text-anchor="middle" font-size="12" fill="#555">100 = matched the reviewed hand-lowered reference for that task and CPU. Outer edge = 100%. Rings at 25, 50, 75, 100%.</text>',
        f'<text x="{title_x}" y="74" text-anchor="middle" font-size="11" fill="#666">Speed row = speed preset. Size row = minsize preset. A compiler with no target for a CPU is absent from that web. sdcc, llvm-z80 and uc80 are z80 only. zsdcc is z80 and sm83.</text>',
    ])
    legend(parts, table, 180, 88)
    for row, (preset, title) in enumerate(PANELS):
        for col, cpu in enumerate(CPUS):
            cx = origin_x + col * pitch_x
            cy = origin_y + row * pitch_y
            panel(parts, cx, cy, radius, tasks, table, cpu, preset, f"{cpu} — {title}")
    parts.append("</svg>")
    dest.write_text("\n".join(parts) + "\n")


def render_z80(report: Path, dest: Path) -> None:
    """Two z80 webs: speed preset on the left, minsize (the size web) on the right."""
    tasks, table = cells(report.read_text())
    if not tasks:
        raise SystemExit(f"{report} has no scored cells")
    width, height = 1240, 700
    radius = 150
    cy = 400
    parts = open_svg(width, height)
    parts.extend([
        '<text x="620" y="32" text-anchor="middle" font-size="21" font-weight="bold" fill="#1c1c1c">optshape z80: speed and size, percent of the hand-lowered optimum</text>',
        '<text x="620" y="54" text-anchor="middle" font-size="12" fill="#555">100 = matched the reviewed hand-lowered reference. Outer edge = 100%. Rings at 25, 50, 75, 100%.</text>',
        '<text x="620" y="74" text-anchor="middle" font-size="11" fill="#666">Left web = speed preset. Right web = minsize preset, the size row of the main radar. z80 only.</text>',
    ])
    legend(parts, table, 170, 88)
    for col, (preset, title) in enumerate((("speed", "z80 — speed preset"), ("minsize", "z80 — minsize preset"))):
        panel(parts, 320 + col * 600, cy, radius, tasks, table, "z80", preset, title)
    parts.append("</svg>")
    dest.write_text("\n".join(parts) + "\n")


def main() -> int:
    if not REPORT.is_file():
        print(f"no {REPORT}", file=sys.stderr)
        return 1
    render(REPORT, SVG)
    render_z80(REPORT, SVG_Z80)
    print(f"wrote {SVG}")
    print(f"wrote {SVG_Z80}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Compiler stamps for the daily optshape run.

Equal stamps skip prove and publish unless force is set. The ext-commit
stamp is the newest commit not authored by github-actions[bot], so the
daily report refresh does not count as a new benchmark. --stamps reads a
file instead of probing compilers, so the comparison runs without docker
or a network.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

STAMP_KEYS = (
    "z88dk-image",
    "z88dk-version",
    "llvm-z80",
    "sdcc",
    "uc80",
    "um80",
    "uc_core",
    "upeepz80",
    "ticks-pin",
    "z80asm-pin",
    "ext-commit",
)

PIN = Path(__file__).resolve().parent / "z88dk-host.commit"

# Author of the report refresh on master. The publish step sets this name.
GITHUB_ACTIONS_BOT = "github-actions[bot]"


def dump_stamps(data: dict) -> str:
    ordered = {key: data[key] for key in STAMP_KEYS}
    return json.dumps(ordered, indent=2) + "\n"


def canonical(data: dict) -> dict:
    return {key: data.get(key) for key in STAMP_KEYS}


def should_run(current: dict, previous: dict | None, force: bool) -> bool:
    """True when prove and publish should run."""
    if force:
        return True
    if previous is None:
        return True
    return canonical(current) != canonical(previous)


def load_stamps(path: Path) -> dict | None:
    if not path.is_file():
        return None
    # A missing or unreadable file means the last publish is unknown, so
    # the daily job runs instead of failing closed until a person edits it.
    try:
        data = json.loads(path.read_text())
    except (json.JSONDecodeError, UnicodeDecodeError):
        return None
    if not isinstance(data, dict):
        raise SystemExit(f"{path} is not a stamps object")
    return {str(key): "" if value is None else str(value) for key, value in data.items()}


def short_stamps(data: dict) -> str:
    """One-line label for commit subjects."""
    z88dk = data.get("z88dk-version") or data.get("z88dk-image") or "unknown"
    llvm = data.get("llvm-z80") or "unknown"
    sdcc = str(data.get("sdcc") or "unknown")
    if len(sdcc) > 12:
        sdcc = sdcc[:12]
    uc80 = data.get("uc80") or "unknown"
    return f"z88dk {z88dk}, llvm-z80 {llvm}, sdcc {sdcc}, uc80 {uc80}"


def _run_text(argv: list[str]) -> str:
    proc = subprocess.run(argv, text=True, capture_output=True)
    return (proc.stdout or "") + (proc.stderr or "")


def collect_z88dk_image() -> str:
    image = os.environ.get("Z88DK_IMAGE", "z88dk/z88dk:latest")
    proc = subprocess.run(
        ["docker", "inspect", "--format", "{{index .RepoDigests 0}}", image],
        text=True,
        capture_output=True,
    )
    if proc.returncode != 0:
        raise SystemExit(f"docker inspect failed for {image}\n{proc.stderr}")
    digest = proc.stdout.strip()
    if not digest or digest == "<no value>":
        raise SystemExit(f"{image} has no RepoDigest; pull it before collecting stamps")
    return digest


def collect_z88dk_version() -> str:
    text = _run_text(["zcc"])
    match = re.search(r"z88dk Cross-C Compiler - (\S+)", text)
    if not match:
        raise SystemExit(f"zcc did not report a z88dk version\n{text}")
    return match.group(1)


def collect_llvm() -> str:
    env = os.environ.get("LLVM_Z80_BIN") or os.environ.get("OPTSHAPE_LLVM")
    if env:
        path = Path(env)
        clang = path if path.is_file() else path / "clang"
    else:
        found = shutil.which("clang")
        clang = Path(found) if found else None
    if clang is None or not clang.is_file():
        raise SystemExit("llvm-z80 clang not found (set LLVM_Z80_BIN)")
    line = _run_text([str(clang), "--version"]).splitlines()
    if not line:
        raise SystemExit("clang --version produced no text")
    match = re.search(r"clang version (\S+)(?: \(\S+ ([0-9a-f]{12}))?", line[0])
    if not match:
        raise SystemExit(f"unrecognised clang version: {line[0]}")
    return " ".join(group for group in match.groups() if group)


def collect_sdcc_sha() -> str:
    env = os.environ.get("OPTSHAPE_SDCC_SHA", "").strip()
    if env:
        return env
    checkout = Path("sdcc-src")
    if checkout.exists():
        proc = subprocess.run(
            ["git", "-C", str(checkout), "rev-parse", "HEAD"],
            text=True,
            capture_output=True,
        )
        if proc.returncode == 0:
            return proc.stdout.strip()
    raise SystemExit("SDCC trunk SHA is not set (OPTSHAPE_SDCC_SHA or ./sdcc-src)")


def collect_uc80() -> dict[str, str]:
    exe = shutil.which("uc80")
    if not exe:
        raise SystemExit("uc80 is not on PATH")
    bindir = Path(exe).resolve().parent
    python = bindir / "python3"
    if not python.is_file():
        python = bindir / "python"
    if not python.is_file():
        python = Path(sys.executable)
    code = (
        "import importlib.metadata as m, json\n"
        "names = ('uc80', 'um80', 'uc_core', 'upeepz80')\n"
        "print(json.dumps({name: m.version(name) for name in names}))\n"
    )
    proc = subprocess.run([str(python), "-c", code], text=True, capture_output=True)
    if proc.returncode != 0:
        raise SystemExit(f"uc80 version probe failed\n{proc.stderr}")
    data = json.loads(proc.stdout)
    return {name: str(data[name]) for name in ("uc80", "um80", "uc_core", "upeepz80")}


def collect_pins() -> tuple[str, str]:
    pin = PIN.read_text().strip()
    # ticks and z80asm are built from this one commit.
    return pin, pin


def newest_non_bot(records: list[tuple[str, str]]) -> str | None:
    """First sha whose author is not the report-refresh bot.

    records is newest first, as `git log` prints it. Each item is
    (sha, author name).
    """
    for sha, author in records:
        if author != GITHUB_ACTIONS_BOT:
            return sha
    return None


def _git_text(repo: Path, *args: str, check: bool = True) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["git", "-C", str(repo), *args],
        text=True,
        capture_output=True,
        check=check,
    )


def _commit_log(repo: Path) -> list[tuple[str, str]]:
    proc = _git_text(repo, "log", "--format=%H%x09%an")
    records = []
    for line in proc.stdout.splitlines():
        if "\t" not in line:
            continue
        sha, author = line.split("\t", 1)
        records.append((sha, author))
    return records


def _shallow(repo: Path) -> bool:
    proc = _git_text(repo, "rev-parse", "--is-shallow-repository")
    return proc.stdout.strip() == "true"


def collect_ext_head(repo: Path | None = None) -> str:
    """Newest z88dk-ext commit that can change a measurement.

    The publish step commits REPORT.md and the two SVGs with author
    github-actions[bot]. That commit changes HEAD, and ext-commit is a
    stamp. Following the bot commit would make the next scheduled run
    prove again, write another bot commit, and never stop. The stamp
    stays on the newest other author. That bot commit is only the
    generated report and diagrams, so the measurements at the parent
    are the ones the next run would repeat.

    The walk uses the author name, not the committer. A human commit
    that the bot merely commits still counts.

    actions/checkout fetches with depth 1. After a bot commit, that one
    commit is the bot and its parent is not in the checkout. A shallow
    repository is deepened until a non-bot author appears.

    GitHub does not start a workflow from a push authenticated with the
    run's own GITHUB_TOKEN. This workflow has no push trigger, so that
    rule does not stop the next cron from reading the new HEAD. It is a
    backstop if a push trigger is added later. The author exclusion is
    the mechanism that keeps the stamp stable.
    """
    repo = PIN.parent if repo is None else repo
    seen = -1
    while True:
        records = _commit_log(repo)
        found = newest_non_bot(records)
        if found:
            return found
        if not _shallow(repo):
            raise SystemExit(
                "z88dk-ext history has no commit that is not authored by "
                "github-actions[bot]"
            )
        if len(records) == seen:
            raise SystemExit(
                "deepening the shallow checkout added no commits, and every "
                "fetched commit is authored by github-actions[bot]"
            )
        seen = len(records)
        proc = _git_text(repo, "fetch", "--deepen=50", check=False)
        if proc.returncode != 0:
            raise SystemExit(
                "could not deepen the shallow checkout to find a non-bot "
                f"z88dk-ext commit\n{proc.stderr}"
            )


def collect() -> dict:
    uc80 = collect_uc80()
    ticks_pin, z80asm_pin = collect_pins()
    return {
        "z88dk-image": collect_z88dk_image(),
        "z88dk-version": collect_z88dk_version(),
        "llvm-z80": collect_llvm(),
        "sdcc": collect_sdcc_sha(),
        "uc80": uc80["uc80"],
        "um80": uc80["um80"],
        "uc_core": uc80["uc_core"],
        "upeepz80": uc80["upeepz80"],
        "ticks-pin": ticks_pin,
        "z80asm-pin": z80asm_pin,
        "ext-commit": collect_ext_head(),
    }


def force_requested(flag: bool) -> bool:
    if flag:
        return True
    return os.environ.get("FORCE", "").strip().lower() in {"1", "true", "yes"}


def write_github_output(run: bool) -> None:
    path = os.environ.get("GITHUB_OUTPUT")
    if not path:
        return
    with open(path, "a", encoding="utf-8") as handle:
        handle.write(f"run={'true' if run else 'false'}\n")


def emit_decision(current: dict, run: bool) -> None:
    sys.stdout.write(dump_stamps(current))
    if run:
        print("optshape: stamps changed or force set; prove will run")
    else:
        print(
            "::notice::No compiler stamp and no non-bot z88dk-ext commit "
            "changed since the last published optshape run. Skipping prove "
            "and publish."
        )
    write_github_output(run)


def self_test() -> int:
    base = {key: f"v-{key}" for key in STAMP_KEYS}
    base["uc80"] = "0.10.6"
    base["z88dk-image"] = "z88dk/z88dk@sha256:aaa"
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        previous_path = root / "versions.json"
        current_path = root / "current.json"
        missing = root / "no-such" / "versions.json"
        previous_path.write_text(dump_stamps(base))
        current_path.write_text(dump_stamps(base))
        previous = load_stamps(previous_path)
        current = load_stamps(current_path)
        if should_run(current, previous, False):
            raise SystemExit("self-test: equal stamps did not skip")
        print("equal => skip")

        changed = dict(base)
        changed["uc80"] = "0.10.7"
        current_path.write_text(dump_stamps(changed))
        if not should_run(load_stamps(current_path), previous, False):
            raise SystemExit("self-test: differing uc80 did not run")
        print("differing uc80 => run")

        changed = dict(base)
        changed["z88dk-image"] = "z88dk/z88dk@sha256:bbb"
        current_path.write_text(dump_stamps(changed))
        if not should_run(load_stamps(current_path), previous, False):
            raise SystemExit("self-test: differing z88dk digest did not run")
        print("differing z88dk digest => run")

        if load_stamps(missing) is not None:
            raise SystemExit("self-test: missing file was loaded")
        if not should_run(previous, load_stamps(missing), False):
            raise SystemExit("self-test: missing file did not run")
        print("missing file => run")

        corrupt = root / "corrupt.json"
        corrupt.write_text("{corrupt")
        if load_stamps(corrupt) is not None:
            raise SystemExit("self-test: corrupt file was loaded")
        if not should_run(previous, load_stamps(corrupt), False):
            raise SystemExit("self-test: corrupt file did not run")
        print("corrupt file => run")

        if not should_run(previous, previous, True):
            raise SystemExit("self-test: force did not run")

        # The file argument is what a caller passes instead of probing.
        decision = should_run(load_stamps(current_path), load_stamps(previous_path), False)
        if not decision:
            raise SystemExit("self-test: --stamps file compare dropped the digest change")

        bot = GITHUB_ACTIONS_BOT
        if newest_non_bot([("bbbb", bot), ("aaaa", "Ada Lovelace")]) != "aaaa":
            raise SystemExit("self-test: bot on top of the log did not keep the parent")
        if newest_non_bot([("cccc", "Ada Lovelace"), ("bbbb", bot), ("aaaa", "Grace Hopper")]) != "cccc":
            raise SystemExit("self-test: newest non-bot commit was not chosen")
        if newest_non_bot([("bbbb", bot)]) is not None:
            raise SystemExit("self-test: an all-bot log returned a commit")
        print("bot on top of the log => parent")

        def ext_commit(ext: Path, author: str, email: str, message: str, body: str,
                       committer: str | None = None, committer_email: str | None = None) -> str:
            (ext / "tree.txt").write_text(body)
            env = os.environ.copy()
            env["GIT_AUTHOR_NAME"] = author
            env["GIT_AUTHOR_EMAIL"] = email
            env["GIT_COMMITTER_NAME"] = author if committer is None else committer
            env["GIT_COMMITTER_EMAIL"] = email if committer_email is None else committer_email
            for args in (["add", "tree.txt"], ["commit", "-q", "-m", message]):
                proc = subprocess.run(
                    ["git", "-C", str(ext), *args],
                    text=True,
                    capture_output=True,
                    env=env,
                )
                if proc.returncode != 0:
                    raise SystemExit(f"self-test: git {' '.join(args)} failed\n{proc.stderr}")
            proc = subprocess.run(
                ["git", "-C", str(ext), "rev-parse", "HEAD"],
                text=True,
                capture_output=True,
                check=True,
            )
            return proc.stdout.strip()

        ext = root / "ext"
        ext.mkdir()
        init = subprocess.run(
            ["git", "-C", str(ext), "init", "-q", "-b", "master"],
            text=True,
            capture_output=True,
        )
        if init.returncode != 0:
            raise SystemExit(f"self-test: git init failed\n{init.stderr}")
        human = ext_commit(ext, "Ada Lovelace", "ada@example.com", "measure", "v1\n")
        if collect_ext_head(ext) != human:
            raise SystemExit("self-test: ext-commit on a human tip was not that commit")
        bot_email = "41898282+github-actions[bot]@users.noreply.github.com"
        bot_tip = ext_commit(
            ext,
            bot,
            bot_email,
            "optshape: refresh report and diagrams (2026-12-19; test)",
            "report\n",
        )
        if bot_tip == human:
            raise SystemExit("self-test: bot commit did not move HEAD")
        # The lamp: a bot commit on top leaves the stamp on the parent.
        if collect_ext_head(ext) != human:
            raise SystemExit("self-test: bot commit on top changed ext-commit")
        print("bot commit on top => ext-commit unchanged")

        shallow = root / "shallow"
        cloned = subprocess.run(
            ["git", "clone", "-q", "--depth", "1", f"file://{ext}", str(shallow)],
            text=True,
            capture_output=True,
        )
        if cloned.returncode != 0:
            raise SystemExit(f"self-test: shallow clone failed\n{cloned.stderr}")
        detached = subprocess.run(
            ["git", "-C", str(shallow), "checkout", "-q", "--detach", "HEAD"],
            text=True,
            capture_output=True,
        )
        if detached.returncode != 0:
            raise SystemExit(f"self-test: detach failed\n{detached.stderr}")
        if _commit_log(shallow) != [(bot_tip, bot)]:
            raise SystemExit("self-test: shallow clone was not a single bot commit")
        if collect_ext_head(shallow) != human:
            raise SystemExit("self-test: shallow bot tip did not deepen to the parent")
        print("shallow bot tip => ext-commit is the parent")

        later = ext_commit(ext, "Ada Lovelace", "ada@example.com", "measure again", "v2\n")
        if collect_ext_head(ext) != later:
            raise SystemExit("self-test: a newer human commit did not move ext-commit")
        print("newer human commit => ext-commit moves")

        # Author is the criterion. A bot committer does not hide a human author.
        authored = ext_commit(
            ext,
            "Ada Lovelace",
            "ada@example.com",
            "bot committed a human change",
            "v3\n",
            committer=bot,
            committer_email=bot_email,
        )
        if collect_ext_head(ext) != authored:
            raise SystemExit("self-test: a human author committed by the bot was skipped")
        print("human author, bot committer => ext-commit moves")
    print("stamps self-test passed")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Compare optshape compiler stamps.")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--check", metavar="PREVIOUS", help="versions.json from the data branch")
    parser.add_argument("--stamps", metavar="FILE", help="stamps to compare, instead of probing")
    parser.add_argument("--write", metavar="FILE", help="write the current stamps here")
    parser.add_argument("--short", metavar="FILE", help="print a one-line stamp label")
    parser.add_argument("--force", action="store_true")
    args = parser.parse_args(argv)

    if args.self_test:
        return self_test()
    if args.short:
        data = load_stamps(Path(args.short))
        if data is None:
            raise SystemExit(f"no stamps file {args.short}")
        print(short_stamps(data))
        return 0
    if not args.check and not args.write:
        raise SystemExit("pass --check PREVIOUS, --write FILE, or --self-test")

    if args.stamps:
        current = load_stamps(Path(args.stamps))
        if current is None:
            raise SystemExit(f"no stamps file {args.stamps}")
    else:
        current = collect()
    missing = [key for key in STAMP_KEYS if key not in current]
    if missing:
        raise SystemExit(f"stamps are missing {', '.join(missing)}")

    if args.write:
        Path(args.write).write_text(dump_stamps(current))
    if args.check:
        previous = load_stamps(Path(args.check))
        run = should_run(current, previous, force_requested(args.force))
        emit_decision(current, run)
    return 0


if __name__ == "__main__":
    sys.exit(main())

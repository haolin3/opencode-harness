#!/usr/bin/env python3
"""prose-lint.py -- flag wording that marks text as agent-written, with replacements.

Reads tab-separated patterns from ../prose-terms.tsv (override with --terms).
Fenced code, inline code, links, and quoted text ("...", \u201c...\u201d, \u300c...\u300d) are skipped
so a passage discussing a phrase is not flagged for it.

Usage:
  python prose-lint.py [--scope all|reply|text] [--terms PATH] FILE...
  python prose-lint.py -     # read from stdin

Exit codes:
  0  no hits
  1  one or more hits printed as path:line: match -> advice
  2  invalid arguments or unreadable input
"""
from __future__ import annotations

import argparse
import os
import re
import sys
from pathlib import Path

DEFAULT_TERMS = Path(os.path.realpath(__file__)).parents[1] / "prose-terms.tsv"
FENCE = re.compile(r"^\s*(```|~~~)")
SKIP_SPANS = re.compile(
    r"`[^`\n]*`|\"[^\"\n]*\"|\u201c[^\u201d\n]*\u201d|\u300c[^\u300d\n]*\u300d|\]\([^)\n]*\)"
)


def configure_stdio() -> None:
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            try:
                stream.reconfigure(encoding="utf-8", errors="replace")
            except Exception:
                pass


def load_terms(terms_path: Path, scope: str) -> list[tuple[re.Pattern[str], str, str]]:
    terms: list[tuple[re.Pattern[str], str, str]] = []
    for line in terms_path.read_text(encoding="utf-8").splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        kind, pattern, advice = line.split("\t", 2)
        if scope == "all" or kind == scope:
            terms.append((re.compile(pattern, re.IGNORECASE), advice.strip(), kind))
    return terms


def prose_lines(text: str):
    """Yield (line number, line) outside fenced code, with code and quotes blanked."""
    in_fence = False
    for number, line in enumerate(text.splitlines(), 1):
        if FENCE.match(line):
            in_fence = not in_fence
            continue
        if not in_fence:
            yield number, SKIP_SPANS.sub(lambda m: " " * len(m.group(0)), line)


def find(text: str, terms: list[tuple[re.Pattern[str], str, str]]) -> list[tuple[int, str, str]]:
    hits: list[tuple[int, str, str]] = []
    for number, line in prose_lines(text):
        for pattern, advice, _ in terms:
            for match in pattern.finditer("\n" + line):
                hits.append((number, match.group(0).strip(), advice))
    return hits


def main(argv: list[str]) -> int:
    configure_stdio()
    parser = argparse.ArgumentParser(
        description="Flag agent-dialect wording in finished prose and suggest plain alternatives."
    )
    parser.add_argument(
        "--scope",
        choices=("all", "reply", "text"),
        default="all",
        help="Pattern subset to check (default: all).",
    )
    parser.add_argument(
        "--terms",
        type=Path,
        default=DEFAULT_TERMS,
        help=f"Path to prose-terms.tsv (default: {DEFAULT_TERMS}).",
    )
    parser.add_argument(
        "files",
        nargs="+",
        help='Input files to check, or "-" for stdin.',
    )
    args = parser.parse_args(argv)

    if not args.terms.is_file():
        print(f"error: terms file not found: {args.terms}", file=sys.stderr)
        return 2

    terms = load_terms(args.terms, args.scope)
    found = 0
    for path in args.files:
        if path == "-":
            if hasattr(sys.stdin, "reconfigure"):
                try:
                    sys.stdin.reconfigure(encoding="utf-8", errors="replace")
                except Exception:
                    pass
            text = sys.stdin.read()
        else:
            file_path = Path(path)
            if not file_path.is_file():
                print(f"error: file not found: {path}", file=sys.stderr)
                return 2
            text = file_path.read_text(encoding="utf-8", errors="replace")
        for number, match, advice in find(text, terms):
            print(f"{path}:{number}: {match} -> {advice}")
            found += 1

    return 1 if found else 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))

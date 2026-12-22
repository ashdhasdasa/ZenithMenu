#!/usr/bin/env python3
"""Zenith Menu builder.

Collects src/*.lua in sorted order, checks bracket/block balance,
and writes the single-file build to build/zenith.lua.
"""

import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent
SRC_DIR = ROOT / "src"
OUT_DIR = ROOT / "build"
OUT_FILE = OUT_DIR / "zenith.lua"

HEADER = "-- Zenith Menu (auto-generated build)\n\n"


def strip_code(text: str) -> str:
    """Remove comments and strings so only code remains."""
    out = []
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        if c == "-" and nxt == "-":
            # long comment --[[ ]] or --[=[ ]=]
            j = i + 2
            if j < n and text[j] == "[":
                k = j + 1
                level = 0
                while k < n and text[k] == "=":
                    level += 1
                    k += 1
                if k < n and text[k] == "[":
                    close = "]" + "=" * level + "]"
                    end = text.find(close, k + 1)
                    if end == -1:
                        return "".join(out) + text[i:]
                    out.append("\n" * text.count("\n", i, end + len(close)))
                    i = end + len(close)
                    continue
            end = text.find("\n", i)
            i = n if end == -1 else end
            continue
        if c in "\"'":
            q = c
            i += 1
            while i < n and text[i] != q:
                if text[i] == "\\":
                    i += 1
                if i < n and text[i] == "\n":
                    out.append("\n")
                i += 1
            i += 1
            out.append(" ")
            continue
        if c == "[" and nxt in "[=":
            k = i + 1
            level = 0
            while k < n and text[k] == "=":
                level += 1
                k += 1
            if k < n and text[k] == "[":
                close = "]" + "=" * level + "]"
                end = text.find(close, k + 1)
                if end == -1:
                    return "".join(out) + text[i:]
                out.append("\n" * text.count("\n", i, end + len(close)))
                i = end + len(close)
                continue
        out.append(c)
        i += 1
    return "".join(out)


def check_balance(code: str, name: str):
    pairs = {")": "(", "]": "[", "}": "{"}
    stack = []
    line = 1
    for ch in code:
        if ch == "\n":
            line += 1
        elif ch in "([{":
            stack.append((ch, line))
        elif ch in ")]}":
            if not stack or stack[-1][0] != pairs[ch]:
                raise SystemExit(f"{name}: bracket mismatch at line {line}")
            stack.pop()
    if stack:
        ch, line = stack[-1]
        raise SystemExit(f"{name}: unclosed '{ch}' from line {line}")

    depth = 0
    line = 1
    word = ""
    opens = {"function", "if", "do", "repeat"}
    closes = {"end", "until"}
    for ch in code + " ":
        if ch == "\n":
            line += 1
        if ch.isalnum() or ch == "_":
            word += ch
            continue
        if word in opens:
            depth += 1
        elif word in closes:
            depth -= 1
            if depth < 0:
                raise SystemExit(f"{name}: extra '{word}' at line {line}")
        word = ""
    if depth != 0:
        raise SystemExit(f"{name}: {depth} unclosed block(s) at end of file")


def build() -> int:
    parts = sorted(SRC_DIR.glob("*.lua"))
    if not parts:
        print("src/ has no .lua files", file=sys.stderr)
        return 1

    base_chunks = []
    for path in parts:
        text = path.read_text(encoding="utf-8").replace("\r\n", "\n")
        marker = f"-- ===== src/{path.name} =====\n"
        if not text.startswith(marker):
            text = marker + text
        check_balance(strip_code(text), path.name)
        base_chunks.append(text.rstrip("\n") + "\n")
        print(f"  + src/{path.name} ({len(text.splitlines())} lines)")

    out = HEADER + "\n".join(base_chunks)

    OUT_DIR.mkdir(exist_ok=True)
    OUT_FILE.write_text(out, encoding="utf-8", newline="\n")
    print(f"Built {OUT_FILE} ({OUT_FILE.stat().st_size} bytes, {len(OUT_FILE.read_text(encoding='utf-8').splitlines())} lines)")
    return 0


if __name__ == "__main__":
    raise SystemExit(build())

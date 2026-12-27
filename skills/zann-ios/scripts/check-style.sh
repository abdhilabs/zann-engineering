#!/usr/bin/env bash
# zann-ios mechanical style check for Swift sources.
# Checks: line width (160 display columns; wide CJK/emoji = 2, ZWJ/modifier
# sequences joined, tabs = 4; terminal-width approximation), CRLF line
# endings, trailing whitespace, tabs in indentation, final newline. Requires python3.
# Indentation check flags tabs only; 2-space indent levels are left to the repo formatter.
# Usage: check-style.sh <file-or-dir>...
set -uo pipefail

MAX_WIDTH=160

if [[ $# -eq 0 ]]; then
  echo "usage: $0 <file-or-dir>..." >&2
  exit 2
fi

targets=()
collect() {
  local path="$1"
  if [[ -d "$path" ]]; then
    while IFS= read -r -d '' f; do
      targets+=("$f")
    done < <(find "$path" -type f -name '*.swift' -print0)
  elif [[ -f "$path" ]]; then
    targets+=("$path")
  else
    echo "skip (not found): $path" >&2
  fi
}

for arg in "$@"; do
  collect "$arg"
done

if [[ ${#targets[@]} -eq 0 ]]; then
  echo "no Swift files found" >&2
  exit 2
fi

python3 - "$MAX_WIDTH" "${targets[@]}" <<'PY'
import sys
import unicodedata
from pathlib import Path

max_width = int(sys.argv[1])
files = sys.argv[2:]
findings = []


def display_width(line):
    width = 0
    join_next = False
    for char in line:
        code = ord(char)
        if char == "\t":
            width += 4
        elif char == "\u200d":
            join_next = True
        elif (
            unicodedata.combining(char)
            or 0xFE00 <= code <= 0xFE0F
            or 0x1F3FB <= code <= 0x1F3FF
        ):
            continue
        elif join_next:
            join_next = False
        elif unicodedata.east_asian_width(char) in ("W", "F"):
            width += 2
        else:
            width += 1
    return width


for name in files:
    with Path(name).open(encoding="utf-8", newline="") as handle:
        text = handle.read()
    if "\r" in text:
        findings.append(f"{name}: CRLF line endings (use LF)")
    normalized = text.replace("\r\n", "\n").replace("\r", "\n")
    lines = normalized.split("\n")
    if normalized.endswith("\n"):
        lines.pop()
    for number, line in enumerate(lines, start=1):
        width = display_width(line)
        if width > max_width:
            findings.append(f"{name}:{number}: line is {width} columns (>{max_width})")
        if line != line.rstrip(" \t"):
            findings.append(f"{name}:{number}: trailing whitespace")
        indent = line[: len(line) - len(line.lstrip(" \t"))]
        if "\t" in indent:
            findings.append(f"{name}:{number}: tab indentation (use 2 spaces)")
    if normalized and not normalized.endswith("\n"):
        findings.append(f"{name}: missing newline at end of file")

if findings:
    print("\n".join(findings))
    print(f"fail: {len(findings)} issue(s) in {len(files)} file(s)", file=sys.stderr)
    sys.exit(1)

print(f"clean: {len(files)} file(s)")
PY

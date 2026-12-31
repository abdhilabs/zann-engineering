#!/usr/bin/env bash
# zann-ios mechanical style check for Swift sources.
# Checks: line width (160 display columns; wide CJK/emoji = 2, ZWJ/modifier
# sequences joined, tabs = 4; terminal-width approximation), CRLF line
# endings, trailing whitespace, tabs in indentation, final newline,
# one-line function/initializer/subscript/computed-property bodies,
# one-line guard bodies, and trailing commas in parenthesized call/parameter
# lists. Requires python3.
# Heuristic line checks skip comments and multiline strings; 2-space indent
# levels and full Swift syntax remain the repo formatter's job.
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
import re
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
    attributes = (
        r"@[\w.]+(?:\([^)]*\))?|public|private|internal|fileprivate|open|final|static|class|"
        r"override|mutating|nonmutating|convenience|required|dynamic|lazy|weak|unowned|indirect"
    )
    declaration_body = re.compile(
        rf"^\s*(?:(?:{attributes})\s+)*(?:func|init|subscript)\b[^{{}}]*\{{[^{{}}]*\S[^{{}}]*\}}\s*$"
    )
    property_body = re.compile(
        rf"^\s*(?:(?:{attributes})\s+)*(?:var|let)\b[^={{}}]*\{{[^{{}}]*\S[^{{}}]*\}}\s*$"
    )
    guard_body = re.compile(r"^\s*guard\b.*\belse\s*\{[^{}]*\S[^{}]*\}\s*$")

    def scrub_literals(code):
        return re.sub(r'"(?:\\.|[^"\\])*"', '""', code)

    in_multiline_string = False
    for index, line in enumerate(lines):
        number = index + 1
        width = display_width(line)
        if width > max_width:
            findings.append(f"{name}:{number}: line is {width} columns (>{max_width})")
        if line != line.rstrip(" \t"):
            findings.append(f"{name}:{number}: trailing whitespace")
        indent = line[: len(line) - len(line.lstrip(" \t"))]
        if "\t" in indent:
            findings.append(f"{name}:{number}: tab indentation (use 2 spaces)")
        if line.count('"""') % 2 == 1:
            in_multiline_string = not in_multiline_string
            continue
        if in_multiline_string or line.lstrip().startswith("//"):
            continue
        code = scrub_literals(line)
        if declaration_body.search(code) or property_body.search(code):
            findings.append(f"{name}:{number}: wrap declaration body onto multiple lines")
        if guard_body.search(code):
            findings.append(f"{name}:{number}: wrap guard body onto multiple lines")
        if re.search(r",\s*\)", code):
            findings.append(f"{name}:{number}: trailing comma in call/parameter list")
        if code.rstrip().endswith(","):
            next_index = index + 1
            while next_index < len(lines) and not lines[next_index].strip():
                next_index += 1
            if next_index < len(lines):
                next_code = scrub_literals(lines[next_index]).lstrip()
                if next_code.startswith(")"):
                    findings.append(
                        f"{name}:{number}: trailing comma before closing parenthesis"
                    )
    if normalized and not normalized.endswith("\n"):
        findings.append(f"{name}: missing newline at end of file")

if findings:
    print("\n".join(findings))
    print(f"fail: {len(findings)} issue(s) in {len(files)} file(s)", file=sys.stderr)
    sys.exit(1)

print(f"clean: {len(files)} file(s)")
PY

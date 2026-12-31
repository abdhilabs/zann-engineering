#!/usr/bin/env python3
"""Generate references/rule-index.md from the bundled rule catalog.

Usage: build-rule-index.py [--check]
"""
import argparse
import re
import sys
from pathlib import Path

SKILL_DIR = Path(__file__).resolve().parent.parent
RULES = SKILL_DIR / "rules"
INDEX = SKILL_DIR / "references" / "rule-index.md"
HOUSE_OVERRIDES = {
    "column-width": "Zann house override: 160 columns — see [house-rules.md](house-rules.md).",
    "long-function-invocation": "Zann house override: closing paren own line, no trailing comma in call/declaration lists — see [house-rules.md](house-rules.md).",
    "multi-line-conditions": "Zann house clarification: single-line conditions stay inline — see [house-rules.md](house-rules.md).",
    "trailing-commas": "Zann house override: array/dictionary literals only; never calls/params/tuples — see [house-rules.md](house-rules.md).",
    "wrap-guard-else": "Zann house addition: non-empty guard bodies are multi-line — see [house-rules.md](house-rules.md).",
}


def summarize(text):
    for line in text.splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        stripped = re.sub(r"^[-*+]\s+", "", stripped)
        stripped = stripped.replace("**", "")
        match = re.match(r"(.+?[.!?])(?:\s|$)", stripped)
        sentence = match.group(1) if match else stripped
        if len(sentence) > 140:
            sentence = sentence[:137].rstrip() + "..."
        return sentence.replace("|", "\\|")
    return ""


def render():
    lines = [
        "# Rule index",
        "",
        "Generated from `rules/*.md`; do not edit by hand. Regenerate with",
        "`python3 <skills-dir>/zann-ios/scripts/build-rule-index.py`.",
        "",
        "| Rule | Summary |",
        "| --- | --- |",
    ]
    for path in sorted(RULES.glob("*.md")):
        rule_id = path.stem
        summary = summarize(path.read_text(encoding="utf-8"))
        override = HOUSE_OVERRIDES.get(rule_id)
        if override:
            summary = f"{summary} **{override}**"
        lines.append(f"| [`{rule_id}`](../rules/{rule_id}.md) | {summary} |")
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    content = render()
    if args.check:
        if not INDEX.exists() or INDEX.read_text(encoding="utf-8") != content:
            print("rule index is stale; run scripts/build-rule-index.py")
            sys.exit(1)
        print("rule index up to date")
        return
    INDEX.parent.mkdir(parents=True, exist_ok=True)
    INDEX.write_text(content, encoding="utf-8")
    print(f"wrote {INDEX}")


if __name__ == "__main__":
    main()

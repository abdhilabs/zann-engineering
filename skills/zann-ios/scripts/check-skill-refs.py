#!/usr/bin/env python3
"""Validate zann-ios SKILL.md rule ids against the bundled catalog (rules/).

Exits 1 when a bracketed rule id has no rules/<id>.md file. Also reports how
many catalog rules have no bracketed citation in SKILL.md.
"""
import os
import sys
from pathlib import Path

SKILL_DIR = Path(__file__).resolve().parent.parent
SKILL = SKILL_DIR / "SKILL.md"
RULES = SKILL_DIR / "rules"

text = SKILL.read_text(encoding="utf-8")
catalog = {name[:-3] for name in os.listdir(RULES) if name.endswith(".md")}

referenced = set()
for chunk in text.split("[")[1:]:
    token = chunk.split("]")[0].strip("`")
    if token and token[0].islower() and all(c.isalnum() or c == "-" for c in token):
        referenced.add(token)

missing = sorted(referenced - catalog)
uncited = sorted(catalog - referenced)

print(f"catalog rules: {len(catalog)}")
print(f"bracketed ids referenced: {len(referenced)}")
for item in missing:
    print(f"  MISSING rule file for id: {item}")
print(f"catalog rules without a bracketed citation: {len(uncited)}")
if uncited:
    print("  " + ", ".join(uncited))

if missing:
    sys.exit(1)
print("ok: every referenced id has a rule file")

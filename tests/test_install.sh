#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BASE="$(mktemp -d)"
trap 'rm -rf "$BASE"' EXIT

realpath_py() {
  python3 -c 'import os, sys; print(os.path.realpath(sys.argv[1]))' "$1"
}

sha256_py() {
  python3 -c 'import hashlib, sys; print(hashlib.sha256(open(sys.argv[1], "rb").read()).hexdigest())' "$1"
}

TARGET="$BASE/target"
SKILLS="$BASE/skills"
FRESH="$BASE/fresh"
ENV_SKILLS="$BASE/env-skills"
BLOCKED="$BASE/blocked"
DAMAGED="$BASE/damaged"
REVERSED="$BASE/reversed"
DUPLICATED="$BASE/duplicated"
DIR_AGENTS="$BASE/dir-agents"
DIR_SKILLS="$BASE/dir-skills"
mkdir -p "$TARGET" "$SKILLS" "$FRESH" "$ENV_SKILLS" "$BLOCKED" "$DAMAGED" "$REVERSED" "$DUPLICATED" "$DIR_AGENTS" "$DIR_SKILLS"

printf '# Existing Instructions\n\nKeep this.\n' > "$TARGET/AGENTS.md"
"$ROOT/setup/install.sh" --yes --workspace "$TARGET" --skills-dir "$SKILLS" >/dev/null

skills=()
for skill_dir in "$ROOT"/skills/*/; do
  skills+=("$(basename "$skill_dir")")
done
link_count=$(find "$SKILLS" -mindepth 1 -maxdepth 1 -type l | wc -l | tr -d ' ')
[ "$link_count" -eq "${#skills[@]}" ]
for skill in "${skills[@]}"; do
  [ -L "$SKILLS/$skill" ]
  [ "$(realpath_py "$SKILLS/$skill")" = "$(realpath_py "$ROOT/skills/$skill")" ]
done
python3 - "$ROOT" <<'PY'
import re
import sys
from pathlib import Path

root = Path(sys.argv[1])
documents = {
    "README.md": (root / "README.md").read_text(encoding="utf-8"),
    "templates/agent-instructions.md": (root / "templates" / "agent-instructions.md").read_text(
        encoding="utf-8"
    ),
}
for directory in sorted((root / "skills").iterdir()):
    skill_file = directory / "SKILL.md"
    if not skill_file.is_file():
        continue
    text = skill_file.read_text(encoding="utf-8")
    match = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not match:
        raise SystemExit(f"{directory.name}: missing frontmatter")
    front = {}
    for line in match.group(1).splitlines():
        if ":" in line:
            key, value = line.split(":", 1)
            front[key.strip()] = value.strip()
    if front.get("name") != directory.name:
        raise SystemExit(f"{directory.name}: frontmatter name={front.get('name')!r}")
    description = front.get("description", "")
    if not description.startswith("Use ") or len(description) > 60:
        raise SystemExit(f"{directory.name}: invalid description length/prefix: {description!r}")
    token = re.compile(rf"(?<![A-Za-z0-9_-]){re.escape(directory.name)}(?![A-Za-z0-9_-])")
    for label, doc in documents.items():
        if not token.search(doc):
            raise SystemExit(f"{directory.name}: not listed in {label}")
    for mention in re.findall(r"\bzann-[a-z0-9-]+\b", text):
        if mention not in {d.name for d in (root / "skills").iterdir() if d.is_dir()}:
            raise SystemExit(f"{directory.name}/SKILL.md: unknown skill {mention}")
    refs_dir = directory / "references"
    if refs_dir.is_dir():
        links = {
            f"references/{name}"
            for name in re.findall(r"references/([A-Za-z0-9._-]+\.md)", text)
        }
        refs = {f"references/{path.name}" for path in refs_dir.glob("*.md")}
        missing = sorted(links - refs)
        unused = sorted(refs - links)
        if missing or unused:
            raise SystemExit(f"{directory.name}: missing={missing} unused={unused}")
        if "## Route by task" in text:
            route_match = re.search(r"## Route by task\n(.*?)(?=\n## )", text, re.S)
            route_text = route_match.group(1) if route_match else ""
            for ref in refs:
                if not re.search(rf"^\|[^\n]*`{re.escape(ref)}`", route_text, re.M):
                    raise SystemExit(f"{directory.name}: {ref} is not in the Route by task table")
                if route_text.count(f"`{ref}`") != 1:
                    raise SystemExit(f"{directory.name}: {ref} appears more than once in route table")
        for ref_file in refs_dir.glob("*.md"):
            if ref_file.stat().st_size == 0:
                raise SystemExit(f"{directory.name}: empty reference {ref_file.name}")
            ref_text = ref_file.read_text(encoding="utf-8")
            for token in re.findall(r"\bzann-[a-z0-9-]+\b", ref_text):
                if token not in {d.name for d in (root / "skills").iterdir() if d.is_dir()}:
                    raise SystemExit(f"{directory.name}/{ref_file.name}: unknown skill {token}")
        for ref_file in refs_dir.glob("*.md"):
            ref_text = ref_file.read_text(encoding="utf-8")
            for prefixed, bare in re.findall(
                r"references/([A-Za-z0-9._-]+\.md)|(?<![A-Za-z0-9./_-])([A-Za-z0-9._-]+\.md)",
                ref_text,
            ):
                target = prefixed or bare
                if target in {"SKILL.md", "README.md", "AGENTS.md"}:
                    continue
                if f"references/{target}" not in refs:
                    raise SystemExit(f"{directory.name}/{ref_file.name}: broken reference {target}")
canonical_scope = {
    "zann-ios": "`zann-ios` owns Swift style/language rules",
    "zann-android": "`zann-android` owns Kotlin/Android language, UI, lifecycle, coroutines/Flow, persistence/background, resources/accessibility, testing, security, and performance technique",
    "zann-swiftui": "`zann-swiftui` owns SwiftUI view, navigation, layout, and availability technique",
    "zann-swift-concurrency": "`zann-swift-concurrency` owns isolation, Sendable, task lifetime, and cancellation semantics",
}
architecture_clause = (
    "target repository conventions and `zann-architecture` own architecture and state ownership"
)
for skill_name, scope in canonical_scope.items():
    normalized = " ".join(
        (root / "skills" / skill_name / "SKILL.md").read_text(encoding="utf-8").split()
    ).lower()
    if scope.lower() not in normalized:
        raise SystemExit(f"{skill_name}: missing self-scope statement: {scope}")
    if architecture_clause not in normalized:
        raise SystemExit(f"{skill_name}: missing architecture/state ownership clause")
for path in [root / "README.md", root / "templates" / "agent-instructions.md"]:
    normalized = " ".join(path.read_text(encoding="utf-8").split()).lower()
    if architecture_clause not in normalized:
        raise SystemExit(f"{path}: missing architecture/state ownership clause")
PY
expected_rules=$(ls "$ROOT/skills/zann-ios/rules" | wc -l | tr -d ' ')
actual_rules=$(ls "$SKILLS/zann-ios/rules" | wc -l | tr -d ' ')
[ "$expected_rules" = "$actual_rules" ]
grep -Fq "$expected_rules-rule" "$ROOT/README.md"
python3 "$SKILLS/zann-ios/scripts/check-skill-refs.py" >/dev/null
[ -f "$SKILLS/zann-architecture/references/mvvm-clean-architecture.md" ]
[ -f "$SKILLS/zann-architecture/references/tca-ios.md" ]
[ -f "$SKILLS/zann-architecture/references/mvi-clean-architecture.md" ]
[ -f "$SKILLS/zann-architecture/references/networking.md" ]
[ -f "$SKILLS/zann-architecture/references/sockets-websockets.md" ]
[ -f "$SKILLS/zann-ios/references/rule-index.md" ]
python3 "$SKILLS/zann-ios/scripts/build-rule-index.py" --check >/dev/null
grep -Fq '# Existing Instructions' "$TARGET/AGENTS.md"
grep -Fq '<!-- zann:start -->' "$TARGET/AGENTS.md"
grep -Fq '<!-- zann:end -->' "$TARGET/AGENTS.md"
python3 - "$ROOT/templates/agent-instructions.md" "$TARGET/AGENTS.md" <<'PY'
import sys
from pathlib import Path

template = Path(sys.argv[1]).read_text(encoding="utf-8").strip()
agents = Path(sys.argv[2]).read_text(encoding="utf-8")
managed = f"<!-- zann:start -->\n{template}\n<!-- zann:end -->"
if managed not in agents:
    raise SystemExit("installed AGENTS.md block does not match templates/agent-instructions.md")
PY

if [ -n "${ZANN_BANNED_NAME:-}" ]; then
  python3 - "$ROOT" "$ZANN_BANNED_NAME" <<'PY'
import os
import sys
from pathlib import Path

root, banned = Path(sys.argv[1]), sys.argv[2].lower().encode()
for path in root.rglob("*"):
    if ".git" in path.parts or not path.is_file():
        continue
    try:
        data = path.read_bytes().lower()
    except OSError:
        continue
    if banned in data:
        sys.stderr.write(f"Banned style-guide name found in {path}\n")
        sys.exit(1)
PY
fi

before=$(sha256_py "$TARGET/AGENTS.md")
"$ROOT/setup/install.sh" --yes --workspace "$TARGET" --skills-dir "$SKILLS" >/dev/null
after=$(sha256_py "$TARGET/AGENTS.md")
[ "$before" = "$after" ]

# Fresh workspace without AGENTS.md gets one created.
"$ROOT/setup/install.sh" --yes --workspace "$FRESH" --skills-dir "$SKILLS" >/dev/null
grep -Fq '<!-- zann:start -->' "$FRESH/AGENTS.md"
grep -Fq '<!-- zann:end -->' "$FRESH/AGENTS.md"

# AGENT_SKILLS_DIR is honoured when --skills-dir is absent.
AGENT_SKILLS_DIR="$ENV_SKILLS" "$ROOT/setup/install.sh" --yes --workspace "$FRESH" >/dev/null
[ -L "$ENV_SKILLS/zann-ios" ]

# Refuses to overwrite a real directory at a skill target.
mkdir -p "$BLOCKED/zann-coding"
if "$ROOT/setup/install.sh" --yes --workspace "$FRESH" --skills-dir "$BLOCKED" >/dev/null 2>&1; then
  printf 'Expected install to refuse a non-symlink target\n' >&2
  exit 1
fi

# Refuses to overwrite a regular file at a skill target and rolls back/rejects cleanly.
REGULAR_SKILLS="$BASE/regular-skills"
mkdir -p "$REGULAR_SKILLS"
printf 'keep me\n' > "$REGULAR_SKILLS/zann-coding"
if "$ROOT/setup/install.sh" --yes --workspace "$FRESH" --skills-dir "$REGULAR_SKILLS" >/dev/null 2>&1; then
  printf 'Expected install to refuse a regular file at a skill target\n' >&2
  exit 1
fi
[ "$(cat "$REGULAR_SKILLS/zann-coding")" = "keep me" ]
for skill in "${skills[@]}"; do
  [ "$skill" = zann-coding ] && continue
  [ ! -e "$REGULAR_SKILLS/$skill" ] && [ ! -L "$REGULAR_SKILLS/$skill" ]
done

# Rejects a flag without its value and empty flag values.
if "$ROOT/setup/install.sh" --yes --workspace >/dev/null 2>&1; then
  printf 'Expected install to reject a missing --workspace value\n' >&2
  exit 1
fi
if "$ROOT/setup/install.sh" --yes --skills-dir >/dev/null 2>&1; then
  printf 'Expected install to reject a missing --skills-dir value\n' >&2
  exit 1
fi
if "$ROOT/setup/install.sh" --yes --workspace "$FRESH" --skills-dir "" >/dev/null 2>&1; then
  printf 'Expected install to reject an empty --skills-dir value\n' >&2
  exit 1
fi

# Malformed managed blocks fail without touching AGENTS.md or linking skills.
printf '<!-- zann:start -->\nstale\n' > "$DAMAGED/AGENTS.md"
printf '<!-- zann:end -->\n<!-- zann:start -->\n' > "$REVERSED/AGENTS.md"
printf '<!-- zann:start -->\nx\n<!-- zann:end -->\n<!-- zann:start -->\ny\n<!-- zann:end -->\n' > "$DUPLICATED/AGENTS.md"
MALFORMED_SKILLS="$BASE/malformed-skills"
for case_dir in "$DAMAGED" "$REVERSED" "$DUPLICATED"; do
  case_before=$(sha256_py "$case_dir/AGENTS.md")
  if "$ROOT/setup/install.sh" --yes --workspace "$case_dir" --skills-dir "$MALFORMED_SKILLS" >/dev/null 2>&1; then
    printf 'Expected install to reject malformed Zann markers in %s\n' "$case_dir" >&2
    exit 1
  fi
  case_after=$(sha256_py "$case_dir/AGENTS.md")
  [ "$case_before" = "$case_after" ]
  [ ! -e "$MALFORMED_SKILLS" ]
  if find "$case_dir" -maxdepth 1 -name '.AGENTS.md.*' | grep -q .; then
    printf 'Staged temp file left behind in %s\n' "$case_dir" >&2
    exit 1
  fi
done

# A symlinked AGENTS.md stays a symlink and the target receives the managed block.
SYMLINK_WS="$BASE/symlink-ws"
SYMLINK_TARGET="$BASE/real-agents.md"
SYMLINK_SKILLS="$BASE/symlink-skills"
mkdir -p "$SYMLINK_WS"
printf '# Linked instructions\n' > "$SYMLINK_TARGET"
ln -s "$SYMLINK_TARGET" "$SYMLINK_WS/AGENTS.md"
"$ROOT/setup/install.sh" --yes --workspace "$SYMLINK_WS" --skills-dir "$SYMLINK_SKILLS" >/dev/null
[ -L "$SYMLINK_WS/AGENTS.md" ]
grep -Fq '# Linked instructions' "$SYMLINK_TARGET"
grep -Fq '<!-- zann:start -->' "$SYMLINK_TARGET"
[ -L "$SYMLINK_SKILLS/zann-ios" ]

# Relative AGENTS.md symlink is written through without replacing the link.
REL_WS="$BASE/rel-ws"
REL_SKILLS="$BASE/rel-skills"
mkdir -p "$REL_WS"
printf '# Relative instructions\n' > "$REL_WS/real-agents.md"
ln -s real-agents.md "$REL_WS/AGENTS.md"
"$ROOT/setup/install.sh" --yes --workspace "$REL_WS" --skills-dir "$REL_SKILLS" >/dev/null
[ -L "$REL_WS/AGENTS.md" ]
[ "$(readlink "$REL_WS/AGENTS.md")" = "real-agents.md" ]
grep -Fq '<!-- zann:start -->' "$REL_WS/real-agents.md"

# Dangling AGENTS.md symlink stays dangling to its target path, which is created.
DANGLE_WS="$BASE/dangle-ws"
DANGLE_SKILLS="$BASE/dangle-skills"
mkdir -p "$DANGLE_WS"
ln -s missing-agents.md "$DANGLE_WS/AGENTS.md"
"$ROOT/setup/install.sh" --yes --workspace "$DANGLE_WS" --skills-dir "$DANGLE_SKILLS" >/dev/null
[ -L "$DANGLE_WS/AGENTS.md" ]
[ "$(readlink "$DANGLE_WS/AGENTS.md")" = "missing-agents.md" ]
grep -Fq '<!-- zann:start -->' "$DANGLE_WS/missing-agents.md"

# If the final AGENTS.md move fails, installed skill links are rolled back.
ROLLBACK_WS="$BASE/rollback-ws"
ROLLBACK_SKILLS="$BASE/rollback-skills"
FAKE_BIN="$BASE/fake-bin"
mkdir -p "$ROLLBACK_WS" "$ROLLBACK_SKILLS" "$FAKE_BIN" "$BASE/old-skill"
printf '# Rollback instructions\n' > "$ROLLBACK_WS/AGENTS.md"
ln -s "$BASE/old-skill" "$ROLLBACK_SKILLS/zann-ios"
rollback_before=$(sha256_py "$ROLLBACK_WS/AGENTS.md")
printf '#!/usr/bin/env bash\nexit 1\n' > "$FAKE_BIN/mv"
chmod +x "$FAKE_BIN/mv"
if PATH="$FAKE_BIN:$PATH" "$ROOT/setup/install.sh" --yes --workspace "$ROLLBACK_WS" --skills-dir "$ROLLBACK_SKILLS" >/dev/null 2>&1; then
  printf 'Expected install to fail when final mv fails\n' >&2
  exit 1
fi
[ "$rollback_before" = "$(sha256_py "$ROLLBACK_WS/AGENTS.md")" ]
[ -L "$ROLLBACK_SKILLS/zann-ios" ]
[ "$(realpath_py "$ROLLBACK_SKILLS/zann-ios")" = "$(realpath_py "$BASE/old-skill")" ]
for skill in "${skills[@]}"; do
  [ "$skill" = zann-ios ] && continue
  [ ! -e "$ROLLBACK_SKILLS/$skill" ] && [ ! -L "$ROLLBACK_SKILLS/$skill" ]
done
if find "$ROLLBACK_WS" -maxdepth 1 -name '.AGENTS.md.*' | grep -q .; then
  printf 'Staged temp file left behind after failed mv\n' >&2
  exit 1
fi

# A failure partway through link creation rolls back earlier links too.
LINKFAIL_WS="$BASE/linkfail-ws"
LINKFAIL_SKILLS="$BASE/linkfail-skills"
LINKFAIL_BIN="$BASE/linkfail-bin"
mkdir -p "$LINKFAIL_WS" "$LINKFAIL_SKILLS" "$LINKFAIL_BIN"
printf '# Link failure instructions\n' > "$LINKFAIL_WS/AGENTS.md"
linkfail_before=$(sha256_py "$LINKFAIL_WS/AGENTS.md")
ln -s "$BASE/old-skill" "$LINKFAIL_SKILLS/zann-architecture"
REAL_LN=$(command -v ln)
cat > "$LINKFAIL_BIN/ln" <<EOF
#!/usr/bin/env bash
case "\${2:-}" in
  */zann-coding) exit 1 ;;
esac
exec "$REAL_LN" "\$@"
EOF
chmod +x "$LINKFAIL_BIN/ln"
if PATH="$LINKFAIL_BIN:$PATH" "$ROOT/setup/install.sh" --yes --workspace "$LINKFAIL_WS" --skills-dir "$LINKFAIL_SKILLS" >/dev/null 2>&1; then
  printf 'Expected install to fail when ln fails partway\n' >&2
  exit 1
fi
[ "$linkfail_before" = "$(sha256_py "$LINKFAIL_WS/AGENTS.md")" ]
[ -L "$LINKFAIL_SKILLS/zann-architecture" ]
[ "$(realpath_py "$LINKFAIL_SKILLS/zann-architecture")" = "$(realpath_py "$BASE/old-skill")" ]
for skill in "${skills[@]}"; do
  [ "$skill" = zann-architecture ] && continue
  [ ! -e "$LINKFAIL_SKILLS/$skill" ] && [ ! -L "$LINKFAIL_SKILLS/$skill" ]
done
if find "$LINKFAIL_WS" -maxdepth 1 -name '.AGENTS.md.*' | grep -q .; then
  printf 'Staged temp file left behind after failed ln\n' >&2
  exit 1
fi

# A directory at AGENTS.md fails before creating skill links.
mkdir -p "$DIR_AGENTS/AGENTS.md"
if "$ROOT/setup/install.sh" --yes --workspace "$DIR_AGENTS" --skills-dir "$DIR_SKILLS" >/dev/null 2>&1; then
  printf 'Expected install to reject a directory at AGENTS.md\n' >&2
  exit 1
fi
[ ! -e "$DIR_SKILLS/zann-coding" ]

# A non-directory skills path fails before AGENTS.md is changed.
SKILLFAIL="$BASE/skillfail"
mkdir -p "$SKILLFAIL"
printf '# Existing Instructions\n' > "$SKILLFAIL/AGENTS.md"
: > "$BASE/skills-file"
skillfail_before=$(sha256_py "$SKILLFAIL/AGENTS.md")
if "$ROOT/setup/install.sh" --yes --workspace "$SKILLFAIL" --skills-dir "$BASE/skills-file" >/dev/null 2>&1; then
  printf 'Expected install to reject a non-directory --skills-dir\n' >&2
  exit 1
fi
[ "$skillfail_before" = "$(sha256_py "$SKILLFAIL/AGENTS.md")" ]
if "$ROOT/setup/install.sh" --yes --workspace "$SKILLFAIL" --skills-dir "$BASE/skills-file/child" >/dev/null 2>&1; then
  printf 'Expected install to reject a skills path under a regular file\n' >&2
  exit 1
fi
[ "$skillfail_before" = "$(sha256_py "$SKILLFAIL/AGENTS.md")" ]

# check-style.sh: clean 160-column file passes; width, CJK width, CRLF, trailing space,
# tab indent, and missing newline fail.
STYLE="$BASE/style"
mkdir -p "$STYLE"
python3 - "$STYLE" <<'PY'
from pathlib import Path
import sys

base = Path(sys.argv[1])
base.joinpath("clean.swift").write_text(
    'func load(_ url: String) {\n'
    '  let a = "' + "x" * 148 + '"\n'
    '  guard let first = url.first else {\n'
    '    return\n'
    '  }\n'
    '  let values = [1, 2]\n'
    '  print(a, first, values)\n'
    '}\n',
    encoding="utf-8",
)
base.joinpath("wide.swift").write_text('let a = "' + "x" * 151 + '"\n', encoding="utf-8")
base.joinpath("cjk.swift").write_text('let a = "' + "字" * 76 + '"\n', encoding="utf-8")
base.joinpath("emoji.swift").write_text('let a = "' + "😀" * 76 + '"\n', encoding="utf-8")
base.joinpath("crlf.swift").write_bytes(b"let a = 1\r\n")
base.joinpath("trailing.swift").write_text("let a = 1  \nlet b = 2\n", encoding="utf-8")
base.joinpath("tab.swift").write_text("\tlet a = 1\n", encoding="utf-8")
base.joinpath("noeol.swift").write_text("let a = 1", encoding="utf-8")
base.joinpath("one_line_body.swift").write_text(
    "func load() { print(1) }\n", encoding="utf-8"
)
base.joinpath("guard_body.swift").write_text(
    "func load(_ x: Int?) {\n  guard let x else { return }\n  print(x)\n}\n",
    encoding="utf-8",
)
base.joinpath("trailing_comma.swift").write_text(
    "func load() {\n  print(\n    1,\n    2,\n  )\n}\n",
    encoding="utf-8",
)
PY
bash "$ROOT/skills/zann-ios/scripts/check-style.sh" "$STYLE/clean.swift" >/dev/null
for bad in wide cjk emoji crlf trailing tab noeol one_line_body guard_body trailing_comma; do
  if bash "$ROOT/skills/zann-ios/scripts/check-style.sh" "$STYLE/$bad.swift" >/dev/null 2>&1; then
    printf 'Expected check-style.sh to fail on %s.swift\n' "$bad" >&2
    exit 1
  fi
done

# zann-android check-style.sh: mechanical Kotlin checks.
KT_STYLE="$BASE/kt-style"
mkdir -p "$KT_STYLE"
python3 - "$KT_STYLE" <<'PY'
from pathlib import Path
import sys

base = Path(sys.argv[1])
base.joinpath("clean.kt").write_text('val a = "' + "x" * 150 + '"\n', encoding="utf-8")
base.joinpath("wide.kt").write_text('val a = "' + "x" * 151 + '"\n', encoding="utf-8")
base.joinpath("cjk.kt").write_text('val a = "' + "字" * 76 + '"\n', encoding="utf-8")
base.joinpath("crlf.kt").write_bytes(b"val a = 1\r\n")
base.joinpath("trailing.kt").write_text("val a = 1  \n", encoding="utf-8")
base.joinpath("tab.kt").write_text("\tval a = 1\n", encoding="utf-8")
base.joinpath("noeol.kt").write_text("val a = 1", encoding="utf-8")
PY
bash "$ROOT/skills/zann-android/scripts/check-style.sh" "$KT_STYLE/clean.kt" >/dev/null
for bad in wide cjk crlf trailing tab noeol; do
  if bash "$ROOT/skills/zann-android/scripts/check-style.sh" "$KT_STYLE/$bad.kt" >/dev/null 2>&1; then
    printf 'Expected Android check-style.sh to fail on %s.kt\n' "$bad" >&2
    exit 1
  fi
done

# check-skill-refs.py resolves its paths from a copied installation, not only a symlink.
COPY="$BASE/copy/zann-ios"
mkdir -p "$BASE/copy"
cp -R "$ROOT/skills/zann-ios" "$COPY"
python3 "$COPY/scripts/check-skill-refs.py" >/dev/null
python3 "$COPY/scripts/build-rule-index.py" --check >/dev/null

printf 'Installer E2E: passed\n'

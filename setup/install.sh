#!/usr/bin/env bash
# Install Zann skills and add the managed block to a target repository.
set -euo pipefail

SOURCE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE="$(pwd)"
SKILLS_DIR="${AGENT_SKILLS_DIR:-$HOME/.agents/skills}"
YES=0

usage() {
  printf 'Usage: setup/install.sh [--yes] [--workspace PATH] [--skills-dir PATH]\n'
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --yes|-y) YES=1; shift ;;
    --workspace)
      [ "$#" -ge 2 ] || { printf 'Missing value for %s\n' "$1" >&2; usage >&2; exit 1; }
      WORKSPACE=$2; shift 2 ;;
    --skills-dir)
      [ "$#" -ge 2 ] || { printf 'Missing value for %s\n' "$1" >&2; usage >&2; exit 1; }
      SKILLS_DIR=$2; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown argument: %s\n' "$1" >&2; usage >&2; exit 1 ;;
  esac
done

if [ -z "$WORKSPACE" ]; then
  printf 'Workspace path must not be empty\n' >&2
  exit 1
fi
if [ -z "$SKILLS_DIR" ]; then
  printf 'Skills directory must not be empty\n' >&2
  exit 1
fi

if [ ! -d "$WORKSPACE" ]; then
  printf 'Workspace does not exist: %s\n' "$WORKSPACE" >&2
  exit 1
fi
WORKSPACE=$(cd "$WORKSPACE" && pwd)
AGENTS_FILE="$WORKSPACE/AGENTS.md"
MARKER_START='<!-- zann:start -->'
MARKER_END='<!-- zann:end -->'

printf 'Zann setup plan\nWorkspace: %s\nSkills directory: %s\nAgent instructions: %s\n' "$WORKSPACE" "$SKILLS_DIR" "$AGENTS_FILE"
if [ "$YES" -ne 1 ]; then
  printf 'Apply this setup? [y/N] '
  read -r answer
  case "$answer" in y|Y|yes|YES) ;; *) printf 'Aborted.\n'; exit 0 ;; esac
fi

if ! command -v python3 >/dev/null 2>&1; then
  printf 'python3 is required to update %s\n' "$AGENTS_FILE" >&2
  exit 1
fi

AGENTS_WRITE="$AGENTS_FILE"
if [ -L "$AGENTS_FILE" ]; then
  AGENTS_WRITE=$(python3 - "$AGENTS_FILE" <<'PY'
import os
import sys

print(os.path.realpath(sys.argv[1]))
PY
)
fi

agents_parent=$(dirname "$AGENTS_WRITE")
if [ ! -d "$agents_parent" ]; then
  printf 'AGENTS.md parent directory does not exist: %s\n' "$agents_parent" >&2
  exit 1
fi
if [ -e "$AGENTS_WRITE" ] && [ ! -f "$AGENTS_WRITE" ]; then
  printf 'AGENTS.md path exists but is not a regular file: %s\n' "$AGENTS_WRITE" >&2
  exit 1
fi
if [ -f "$AGENTS_WRITE" ] && [ ! -w "$AGENTS_WRITE" ]; then
  printf 'AGENTS.md is not writable: %s\n' "$AGENTS_WRITE" >&2
  exit 1
fi
if [ ! -e "$AGENTS_WRITE" ] && [ ! -w "$agents_parent" ]; then
  printf 'AGENTS.md directory is not writable: %s\n' "$agents_parent" >&2
  exit 1
fi

if [ -e "$SKILLS_DIR" ]; then
  if [ ! -d "$SKILLS_DIR" ] || [ ! -w "$SKILLS_DIR" ]; then
    printf 'Skills directory is not a writable directory: %s\n' "$SKILLS_DIR" >&2
    exit 1
  fi
else
  ancestor=$(dirname "$SKILLS_DIR")
  while [ ! -e "$ancestor" ] && [ "$ancestor" != "." ] && [ "$ancestor" != "/" ]; do
    ancestor=$(dirname "$ancestor")
  done
  if [ ! -d "$ancestor" ] || [ ! -w "$ancestor" ]; then
    printf 'Cannot create skills directory: %s\n' "$SKILLS_DIR" >&2
    exit 1
  fi
fi

python3 - "$AGENTS_FILE" "$MARKER_START" "$MARKER_END" <<'PY'
import sys
from pathlib import Path

path = Path(sys.argv[1])
start, end = sys.argv[2], sys.argv[3]
if not path.exists():
    sys.exit(0)
text = path.read_text(encoding="utf-8")
starts, ends = text.count(start), text.count(end)
if starts != ends or starts > 1:
    sys.stderr.write("AGENTS.md has malformed Zann markers; repair the block before rerunning\n")
    sys.exit(1)
if starts == 1 and text.index(start) > text.index(end):
    sys.stderr.write("AGENTS.md has reversed Zann markers; repair the block before rerunning\n")
    sys.exit(1)
PY

skill_names=()
for source in "$SOURCE_ROOT"/skills/*/; do
  [ -d "$source" ] || continue
  source=${source%/}
  name=${source##*/}
  if [ ! -f "$source/SKILL.md" ]; then
    printf 'Missing skill source: %s\n' "$source" >&2
    exit 1
  fi
  if [ -e "$SKILLS_DIR/$name" ] && [ ! -L "$SKILLS_DIR/$name" ]; then
    printf 'Refusing to overwrite non-symlink: %s\n' "$SKILLS_DIR/$name" >&2
    exit 1
  fi
  skill_names+=("$name")
done
if [ "${#skill_names[@]}" -eq 0 ]; then
  printf 'No skill sources found under: %s\n' "$SOURCE_ROOT/skills" >&2
  exit 1
fi

if ! mkdir -p "$SKILLS_DIR"; then
  printf 'Cannot create skills directory: %s\n' "$SKILLS_DIR" >&2
  exit 1
fi

staged=""
cleanup_staged() {
  if [ -n "${staged:-}" ]; then
    rm -f "$staged"
  fi
}
trap cleanup_staged EXIT

block=$(cat "$SOURCE_ROOT/templates/agent-instructions.md")
staged=$(python3 - "$AGENTS_WRITE" "$MARKER_START" "$MARKER_END" "$block" <<'PY'
import os
import sys
import tempfile
from pathlib import Path

path = Path(sys.argv[1])
start, end, block = sys.argv[2:]
existing = path.read_text(encoding="utf-8") if path.exists() else "# Agent Instructions"
managed = f"{start}\n{block.rstrip()}\n{end}"
if start in existing and end in existing:
    before = existing.split(start, 1)[0].rstrip()
    after = existing.split(end, 1)[1].lstrip()
    content = "\n\n".join(part for part in (before, managed, after) if part)
else:
    content = existing.rstrip() + "\n\n" + managed
descriptor, temp_name = tempfile.mkstemp(prefix=".AGENTS.md.", dir=str(path.parent))
os.close(descriptor)
temp_path = Path(temp_name)
temp_path.write_text(content.rstrip() + "\n", encoding="utf-8")
mode = (path.stat().st_mode & 0o777) if path.exists() else 0o644
os.chmod(temp_path, mode)
print(temp_path)
PY
)

old_targets=()
had_target=()
for name in "${skill_names[@]}"; do
  target="$SKILLS_DIR/$name"
  if [ -L "$target" ]; then
    had_target+=(1)
    old_targets+=("$(readlink "$target")")
  else
    had_target+=(0)
    old_targets+=("")
  fi
done

rollback_skills() {
  for index in "${!skill_names[@]}"; do
    target="$SKILLS_DIR/${skill_names[$index]}"
    rm -f "$target"
    if [ "${had_target[$index]}" = 1 ]; then
      ln -s "${old_targets[$index]}" "$target"
    fi
  done
}

for name in "${skill_names[@]}"; do
  target="$SKILLS_DIR/$name"
  source="$SOURCE_ROOT/skills/$name"
  if ! rm -f "$target"; then
    rollback_skills
    printf 'Failed to remove existing link: %s\n' "$target" >&2
    exit 1
  fi
  if ! ln -s "$source" "$target"; then
    rollback_skills
    printf 'Failed to link skill: %s\n' "$name" >&2
    exit 1
  fi
  printf 'Installed %s\n' "$name"
done

if ! mv -f "$staged" "$AGENTS_WRITE"; then
  rollback_skills
  printf 'Failed to update %s\n' "$AGENTS_FILE" >&2
  exit 1
fi
staged=""
printf 'Updated %s\n' "$AGENTS_FILE"
printf 'Setup complete.\n'

#!/usr/bin/env bash
# Re-sync the zann-ios rule catalog from the published upstream archive and
# diff it against this skill's bundled rules/ mirror.
# Exit 0 means the mirror is current; 1 means upstream changed and files must be copied in.
set -uo pipefail

ARCHIVE_URL="https://swift.airbnb.tech/skills/swift.zip"
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MIRROR="$SKILL_DIR/rules"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

cd "$WORK" || exit 2

if ! curl -fsSL -o swift.zip "$ARCHIVE_URL"; then
  echo "download failed: $ARCHIVE_URL" >&2
  exit 2
fi

if ! unzip -q swift.zip; then
  echo "extract failed: $WORK/swift.zip" >&2
  exit 2
fi

if [ ! -d swift/rules ]; then
  echo "unexpected archive layout: $WORK/swift/rules missing" >&2
  exit 2
fi

set +e
diff -rq swift/rules "$MIRROR"
status=$?
set -e

if [[ $status -eq 0 ]]; then
  echo "mirror is current ($(ls swift/rules | wc -l | tr -d ' ') rules)"
elif [[ $status -eq 1 ]]; then
  echo "mirror differs: replace $MIRROR with $WORK/swift/rules (delete stale files) and re-run scripts/check-skill-refs.py" >&2
else
  echo "diff failed comparing $WORK/swift/rules with $MIRROR" >&2
  exit 2
fi

exit $status

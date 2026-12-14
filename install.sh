#!/usr/bin/env bash
# Install or update the OpenCode research harness into ~/.config/opencode.
# Preserves AGENTS.local.md, skills/cluster-compute/SKILL.md, and existing
# provider/model settings in opencode.json unless --force-local is passed.

set -euo pipefail

TARGET_DIR="${OPENCODE_CONFIG_DIR:-$HOME/.config/opencode}"
FORCE_LOCAL=0
DRY_RUN=0

while [ $# -gt 0 ]; do
  case "$1" in
    --target-dir)
      TARGET_DIR="$2"
      shift 2
      ;;
    --force-local)
      FORCE_LOCAL=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      echo "Usage: ./install.sh [--target-dir DIR] [--force-local] [--dry-run]"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 2
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_ROOT="$SCRIPT_DIR/opencode"
LOCAL_INSTR="~/.config/opencode/AGENTS.local.md"

if [ ! -d "$SRC_ROOT" ]; then
  echo "Source directory not found: $SRC_ROOT" >&2
  exit 1
fi

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

echo "Installing OpenCode harness into: $TARGET_DIR"
run mkdir -p "$TARGET_DIR/agents" "$TARGET_DIR/commands" "$TARGET_DIR/skills"

# 1. Core global rules
run cp "$SRC_ROOT/AGENTS.md" "$TARGET_DIR/AGENTS.md"

# 2. Local override template (preserve once created)
if [ "$FORCE_LOCAL" -eq 1 ] || [ ! -f "$TARGET_DIR/AGENTS.local.md" ]; then
  run cp "$SRC_ROOT/AGENTS.local.template.md" "$TARGET_DIR/AGENTS.local.md"
else
  echo "Preserving existing $TARGET_DIR/AGENTS.local.md (pass --force-local to reset)"
fi

# 3. Subagents and commands
for sub in agents commands; do
  run cp -R "$SRC_ROOT/$sub/." "$TARGET_DIR/$sub/"
done

# 4. Skills (preserve customized cluster-compute unless --force-local)
for skill_dir in "$SRC_ROOT"/skills/*; do
  [ -d "$skill_dir" ] || continue
  skill_name="$(basename "$skill_dir")"
  if [ "$skill_name" = "cluster-compute" ] && [ "$FORCE_LOCAL" -eq 0 ] && [ -f "$TARGET_DIR/skills/cluster-compute/SKILL.md" ]; then
    echo "Preserving existing $TARGET_DIR/skills/cluster-compute/SKILL.md (pass --force-local to reset)"
    continue
  fi
  run mkdir -p "$TARGET_DIR/skills/$skill_name"
  run cp -R "$skill_dir/." "$TARGET_DIR/skills/$skill_name/"
done

# 5. Wire AGENTS.local.md into opencode.json without disturbing existing settings
JSONC_PATH="$TARGET_DIR/opencode.jsonc"
JSON_PATH="$TARGET_DIR/opencode.json"

if [ -f "$JSONC_PATH" ]; then
  if grep -q "AGENTS\.local\.md" "$JSONC_PATH"; then
    echo "opencode.jsonc already references AGENTS.local.md"
  else
    echo ""
    echo "NOTE: Existing $JSONC_PATH detected (JSONC is not auto-rewritten)."
    echo "Add \"$LOCAL_INSTR\" to the \"instructions\" array in $JSONC_PATH."
  fi
elif [ -f "$JSON_PATH" ]; then
  PY_BIN=""
  if command -v python3 >/dev/null 2>&1; then
    PY_BIN="python3"
  elif command -v python >/dev/null 2>&1; then
    PY_BIN="python"
  fi
  if [ -z "$PY_BIN" ]; then
    echo "NOTE: Python not found; ensure \"$LOCAL_INSTR\" is listed under \"instructions\" in $JSON_PATH."
  else
    "$PY_BIN" - "$JSON_PATH" "$LOCAL_INSTR" "$DRY_RUN" <<'PYEOF'
import json, shutil, sys
from pathlib import Path

json_path = Path(sys.argv[1])
local_instr = sys.argv[2]
dry_run = sys.argv[3] == "1"

raw = json_path.read_text(encoding="utf-8")
try:
    data = json.loads(raw)
except ValueError:
    print(f"NOTE: {json_path} could not be parsed as strict JSON (likely JSONC comments).")
    print(f'Leaving it untouched. Add "{local_instr}" to "instructions" manually or during /adapt-harness.')
    sys.exit(0)

if not isinstance(data, dict):
    print(f"NOTE: {json_path} root is not a JSON object; leaving it untouched.")
    sys.exit(0)

instr = data.get("instructions")
if instr is None:
    instr = []
elif not isinstance(instr, list):
    print(f'NOTE: "instructions" in {json_path} is not a list; leaving it untouched.')
    sys.exit(0)

if any(isinstance(x, str) and "AGENTS.local.md" in x for x in instr):
    print("opencode.json already references AGENTS.local.md")
    sys.exit(0)

instr.append(local_instr)
data["instructions"] = instr
if dry_run:
    print(f"[dry-run] update {json_path} (backup to {json_path}.bak)")
else:
    shutil.copy2(json_path, str(json_path) + ".bak")
    json_path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    print(f"Updated {json_path} (backup saved at {json_path}.bak)")
PYEOF
  fi
else
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] create $JSON_PATH"
  else
    cat > "$JSON_PATH" <<EOF
{
  "\$schema": "https://opencode.ai/config.json",
  "instructions": [
    "$LOCAL_INSTR"
  ]
}
EOF
    echo "Created $JSON_PATH"
  fi
fi

echo ""
echo "Done. Next: open OpenCode Desktop and run /adapt-harness (see BOOTSTRAP.md)."

#!/usr/bin/env bash
# Runs a hidden test twice: normal (must PASS) and sabotaged (must FAIL).
# Usage: bash judge.sh /path/to/your/project fireball|fire_dome [path to godot]
P="$1"; T="${2:-fireball}"; GODOT="${3:-godot}"
[ -f "$P/project.godot" ] || { echo "Usage: bash judge.sh /path/to/project fireball|fire_dome [godot]"; exit 2; }
mkdir -p "$P/tests"; cp "$(dirname "$0")/tests/judge_fireball.gd" "$(dirname "$0")/tests/judge_fire_dome.gd" "$P/tests/"
[ -f "$P/tests/judge_adapter.gd" ] || cp "$(dirname "$0")/tests/judge_adapter.gd" "$P/tests/"
"$GODOT" --headless --path "$P" --import >/dev/null 2>&1
echo "== normal (must PASS)"; "$GODOT" --headless --path "$P" --fixed-fps 60 --script "res://tests/judge_$T.gd" 2>&1 | grep "\[JUDGE\]"
echo "== sabotage (must FAIL)"; "$GODOT" --headless --path "$P" --fixed-fps 60 --script "res://tests/judge_$T.gd" -- --sabotage 2>&1 | grep "\[JUDGE\] END"

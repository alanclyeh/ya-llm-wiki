#!/usr/bin/env bash
# 回歸測試：在 fixture vault 的副本上執行兩支腳本，比對預期輸出。
# 用法：bash tests/run.sh；更新預期輸出：bash tests/run.sh --update
set -euo pipefail
export LC_ALL=C  # brief_status.sh 用 sort，固定 locale 才能重現排序
here=$(cd "$(dirname "$0")" && pwd)
scripts="$here/../skills/llm-wiki/scripts"
V=$(sed -n 's/^brief-version: *\([^ #]*\).*/\1/p' "$here/../skills/llm-wiki/SKILL.md" | head -1)

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R "$here/fixture/." "$tmp"
# fixture 中的 brief-version: CURRENT 代表「與 SKILL.md 相同」，SKILL.md 改版時不必改 fixture
find "$tmp/briefs" -name '*.md' -exec sed -i.bak "s/^brief-version: CURRENT$/brief-version: $V/" {} +
find "$tmp/briefs" -name '*.bak' -delete

cd "$tmp"
uv run --quiet "$scripts/check_evidence.py" . > check_evidence.out
bash "$scripts/brief_status.sh" > brief_status.out

if [ "${1:-}" = "--update" ]; then
  cp check_evidence.out "$here/expected/check_evidence.txt"
  cp brief_status.out "$here/expected/brief_status.txt"
  echo "UPDATED"
  exit 0
fi

fail=0
diff -u "$here/expected/check_evidence.txt" check_evidence.out || fail=1
diff -u "$here/expected/brief_status.txt" brief_status.out || fail=1
if [ "$fail" -eq 0 ]; then echo "PASS"; else echo "FAIL"; exit 1; fi

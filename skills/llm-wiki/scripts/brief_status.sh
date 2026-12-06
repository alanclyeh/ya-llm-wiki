#!/usr/bin/env bash
# 列出 raw 檔的 brief 狀態：<狀態>\t<raw-hash>\t<raw 路徑>，依檔名日期新到舊。
# 用法（vault 根目錄執行）：brief_status.sh [raw 檔...]；不給參數就列 raw/ 全部 .md。
# raw-hash 只算 frontmatter 以下的正文，ingest 補 frontmatter 不會讓 brief 過期。
set -euo pipefail
dir=$(cd "$(dirname "$0")/.." && pwd)
V=$(sed -n 's/^brief-version: *\([^ #]*\).*/\1/p' "$dir/SKILL.md" | head -1)
[ -n "$V" ] || { echo "SKILL.md 找不到 brief-version" >&2; exit 1; }

list() { if [ $# -gt 0 ]; then printf '%s\n' "$@"; else find raw -name '*.md'; fi; }

list "$@" | while IFS= read -r f; do
  h=$(awk 'NR==1&&/^---$/{f=1;next} f&&/^---$/{f=0;next} !f' "$f" | shasum -a 256 | cut -c1-12)
  b="briefs/${f#raw/}"
  if [ ! -f "$b" ]; then s="未產生"
  elif [ "$(sed -n 's/^brief-version: *\([^ #]*\).*/\1/p' "$b" | head -1)" != "$V" ]; then s="過期(skill 改版)"
  elif [ "$(sed -n 's/^raw-hash: *\([^ #]*\).*/\1/p' "$b" | head -1)" != "$h" ]; then s="過期(raw 改過)"
  else s="已產生"; fi
  n=$(basename "$f"); case "$n" in [0-9]*) k=$n;; *) k="0000-$n";; esac  # 沒日期的排最後
  printf '%s\t%s\t%s\t%s\n' "$k" "$s" "$h" "$f"
done | sort -r | cut -f2-

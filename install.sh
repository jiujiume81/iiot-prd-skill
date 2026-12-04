#!/usr/bin/env bash
# 安装 / 重装四个 skill 到 skills 目录（幂等，可重复跑）。
#
#   bash install.sh              # 默认装到 ~/.workbuddy/skills
#   bash install.sh <目标目录>    # 装到别处
#
# 只建软链，不复制文件——套件改了立刻生效，不用重装。
set -eu

S="$(cd "$(dirname "$0")" && pwd)"
K="${1:-$HOME/.workbuddy/skills}"
mkdir -p "$K"

PAIRS="00-entry:iiot-prd-entry 01-business:iiot-business-analysis 02-requirement:iiot-req-analysis 03-prototype:iiot-prototype"

echo "套件根：$S"
echo "安装到：$K"
echo

for pair in $PAIRS; do
  dir="${pair%%:*}"; name="${pair##*:}"
  rm -rf "$K/$name"
  ln -s "$S/$dir" "$K/$name"
done

# 自检：SKILL.md 可读 + frontmatter 的 name 与目录名一致
fail=0
for pair in $PAIRS; do
  dir="${pair%%:*}"; name="${pair##*:}"
  f="$K/$name/SKILL.md"
  if [ ! -f "$f" ]; then
    echo "  ✗ $name：SKILL.md 不可读（断链）"; fail=1; continue
  fi
  got="$(sed -n 's/^name:[[:space:]]*//p' "$f" | head -1)"
  if [ "$got" != "$name" ]; then
    echo "  ✗ $name：frontmatter name 是「$got」，与目录名不一致"; fail=1; continue
  fi
  printf "  ✓ %-24s → %s\n" "$name" "$(basename "$(readlink "$K/$name")")"
done

# 自检：从软链路径能否推出套件根
D="$K/iiot-prd-entry"
R="$(readlink "$D" 2>/dev/null || echo "$D")"
GUESS="$(cd "$R/.." && pwd)"
if [ "$GUESS" = "$S" ]; then
  echo "  ✓ 路径推导：从软链得 $GUESS"
else
  echo "  ✗ 路径推导：从软链得 $GUESS，应为 $S"; fail=1
fi

echo
if [ "$fail" -eq 0 ]; then
  echo "装好了。对 AI 说「用 iiot-prd-skill 分析这个需求」即可，入口是 iiot-prd-entry。"
else
  echo "有检查项失败，先看上面的 ✗。"
  exit 1
fi

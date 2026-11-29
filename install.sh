#!/usr/bin/env bash
# 从本仓库还原已备份的 agent skills。
#
# 用法:
#   ./install.sh                 同时安装到 Claude 与 Reasonix
#   ./install.sh --target reasonix
#   ./install.sh --skills si-remember,writing-plans
#   ./install.sh --dest /path/to/skills   只装到指定目录
#   ./install.sh --list
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/skills"
TARGET="both"
SKILLS=""
DEST=""

while [ $# -gt 0 ]; do
  case "$1" in
    --target) TARGET="${2:?}"; shift 2 ;;
    --skills) SKILLS="${2:?}"; shift 2 ;;
    --dest)   DEST="${2:?}"; shift 2 ;;
    --list)   ls -1 "$SRC"; exit 0 ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "未知参数: $1" >&2; exit 1 ;;
  esac
done

[ -d "$SRC" ] || { echo "找不到 skills 目录: $SRC" >&2; exit 1; }

os="$(uname -s)"
case "$os" in
  Darwin) reasonix_dest="$HOME/Library/Application Support/reasonix/skills" ;;
  *)      reasonix_dest="${XDG_CONFIG_HOME:-$HOME/.config}/reasonix/skills" ;;
esac

dests=()
if [ -n "$DEST" ]; then
  dests=("$DEST")
else
  case "$TARGET" in
    both)     dests=("$HOME/.claude/skills" "$reasonix_dest") ;;
    claude)   dests=("$HOME/.claude/skills") ;;
    reasonix) dests=("$reasonix_dest") ;;
    *) echo "--target 只能是 both|claude|reasonix" >&2; exit 1 ;;
  esac
fi

names=()
if [ -n "$SKILLS" ]; then
  IFS=',' read -r -a names <<< "$SKILLS"
  for n in "${names[@]}"; do
    [ -d "$SRC/$n" ] || { echo "仓库里没有 skill: $n" >&2; exit 1; }
  done
else
  while IFS= read -r d; do names+=("$(basename "$d")"); done < <(find "$SRC" -mindepth 1 -maxdepth 1 -type d | sort)
fi

count=0
for dest in "${dests[@]}"; do
  mkdir -p "$dest"
  for n in "${names[@]}"; do
    rm -rf "$dest/$n"
    cp -R "$SRC/$n" "$dest/$n"
    printf '  installed %-32s -> %s\n' "$n" "$dest"
    count=$((count + 1))
  done
done

echo
echo "完成：${#names[@]} 个 skill，${#dests[@]} 个目录（共写入 $count 次）。"

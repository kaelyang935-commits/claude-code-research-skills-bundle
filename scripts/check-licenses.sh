#!/usr/bin/env bash
#
# check-licenses.sh — 掃描 skills/ 下每個 skill 資料夾，輸出授權報告。
#   * 偵測 LICENSE / LICENSE.txt / LICENSE.md
#   * 粗略判定授權類型（MIT / Apache-2.0 / BSD / CC-BY-NC / GPL / Unknown）
#   * 統計各類型數量，標出「缺 LICENSE」「NC / copyleft」警示
#
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS="$ROOT/skills"

bold=$'\033[1m'; red=$'\033[1;31m'; yel=$'\033[1;33m'; grn=$'\033[1;32m'; rst=$'\033[0m'

TYPES_LOG="$(mktemp)"; trap 'rm -f "$TYPES_LOG"' EXIT
MISSING=()
NC_LIST=()
COPYLEFT=()

classify() { # <license file>  -> echoes type
  local f="$1" head
  head="$(tr 'A-Z' 'a-z' < "$f" | tr -d '\r')"
  if   grep -q "attribution-noncommercial\|creativecommons.org/licenses/by-nc" <<<"$head"; then echo "CC-BY-NC-4.0"
  elif grep -q "gnu general public\|gnu affero\|gnu lesser" <<<"$head";                       then echo "GPL/Copyleft"
  elif grep -q "apache license" <<<"$head";                                                   then echo "Apache-2.0"
  elif grep -q "mit license\|permission is hereby granted, free of charge" <<<"$head";        then echo "MIT"
  elif grep -q "redistribution and use in source and binary" <<<"$head";                      then echo "BSD"
  elif grep -q "mozilla public license" <<<"$head";                                           then echo "MPL-2.0"
  else echo "Unknown"; fi
}

printf '%s================ 授權掃描報告 ================%s\n' "$bold" "$rst"
printf '%-34s %-16s %s\n' "SKILL" "TYPE" "LICENSE 檔"
printf -- '------------------------------------------------------------------------\n'

# 逐一掃描含 SKILL.md 的資料夾（含 _noncommercial 子層）
while IFS= read -r skillmd; do
  dir="$(dirname "$skillmd")"
  rel="${dir#"$SKILLS"/}"
  # 找出最近一層含 LICENSE 的目錄（skill 夾本身或其上層 bundle 夾）
  lic=""; probe="$dir"
  while [ "$probe" != "$SKILLS" ] && [ "$probe" != "/" ]; do
    for cand in LICENSE LICENSE.txt LICENSE.md LICENCE COPYING; do
      [ -f "$probe/$cand" ] && { lic="$probe/$cand"; break; }
    done
    [ -n "$lic" ] && break
    probe="$(dirname "$probe")"
  done

  if [ -z "$lic" ]; then
    type="MISSING"; MISSING+=("$rel")
    printf '%-34s %s%-16s%s %s\n' "$rel" "$red" "$type" "$rst" "—"
  else
    type="$(classify "$lic")"
    licrel="${lic#"$SKILLS"/}"
    color="$grn"
    case "$type" in
      CC-BY-NC-4.0) color="$yel"; NC_LIST+=("$rel  ($licrel)") ;;
      GPL/Copyleft) color="$red"; COPYLEFT+=("$rel  ($licrel)") ;;
      Unknown)      color="$red" ;;
    esac
    printf '%-34s %s%-16s%s %s\n' "$rel" "$color" "$type" "$rst" "$licrel"
  fi
  echo "$type" >> "$TYPES_LOG"
done < <(find "$SKILLS" -name SKILL.md | sort)

printf -- '------------------------------------------------------------------------\n'
printf '%s類型統計：%s\n' "$bold" "$rst"
sort "$TYPES_LOG" | uniq -c | awk '{printf "  %-16s %s\n", $2, $1}'

echo
if [ "${#MISSING[@]}" -gt 0 ]; then
  printf '%s⚠ 缺 LICENSE（預設不應打包，需處理）：%s\n' "$red" "$rst"
  printf '   - %s\n' "${MISSING[@]}"
else
  printf '%s✓ 無缺少 LICENSE 的 skill。%s\n' "$grn" "$rst"
fi

if [ "${#NC_LIST[@]}" -gt 0 ]; then
  printf '%s⚠ 非商業（CC-BY-NC）— 僅限 skills/_noncommercial/，禁止商業使用、不可重新授權：%s\n' "$yel" "$rst"
  printf '   - %s\n' "${NC_LIST[@]}"
fi

if [ "${#COPYLEFT[@]}" -gt 0 ]; then
  printf '%s⚠ Copyleft（GPL 系）— 可能傳染整個 repo，需人工確認：%s\n' "$red" "$rst"
  printf '   - %s\n' "${COPYLEFT[@]}"
else
  printf '%s✓ 無 GPL/copyleft skill。%s\n' "$grn" "$rst"
fi

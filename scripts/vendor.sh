#!/usr/bin/env bash
#
# vendor.sh — 依固定 commit SHA 將上游社群 skill「實際打包」進本 repo。
#
# 原則（對應 README 的授權鐵則）：
#   1. 以 pinned SHA shallow-fetch，確保可重現、署名精確。
#   2. 整個 skill 資料夾照搬，原始 LICENSE / NOTICE / README / 版權標頭一字不改。
#   3. 若 skill 資料夾本身無 LICENSE，補入該倉庫根目錄 LICENSE，並於 CREDITS 記錄。
#   4. CC-BY-NC 的 skill 一律放進 skills/_noncommercial/。
#
# 用法： bash scripts/vendor.sh
#
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS="$ROOT/skills"
NC="$SKILLS/_noncommercial"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/ccrsb-vendor.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

log() { printf '\033[1;34m[vendor]\033[0m %s\n' "$*"; }

# clone <url> <sha> <localdir>  —— 以固定 SHA 取得內容
clone() {
  local url="$1" sha="$2" dir="$TMP/$3"
  mkdir -p "$dir"
  ( cd "$dir"
    git init -q
    git remote add origin "$url"
    git fetch -q --depth 1 origin "$sha"
    git checkout -q FETCH_HEAD )
}

# copyskill <srcdir> <destdir> [root_license] [extra_notice]
#   照搬整個資料夾；若無 LICENSE 才補入倉庫根 LICENSE（絕不覆蓋既有授權）。
copyskill() {
  local src="$1" dest="$2" lic="${3:-}" notice="${4:-}"
  rm -rf "$dest"
  mkdir -p "$(dirname "$dest")"
  cp -R "$src" "$dest"
  if [ -n "$lic" ] && [ ! -e "$dest/LICENSE" ] && [ ! -e "$dest/LICENSE.txt" ] && [ ! -e "$dest/LICENSE.md" ]; then
    cp "$lic" "$dest/LICENSE"
    log "  + 補入倉庫根 LICENSE -> $(basename "$dest")/LICENSE"
  fi
  if [ -n "$notice" ]; then
    cp "$notice" "$dest/"
  fi
  return 0
}

# ───────────────────────── 上游清單與 pinned SHA ─────────────────────────
URL_NATURE="https://github.com/Yuan1z0825/nature-skills.git";          SHA_NATURE="832b70c461a46962f250aef41bb60d2dd0c39e65"
URL_SCHOLAR="https://github.com/Galaxy-Dawn/claude-scholar.git";        SHA_SCHOLAR="34d0cdb48a03080c7243841e19ff03ef30967d97"
URL_ACADEMIC="https://github.com/Imbad0202/academic-research-skills.git"; SHA_ACADEMIC="b5a3370091eef5ded414daab4260c8500510f211"
URL_DRS="https://github.com/Weizhena/Deep-Research-skills.git";         SHA_DRS="e5479f857f484cde13fe69d2f3ce8de7af193bc7"
URL_AIGCDOWN="https://github.com/Yezery/aigc-down-skill.git";           SHA_AIGCDOWN="dc47917ab69df9dad2d5bc2d500c45091d2301b9"
URL_HUMAN="https://github.com/op7418/Humanizer-zh.git";                 SHA_HUMAN="91f3d394db8419c20d67ebe22a96cf8fee0a404b"
URL_DETECT="https://github.com/free-revalution/AIGC-Detector-Pro.git";  SHA_DETECT="ccae71e59d4c0c4b4143e745013fd6fdd3551814"

mkdir -p "$SKILLS" "$NC"

# ── 1) Yuan1z0825/nature-skills (MIT) ──────────────────────────────────
log "clone nature-skills @ $SHA_NATURE"
clone "$URL_NATURE" "$SHA_NATURE" nature
NS="$TMP/nature/skills"; NSL="$TMP/nature/LICENSE"
for s in nature-reader nature-figure nature-paper2ppt nature-citation \
         nature-data nature-polishing nature-writing nature-academic-search nature-reviewer; do
  copyskill "$NS/$s" "$SKILLS/$s" "$NSL"
done

# ── 2) Galaxy-Dawn/claude-scholar (MIT) ────────────────────────────────
log "clone claude-scholar @ $SHA_SCHOLAR"
clone "$URL_SCHOLAR" "$SHA_SCHOLAR" scholar
SS="$TMP/scholar/skills"; SSL="$TMP/scholar/LICENSE"
for s in nature-response ml-paper-writing review-response writing-anti-ai; do
  copyskill "$SS/$s" "$SKILLS/$s" "$SSL"
done

# ── 3) Weizhena/Deep-Research-skills (MIT) — 中文 deep-research 流程 ─────
log "clone Deep-Research-skills @ $SHA_DRS"
clone "$URL_DRS" "$SHA_DRS" drs
copyskill "$TMP/drs/skills/research-zh" "$SKILLS/research-zh" "$TMP/drs/LICENSE"

# ── 4) Yezery/aigc-down-skill (MIT) — 倉庫根即 skill ───────────────────
log "clone aigc-down-skill @ $SHA_AIGCDOWN"
clone "$URL_AIGCDOWN" "$SHA_AIGCDOWN" aigcdown
rm -rf "$SKILLS/aigc-down-skill"; mkdir -p "$SKILLS/aigc-down-skill"
cp "$TMP/aigcdown/SKILL.md" "$TMP/aigcdown/README.md" "$TMP/aigcdown/LICENSE.txt" "$SKILLS/aigc-down-skill/"

# ── 5) op7418/Humanizer-zh (MIT) — 倉庫根即 skill ─────────────────────
log "clone Humanizer-zh @ $SHA_HUMAN"
clone "$URL_HUMAN" "$SHA_HUMAN" human
rm -rf "$SKILLS/humanizer-zh"; mkdir -p "$SKILLS/humanizer-zh"
cp "$TMP/human/SKILL.md" "$TMP/human/README.md" "$TMP/human/LICENSE" "$SKILLS/humanizer-zh/"

# ── 6) free-revalution/AIGC-Detector-Pro (MIT) — skill 夾無 LICENSE，補根 ─
log "clone AIGC-Detector-Pro @ $SHA_DETECT"
clone "$URL_DETECT" "$SHA_DETECT" detect
copyskill "$TMP/detect/.claude/skills/aigc-detector" "$SKILLS/aigc-detector" "$TMP/detect/LICENSE"

# ── 7) Imbad0202/academic-research-skills (CC-BY-NC 4.0) → _noncommercial ─
log "clone academic-research-skills @ $SHA_ACADEMIC  (CC-BY-NC 4.0)"
clone "$URL_ACADEMIC" "$SHA_ACADEMIC" academic
AL="$TMP/academic/LICENSE"; AN="$TMP/academic/NOTICE.md"
for s in deep-research academic-paper academic-paper-reviewer academic-pipeline; do
  copyskill "$TMP/academic/$s" "$NC/$s" "$AL" "$AN"
  # 指定署名（逐字，依上游要求），與授權同行存放
  cat > "$NC/$s/ATTRIBUTION.md" <<'EOF'
Based on Academic Research Skills by Cheng-I Wu
https://github.com/Imbad0202/academic-research-skills

Licensed under Creative Commons Attribution-NonCommercial 4.0 International
(CC-BY-NC 4.0). 非商業使用，不可重新授權。原作者：吳政宜 / Cheng-I Wu。
EOF
done

log "完成。執行 bash scripts/check-licenses.sh 檢視授權報告。"

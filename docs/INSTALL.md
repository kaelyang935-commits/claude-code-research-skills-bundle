# 安裝指南（INSTALL）

本指南說明如何把本工具包的 skill 安裝到 Claude Code / Cowork / claude.ai，
以及如何自行重現打包與檢查授權。

> ⚠ **授權前提**：`skills/_noncommercial/` 之下的 skill 為 **CC-BY-NC 4.0**，
> 僅限非商業用途、不可重新授權。商業場景請勿安裝該目錄，改用速查表中的 MIT 替代。

---

## 0. 取得本 repo

```bash
git clone https://github.com/<USER>/claude-code-research-skills-bundle.git
cd claude-code-research-skills-bundle
```

skill 已隨 repo 一併附上（位於 `skills/`）。如需依固定 SHA 重新打包：

```bash
bash scripts/vendor.sh          # 依 pinned SHA 重新 vendor 各 skill
bash scripts/check-licenses.sh  # 輸出授權報告
```

需求：`git`、`bash`（macOS 自帶 3.2 即可）。

---

## 1. 認識 skill 結構

每個 skill 是一個資料夾，內含 `SKILL.md`（YAML frontmatter + 指示內容），
可能還有 `references/`、`scripts/`、`templates/` 等附屬資源。安裝時請**整個資料夾**
複製，不要只拿 `SKILL.md`（claude.ai 情境例外，見下）。

```
skills/
├── nature-reader/              # MIT
│   ├── SKILL.md
│   ├── LICENSE
│   └── references/ ...
├── research-zh/                # MIT，內含 5 個子 skill
│   ├── LICENSE
│   ├── research/SKILL.md
│   └── research-deep/SKILL.md ...
└── _noncommercial/             # ⚠ CC-BY-NC 4.0
    └── deep-research/
        ├── SKILL.md
        ├── LICENSE
        ├── NOTICE.md
        └── ATTRIBUTION.md
```

---

## 2. 四種安裝情境

### (a) 專案層級
只在某個專案內啟用：
```bash
mkdir -p /path/to/project/.claude/skills
cp -R skills/nature-reader /path/to/project/.claude/skills/
cp -R skills/research-zh   /path/to/project/.claude/skills/
```

### (b) 全域
對所有專案啟用：
```bash
mkdir -p ~/.claude/skills
cp -R skills/nature-figure ~/.claude/skills/
```
> 同名 skill 以專案層級優先於全域。

### (c) Claude Cowork（桌面版）
把本 repo（或你挑好的子集）資料夾設為 Cowork 工作目錄即可，Claude 會自動讀取
各 `SKILL.md` 並依任務描述觸發，**無需手動複製**。

### (d) claude.ai Project
1. 在 Project 的知識庫上傳各 skill 的 `SKILL.md`。
2. 注意單檔上限約 **200KB**；過大的 skill 只放 `SKILL.md`，附屬檔案酌情精簡。
3. frontmatter 的 `version` / `last_updated` 等欄位須置於 **`metadata:`** 底下，
   否則可能解析失敗（Imbad 系列已是此格式，可直接參考）。

---

## 3. 驗證安裝

* Claude Code：開新 session，用 skill `description` 中提到的中文觸發詞（如「精讀論文」「論文降 AI 率」）測試是否自動觸發。
* 也可在 Claude Code 內以 `/` 查看可用 skill 清單。

---

## 4. 更新

1. 編輯 `scripts/vendor.sh` 內對應上游的 `SHA_*` 至新 commit。
2. 重新執行 `bash scripts/vendor.sh && bash scripts/check-licenses.sh`。
3. 確認授權報告無新增的 NC / copyleft / 缺 LICENSE 項，再更新 `CREDITS.md`、
   `NOTICE`、`CHANGELOG.md`。

---

## 5. 常見問題

**Q：可以商業使用嗎?**
A：`skills/` 下 MIT 的部分可以（須保留授權與署名）；`skills/_noncommercial/`
為 CC-BY-NC 4.0，**不可商業使用、不可重新授權**。

**Q：`omics-analysis` 在哪?**
A：目前無授權明確的現成上游，標記「待自建」，未打包。建議自行把實驗室慣用的
R/Python 生信流程固化成 skill。

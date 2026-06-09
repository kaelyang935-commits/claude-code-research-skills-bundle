# CHANGELOG

本檔記錄本 repo 的「打包(vendor)/更新」歷程。各上游 skill 自身的版本見其 `SKILL.md`。

格式參考 [Keep a Changelog](https://keepachangelog.com/)。日期為 YYYY-MM-DD。

## [0.1.0] — 2026-06-09

### 新增
* 初始打包：以固定 commit SHA vendor 進 21 個 MIT skill + 4 個 CC-BY-NC skill。
* 五階段 16 任務中文索引（README 速查表）。
* `scripts/vendor.sh`：依 pinned SHA 可重現打包。
* `scripts/check-licenses.sh`：授權掃描報告（類型統計 / 缺 LICENSE / NC / copyleft 警示）。
* `docs/INSTALL.md`：四種安裝情境說明。

### 打包來源與 pinned SHA
| 上游 | SHA | 授權 |
|---|---|---|
| Yuan1z0825/nature-skills | `832b70c` | MIT |
| Galaxy-Dawn/claude-scholar | `34d0cdb` | MIT |
| Weizhena/Deep-Research-skills | `e5479f8` | MIT |
| Yezery/aigc-down-skill | `dc47917` | MIT |
| op7418/Humanizer-zh | `91f3d39` | MIT |
| free-revalution/AIGC-Detector-Pro | `ccae71e` | MIT |
| Imbad0202/academic-research-skills | `b5a3370` | CC-BY-NC 4.0（`_noncommercial/`） |

### 備註
* `omics-analysis`（組學數據分析）暫無授權明確的現成上游，標記「待自建」，未打包。
* 名稱對照：`manuscript-writing`=`ml-paper-writing`、`ai-check`=`aigc-detector`、
  `humanize`=`humanizer-zh`、`pdf`=Claude 內建。詳見 CREDITS.md。

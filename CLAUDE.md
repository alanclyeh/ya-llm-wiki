# ya-llm-wiki 開發規則

這個 repo 是公開的 Claude Code plugin。回覆與文件用繁體中文，技術名詞保留英文。

## 結構

- `.claude-plugin/`：`plugin.json`（版本號在這）、`marketplace.json`。
- `skills/llm-wiki/SKILL.md`：skill 本體，在 vault schema 之上加嚴流程。
- `skills/llm-wiki/assets/vault/`：`init` 複製給使用者的 vault 範本（schema `CLAUDE.md`、`templates/`、`gitignore`）。這裡的 `CLAUDE.md` 是給使用者 vault 用的，不是本 repo 的規則。
- `skills/llm-wiki/scripts/`：`check_evidence.py`（lint 證據檢查，用 uv 跑，零依賴）、`brief_status.sh`（brief 快取狀態）。

## 改動時的契約

- 分層：vault schema（`assets/vault/CLAUDE.md`）是規則來源，`SKILL.md` 只加嚴、不重複定義。兩邊衝突時以 schema 為準。
- `SKILL.md` 的 brief「筆記架構」或「寫法」有不相容變更時，把 `brief-version` +1（`brief_status.sh` 讀這個值判斷過期）。
- 以下字串由腳本、schema、範本共用，改一處要同步改全部：`來源 - ` 頁名前綴、`問答歸檔`（guide kind）、log 標題 `## [YYYY-MM-DD] ingest | no material: <path>`、frontmatter `raw:`／`sources:`／`type:`。
- `check_evidence.py` 的候選規則已凍結，見其 docstring；新增形式先改 docstring 再改 regex。
- SKILL.md 引用自己的檔案一律用 `${CLAUDE_SKILL_DIR}/…`，不要寫死 `.claude/skills/…`（plugin 安裝路徑不同）。
- 發版時更新 `plugin.json` 的 `version`。

## 測試

在 scratchpad 建一個假 vault（`raw/`、`wiki/`、一頁來源頁），在該目錄執行：

```bash
uv run <repo>/skills/llm-wiki/scripts/check_evidence.py .
bash <repo>/skills/llm-wiki/scripts/brief_status.sh
```

## 公開前隱私檢查

不要加入任何個人 vault 的 `raw/`、`wiki/`、`briefs/` 內容或 `.obsidian/` 設定。

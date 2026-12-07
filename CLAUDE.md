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
- SKILL.md 引用自己的檔案一律用 `${CLAUDE_SKILL_DIR}/…`，不要寫死 `.claude/skills/…`（plugin 安裝路徑不同）。Claude Code 在 skill 載入時代換這個變數，#5 已實測。

## 測試

修改 `scripts/` 後，必須在 repo 根目錄執行回歸測試，結果必須是 `PASS`：

```bash
bash tests/run.sh
```

- `tests/fixture/` 是假 vault，`tests/expected/` 是兩支腳本的預期輸出。
- 輸出有意改變時，執行 `bash tests/run.sh --update`，再逐行檢查 `git diff tests/expected/`。
- fixture brief 的 `brief-version: CURRENT` 代表與 `SKILL.md` 相同。`brief-version` 加 1 時，不必修改 fixture。

修改 `.claude-plugin/` 或 `SKILL.md` 後，必須執行 `claude plugin validate .`，結果必須是 `Validation passed`。`.DS_Store` 與 icon 的警告可以忽略。

### 實測 plugin（發版前）

用 headless Claude 實際執行 skill。步驟見 #5 的留言。

- 從 desktop app 的 session 執行 `claude` 時，必須用 `env -i HOME="$HOME" PATH="$PATH" USER="$USER" LANG=en_US.UTF-8 claude …`。不清掉繼承的環境變數時，CLI 讀不到登入。
- `claude auth status` 顯示 `"loggedIn": false` 時，請作者執行 `claude auth login`。Claude 不得代為登入。
- 提示字必須用 stdin 傳入（`echo "<提示>" | claude -p …`）。`--allowedTools` 是可變長度參數，會把後面的提示字當成工具名稱。
- 接續同一對話用 `--resume <session_id>`。`session_id` 從 `--output-format stream-json` 的最後一行取得。
- 測試不得改動作者的全域設定：
  - plugin 用 `--scope project` 安裝在 scratchpad 的測試資料夾。
  - 測試後，執行 `claude plugin uninstall … --scope project` 與 `claude plugin marketplace remove ya-llm-wiki`。
  - 不得把 skill 複製到 `~/.claude/skills/`。

## 公開前隱私檢查

- 不要加入任何個人 vault 的 `raw/`、`wiki/`、`briefs/` 內容或 `.obsidian/` 設定。
- commit、issue、release 不得包含本機路徑、個人 vault 名稱、個人 email。

## 工作規範

- 動工前，先與作者討論計畫。作者同意後，才修改檔案。
- 給作者的回覆用繁體中文。請作者選擇時，用選單。
- push 與發版前，必須取得作者同意。

### git

- commit 用這個 repo 的 local git 身分（GitHub noreply email）。不得用個人 email。
- 只 `git add` 要提交的檔案。不得用 `git add -A`。
- `HANDOFF.md` 是本機交接檔，內含個人路徑，不得 commit。
- 已 push 的 tag 不得移動或重建。tag 之後的修正放在新的 commit。

### 發版

1. 執行 `bash tests/run.sh` 與 `claude plugin validate .`。
2. 依上方「實測 plugin」執行 `init`、`ingest`、`lint`、`brief`。
3. 更新 `.claude-plugin/plugin.json` 的 `version` 與 `CHANGELOG.md`。
4. 建立 annotated tag `v<版本>`，push tag。
5. 用 `CHANGELOG.md` 該版的內容建立 GitHub release。

第 2 步沒有執行或阻塞時，release 必須標記為 pre-release。實測通過後，再取消標記。

### issue 與工作紀錄

- 工作 session 結束前，有需要交接的待辦時，自動執行以下動作，不必先問作者：
  1. 為每項待辦開一個 GitHub issue，一個 issue 一項工作。
  2. 開一個匯總 issue（工作紀錄），連結本次開的待辦 issue。匯總 issue 建立後即關閉。
- 已有 issue 涵蓋的待辦，不得重複開。改在原 issue 留言補充。
- issue 內文分「問題」與「要做」兩節。「要做」寫可以檢查的結果，用 checkbox。
- 完成 issue 的 commit 必須寫 `Closes #<編號>`，讓 issue 自動關閉。
- 沒有 commit 的 issue（只有驗證或設定），手動關閉，並在關閉留言寫出驗證結果。
- 關閉 issue 時，勾選已完成的 checkbox。
- issue 的一部分阻塞時，把阻塞的部分拆成新 issue，並寫出阻塞條件。原 issue 寫明拆分後再關閉。
- 每次交付後，也必須開一個匯總 issue，建立後即關閉。匯總 issue 的內容包含：術語、需求、決定、工作紀錄、驗證、後續 issue、待確認。範例見 #4。

### 回報格式

回報、issue、工作紀錄按 [ste-zht](https://github.com/dualface/ste-zht) 原則寫：

- 首句寫狀態與完成範圍。
- 狀態只用固定狀態詞：已完成、部分完成、未開始、進行中、已驗證、未驗證、失敗、跳過、阻塞、未確認。
- 工作狀態與驗證狀態分開寫。驗證必須寫出檢查方法、結果與範圍。
- 一句一事。不敘述過程。不用「可能」「大概」掩蓋不確定，改寫「未確認」與確認方法。

# ya-llm-wiki

> **English:** A Claude Code plugin that turns an Obsidian vault into a Karpathy-style LLM Wiki. You collect sources into `raw/`; Claude compiles them into a cross-linked `wiki/`, keeps every number, date and quote traceable to the raw text, and can lint, review and write reading briefs. The skill and vault schema are written in Traditional Chinese. 


一個 Claude Code plugin，把 Obsidian vault 變成 Karpathy 式的 LLM Wiki：你負責收集來源和提問，Claude 負責整理、交叉連結、保持一致。

## 特色

- **三層結構**：`raw/` 放原始來源，`wiki/` 由 Claude 編寫，`briefs/` 是閱讀筆記快取。
- **來源逐字原則**：wiki 裡的數字、日期、引文都能在 raw 原文逐字找到，`lint` 時用腳本驗證。
- **子指令**：`init`、`ingest`、`query`、`research`、`lint`、`review`、`archive`、`brief`。
- **純 markdown**：頁面不依賴社群外掛，手機上的 Obsidian 也能直接讀。

## 需求

- [Claude Code](https://claude.com/claude-code)
- [Obsidian](https://obsidian.md)（選用，任何 markdown 編輯器都能讀）
- [uv](https://docs.astral.sh/uv/)：`lint` 用來執行 `check_evidence.py`
- `bash`、`shasum`：`brief` 用（macOS、Linux 內建）

## 安裝

### 方式一：plugin（建議）

在 Claude Code 中執行：

```
/plugin marketplace add alanclyeh/ya-llm-wiki
/plugin install ya-llm-wiki@ya-llm-wiki
```

安裝後指令是 `/ya-llm-wiki:llm-wiki`。

### 方式二：手動複製 skill

把 `skills/llm-wiki/` 整個資料夾複製到以下其中一處：

- `~/.claude/skills/llm-wiki/`：所有專案都能用
- `<你的 vault>/.claude/skills/llm-wiki/`：只在這個 vault 用

安裝後指令是 `/llm-wiki`。

## 開始使用

1. 建立一個空資料夾當 vault，在 Claude Code 中以它為工作目錄。
2. 執行 `/ya-llm-wiki:llm-wiki init`。Claude 會列出要建立的檔案，確認後建立 `CLAUDE.md`、`templates/`、`raw/`、`wiki/`。已存在的檔案不會被覆蓋。
3. 用 Obsidian 開啟這個資料夾，並設定：
   - 設定 → 檔案與連結：「使用 [[維基連結]]」開、「新連結格式」選最短路徑、「附件預設存放位置」填 `raw/assets`。
   - 設定 → 核心外掛 → 範本：範本資料夾填 `templates`。
4. 匯入第一個來源：`/ya-llm-wiki:llm-wiki ingest <URL 或檔案路徑>`。

常用指令（手動安裝時把 `/ya-llm-wiki:llm-wiki` 換成 `/llm-wiki`）：

| 指令 | 用途 |
| --- | --- |
| `init` | 在目前資料夾建立 vault 結構 |
| `ingest <來源>` | 存進 `raw/`，判斷是否要編進 wiki，建立或更新頁面 |
| `query <問題>` | 依 wiki 內容回答，標明依據頁面 |
| `research <主題>` | 多來源搜尋後逐一 ingest |
| `lint` | 檢查斷鏈、frontmatter、證據是否對得上原文 |
| `review` | 回顧 backlog，找出可以整併或補頁的地方 |
| `archive` | 把剛才的問答歸檔成 wiki 頁 |
| `brief [文章]` | 寫一份閱讀筆記，存進 `briefs/` |

收集來源可以用 Obsidian Web Clipper，儲存位置設成 `raw/clips`。

## Backlog：wiki 的待辦清單

`wiki/backlog.md` 是你和 Claude 共用的待辦清單，也是 wiki 裡唯一你可以手動編輯的頁面。內容以檔案為準。

- **四個分區**：
  - `## 下一步行動`：要做的事。
  - `## 待決`：需要你決定的問題。
  - `## 以後再說`：暫時不處理的事。
  - `## 已完成`：做完的項目。
- **每項一行**，例如 `- [ ] 事項（YYYY-MM-DD，出處：lint）`。完成時改成 `- [x]`，句尾加 `✓ YYYY-MM-DD` 和一句說明，不刪除。
- **誰會寫進來**：
  - `ingest` 遇到要你決定的衝突或疑問時，會加進「待決」。
  - `lint` 發現內容判斷類的問題（矛盾、缺出處、過時）時，會加進「待決」。
  - 你自己想追的主題、想補的來源，也可以直接寫進來。
- **怎麼消化**：定期跑 `review`。Claude 會逐項檢查哪些已經解決、可以打勾，並建議新增項目。你同意後它才會改 backlog。

## 規則在哪裡改

vault 根目錄的 `CLAUDE.md` 是 wiki 的 schema（結構、命名、frontmatter、各操作流程），skill 只在它之上加嚴流程。想調整規則就直接改你 vault 裡的 `CLAUDE.md` 和 `templates/`。Claude 修改這兩處前會先徵求你同意。

## 選用：iCloud 同步＋iPhone 只讀

1. vault 放在 `iCloud Drive/Obsidian/<vault 名>`（Obsidian iOS 的要求），在 Finder 對它按右鍵選「保持下載」，避免檔案被卸載到雲端導致讀不到。
2. 想用 git 追蹤 Claude 的異動，但不想讓 `.git` 同步到手機，就把 git 目錄放到 vault 外：

   ```bash
   cd "<你的 vault 路徑>" && git init --separate-git-dir ~/.gitdirs/<vault 名>
   ```

3. 手機上不要裝社群外掛，只用內建的連結、反向連結、搜尋與圖譜。
4. 想從手機遙控：在 Mac 的 Claude Code session 執行 `/remote-control`，再到 iPhone 的 Claude app 的 Code 分頁找到該 session。Mac 必須保持開機，session 要持續執行。建議在你的 vault `CLAUDE.md` 加一條「遙控時回覆保持簡短」。

## 安全提醒

- 這個 skill 刻意不封鎖 Claude 修改 `raw/`，因為你會請它搬移、標籤、刪除來源。保障是 `CLAUDE.md` 的「整理 raw/」規則（先列清單等確認、搬移後同步 wiki、刪除不連帶刪頁、全部寫進 log），加上 git。批次搬移或刪除前先 commit。
- `ingest` 時來源內容會送到 Anthropic 的 API 處理。放進公司內部或機密文件前，先確認公司的資料政策。

## 致謝與授權

- 概念來自 Andrej Karpathy 的 [LLM Wiki](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)。
- skill 與 `check_evidence.py` 改編自 [Astro-Han/karpathy-llm-wiki](https://github.com/Astro-Han/karpathy-llm-wiki)（MIT）。
- 以 [MIT](LICENSE) 授權釋出。

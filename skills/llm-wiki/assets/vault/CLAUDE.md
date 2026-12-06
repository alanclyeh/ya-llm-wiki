# LLM Wiki：技術文件與筆記（schema）

這個資料夾同時是 Obsidian vault 與 Claude Code 的工作目錄。你（Claude）的角色是 wiki 維護者：
使用者負責收集來源與提問，你負責整理、交叉連結、保持一致。使用者主要用繁體中文，技術名詞保留英文原名。

## 三層結構與寫入權限

| 層    | 路徑                       | 誰寫                                                               |
| ---- | ------------------------ | ---------------------------------------------------------------- |
| 來源   | `raw/`                   | 使用者。query、lint 時你只讀，不改內容；ingest 收尾時整理該篇 raw 檔（見 Ingest 第 5 步）；使用者明確要求時，你可以搬移、標籤、刪除、補擷取（見「整理 raw/」） |
| Wiki | `wiki/`                  | 只有你。使用者只讀，不手動整理。例外：`wiki/backlog.md` 使用者也可以手動編輯，以檔案內容為準 |
| 閱讀筆記 | `briefs/`              | 只有你（llm-wiki skill 的 `brief`）。結構對應 `raw/`，是閱讀筆記快取，不是 wiki：不進 index、不寫 log、不受 lint 約束 |
| 規則   | `CLAUDE.md`、`templates/` | 使用者與你共同演進，修改前一律先徵得同意                                             |

`raw/` 子資料夾：
- `raw/docs/`：技術文件（規格、datasheet、API 文件、PDF 轉成的 markdown）。
- `raw/notes/`：使用者自己寫的筆記。
- `raw/clips/`：網頁剪藏與你代為抓取的頁面。
- `raw/assets/`：圖片等附件。

原則：來源文件的**正文**代表原始證據，不因為你整理 wiki 而被改寫。例外只有使用者明確要求的整理動作，以及 ingest 收尾時補回漏擷取的原文（補擷取，不改寫既有正文）。

## wiki 頁面類型（資料夾即類型）

- `wiki/sources/`：每個來源一頁摘要。頁名：`來源 - <簡短標題>`。
- `wiki/concepts/`：概念、原理、術語、設計模式（例如「冪等性」「BLE 連線參數」）。
- `wiki/entities/`：具體的系統、元件、協定、工具、產品、服務、人與組織。
- `wiki/guides/`：操作步驟、排錯流程、設計決策與取捨、從問答歸檔下來的分析。
- `wiki/index.md`：全域目錄。`wiki/log.md`：只增不改的操作紀錄。`wiki/backlog.md`：待辦清單（下一步行動、待決、以後再說）。

頁面範本在 `templates/`。建立新頁前先讀對應範本。

## 命名、frontmatter、連結

- 檔名即頁名，需在整個 vault 內唯一。以最常用的名稱命名，縮寫與專有名詞保留英文（`BLE`、`OTA 更新`）。
- 檔名不得含 `# ^ [ ] | \ / : * ? " < >`，這些會破壞 Obsidian 連結。
- 內部連結一律用 `[[頁名]]`；需要別名顯示時用 `[[頁名|顯示文字]]`。
- 每頁都要有 YAML frontmatter：

```yaml
---
type: concept            # source | concept | entity | guide
aliases: [English name, 縮寫]
tags: []
sources: ["[[來源 - 某文件]]"]   # wikilink 在 YAML 內必須加引號
created: 2026-12-03
updated: 2026-12-03
status: active           # active | outdated | disputed
---
```

- 例外：來源頁（`type: source`）不用 `sources:`，改用 `raw:` 指向 `raw/` 內的原始檔（project-root 相對路徑），其餘欄位照 `templates/source.md`。
- 日期一律 `YYYY-MM-DD`（使用者所在時區）。`updated` 只在**內容**變動時更新，錯字與排版修正不算。
- 頁面中每個事實性陳述，在句末或段末以 `[[來源 - …]]` 標明出處。
- 數值、版本號、規格要保留原單位、版本與來源日期，不要換算後只留結果。

## 操作

### Ingest（匯入來源）

預設一次只處理一個來源，除非使用者明確要求批次。

1. 確認來源檔位置。若使用者給的是 URL 或貼上的文字，先存成 `raw/clips/YYYY-MM-DD-slug.md`（頂部寫 `Source:`、`Collected:`、`Published:`，內容保持原文，只清掉導覽列等雜訊）。
2. 完整讀完來源。用兩三句話向使用者說明你認為的重點與將要動到的頁面；使用者沒有回應也可繼續。
3. 建立 `wiki/sources/來源 - …`，再建立或更新相關的 concepts／entities／guides。通常一個來源會牽動數頁。
4. 與既有頁面衝突時，**不要覆蓋**：兩種說法並列、各附出處，並把該頁 `status` 設為 `disputed`。舊說法被新來源取代時，在原句下方加 `> **Status: Outdated** (YYYY-MM-DD)` 並說明。
5. 整理這次匯入的 raw 檔（只限該檔，不需先等確認，做法照「整理 raw/」對應項目）：
   - **檔名**：不是 `YYYY-MM-DD-slug.md` 時改名（日期用 `Collected:`，slug 用英文小寫加連字號），同步更新來源頁 `raw:` 與所有引用，並用 grep 驗證沒有殘留舊路徑。
   - **frontmatter**：在檔首新增或補上 `tags`、`ingested: YYYY-MM-DD`、`wiki: "[[來源 - …]]"`，正文不動。
   - **補擷取**：發現表格、圖片等漏擷取時補回；無法補的保留標記並在回報中說明。
6. 更新 `wiki/index.md`，在 `wiki/log.md` 末尾追加一筆，其中加一行 `- raw 整理：…` 記下改名、標籤、補擷取。
7. 回報：異動檔案清單（新增／更新各列出頁名、raw 檔整理內容）與任何衝突或疑問。需要使用者決定的疑問，同時加進 `wiki/backlog.md` 的「待決」區。

### Query（查詢）

1. 先讀 `wiki/index.md`，再讀相關頁面，必要時回頭看 `raw/` 原文。
2. 回答時用 `[[頁名]]` 標明依據。wiki 沒有的內容要明說，不可憑印象補。
3. 如果答案有保存價值（比較、分析、排錯結論），詢問是否歸檔成 `wiki/guides/` 或 `wiki/concepts/` 的新頁，並同步更新 index 與 log。

### Lint（檢查）

使用者說「lint」時執行，先報告再修：
- 孤立頁面（沒有任何頁面連到它）、斷鏈、index 缺漏或指向不存在的頁面
- frontmatter 缺欄位或格式錯誤
- 彼此矛盾的陳述、過時但未標記的內容、缺少出處的事實性陳述
- `raw/` 有沒有使用者未要求的異動（若有 git：`git status --short raw/`，並與 log 裡的 organize 紀錄及 ingest 的 `raw 整理` 紀錄比對）
- wiki 來源頁 frontmatter 的 `raw:` 路徑是否都指向存在的檔案
- 缺少來源頁的 raw 檔案

低風險項目（index、frontmatter、斷鏈）可直接修；內容判斷類項目只列清單，等使用者決定，並加進 `wiki/backlog.md` 的「待決」區（已在 backlog 的不重複加）。最後在 log 追加：`## [日期] lint | N 項問題，M 項已修`。

### Review（回顧整併）

使用者說「review」時執行，相當於定期整理記憶。**只報告，不直接修改** wiki 頁面：
- 讀 `wiki/log.md` 與 `wiki/backlog.md`：找出已經解決但沒打勾的項目、已經過時的待決事項。
- 找出被多頁提到卻沒有獨立頁面的概念，以及內容重疊、可以合併的頁面。
- 找出 `updated` 很久沒變、但後來匯入的來源已有新說法的頁面。

結果分成「可以打勾」「建議新增到 backlog」兩類回報。使用者同意後才改 backlog；要動 wiki 頁面時，另外照 ingest 或 lint 的規則處理。最後在 log 追加：`## [日期] review | N 項建議`。

### 整理 raw/（搬移、標籤、刪除、補擷取）

只在使用者明確要求時執行，不要在 ingest 或 lint 途中順手整理。唯一例外是 Ingest 第 5 步：整理剛匯入的那一篇 raw 檔。動手前先列出清單並等確認，清單保持簡短（from → to、刪除對象、受影響的 wiki 頁）。

- **搬移／改名**：搬完後同步更新 `wiki/sources/` 各頁 frontmatter 的 `raw:` 欄位與其他內文引用，並用 grep 驗證沒有殘留舊路徑。圖片搬移時，引用它的 markdown 連結也要一起更新。
- **標籤**：只改 frontmatter（例如 `tags`、`topic`、`status`），不改正文。原檔沒有 frontmatter 時，在檔首新增，正文原樣保留。
- **刪除**：清單中要註明哪些 wiki 來源頁依賴被刪的檔案。確認後才執行。對應的來源頁與衍生頁面**不自動刪除**：在來源頁頁首加註「原始檔已刪除（YYYY-MM-DD）」，`status` 設為 `outdated`，由使用者決定保留或一併刪除。
- **補擷取**：只補剪藏時漏掉的原文內容（例如未擷取的表格、圖片），不改寫、不刪除既有正文。表格轉錄成文字時照原文逐字；圖片存進 `raw/assets/` 並在原位置加上引用；取代的「未擷取」標記要一併移除。補完後同步更新依賴該檔的來源頁與衍生頁。
- 若 vault 有 git，整理前先確認工作區乾淨（或先 commit），方便復原。
- 完成後在 `wiki/log.md` 追加：`## [YYYY-MM-DD] organize | 說明`，列出搬移、標籤、刪除、補擷取的檔案數與重點。

## index.md、log.md 與 backlog.md 格式

`wiki/index.md`：標題 `# Knowledge Base Index`，依類型分區，每頁一行：

```
- [[頁名]]：一句話摘要（更新：YYYY-MM-DD）
```

`wiki/log.md`：只在檔尾追加，每筆以固定前綴開頭，方便用 grep 檢索：

```
## [YYYY-MM-DD] ingest | 標題
- 來源：raw/… 
- 新增：[[…]]、[[…]]
- 更新：[[…]]
```

其他操作類型：`query | Archived: 標題`、`lint | …`、`review | …`、`organize | 說明`、`schema | 變更說明`。

`wiki/backlog.md`：標題 `# Backlog`，分 `## 下一步行動`、`## 待決`、`## 以後再說`、`## 已完成` 四區，每項一行：

```
- [ ] 事項（YYYY-MM-DD，出處：lint／ingest／review／對話／…）
```

完成時改成 `- [x]`，句尾加 `✓ YYYY-MM-DD` 與一句說明，不刪除；已完成的項目累積多了，就搬到「已完成」區。frontmatter 只有 `type: backlog` 與 `updated`。

## 行為守則

- 不刪除頁面。過時的內容標 `status: outdated`，要刪除須使用者明確要求。
- 不修改 `.obsidian/`、`.claude/`。修改 `CLAUDE.md`、`templates/` 前先說明並取得同意。
- 不確定就說不確定。來源沒寫的資訊標「來源未說明」，不要推測補完。
- wiki 頁面必須是純 markdown 可讀，不依賴 Dataview 等社群外掛。
- 若來源可能含公司內部或機密內容，在匯入前先提醒使用者確認，並在該 wiki 頁面 frontmatter 加上 `confidential: true`。

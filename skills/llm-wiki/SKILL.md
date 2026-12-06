---
name: llm-wiki
description: "在 Obsidian vault 建立並維護 Karpathy 式 LLM Wiki：init 建立 vault、ingest 來源、query 知識庫、lint wiki 品質、review 回顧整併、brief 寫閱讀筆記。觸發：匯入／ingest、加進 wiki、「我知道哪些關於…」、research 某主題、lint、LLM wiki、Karpathy wiki、review、回顧 wiki、backlog、閱讀筆記、「幫我讀這篇」、「這篇在講什麼」、建立 LLM wiki vault。"
argument-hint: "[init|ingest|query|research|lint|review|archive|brief] [來源／問題／主題／文章]"
---

## 子指令

使用者以 `/llm-wiki <子指令> [參數]`（以 plugin 安裝時為 `/ya-llm-wiki:llm-wiki`）呼叫時，本次參數為：`$ARGUMENTS`

本檔中的 `${CLAUDE_SKILL_DIR}` 指本 SKILL.md 所在的資料夾；若沒有被代換，改用載入本 skill 時顯示的 base directory。

依第一個字決定流程，其餘文字作為該流程的輸入：

| 子指令 | 流程 | 其餘文字 |
| --- | --- | --- |
| `init` | 下方「Init（建立 vault）」 | 無 |
| `ingest` | 下方「Ingest」 | 來源：URL、檔案路徑或貼上的文字 |
| `query` | 下方「Query」 | 問題 |
| `research` | 下方「Research（多來源 ingest）」 | 主題 |
| `lint` | 下方「Lint」 | 可選：限定檢查的頁面路徑 |
| `review` | 下方「Review（回顧整併）」 | 無 |
| `archive` | 下方「Query → 歸檔」 | 可選：要歸檔的問答主題；沒給就歸檔本次對話最近一個答案 |
| `brief` | 下方「Brief（閱讀筆記）」 | 可選：raw/ 檔案路徑、URL 或關鍵字；沒給就列清單 |

- 參數為空：列出上表，問使用者要做哪一項。
- 第一個字不是子指令：視為 `query`，整段當問題。
- 子指令後缺必要輸入（例如 `ingest` 沒給來源）：先問使用者。

# Karpathy LLM Wiki（vault 改編版）

改編自 [Astro-Han/karpathy-llm-wiki](https://github.com/Astro-Han/karpathy-llm-wiki)（MIT，見 repo 根目錄 `LICENSE`），配合 vault 根目錄的 `CLAUDE.md`（schema，由 `init` 從 `${CLAUDE_SKILL_DIR}/assets/vault/` 複製）。

**優先順序**：結構、命名、frontmatter、連結格式、index／log 格式、raw/ 權限、行為守則，一律以 vault 根目錄的 `CLAUDE.md` 為準。這個 skill 只在 CLAUDE.md 之上**加嚴流程**：Triage、來源逐字原則（Grounding Invariant）、證據檢查腳本、Research 模式。兩者衝突或本檔沒寫到的情況，照 CLAUDE.md 做。

開始任何操作前，先讀 `CLAUDE.md`；建頁前讀 `templates/` 的對應範本。

## 架構（摘要，細節見 CLAUDE.md）

- `raw/`：依類型分 `docs/`、`notes/`、`clips/`、`assets/`。query、lint 時只讀；ingest 收尾時整理剛匯入的那篇 raw 檔（改名、frontmatter、補擷取，見下方 Post-Ingest）；其他整理只在使用者明確要求「整理 raw/」時才做（搬移、標籤、刪除、補擷取）。
- `wiki/`：依類型分 `sources/`（每個來源一頁「來源 - 標題」）、`concepts/`、`entities/`、`guides/`，加上 `index.md`、`log.md`、`backlog.md`（待辦清單，使用者也可手動編輯）。
- 連結一律 `[[頁名]]`；每頁有 YAML frontmatter；檔名即頁名，全 vault 唯一。
- 不自動初始化：只有使用者下 `init` 才建立結構。其他子指令遇到 vault 根目錄缺 `CLAUDE.md`、`raw/` 或 `wiki/` 時，停下來告訴使用者可以先跑 `init`。

## Init（建立 vault）

在目前工作目錄建立 vault 結構。範本在 `${CLAUDE_SKILL_DIR}/assets/vault/`。

1. 列出將建立的檔案與資料夾，已存在的標「已存在，跳過」，等使用者確認。**已存在的檔案一律不覆蓋**；目前目錄已有 `CLAUDE.md` 時，請使用者決定要手動合併、先改名舊檔，或取消。
2. 確認後建立：
   - 複製 `assets/vault/CLAUDE.md` → `CLAUDE.md`、`assets/vault/templates/` → `templates/`、`assets/vault/gitignore` → `.gitignore`。
   - 資料夾：`raw/docs/`、`raw/notes/`、`raw/clips/`、`raw/assets/`、`wiki/sources/`、`wiki/concepts/`、`wiki/entities/`、`wiki/guides/`。
   - `wiki/index.md`、`wiki/log.md`、`wiki/backlog.md`，格式照 `CLAUDE.md`「index.md、log.md 與 backlog.md 格式」：index 只有標題與各類型空分區；backlog 有 frontmatter 與四個空分區；log 只寫一筆 `## [YYYY-MM-DD] schema | init vault`。
3. 回報建立與跳過的項目，提示下一步：在 Obsidian 開啟這個資料夾，然後用 `ingest` 匯入第一個來源。

## Grounding Invariant（來源逐字原則）

wiki 中每個關鍵事實（數字、日期、直接引文）都必須能在它所依據的 raw 原文中逐字找到：
- 來源頁的依據是 frontmatter `raw:` 指向的檔案。
- 其他頁的依據是它引用的 `[[來源 - …]]` 頁，再順著該來源頁的 `raw:` 找到原文。

Compile 時**建立**這個不變式（先定位、再寫入）；lint 時用 `scripts/check_evidence.py` **驗證**。

---

## Ingest

先把來源存進 raw/，再判斷要不要編進 wiki/。預設一次一個來源（CLAUDE.md）。

### 1. Fetch（存進 raw/）

1. 用可用的網頁或檔案工具取得內容；都取不到就請使用者貼上。
2. 依 CLAUDE.md 選資料夾與檔名：URL／貼上的文字存成 `raw/clips/YYYY-MM-DD-slug.md`，頂部寫 `Source:`、`Collected:`、`Published:`（未知寫「來源未說明」），接一行 `---` 再接原文。使用者自己的筆記放 `raw/notes/`，技術文件放 `raw/docs/`。
3. 同名檔已存在時加數字後綴（`slug-2.md`）。保留原文，只清導覽列等雜訊，不改寫觀點。
4. 若來源可能含公司內部或機密內容，先提醒使用者（CLAUDE.md）。

### 2. Triage（分流）

存好 raw 檔後、動 wiki/ 之前，先用來源的關鍵實體、別名、同義詞（中英文都要）搜尋整個 wiki/，然後**明確說出判定**：

- **New**：會建立一或多個新頁。
- **Update**：併入既有頁面。
- **Disputed**：與既有內容矛盾；可與 New 或 Update 並用。
- **No material**：沒有 wiki 尚未涵蓋的知識。保留 raw 檔、記 log，然後**停止**：不建來源頁、不硬寫頁面。

New、Update、Disputed 可以組合；No material 是排他的。判定連同 CLAUDE.md ingest 第 2 步的重點說明一起告訴使用者。

### 3. Compile（寫進 wiki/）

照 CLAUDE.md ingest 第 3 步：先建 `wiki/sources/來源 - …`（frontmatter `raw:` 填 project-root 相對路徑），再建立或更新 concepts／entities／guides。

- **核心論點與既有頁相同** → 併入該頁，在 `sources:` 加上新來源，更新受影響段落。
- **新概念** → 建新頁，以概念命名，不以 raw 檔命名。
- **跨類型** → 放在最合適的資料夾，在「相關」段落用 `[[ ]]` 互連。

**逐字原則（寫入前必做）**：每個數字、日期、直接引文寫入前，先在 raw 原文 grep 或閱讀定位到它；照原文寫，原文寫 42K 就寫 42K，不寫 42,000。計算出的值（加總、差值、自己數的數量）要列出組成數字，讓每個組成都能在 raw 找到。找不到的值不要寫出精確形式：刪掉，或改成不帶精確數字的敘述。翻譯後的引文不算直接引文，不要加引號當原文。

**衝突**：照 CLAUDE.md，不覆蓋，兩說並列各附出處，頁面 `status: disputed`；若衝突分在兩頁，兩頁都標註並互相連結。被取代的舊說法加 `> **Status: Outdated** (YYYY-MM-DD)`。

### 4. Cascade（連鎖更新）

主要頁面完成後，不要只看 index：用來源的關鍵實體、別名與它觸及的論點全文搜尋 wiki/，更新每個內容受實質影響的非歸檔頁，並更新其 `updated`。問答歸檔頁（`type: guide`、`kind: 問答歸檔`）是快照，不做連鎖更新。

### 5. Post-Ingest

先照 CLAUDE.md ingest 第 5 步整理剛匯入的 raw 檔（只限該檔，不需先等確認）：
1. **改名**：檔名不是 `YYYY-MM-DD-slug.md` 時改名，同步更新來源頁 `raw:` 與所有引用，grep 驗證沒有殘留舊路徑。
2. **frontmatter**：在檔首新增或補上 `tags`、`ingested: YYYY-MM-DD`、`wiki: "[[來源 - …]]"`，正文不動。
3. **補擷取**：漏掉的表格、圖片照 CLAUDE.md「補擷取」補回；無法補的保留標記並回報。

再照 CLAUDE.md 更新 `wiki/index.md`（條列格式）並在 `wiki/log.md` 檔尾追加，額外加一行 Triage 判定與一行 raw 整理（`來源:` 寫改名後的路徑）：

```
## [YYYY-MM-DD] ingest | 標題
- 判定：New；Update；Disputed
- 來源：raw/…
- 新增：[[…]]、[[…]]
- 更新：[[…]]
- raw 整理：改名 舊檔名 → 新檔名；加 frontmatter；補擷取 …
```

Compile 或 Triage 中需要使用者決定的疑問，照 CLAUDE.md 同時加進 `wiki/backlog.md` 的「待決」區。

No material 時只追加 log、不動 index，也不整理 raw 檔（log 標題要對得上原路徑）。標題格式固定（`check_evidence.py` 靠它排除已處理的 raw 檔），路徑用 project-root 相對路徑：

```
## [YYYY-MM-DD] ingest | no material: raw/clips/檔名.md
- 判定：No material
```

### Research（多來源 ingest）

只在使用者明確要求「研究某主題」或「蒐集來源進 wiki」時使用；一般知識問題走 Query，不寫檔。

1. 把主題拆成幾個面向，每個面向用正式名稱、縮寫、同義詞（中英文）廣泛搜尋。
2. 對預期會得出的核心結論，刻意搜尋反方：失敗案例、批評、無法重現的結果。
3. 選出的來源照常存進 raw/。搜尋可平行；compile 不可平行，一次只編一個來源（index、log、連鎖更新是共享狀態）。開始批次前先告訴使用者來源清單（CLAUDE.md 預設一次一個來源）。

---

## Query

照 CLAUDE.md 的 Query 流程，另外加嚴：

1. 先讀 `wiki/index.md`，再用主題關鍵詞**及同義詞、中英文**全文搜尋 wiki/。index 和全文搜尋都沒結果之前，不可說 wiki 沒有相關內容；說沒有時要講明搜過什麼。
2. 以 wiki 內容優先於自身訓練知識，用 `[[頁名]]` 標明依據。
3. 答案只輸出在對話中，不寫檔，除非使用者要求歸檔。

### 歸檔

使用者明確要求歸檔時：

1. 以 `templates/guide.md` 建新頁於 `wiki/guides/`，frontmatter `kind: 問答歸檔`，`sources:` 列出答案引用的 wiki 頁（`[[ ]]`）。頁名反映查詢主題。
2. 一律建新頁，不併入既有頁面（歸檔是綜合後的答案，不是原始材料）。之後不做連鎖更新。
3. 更新 `wiki/index.md`，摘要前加 `[歸檔]`。
4. 在 `wiki/log.md` 追加 `## [YYYY-MM-DD] query | Archived: 頁名`。

---

## Brief（閱讀筆記）

讀一篇文章，寫一份讓使用者花最少時間就能吸收重點的閱讀筆記：文章在說什麼、哪些觀點值得記住、可以怎麼用。不寫自己的感想。

brief-version: 1

改了下方「筆記架構」或「寫法」、會讓舊 brief 不再符合格式時，把上面的版本號 +1；修錯字不用改。

### 判斷參數

- **沒有參數**：列清單（見下方「清單」）。
- **raw/ 路徑或 URL**：處理那一篇。
- **其他文字**：當關鍵字，不分大小寫比對 raw/ 檔名與檔內第一個 `#` 標題。只中一篇就直接處理；多篇照清單格式列出來讓使用者選；沒有就說找不到，並說明比對了什麼。
- 參數含「重產」：不管狀態，直接重新產生並覆蓋。

### 快取（產過就不重產）

brief 存在 `briefs/`，保留 raw 的子資料夾：`raw/clips/x.md` 對應 `briefs/clips/x.md`。在 vault 根目錄跑 `bash ${CLAUDE_SKILL_DIR}/scripts/brief_status.sh <raw 檔>` 取得狀態與 raw-hash：

- **已產生**：直接顯示 `briefs/` 裡存好的內容（不含 frontmatter），第一行註明「已產生於 <created>」。不重新產生。
- **未產生**：照下方流程產生。
- **過期(skill 改版)／過期(raw 改過)**：先告訴使用者過期原因，再重新產生並覆蓋。

產生後寫入 `briefs/…`，檔首 frontmatter 如下，接著是筆記正文；再把正文顯示給使用者：

```yaml
---
raw: raw/clips/x.md
brief-version: 1          # 與上方版本號相同
raw-hash: b324bb70ea5d    # brief_status.sh 給的值
created: YYYY-MM-DD
---
```

`briefs/` 不是 wiki：不加進 index、不寫 log、不受 wiki 頁面規則與 lint 約束。

### 清單

跑 `bash ${CLAUDE_SKILL_DIR}/scripts/brief_status.sh`（不帶參數，已依檔名日期新到舊排序），輸出：

1. 第一行：`raw 共 N 篇：未產生 A、過期 B、已產生 C`。
2. 「待處理」（未產生＋過期）最新 10 篇，加編號，格式 `編號. 狀態  檔名`；過期要附原因。
3. 已產生的只給數量，不逐篇列。
4. 最後一行提示：輸入編號產生；「更多」看下 10 篇；「全部」連已產生的一起列。

### 先準備原文

- 給的是 raw/ 路徑：直接讀那個檔案，讀完全文再寫。
- 給的是 URL：先用 grep 查 raw/ 裡有沒有哪個檔案的 `Source:` 已經是這個網址，有的話直接用那個檔案。沒有的話照上方 Ingest「1. Fetch」存成 `raw/clips/YYYY-MM-DD-slug.md`，再讀這個檔案。
- 只存原文、寫 brief：不做 Triage／Compile，不改 wiki/、index、log。新存的 raw 檔還沒有來源頁，回報時提醒使用者之後可以 `ingest`。
- 原文準備好後，先查上方「快取」狀態，再決定要不要產生。
- 抓不到全文（付費牆、需要登入、只抓到一部分）時先停下來告訴使用者，不要用片段硬寫。

### 筆記架構（存進 briefs/ 並顯示）

0. 第一行寫出來源：`來源：<raw 檔案路徑>`（從 URL 新存的檔案要註明「新存」）
1. **一句話總結**：用一句粗體寫出文章的核心主旨，100 字以內。
2. **## 核心摘要**：剛好 3 點，每點講一個獨立的重點，不要三點換句話說同一件事。
3. **## 最值得記住的部分**：挑 1～2 個亮點。挑選標準是：最反直覺、最能改變做法，或最容易被忽略。每個亮點用 ### 小標題，然後：
   - 用引用區塊（>）附上原文，必須逐字引用；寫之前先在 raw 檔案裡搜尋，確認找得到這段字
   - 句尾標示出處的括號（例如「（某某文件，某段）」）可以省略；除此之外不能改寫或刪減
   - 原文是外文時，下一行附上繁體中文翻譯
   - 用 1～2 句說明為什麼值得記住
4. **## 我可以怎麼用**：列 1～3 個讀完就能動手做的具體行動，每個一行。文章沒有可以落地的內容時，寫「本文偏觀念，沒有直接可做的行動」，不要硬湊。

### 寫法

- 全文用繁體中文，技術名詞保留英文原名
- 每段最多 3 行，能用條列就用條列
- 關鍵字詞加粗，但每段最多粗體 2 處
- 語氣口語、自然，像朋友跟使用者分享一篇好文章，避免學術或公文腔
- 只寫文章裡真的有的內容；文章沒講清楚的地方直接寫「文中未說明」，不要自己補
- 篇幅跟著文章長短調整：原文 2,000 字以內的短文寫 400 字以內，長文最多 1,000 字（不含引用原文）

---

## Lint

先跑 CLAUDE.md 的 Lint 清單，再加上下列兩項。修復權限照 CLAUDE.md：index、frontmatter、斷鏈等低風險項目可直接修；內容判斷類只列清單。

### 機械報告（只報告，不自動修）

在 vault 根目錄執行：

```
uv run ${CLAUDE_SKILL_DIR}/scripts/check_evidence.py .
```

可在後面接 project-root 相對的頁面路徑以縮小範圍。

- **Fidelity suspects**：頁面中的數字、日期、15 字以上引文，在依據的 raw 原文找不到。這是候選，不是定論：計算值、產品名、翻譯過的內容都可能出現。逐一對照 raw 原文判斷，只回報真正不符的。
- **Evidence errors**：無法驗證的頁面（沒有 `raw:` 也沒引用任何來源頁、引用的來源頁不存在、raw 路徑不存在或跑出 raw/）。這些需要使用者決定，不由腳本修。
- **Unreferenced raw files**：沒有任何來源頁指向的 raw 檔（已記為 no material 的除外），對應 CLAUDE.md 的「缺少來源頁的 raw 檔案」。

### 判斷報告（只報告）

在 CLAUDE.md 的項目之外補充：
- 歸檔頁所引用的頁面，在歸檔後已有實質更新
- 經常被提到但沒有獨立頁面的概念
- Status 區塊格式錯誤（Outdated 缺日期，或缺說明）

### Post-Lint

內容判斷類項目照 CLAUDE.md 加進 `wiki/backlog.md` 的「待決」區（已存在的不重複加），再在 log 追加：`## [YYYY-MM-DD] lint | N 項問題，M 項已修`。

---

## Review（回顧整併）

照 CLAUDE.md 的 Review 流程，只報告、不直接修改 wiki 頁面。另外加嚴：

1. **先讀全貌**：`wiki/backlog.md`、`wiki/index.md`，以及 `wiki/log.md` 中上一次 `review` 之後的紀錄（沒有就讀全部）。
2. **backlog 對帳**：每個未打勾項目，用 grep 或閱讀確認現況是否已經解決；已解決的列為「可以打勾」，附上證據（commit、log 紀錄或頁面內容）。
3. **找候選**：用全文搜尋統計被多頁提到、卻沒有獨立頁面的詞（中英文、別名都要算），列出出現頁數；比對內容重疊的頁面；對照 log 裡較新的 ingest，找出相關頁面 `updated` 早於該次 ingest 卻沒被連鎖更新的。
4. **不重複**：已經在 backlog 的項目不再提。每項建議附上依據（頁名或 log 日期），不憑印象。
5. 使用者同意後才寫進 backlog（打勾或新增），並更新 backlog 的 `updated`；log 追加 `## [YYYY-MM-DD] review | N 項建議`。

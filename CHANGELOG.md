# Changelog

格式依 [Keep a Changelog](https://keepachangelog.com/zh-TW/1.1.0/)，版本號依 [Semantic Versioning](https://semver.org/lang/zh-TW/)。

## [0.1.0] - 2026-12-07

第一個公開版本。

### Added

- Claude Code plugin `ya-llm-wiki`：`.claude-plugin/plugin.json` 與 `marketplace.json`。
- `llm-wiki` skill，子指令：`init`、`ingest`、`query`、`research`、`lint`、`review`、`archive`、`brief`。
- `init`：從 `skills/llm-wiki/assets/vault/` 建立 vault，不覆蓋已存在的檔案。
- vault 範本：schema `CLAUDE.md`、4 個頁面範本、`.gitignore`。
- `check_evidence.py`：lint 時檢查 wiki 的數字、日期、引文能否在 raw 原文找到。
- `brief_status.sh`：列出 brief 快取狀態。
- 回歸測試：`tests/run.sh`，fixture 在 `tests/fixture/`。

### Verified

- 用 `/plugin` 安裝後，Claude 執行 `init`、`ingest`、`lint`、`brief` 都正常。見 [#5](https://github.com/alanclyeh/ya-llm-wiki/issues/5)。

[0.1.0]: https://github.com/alanclyeh/ya-llm-wiki/releases/tag/v0.1.0

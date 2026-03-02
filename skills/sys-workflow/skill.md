---
name: sys-workflow
description: "Use when receiving task instructions, starting a work session, or when the user says '開始今天的工作'. Guides the complete autonomous task loop with P0-P4 decision levels."
---

# Autonomous Workflow

核心：**95% 自動，人類只在 P0（架構/部署/不可逆）和 P1（每日計劃）介入。**

---

## Session 開始

使用者說「開始今天的工作」時才執行完整啟動：
1. 讀 Obsidian `待辦_當前.md` + `專案整體進度.md`
2. 掃 `git status` / branch 狀態
3. 一句話摘要 → 列出今日任務 + 優先順序（P1 等確認）

一般任務指令 → 直接進 Task Loop，不讀 Obsidian。

---

## Task Loop

### 1. 執行
- 探索 codebase → 規劃 → 委派 subagent
- P0 決策 → 暫停問人
- subagent 失敗 → 升級鏈（Haiku → Sonnet → Opus → P0）

### 2. 品質門檻
- 跑測試（pytest / vitest）
- 失敗 → 修復重試（最多 2 輪）→ 升級鏈

### 3. Commit（P2）
- 1 任務 = 1 commit
- 通知：`已完成: type: 描述（N 檔案）[hash]`

### 4. 紀錄（每個任務都做）
- 派 Haiku subagent 更新 Obsidian：`待辦_當前.md`（移除完成項）+ `專案整體進度.md`（更新完成度）
- 大任務（≥5 檔案 或 架構變更）→ 同時更新執行紀錄
- 值得記的教訓 → 寫入 auto-memory

### → 取下一個任務，無任務 → Session 結束

---

## Session 結束（P2）

- 完成/跳過的任務清單
- 下次建議（口頭，不強制寫 Obsidian）

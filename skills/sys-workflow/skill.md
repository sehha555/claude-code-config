---
name: sys-workflow
description: "Use when receiving task instructions, starting a work session, or when the user says '開始今天的工作'. Guides the complete autonomous task loop with P0-P4 decision levels."
---

# Autonomous Workflow

核心：**95% 自動，人類只在 P0（架構/部署/不可逆）和 P1（每日計劃）介入。**

---

## Session 開始 Checklist

1. 讀 Obsidian `待辦_當前.md` + `專案整體進度.md`
2. 載入 `sys-memory`（經驗庫回讀）
3. 掃 `git status` / branch 狀態
4. 比對 skill 列表，預載相關 skill
5. → 一句話摘要目前狀態

## 今日計劃（P1 — 唯一的開工前等待）

1. 列出任務清單 + 優先順序（依賴優先 > 影響範圍 > 難度）
2. 預估產出（幾個 commit、影響哪些模組）
3. **等使用者確認** → 確認後進入 Task Loop，不再逐步等人

---

## Task Loop（每個任務重複）

### Step 1：取任務
- 從清單取下一個未完成任務
- 無任務 → 跳到 Session 結束

### Step 2：準備（平行）
- 載入相關 skill（P4）
- 派 Sonnet subagent：建 Obsidian 任務筆記（P3）

### Step 3：執行
- 探索 codebase → 規劃 → 委派 subagent 執行
- 前後端可同時派不同 subagent
- 遇到 P0 決策 → 暫停問人
- subagent 失敗 → 升級鏈：Haiku → Sonnet → Opus → P0 問人

### Step 4：品質門檻
- 跑測試（pytest / vitest）
- 失敗 → 修復重試（最多 2 輪）→ 升級鏈 → 用盡 → P0 問人

### Step 5：Commit + Push（P2）
- 1 任務 = 1 commit，自動 push
- 通知：`已完成: type: 描述（N 檔案）[hash]`

### Step 6：紀錄（平行）
- 派 Sonnet subagent：更新 Obsidian 執行紀錄 + 任務狀態 + 待辦 + 進度
- 值得記的經驗 → 自動記錄到 sys-memory

### → 回到 Step 1

---

## Session 結束（P2）

- 完成任務清單 + commit 清單
- 被跳過的任務 + 原因
- 下次建議 + 交接摘要寫入 Obsidian

---

## 簡化模式

預估變更 < 3 檔案且不涉及架構 → 跳過 Phase 1 和 Obsidian 筆記，直接執行 + 紀錄。

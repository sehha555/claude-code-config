---
name: strategic-compact
description: 在邏輯斷點建議手動 compact，避免 auto-compaction 在任務中途觸發丟失 context。長 session 的 context window 管理策略。
---

# Strategic Compact — Context Window 管理

## 何時觸發

- 長 session 接近 context 上限（200K+ tokens）
- 多階段任務（研究 → 規劃 → 實作 → 測試）
- 切換不相關的任務
- 完成一個重要里程碑後

## 為什麼需要策略性 Compact？

Auto-compaction 在任意時間點觸發（可能在任務中途），會丟失：
- 中間推理過程
- 之前讀過的檔案內容
- 多步驟對話 context
- Tool call 歷史

策略性 compact 在**邏輯斷點**觸發，可以先保存重要狀態。

## Compact 時機決策表

| 階段轉換 | 是否 Compact？ | 原因 |
|----------|---------------|------|
| 研究 → 規劃 | **是** | 研究結果已整理成計畫 |
| 規劃 → 實作 | **是** | 計畫已寫入 TaskCreate |
| 實作中途 | **否** | 會丟失正在修改的 context |
| 實作 → 測試 | **視情況** | 如果 context 夠就不用 |
| Debug → 下一個功能 | **是** | 清除 debug 雜訊 |
| 失敗的方案 → 重新開始 | **是** | 清除錯誤路徑的 context |

## Compact 前的保存清單

在 `/compact` 之前，確保以下資訊已持久化：

| 已持久化（會保留） | 會丟失 |
|-------------------|--------|
| CLAUDE.md 指令 | 中間推理過程 |
| TaskCreate 任務清單 | 之前讀過的檔案內容 |
| Memory files (auto memory) | 多步驟對話 context |
| Git 狀態（已 commit 的） | Tool call 歷史 |
| 已寫入的檔案修改 | 未保存的分析結論 |

## Compact 前必做

1. **重要結論寫入 memory** — 如果有跨 session 有用的 insight
2. **任務進度更新 TaskUpdate** — 標記已完成的、記錄進行中的狀態
3. **未 commit 的修改確認** — `git status` 確認沒有遺失的變更
4. **帶摘要 compact** — `/compact 摘要：剛完成 X，下一步是 Y，注意 Z`

## 使用方式

```
/compact 摘要：完成了 ruff lint 修復（128 errors → 0），CI 已綠燈。
下一步：安裝 security-review skill。注意：pyproject.toml 的 ruff
設定已遷移到 [tool.ruff.lint]。
```

## 最佳實踐

1. **規劃完成後 compact** — 計畫已寫入，實作不需要研究 context
2. **Debug 完成後 compact** — 清除大量錯誤 log 和嘗試紀錄
3. **不要在實作中途 compact** — 會丟失正在修改的多檔案 context
4. **先寫再 compact** — 把重要資訊寫入檔案/memory 再 compact
5. **摘要要具體** — `/compact` 的摘要是 compact 後唯一的 context 線索

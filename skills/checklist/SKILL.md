# Pre-completion Checklist

任務完成前的必要檢查。手動觸發 `/checklist` 或 Claude 自動在任務完成前執行。

## 檢查項目

依序執行以下檢查，全部通過才算任務完成：

1. **測試通過** — 跑 `pytest`（後端）或 `vitest`（前端），確認全綠
2. **Git 安全** — 檢查 staged files 無 `.env` / secrets / credentials
3. **Obsidian 紀錄** — 任務本體 + 執行紀錄已建立或更新，連結到 TASK 節點（不是日期節點）
4. **待辦更新** — `待辦_當前.md` 已更新完成狀態 + Audit Trail
5. **Commit** — 訊息用繁體中文，format: `type: 簡短描述`

## 執行方式

逐項檢查，每項標記 PASS / FAIL。有 FAIL 的項目先修正再重新檢查。全部 PASS 後才進行 commit。

## 輸出格式

```
✅ 測試通過（124 passed）
✅ Git 安全（無敏感檔案）
✅ Obsidian 紀錄已更新
✅ 待辦已更新
✅ Commit 完成：type: 描述
```

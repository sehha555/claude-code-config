# Obsidian 知識庫（AI-OS）

Vault：`C:\Users\User\Documents\AI-OS`
完整規則：操作前先 Read `C:\Users\User\Documents\AI-OS\System\obsidian-rules.md`

## 防錯規則（最常犯的錯誤）
- **永遠不建立 ghost node** — `[[連結]]` 的目標必須已存在，不確定就先查
- **連結到 TASK 節點，不是日期節點** — 執行紀錄/決策紀錄 → `[[任務NN_名稱]]`
- **階層**：專案 → 日期 → 任務 → 執行紀錄/決策紀錄
- **只改 `#ai_fixable` 筆記**，沒有的只追加 `[[連結]]`
- **變更 vault 結構前先輸出 BEFORE/AFTER 樹狀圖**，等確認再動

## 格式
- 第一行：`#ai_fixable` + 分類 tag + `#claude_code`
- 末尾：`## 修改紀錄 (Audit Trail)` 最多 5 條，新增超過就刪最舊的
- 任務路徑：`Projects/{專案}/日期/日期_YYYY_MM_DD/Tasks/任務NN_名稱.md`

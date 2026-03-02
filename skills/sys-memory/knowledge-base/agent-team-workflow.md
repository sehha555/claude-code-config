#ai_fixable #經驗 #claude_code

# Agent Team 並行開發工作流程

歸屬：[[經驗庫]]

## 🔧 Haiku Agent Team 並行開發模式
**日期：** 2026-02-11
**情境：** 需要同時修改多個獨立檔案（無跨檔案依賴）時，用 Haiku agent 並行加速
**最佳實踐：**
- **適用場景**：多檔案獨立修改（每個 agent 的改動不依賴其他 agent 的結果）
- **不適用**：檔案間有順序依賴（如 A 的輸出是 B 的輸入）

## 🔧 分工策略：按檔案群組而非步驟切分
**日期：** 2026-02-11
**情境：** 計畫有 7 個步驟、8 個檔案，如何分配給 agent
**最佳實踐：**
- 按「相關檔案群組」分 agent，而非按計畫步驟一一對應
- 本次分法：① 後端工具（1 檔）② SSE 管線（2 檔）③ System Prompt（1 檔）④ 前端全部（4 檔）
- 每個 agent 2-4 個檔案為佳，太多會增加出錯機率

## 🔧 Prompt 撰寫要點
**日期：** 2026-02-11
**情境：** Haiku agent 需要精確的指令才能正確 Edit
**最佳實踐：**
- 給完整的「目前內容」和「目標內容」，不要只描述抽象意圖
- 對小改動用 Edit（給精確 old_string），對大改動用 Write（給完整檔案內容）
- 明確指示「先 Read 檔案，再用 Edit/Write 工具」
- 行號僅供參考，要求 agent 以實際內容匹配

## 🔧 Opus 主控 + Haiku 執行的職責分工
**日期：** 2026-02-11
**情境：** 大型任務中 Opus 和 Haiku 各自負責什麼
**最佳實踐：**
- **Opus 負責**：讀取所有檔案 → 理解架構 → 撰寫精確 prompt → 發派 agent → 驗證結果 → 修正問題 → 更新測試
- **Haiku 負責**：依 prompt 執行檔案修改（Read → Edit/Write）
- **測試由 Opus 做**：因為測試需要理解新舊型別差異，Haiku 容易漏改
- 本次實測：4 agent 並行 ~60 秒完成，Opus 驗證+測試更新 ~3 分鐘

## 🔧 驗證流程
**日期：** 2026-02-11
**情境：** agent 全部完成後如何確認品質
**最佳實踐：**
- Python 檔：`python -m py_compile` 語法檢查
- TypeScript 檔：`npx tsc --noEmit` 型別檢查
- 測試：跑完整測試套件（測試檔本身可能需要 Opus 手動更新）
- 預期：核心程式碼零錯誤，測試檔因型別變更需要同步更新

## 🔧 Bash Agent 權限陷阱 — 改用 general-purpose agent
**日期：** 2026-02-17
**情境：** 派 Bash agent（Haiku）用 sed 做機械式替換，被使用者的權限設定擋住
**最佳實踐：**
- **Bash agent 只能用 Bash tool**，如果使用者未預先允許 Bash 權限，agent 會卡死
- **解法**：機械式程式碼替換改用 `general-purpose` agent（有 Read + Edit + Write 工具），不依賴 Bash
- **或者**：直接在主對話用 Edit tool 自己改（適合檔案少、改動小的情況）
- **經驗法則**：agent 數量 > 3 個且改動簡單 → general-purpose agent 並行；≤ 3 個 → 主對話 Edit 更快

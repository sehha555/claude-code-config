#ai_fixable #經驗
# 工作流程最佳實踐

此分類記錄工作流程和效率相關的經驗和最佳實踐。

---

## 🔧 Skill 被動運行模式 vs Skill tool 主動呼叫
**日期：** 2026-02-14
**情境：** task-lifecycle 每次用 Skill tool 呼叫會 dump 117 行 SKILL.md 到 context，但實際規則是固定的 checklist，不需要每次重讀
**最佳實踐：**
- **被動模式**（適合固定流程 skill）：把核心規則嵌入 CLAUDE.md，每次對話自動載入，零額外 token
- **主動模式**（適合需讀取外部資料的 skill）：保留 Skill tool 呼叫，如 sys-memory 需要讀 _index.json
- **判斷標準**：skill 的規則是否每次都一樣？是 → 被動；需要動態讀取外部檔案？→ 主動
- **回報格式必須強制寫進 CLAUDE.md**：只說「呼叫 skill」不夠，要明確規定輸出什麼讓使用者可驗證

## 🔧 Subagent（Bash type）無法寫檔
**日期：** 2026-02-14
**情境：** 用 Task tool 派 Bash type subagent 建立多個檔案，agent 回報完成但檔案沒建立
**最佳實踐：**
- Bash type subagent 只有 Bash 工具，沒有 Write/Read/Edit 等專用工具
- 需要寫檔時改用 `general-purpose` subagent（有完整工具集）
- 或者直接自己用 Write 工具，不委派
- 多檔案建立場景：自己寫比委派更可靠

## 🔧 CLAUDE.md 去重原則
**日期：** 2026-02-14
**情境：** 全局 CLAUDE.md 和專案 CLAUDE.md 有大量重複規則（語言、Git、Code style）
**最佳實踐：**
- 全局 CLAUDE.md：放跨專案通用規則（語言、Git、Code style、Tech preferences）
- 專案 CLAUDE.md：只放該專案特有的 context 和補充規則
- 重複 = 浪費 context + 修改時容易不一致

## 🔧 Gemini CLI 寫 Obsidian 筆記的格式陷阱
**日期：** 2026-02-15
**情境：** 委派 Gemini CLI 寫 Obsidian 任務筆記，產出的檔案用 `---` 包裹整個內容
**最佳實踐：**
- Gemini 會在第一行加 `---`、末尾也加 `---`，Obsidian 把兩個 `---` 之間當成 YAML frontmatter
- 結果：tags（`#ai_fixable`）和所有內容被當成無效 YAML，Obsidian 無法正確解析
- **解法**：委派 prompt 中明確指示「第一行直接放 tags，不要用 `---` 包裹」
- 或改用範例格式貼在 prompt 裡，讓 Gemini 照抄結構
- 委派後必須驗證產出格式，尤其是第一行是否正確


## 🔧 Gemini CLI 429 rate limit 的 fallback 策略
**日期：** 2026-02-18
**情境：** 呼叫 `gemini -p "..." -y -o text` 建立 Obsidian 筆記，遭遇 `MODEL_CAPACITY_EXHAUSTED` 429 錯誤
**最佳實踐：**
- **優先 fallback**：加 `--model gemini-2.5-flash` 切換模型重試，通常可繞過 quota 限制
  - 完整指令：`gemini --model gemini-2.5-flash -p "..." -y -o text`
- **次要 fallback**：若 2.5-flash 也失敗，改用 Python `open(..., 'w', encoding='utf-8')` 直接寫檔
- Gemini 的工作區限制（workspace restriction）也會阻止讀取 Obsidian vault 以外的路徑
- Gemini 在 `-p` 非互動模式下，`run_shell_command` 可能因 AttachConsole 失敗而無法使用
- **不要重試同一模型**：429 是 capacity 問題，重試無效，換模型或換方法

<!-- 新的經驗條目會自動添加在這裡 -->

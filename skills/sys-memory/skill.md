---
name: sys-memory
description: "Use when starting any task session or switching topics — manages cross-skill experience retrieval and knowledge base matching. 每次對話自動檢查知識庫並調用最佳實踐，任務完成時記錄經驗。"
---

# Auto-Skill 自進化知識系統

## 對話內快取（內部用，不展示）

- `last_keywords` / `last_topic_fingerprint`
- `last_matched_categories` / `last_used_skills`
- `loaded_experience_skills`（已讀取過經驗的 skill-id）

---

## 核心循環

### 1. 抽取關鍵詞（每回合，不讀檔）
- 從用戶訊息抽 3-8 個核心名詞
- 生成 `topic_fingerprint = 前 3 個關鍵詞`

### 2. 判斷話題切換（不讀檔）
觸發條件（任一）：
- 轉折詞：「另外」「改成」「換成」「再來」「順便」
- 關鍵詞與 `last_keywords` 差異 ≥ 40%
- 用戶明確要求

### 3. 跨技能經驗讀取（強制，不受話題切換影響）
使用非 sys-memory 技能時：
- 已在 `loaded_experience_skills` → 不重讀
- 否則：讀 `experience/_index.json` → 載入 `experience/skill-[id].md` → 提示已讀取

### 4. 知識庫檢索（僅話題切換時）
- 讀 `knowledge-base/_index.json`
- 關鍵詞匹配分類 → 載入匹配的 `.md`
- 未匹配 → 動態分類（建議新分類名 + 關鍵詞）

### 5. 任務結束：主動記錄
**觸發**：任務明顯完成 且 值得記錄時

1. 一句話提煉解決方案
2. 判斷：下次能幫用戶省時間嗎？
3. 詢問用戶是否記錄
4. 寫入對應檔案 + 更新索引

**寫入規則**：
- 跨技能經驗 → `experience/skill-[id].md`
- 通用知識 → `knowledge-base/[category].md`
- 缺少經驗的技能 → 任務結束時必問

---

## 記錄判斷

**應記錄**：可重用流程、高成本錯誤、關鍵參數、用戶偏好、多次嘗試才成功、可套用模板、外部依賴位置

**不記錄**：一問一答、純概念解釋、無具體上下文

---

## 條目格式

### knowledge-base
```
## [標題]
**日期：** YYYY-MM-DD | **情境：** 一句話
**最佳實踐：** - 重點 1  - 重點 2
```

### experience
```
## [問題/技巧]
**日期：** YYYY-MM-DD | **技能：** [skill-id] | **情境：** 一句話
**解法：** - 步驟 1  - 步驟 2
**關鍵檔案：** /path/to/file
**keywords：** keyword1, keyword2
```

---

## 存儲路徑

- `knowledge-base/_index.json` + `knowledge-base/[category].md`
- `experience/_index.json` + `experience/skill-[skill-id].md`

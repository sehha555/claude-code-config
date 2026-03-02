#ai_fixable #經驗
# 前端開發最佳實踐

此分類記錄前端開發相關的經驗和最佳實踐。

---

## 🔧 React useCallback 宣告順序與 Temporal Dead Zone
**日期：** 2026-02-17
**情境：** Subagent 產出的 React 元件中，`calibrateVAD`（useCallback）依賴 `startVADLoop`（useCallback），但被放在 `startVADLoop` 之前宣告
**最佳實踐：**
- `const` 變數有 Temporal Dead Zone（TDZ）— 在宣告前的程式碼中引用會 ReferenceError
- `useCallback(fn, [dep])` 的 dependency array 在 hook 執行時就會被讀取，不是延遲到回呼被呼叫時
- 因此 **被依賴的 useCallback 必須宣告在依賴它的 useCallback 之前**
- Subagent 容易忽略這點（它們按邏輯順序寫，不考慮 JS 執行順序），Opus 主控驗證時要特別注意 hook 之間的依賴鏈

<!-- 新的經驗條目會自動添加在這裡 -->

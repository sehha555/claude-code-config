#ai_fixable #經驗
# 本地 LLM / LM Studio 最佳實踐

此分類記錄本地 LLM 推理、LM Studio 設定、benchmark 相關經驗。

---

## 🔧 LM Studio `/api/v0` vs `/v1` 差異
**日期：** 2026-02-27 | **情境：** 需要確認模型載入狀態和精準 TTFT 統計
**最佳實踐：**
- `/v1/models` 只列**可用**模型名稱，不代表已載入 VRAM
- `/api/v0/models` 才有 `loaded: true/false`、`maxContext`、量化資訊
- `stream_options.include_usage: true` 可在 response 中直接拿 TTFT，不用自己計時
- `draft_model` 參數可啟用 Speculative Decoding（短回覆效益遞減，需實測）

## 🔧 LM Studio Flash Attention 相容性
**日期：** 2026-02-27 | **情境：** RTX 5070 Ti (Blackwell SM 100) 嘗試啟用 FA
**最佳實踐：**
- Blackwell 架構不相容 llama.cpp Flash Attention kernel，直接跳過
- 判斷方式：reload 後看 config 有無 `flashAttention: true`；沒有 = 沒生效
- 不影響推理正確性，只是少了省 VRAM 的效果

## 🔧 LM Studio "Context size exceeded" 排查
**日期：** 2026-02-27 | **情境：** 簡單 API 呼叫回傳 context size exceeded
**最佳實踐：**
- 最常見原因：模型還在 loading 中 → 等載入完成再試
- `contextLength` 設太大（如 12288）→ 觸發 `gpuStrictVramCap`，全落 CPU → 速度爆炸
- 30B 建議 `contextLength: 8192`，KV cache `q4_0`
- LM Studio 偵測 context 溢出後會自動 unload → 接著出現 "Model unloaded" 是連鎖反應
- 解法：unload → reload 模型（LM Studio 已知暫時性 bug）

## 🔧 LM Studio 推理速度異常排查
**日期：** 2026-02-27 | **情境：** 推理從 4s 暴漲到 42s 或 90s+
**最佳實踐：**
- 同時載入多個模型 → VRAM 搶佔，只保留一個模型
- `contextLength` 過大（12288+）→ KV cache 溢到 CPU，降到 8192
- LM Studio tools middleware 慢路徑：request 帶 `tools` 欄位 → ~58s；不帶 → ~14s
- Priming 含 `role:tool` → 觸發 tools middleware 特殊處理（4s→42s），改用 `role:user + <tool_result>` tag

<!-- 新的經驗條目會自動添加在這裡 -->

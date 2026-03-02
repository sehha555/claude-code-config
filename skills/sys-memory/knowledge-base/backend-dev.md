#ai_fixable #經驗
# 後端開發最佳實踐

此分類記錄後端開發相關的經驗和最佳實踐。

---

## 🔧 loguru 日誌系統整合模式
**日期：** 2026-02-15
**情境：** FastAPI 專案從 print(stderr) 遷移到統一日誌框架
**最佳實踐：**
- 建立 `logging_config.py` 集中配置，app 啟動時呼叫一次 `setup_logging()`
- 用 `InterceptHandler` 攔截標準 logging（uvicorn/FastAPI），統一進 loguru 管道
- 環境變數切換格式：`LOG_FORMAT=color`（開發）/ `json`（生產）
- 檔案輸出用 `logger.add("logs/app.log", rotation="00:00", retention="7 days")`
- 性能計時：`PerfTimer` context manager + `@log_perf` decorator，超閾值自動升 WARNING
- CLI 腳本的 print()（UI 輸出）不需遷移，只遷移 debug/logging 用途的 print
- loguru 用 `{}` 佔位符（不是 f-string），例如 `logger.info("收到: {}", text)`
- `logger.exception()` 自動帶 traceback，不需手動 `traceback.format_exc()`

## 🔧 pyproject.toml 改依賴後必須 uv lock
**日期：** 2026-02-15
**情境：** 加了 loguru 依賴到 pyproject.toml，CI 用 `uv sync --locked` 失敗
**最佳實踐：**
- 修改 `pyproject.toml` 的 dependencies 後，**必須立即執行 `uv lock`** 更新 lockfile
- CI 指令 `uv sync --locked` 要求 lockfile 與 pyproject.toml 完全一致，否則直接 fail
- commit 時記得把 `uv.lock` 一起 stage 進去

## 🔧 Benchmark 評分設計：F1 Score + 關鍵詞覆蓋率
**日期：** 2026-02-15
**情境：** LLM benchmark 只用 Recall 計算 tool_call_match，無法懲罰多餘呼叫
**最佳實踐：**
- tool_call_match 用 **F1 Score**（Precision + Recall 調和平均），而非單一 Recall
- 新增 `response_quality_check`：檢查回應是否包含預期關鍵詞（覆蓋率 0~1）
- TTS 評分加入 **RTF**（Real-Time Factor）= 生成時間 / 預估音檔時長
- 測試場景設計重點：「**缺少資訊時的追問能力**」是點餐 LLM 的核心價值
  - 缺口味、缺數量、缺飲料規格、模糊品名 → 應追問而非直接加入購物車
  - 用 `expected_behavior` 欄位記錄人工審核標準（非自動化評分）
- 通過閾值不要 hardcode，用參數傳入（`pass_threshold=0.8`）

## 🔧 跨模組呼叫私有方法的靜默失敗陷阱
**日期：** 2026-02-16
**情境：** voice_router.py 呼叫 DialogueManager 的方法名稱錯誤（缺底線前綴），try-except 靜默吞掉 AttributeError，導致 total=0
**最佳實踐：**
- 被多個模組呼叫的方法**必須是 public**（無底線前綴），避免名稱不一致
- 跨模組的 try-except 不要用裸 `except Exception`，至少 log `logger.exception()` 記錄完整 traceback
- 重構私有 → public 時，用 `grep -r` 確認所有呼叫點一次性改完
- **測試驗證**：端對端測試要檢查 total 等計算結果是否正確，不能只看 HTTP status 200

## 🔧 本地 LLM（Qwen）tool call 格式不一致的 fallback 解法
**日期：** 2026-02-16
**情境：** Qwen2.5-14B 透過 LM Studio 有時把 tool call 輸出到 content（`<tool_call>` XML）而非 OpenAI 標準的 `msg.tool_calls` 欄位
**最佳實踐：**
- `pick_first_tool_call()` 先查 `msg.tool_calls`（正常路徑），再用 regex 從 content 解析 fallback
- Regex 要容忍 `<|im_start|>` 前綴和可選的 `<tool_call>` 標籤
- fallback 成功後**必須清理 content**（只保留 match 之前的文字），避免 raw JSON 外洩給使用者
- 構造的 fallback tool_call 要包含 `id`、`type`、`function` 三個欄位，與 OpenAI 格式一致

## 🔧 LM Studio Flash Attention 在 RTX 5070 Ti (Blackwell) 不相容
**日期：** 2026-02-27
**情境：** Qwen3-30B-A3B 在 LM Studio 嘗試啟用 Flash Attention 提升效能
**最佳實踐：**
- RTX 5070 Ti (Blackwell SM 100) 的 Flash Attention **不相容** llama.cpp，直接跳過不需設定
- 判斷方式：reload 模型後看 config 檔（`~/.lmstudio/.internal/user-concrete-model-default-config/.../*.json`）有沒有 `flashAttention: true`；沒有就是沒生效
- UI 開了但沒寫入 config → 代表 LM Studio 偵測到不相容，靜默忽略
- `/v1/models` 回傳的是所有**可用**模型清單，不是已載入/佔用 VRAM 的模型

## 🔧 LM Studio "Context size has been exceeded" 排查
**日期：** 2026-02-27
**情境：** 模型在 LM Studio chat 正常，但 API 呼叫回傳 context size exceeded
**最佳實踐：**
- 先確認模型是否**完全載入**（非 loading 狀態）；loading 期間收到請求就會報此錯
- 若模型已載入仍報錯，是 LM Studio 暫時性 bug：unload 再 reload 即可解決
- LM Studio 偵測到 context 溢出後會自動 unload 模型（連帶出現 "Model unloaded" 錯誤）
- config 確認項目：`contextLength` 是否明確設定（建議 8192），`kCacheQuantizationType: q4_0`

<!-- 新的經驗條目會自動添加在這裡 -->

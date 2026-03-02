---
name: lmstudio-debug
description: "LM Studio 疑難排解 + API 參考。當模型有問題（context exceeded、沒上 GPU、速度異常、API 連不到）時調用。含 v0 API endpoint 速查、config 路徑、benchmark 前置檢查流程。"
tools: ["Bash", "Read"]
model: sonnet
---

# LM Studio 疑難排解 + API 參考

## 快速診斷流程

### Step 1：確認 API 在線
```bash
curl http://127.0.0.1:1234/api/v0/models
```
- 回傳 JSON 且有 `loaded: true` → API 正常
- 連不到 → LM Studio server 沒啟動
- 回傳空 data 或 loaded: false → 模型未載入

### Step 2：確認模型真的在 GPU 上
```bash
# 發一個簡單 request 計時
curl -s -w "\n時間: %{time_total}s\n" http://127.0.0.1:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"qwen3-30b-a3b","messages":[{"role":"user","content":"hi"}],"max_tokens":5,"temperature":0}'
```
- < 2s → GPU 正常
- 10s+ → 可能跑在 CPU（VRAM 不夠或設定錯誤）

### Step 3：確認 config 設定
```bash
# 30B config 路徑
cat ~/.lmstudio/.internal/user-concrete-model-default-config/unsloth/Qwen3-30B-A3B-GGUF/Qwen3-30B-A3B-Q3_K_S.gguf.json
```
必要欄位：
- `contextLength`: 8192（不能太大，12288 會觸發 gpuStrictVramCap）
- `kCacheQuantizationType`: q4_0（省 VRAM）

---

## 常見錯誤排查

### ❌ "Context size has been exceeded"
**原因 A（最常見）**：模型還在 loading，收到請求就報錯
→ 等模型完全載入後再試

**原因 B**：contextLength 設太大，VRAM 不夠，模型被擠到 CPU
→ 把 contextLength 降到 8192，reload 模型

**原因 C**：LM Studio 暫時性 bug
→ 在 LM Studio UI 裡 unload → reload 模型

### ❌ 推理速度異常慢（10-90s）
1. 確認只載入一個模型（其他模型 unload）
2. 確認 contextLength ≤ 8192（12288 觸發 gpuStrictVramCap → 全 CPU）
3. 確認 LM Studio 沒有其他 process 搶 VRAM

### ❌ "Model unloaded" 緊接在 context error 後
這是連鎖反應：LM Studio 偵測到 context 溢出 → 自動 unload 保護記憶體
→ 解法同 "Context size has been exceeded" 原因 B/C

### ❌ Flash Attention 設定後沒效果
RTX 5070 Ti (Blackwell SM 100) 不相容 llama.cpp 的 FA kernel
→ 判斷方式：reload 後看 config 檔有無 `flashAttention: true`，沒有就是沒生效
→ 直接跳過，不需設定

---

## LM Studio REST API v0 速查

### 模型管理
```bash
# 列出所有模型（含載入狀態、max context、量化資訊）
GET /api/v0/models

# 特定模型詳情
GET /api/v0/models/{model_id}
```
**注意**：`/v1/models` 只列可用模型名稱；`/api/v0/models` 才有 loaded 狀態

### Chat（含 TTFT 統計）
```bash
POST /api/v0/chat/completions
{
  "model": "qwen3-30b-a3b",
  "messages": [...],
  "stream_options": {"include_usage": true},  # 精準 TTFT
  "temperature": 0
}
```

### Speculative Decoding（實驗性）
```bash
POST /api/v0/chat/completions
{
  "model": "qwen3-30b-a3b",
  "draft_model": "qwen3-0.6b",  # 小模型加速
  ...
}
```
> 注意：對 30-80 token 短回覆效益遞減（TTFT 可能 +50-150ms），需實測

---

## Benchmark 前置檢查清單

跑 benchmark 前必做：

- [ ] `/api/v0/models` 確認目標模型 `loaded: true`
- [ ] config 確認 `contextLength: 8192`（非更大值）
- [ ] 只載入一個模型（其他 unload）
- [ ] 發一個測試 request 確認回應時間 < 3s
- [ ] `PYTHONIOENCODING=utf-8` 避免 Windows emoji 亂碼

```bash
# 一鍵前置確認
curl -s http://127.0.0.1:1234/api/v0/models | python -c "
import json,sys
data = json.load(sys.stdin)
for m in data.get('data', []):
    print(f\"{m['id']}: loaded={m.get('loaded','?')}, maxContext={m.get('maxContext','?')}\")"
```

---

## 關鍵 Config 路徑

| 模型 | Config 路徑 |
|------|------------|
| Qwen3-30B-A3B-Q3_K_S | `~/.lmstudio/.internal/user-concrete-model-default-config/unsloth/Qwen3-30B-A3B-GGUF/Qwen3-30B-A3B-Q3_K_S.gguf.json` |
| Qwen3-14B | `~/.lmstudio/.internal/user-concrete-model-default-config/` 下找對應路徑 |

**改完 config 必須 reload 模型才生效。**

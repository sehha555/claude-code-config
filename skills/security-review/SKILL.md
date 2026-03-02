---
name: security-review
description: 安全審查 — 在處理使用者輸入、認證、API 端點、敏感資料時自動觸發。掃描 secrets、injection、OWASP Top 10。
---

# 安全審查

## 何時觸發

- 實作認證或授權邏輯
- 處理使用者輸入或檔案上傳
- 建立新的 API 端點
- 操作 secrets 或 credentials
- 處理付款或敏感功能
- 依賴更新（新增/升級 package）

## 審查流程

### 1. 初步掃描

```bash
# Python 依賴安全
uv run pip-audit 2>/dev/null || echo "pip-audit 未安裝"

# 搜尋 hardcoded secrets
grep -rn "sk-\|api_key\s*=\s*['\"].*['\"]" src/ --include="*.py"
grep -rn "password\s*=\s*['\"]" src/ --include="*.py"

# 搜尋 .env 檔案是否被追蹤
git ls-files | grep -i "\.env"
```

### 2. OWASP Top 10 檢查

| # | 風險 | 檢查重點 |
|---|------|----------|
| 1 | **Injection** | SQL 用參數化查詢？使用者輸入有 sanitize？ORM 安全使用？ |
| 2 | **Broken Auth** | 密碼有 hash（bcrypt/argon2）？JWT 有驗證？Session 安全？ |
| 3 | **Sensitive Data** | HTTPS 強制？Secrets 在 env vars？PII 加密？Log 脫敏？ |
| 4 | **XXE** | XML parser 有安全設定？External entities 停用？ |
| 5 | **Broken Access** | 每個路由都有 auth 檢查？CORS 正確設定？ |
| 6 | **Misconfiguration** | Debug mode 生產環境關閉？Security headers 設定？ |
| 7 | **XSS** | Output 有 escape？CSP 有設定？Framework auto-escaping？ |
| 8 | **Insecure Deserialization** | 使用者輸入的反序列化安全？ |
| 9 | **Known Vulnerabilities** | 依賴是否最新？npm audit / pip-audit 乾淨？ |
| 10 | **Insufficient Logging** | 安全事件有 log？告警有設定？ |

### 3. 程式碼模式審查

立即標記這些模式：

| 模式 | 嚴重度 | 修復 |
|------|--------|------|
| Hardcoded secrets | **CRITICAL** | 用 `os.environ` / `settings` |
| Shell command + user input | **CRITICAL** | 用安全 API 或 `shlex.quote()` |
| 字串拼接 SQL | **CRITICAL** | 參數化查詢 |
| `subprocess.run(shell=True)` + 外部輸入 | **CRITICAL** | 改用 `shell=False` + list args |
| Path traversal（使用者控制路徑） | **HIGH** | `Path.resolve()` + 白名單驗證 |
| 無 rate limiting 的公開端點 | **HIGH** | 加 slowapi 限流 |
| Log 中包含密碼/token | **MEDIUM** | 脫敏處理 |
| 沒有 input validation 的 API | **MEDIUM** | Pydantic model 驗證 |

### 4. FastAPI 專屬檢查

- [ ] 所有端點都有 Pydantic request model（不直接用 dict）
- [ ] 檔案上傳有大小限制和類型驗證
- [ ] CORS origins 不是 `["*"]`（生產環境）
- [ ] API key 驗證用 `Depends()` 注入
- [ ] Rate limiting 設定合理（slowapi）
- [ ] Error handler 不洩露內部資訊

### 5. 前端專屬檢查

- [ ] 不用 `dangerouslySetInnerHTML`（除非有 DOMPurify）
- [ ] API key 不在前端 bundle 中
- [ ] 使用者輸入有 sanitize
- [ ] CSP headers 有設定

## 輸出格式

```
安全審查報告
==================
掃描範圍: [X files]

[CRITICAL] Hardcoded API key
  檔案: src/api/app.py:42
  問題: API key 直接寫在原始碼
  修復: 移到環境變數，加入 .gitignore

[HIGH] 缺少 input validation
  檔案: src/api/voice_router.py:100
  問題: 端點直接使用未驗證的請求資料
  修復: 加 Pydantic model

| 嚴重度 | 數量 | 狀態 |
|--------|------|------|
| CRITICAL | 0 | pass |
| HIGH | 1 | warn |
| MEDIUM | 2 | info |

結論: [PASS/WARNING/BLOCK]
```

## 緊急處理

發現 CRITICAL 漏洞時：
1. 立即記錄詳細報告
2. 提供安全的程式碼範例
3. 驗證修復有效
4. 如果 credentials 外洩 → 立即 rotate

## 原則

1. **Defense in Depth** — 多層防禦
2. **Least Privilege** — 最小權限
3. **Fail Securely** — 錯誤不應洩露資料
4. **Don't Trust Input** — 驗證和清理一切外部輸入
5. **Update Regularly** — 保持依賴更新

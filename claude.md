# Global Instructions

## 語言：繁體中文（回覆 + code comments + commit messages）

## Tech：Next.js App Router + Zustand + Tailwind + FastAPI

## 原則（永遠生效）
- DRY, YAGNI, Minimal Impact — 不加額外功能/重構/「改進」
- No Laziness — 找根本原因，不用 workaround
- 驗證才完成 — pytest/vitest 通過 + commit 前 diff 確認
- Subagent 優先 — 研究/探索/平行分析委派，一個只做一件事
- 自主修 Bug — 看 log/錯誤/測試 → 直接修，不反問
- 錯誤即記憶 → 立即寫 auto memory
- 規劃優先 — 3+ 步驟或架構決策 → plan mode
- Session 啟動：`sys-workflow` + `sys-memory` 僅在開發 session 載入，一般問答跳過

## 情境規則（遇到時先 Read 再行動）
- 模型委派 / 派 subagent → `~/.claude/rules/delegation.md`
- 不確定是否需要人類確認 → `~/.claude/rules/decision-levels.md`
- Git commit / worktree → `~/.claude/rules/git.md`
- Obsidian 操作 → `~/.claude/rules/obsidian.md`
- LM Studio / Benchmark → `memory/lm-studio.md`

## AI 修改 Obsidian 標記
- 第一行加 `#claude_code`，末尾 Audit Trail 追加 `- YYYY-MM-DD: 描述 #AuditTrail by claude-code`

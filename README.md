# Claude Code Config

我的 Claude Code 設定，針對 context engineering 優化 — 最小化靜態 context、按需載入規則、分層模型委派。

## 設計理念

**CLAUDE.md 是 router，不是百科全書。**

- `claude.md`：永遠載入，只放最核心的原則（25 行）
- `rules/`：按需載入，CLAUDE.md 用「遇到 X 時先 Read Y」指向
- `skills/`：agent profiles + workflow skills，只在觸發時載入

這樣每次對話的靜態 context 壓到 ~120 行，避免 auto-compaction 時丟失重要指令。

## 結構

```
├── claude.md                  # → ~/.claude/CLAUDE.md（router pattern）
├── settings.example.json      # hooks 範例（pre-commit 敏感檔攔截）
├── rules/
│   ├── decision-levels.md     # P0-P4 決策分層（何時問人、何時自主）
│   ├── delegation.md          # 三層模型分工 + subagent/team 策略
│   ├── git.md                 # commit 規範 + worktree 使用時機
│   └── obsidian.md            # Obsidian 知識庫操作防錯規則
└── skills/
    ├── agent-code-writer/     # Sonnet — 功能開發、bug 修復
    ├── agent-explorer/        # Haiku — codebase 搜尋
    ├── agent-reviewer-gatekeeper/  # Sonnet — 安全+正確性審查
    ├── agent-test-runner/     # Sonnet — 測試執行+分析
    ├── agent-market-analyst/  # Sonnet — 市場/競品分析
    ├── agent-obsidian-writer/ # Haiku — Obsidian 筆記
    ├── agent-team-session/    # 多角度討論團隊組建
    ├── sys-workflow/          # 每日任務循環（P0-P4 決策）
    ├── sys-memory/            # 經驗庫回讀 + 知識庫匹配
    ├── checklist/             # 任務完成前驗證清單
    ├── security-review/       # OWASP Top 10 安全審查
    ├── strategic-compact/     # 長 session context 管理
    └── lmstudio-debug/       # LM Studio 疑難排解
```

## 安裝

```bash
git clone https://github.com/YOUR_USERNAME/claude-code-config.git
cd claude-code-config
bash install.sh
```

安裝腳本會：
- 複製 `claude.md` → `~/.claude/CLAUDE.md`（有既有檔案會備份）
- 複製 `rules/` → `~/.claude/rules/`
- 複製 `skills/` → `~/.claude/skills/`
- 複製 `settings.example.json` → `~/.claude/settings.json`（僅首次）

## 搭配使用

### Awesome Agents（選配）
131 個通用領域專家，用 Agent tool 的 `subagent_type` 呼叫：
```bash
# 安裝
git clone https://github.com/VoltAgent/awesome-claude-code-subagents.git
cp awesome-claude-code-subagents/agents/*.md ~/.claude/agents/
```

### 自訂
- **語言/Tech stack**：改 `claude.md` 前兩行
- **新增情境規則**：在 `rules/` 加檔案，`claude.md` 加一行 router
- **新增 agent profile**：在 `skills/` 加 `agent-xxx/SKILL.md`，`delegation.md` 加一行

## 核心概念

### Router Pattern
CLAUDE.md 不放細節，只放指引：
```markdown
## 情境規則（遇到時先 Read 再行動）
- 模型委派 / 派 subagent → `~/.claude/rules/delegation.md`
- Git commit / worktree → `~/.claude/rules/git.md`
```
Claude 遇到相關情境時才 Read 對應檔案，不佔靜態 context。

### 三層模型委派
| 層級 | 模型 | 用途 |
|------|------|------|
| 輕量 | Haiku | 搜尋、替換、筆記、文字整理 |
| 主力 | Sonnet | 開發、測試、review |
| 決策 | Opus | 架構、指揮、複雜推理 |

升級鏈：Haiku → Sonnet → Opus → 回報人類

### P0-P4 決策分層
| 等級 | 決策權 | 範例 |
|------|--------|------|
| P0 | 人類決定 | 架構決策、不可逆操作 |
| P1 | AI 決定，事前報告 | 每日工作規劃 |
| P2 | AI 決定，事後通知 | git commit/push |
| P3 | AI 決定，寫入日誌 | 功能開發、bug 修復 |
| P4 | AI 決定，完全靜默 | 程式碼探索、subagent 委派 |

## Pre-commit Hook
`settings.example.json` 包含 pre-commit hook，自動攔截 `.env` / `.key` / `.secret` 等敏感檔案。

## License
MIT

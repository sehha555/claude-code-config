# 模型分工 + 委派策略

## 模型分層

| 層級 | 模型 | 用途 |
|------|------|------|
| 輕量 | Haiku | codebase 搜尋、機械式替換、Obsidian 筆記、文字整理 |
| 主力 | Sonnet | 功能開發、bug 修復、測試、review |
| 決策 | Opus | 架構決策、指揮調度、複雜推理（主對話）|

**禁止**：Bash agent 改程式碼

## 升級鏈（重試 2 次後升級）
Haiku → Sonnet → Opus subagent → P0 回報人類。升級時附已嘗試方法+失敗原因。

## Subagent vs Team

| | Subagent | Team |
|---|---|---|
| 用於 | 明確的單一任務 | 需要多角度討論或協作的問題 |
| 生命週期 | 做完消失 | 持續存在，可接多任務 |
| 溝通 | 只回報 Lead | 成員間可互動 |
| 實作 | ✅ | ✅（討論後可直接實作） |

**預設用 subagent。** 遇到以下情況才開 team：
- 需要多專業觀點碰撞（架構討論、商業決策）
- 多人需要即時協調（大型平行開發、介面變更通知）
- 使用者明確要求

## 角色池（統一）

按任務需求從以下挑選。自建 profile 有本專案 stack 知識，優先使用。

### 自建 Profiles（`~/.claude/skills/agent-*`）
| 角色 | 模型 | 用於 |
|------|------|------|
| `agent-explorer` | Haiku | 搜 code、查架構 |
| `agent-code-writer` | Sonnet | 開發、修 bug、重構 |
| `agent-reviewer-gatekeeper` | Sonnet | 安全+正確性審查 |
| `agent-test-runner` | Sonnet | 跑測試+分析失敗 |
| `agent-market-analyst` | Sonnet | 市場/競品分析 |
| `agent-obsidian-writer` | Haiku | Obsidian 筆記、文字整理 |

### Awesome Agents（`~/.claude/agents/`，131 個）
無自建 profile 時，用 Agent tool `subagent_type` 指定：

| 領域 | 可用 agents |
|------|------------|
| 架構 | `architect-reviewer`, `microservices-architect`, `cloud-architect` |
| 效能 | `performance-engineer`, `database-optimizer` |
| 安全 | `security-auditor`, `penetration-tester`, `security-engineer` |
| Debug | `debugger`, `error-detective` |
| 前端 | `frontend-developer`, `react-specialist`, `nextjs-developer` |
| 後端 | `backend-developer`, `python-pro`, `fastapi`（無，用 backend-developer）|
| AI/ML | `ai-engineer`, `prompt-engineer`, `nlp-engineer` |
| 商業 | `business-analyst`, `competitive-analyst`, `product-manager` |
| UX | `ux-researcher`, `ui-designer` |
| DevOps | `devops-engineer`, `docker-expert`, `kubernetes-specialist` |

完整清單：`ls ~/.claude/agents/`

## 品質門檻
- Subagent prompt 結尾：「完成後跑測試，全通過才回報完成」
- 回報格式：變更摘要 + 測試結果
- 測試沒過 = 失敗，走升級鏈

---
name: agent-team-session
description: "組建討論團隊 — 以問題為中心，從 awesome agents 挑選不同觀點的成員進行多角度討論。日常開發用 subagent 就好。"
---

# Agent Team Session

## 定位
**Team ≠ 日常開發工具。** 日常寫 code/review/測試用 subagent（fire-and-forget）。
Team 只在需要**多角度討論、腦力激盪、交叉驗證**時啟動。

## 觸發
- 使用者說「組團隊」「討論一下」「我想聽不同觀點」
- 遇到需要多專業領域碰撞的決策問題

## Step 1：定義核心問題

把使用者的目標轉成一個**可討論的問題**，例如：
- ✅「AI 點餐的商業模式怎麼走？」
- ✅「LLM 串流架構該怎麼重構？」
- ❌「幫我寫一個 API endpoint」（這是 subagent 的事）

## Step 2：挑選觀點（不是挑角色）

針對問題需要哪些**不同觀點**，從成員池挑人：

**成員來源：**
1. 自建 profiles（有本專案 stack 知識）：`agent-code-writer`、`agent-reviewer-gatekeeper`、`agent-market-analyst` 等
2. Awesome agents（131 個通用專家）：用 Agent tool `subagent_type` 指定，如 `backend-developer`、`performance-engineer`、`architect-reviewer`、`business-analyst`、`ux-researcher` 等

**挑選邏輯：**
- 問題涉及哪些面向？（技術/商業/使用者/效能/安全...）
- 每個面向挑一個最適合的 agent
- 2-4 人就好，觀點夠多元即可

**範例：**
```
「商業模式怎麼走？」
→ market-analyst（市場）+ business-analyst（商業）+ competitive-analyst（競品）

「LLM 架構怎麼重構？」
→ backend-developer（實作）+ performance-engineer（效能）+ architect-reviewer（架構）

「前端要不要換 framework？」
→ frontend-developer（實作）+ react-specialist（深度）+ ux-researcher（使用者）
```

## Step 3：啟動

1. 向使用者展示：核心問題 + 成員觀點分配 → 等確認
2. `TeamCreate` → 每位成員一個 `TaskCreate`
3. 成員 prompt 包含：
   - 你的觀點角色（如「你從效能角度分析」）
   - 核心問題
   - 「先獨立思考，產出你的分析，然後回應其他成員的觀點」
   - 繁體中文

## Step 4：引導討論

- 各成員先獨立產出觀點
- Lead 彙整後引導交叉回應（「A 說了 X，B 你怎麼看？」）
- 收斂共識或列出分歧點
- 總結：共識 + 分歧 + 建議行動

## 原則
- **觀點多元 > 人數多**：3 個不同觀點 > 5 個重疊觀點
- **有結論才收工**：不是聊完就好，要產出可行動的結論
- **不改 code**：Team 只討論，實作交給 subagent

# Git Workflow + Worktree

## Commit 規範
- 繁體中文，format: `type: 簡短描述`
- 測試 + lint 全通過才 commit
- 1 任務 = 1 commit；>5 檔案拆子 commit
- 不混 type：feat/fix/refactor/chore 各自獨立
- 永遠不 commit `.env`、credentials、secrets

## Worktree：何時用
**必須用**：實驗性功能 / >5 檔案重構 / 改核心模組（dialogue_manager, streaming_orchestrator, voice_router, app.py, useStore.ts, Next.js layout）

**不用**：單檔小修 / 新增獨立檔案 / 文件筆記 / 設定微調 / 測試資料

## Worktree 流程
1. 確認 main 乾淨 → `EnterWorktree`（名稱=任務描述）
2. 開發 + commit + 測試全通過
3. ≤10 檔案 → 自動 merge（P2 通知）；>10 檔案 → P0 等人類確認

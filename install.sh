#!/usr/bin/env bash
# Claude Code Config 安裝腳本
# 將 repo 內容 symlink 到 ~/.claude/
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

echo "=== Claude Code Config Installer ==="
echo "Repo:   $REPO_DIR"
echo "Target: $CLAUDE_DIR"
echo ""

# 確認 ~/.claude 存在
mkdir -p "$CLAUDE_DIR/rules" "$CLAUDE_DIR/skills"

# CLAUDE.md
if [ -f "$CLAUDE_DIR/CLAUDE.md" ]; then
  echo "[skip] CLAUDE.md already exists (backup: CLAUDE.md.bak)"
  cp "$CLAUDE_DIR/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md.bak"
fi
cp "$REPO_DIR/claude.md" "$CLAUDE_DIR/CLAUDE.md"
echo "[done] CLAUDE.md"

# Rules
for f in "$REPO_DIR"/rules/*.md; do
  name=$(basename "$f")
  cp "$f" "$CLAUDE_DIR/rules/$name"
  echo "[done] rules/$name"
done

# Skills
for d in "$REPO_DIR"/skills/*/; do
  name=$(basename "$d")
  if [ -d "$CLAUDE_DIR/skills/$name" ]; then
    echo "[skip] skills/$name already exists, overwriting..."
    rm -rf "$CLAUDE_DIR/skills/$name"
  fi
  cp -r "$d" "$CLAUDE_DIR/skills/$name"
  echo "[done] skills/$name"
done

# Settings
if [ ! -f "$CLAUDE_DIR/settings.json" ]; then
  cp "$REPO_DIR/settings.example.json" "$CLAUDE_DIR/settings.json"
  echo "[done] settings.json (from example)"
else
  echo "[skip] settings.json already exists (see settings.example.json for reference)"
fi

echo ""
echo "=== Done! ==="
echo "Restart Claude Code to apply changes."

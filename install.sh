#!/bin/bash
# multi-perspective-agents installer for Linux/macOS/WSL

set -e

AGENTS_DIR="$HOME/.claude/agents"
SOURCE_DIR="$(cd "$(dirname "$0")" && pwd)/agents"
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

echo ""
echo -e "${CYAN}=== multi-perspective-agents installer ===${NC}"
echo ""

# Check Claude Code
if command -v claude &> /dev/null; then
    VERSION=$(claude --version 2>/dev/null || echo "unknown")
    echo -e "${GREEN}[OK] Claude Code: ${VERSION}${NC}"
else
    echo -e "${RED}[ERROR] Claude Code が見つかりません。先にインストールしてください。${NC}"
    exit 1
fi

# Create directory
mkdir -p "$AGENTS_DIR"
echo -e "${GREEN}[OK] ディレクトリ確認: ${AGENTS_DIR}${NC}"

# Copy agents
COUNT=0
for agent in "$SOURCE_DIR"/*.md; do
    NAME=$(basename "$agent")
    DEST="$AGENTS_DIR/$NAME"

    if [ -f "$DEST" ]; then
        echo -ne "${YELLOW}[SKIP] ${NAME} は既に存在します。上書きしますか? (y/N): ${NC}"
        read -r ANSWER
        if [ "$ANSWER" != "y" ]; then
            echo "       スキップしました"
            continue
        fi
    fi

    cp "$agent" "$DEST"
    echo -e "${GREEN}[OK] ${NAME} をインストール${NC}"
    COUNT=$((COUNT + 1))
done

echo ""
echo -e "${CYAN}=== インストール完了 (${COUNT} ファイル) ===${NC}"
echo ""
echo -e "確認コマンド: claude agents"
echo ""

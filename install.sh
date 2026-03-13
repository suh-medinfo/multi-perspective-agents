#!/bin/bash
# multi-perspective-agents installer for Linux/macOS/WSL

set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
AGENTS_DIR="$HOME/.claude/agents"
SKILLS_DIR="$HOME/.claude/skills/team-investigation"
GREEN='\033[0;32m' YELLOW='\033[0;33m' RED='\033[0;31m' CYAN='\033[0;36m' NC='\033[0m'

echo ""
echo -e "${CYAN}=== multi-perspective-agents installer ===${NC}"
echo ""

if command -v claude &> /dev/null; then
    echo -e "${GREEN}[OK] Claude Code: $(claude --version 2>/dev/null)${NC}"
else
    echo -e "${RED}[ERROR] Claude Code が見つかりません。${NC}"; exit 1
fi

# --- Agents ---
echo -e "\n${CYAN}--- Agents ---${NC}"
mkdir -p "$AGENTS_DIR"
COUNT=0
for agent in "$SCRIPT_DIR/agents/"*.md; do
    NAME=$(basename "$agent")
    DEST="$AGENTS_DIR/$NAME"
    if [ -f "$DEST" ]; then
        echo -ne "${YELLOW}[SKIP] ${NAME} 上書き? (y/N): ${NC}"; read -r ANS
        [ "$ANS" != "y" ] && continue
    fi
    cp "$agent" "$DEST"
    echo -e "${GREEN}[OK] ${NAME}${NC}"
    COUNT=$((COUNT + 1))
done

# --- Skills ---
echo -e "\n${CYAN}--- Skills ---${NC}"
mkdir -p "$SKILLS_DIR"
SKILL_SRC="$SCRIPT_DIR/skills/team-investigation/SKILL.md"
SKILL_DST="$SKILLS_DIR/SKILL.md"
if [ -f "$SKILL_DST" ]; then
    echo -ne "${YELLOW}[SKIP] SKILL.md 上書き? (y/N): ${NC}"; read -r ANS
    [ "$ANS" != "y" ] || { cp "$SKILL_SRC" "$SKILL_DST"; echo -e "${GREEN}[OK] team-investigation/SKILL.md${NC}"; COUNT=$((COUNT+1)); }
else
    cp "$SKILL_SRC" "$SKILL_DST"
    echo -e "${GREEN}[OK] team-investigation/SKILL.md${NC}"
    COUNT=$((COUNT + 1))
fi

echo -e "\n${CYAN}=== 完了 (${COUNT} ファイル) ===${NC}"
echo "確認: claude agents"
echo ""

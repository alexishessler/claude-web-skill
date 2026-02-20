#!/bin/bash
# uninstall.sh — Desinstalle le skill /web
set -e

CLAUDE_DIR="$HOME/.claude"

echo ""
echo "  Desinstallation de claude-web-skill"
echo "  ────────────────────────────────────"
echo ""

rm -f "$CLAUDE_DIR/web_launcher.sh" && echo "  [OK] web_launcher.sh supprime"
rm -f "$CLAUDE_DIR/commands/web.md" && echo "  [OK] web.md supprime"

echo ""
read -p "  Supprimer aussi la config ($CLAUDE_DIR/web_launcher.conf) ? [y/N] " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -f "$CLAUDE_DIR/web_launcher.conf"
    echo "  [OK] Config supprimee"
fi

echo ""
echo "  Desinstallation terminee."
echo ""

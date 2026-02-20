#!/bin/bash
# install.sh — Installe le skill /web pour Claude Code
set -e

CLAUDE_DIR="$HOME/.claude"
COMMANDS_DIR="$CLAUDE_DIR/commands"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo "  claude-web-skill"
echo "  ────────────────────────────────"
echo "  Envoie tes prompts Claude Code"
echo "  directement dans Claude.ai web"
echo ""

# Creer les dossiers si necessaire
mkdir -p "$COMMANDS_DIR"

# Copier le launcher
cp "$SCRIPT_DIR/web_launcher.sh" "$CLAUDE_DIR/web_launcher.sh"
chmod +x "$CLAUDE_DIR/web_launcher.sh"
echo "  [OK] web_launcher.sh -> $CLAUDE_DIR/web_launcher.sh"

# Copier la commande /web
cp "$SCRIPT_DIR/commands/web.md" "$COMMANDS_DIR/web.md"
echo "  [OK] web.md -> $COMMANDS_DIR/web.md"

# Creer la config par defaut si elle n'existe pas
CONF_FILE="$CLAUDE_DIR/web_launcher.conf"
if [ ! -f "$CONF_FILE" ]; then
    cat > "$CONF_FILE" << 'CONFEOF'
# claude-web-skill — Configuration
# Decommenter et modifier selon votre setup

# Navigateur (defaut: Google Chrome)
# CLAUDE_WEB_BROWSER="Google Chrome"
# CLAUDE_WEB_BROWSER="Arc"
# CLAUDE_WEB_BROWSER="Safari"

# URL Claude (defaut: https://claude.ai/new)
# CLAUDE_WEB_URL="https://claude.ai/new"
CONFEOF
    echo "  [OK] Config creee -> $CONF_FILE"
else
    echo "  [--] Config existante conservee -> $CONF_FILE"
fi

echo ""
echo "  Installation terminee !"
echo ""
echo "  Utilisation dans Claude Code :"
echo "    /web explique ce fichier route.ts"
echo "    /web qu'est-ce que ce screenshot ?"
echo "    /web (ouvre juste claude.ai)"
echo ""
echo "  Pour changer de navigateur :"
echo "    vim $CONF_FILE"
echo ""

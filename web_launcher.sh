#!/bin/bash
# claude-web-skill — Launcher pour /web
# Ouvre Claude.ai, colle le prompt + pièces jointes (images, fichiers, documents)
# macOS uniquement (utilise AppleScript + pbcopy)

PROMPT="$1"
PROJECT_DIR="$HOME/.claude/projects"
LOG_PATH="/tmp/claude_web_debug.log"

# Auto-détecter le repo root (git) ou fallback sur le dossier courant
REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || echo "$PWD")

# Charger la config utilisateur si elle existe
CONF_FILE="$HOME/.claude/web_launcher.conf"
if [ -f "$CONF_FILE" ]; then
    source "$CONF_FILE"
fi

# Browser par défaut : Google Chrome (configurable via CLAUDE_WEB_BROWSER)
BROWSER="${CLAUDE_WEB_BROWSER:-Google Chrome}"
CLAUDE_URL="${CLAUDE_WEB_URL:-https://claude.ai/new}"

open "$CLAUDE_URL"

echo "=== $(date) ===" > "$LOG_PATH"
echo "REPO_ROOT: $REPO_ROOT" >> "$LOG_PATH"
echo "BROWSER: $BROWSER" >> "$LOG_PATH"

# ─── Extraire images + documents du JSONL de la session courante ───────────────
python3 << 'PYEOF' 2>>"$LOG_PATH"
import json, os, glob, base64, sys

project_dir = os.path.expanduser('~/.claude/projects')
jsonl_files = glob.glob(project_dir + '/**/*.jsonl', recursive=True)
if not jsonl_files:
    sys.exit(0)

latest = max(jsonl_files, key=os.path.getmtime)
print(f"JSONL: {latest}", file=sys.stderr)

with open(latest) as f:
    lines = f.readlines()

# Chercher images et documents dans les 3 derniers messages user (même "tour" /web)
last_images = []
last_docs = []
user_msgs_checked = 0
found_any = False

for line in reversed(lines):
    if user_msgs_checked >= 3:
        break
    try:
        msg = json.loads(line)
        if msg.get('message', {}).get('role') != 'user':
            continue
        user_msgs_checked += 1
        content = msg.get('message', {}).get('content', [])
        if not isinstance(content, list):
            continue

        msg_images = []
        msg_docs = []
        for c in content:
            if not isinstance(c, dict):
                continue
            ctype = c.get('type', '')

            if ctype == 'image':
                msg_images.append(c)

            if ctype == 'document':
                src = c.get('source', {})
                title = c.get('title', c.get('name', 'fichier'))
                data = src.get('data', '')
                if data:
                    msg_docs.append({'title': title, 'data': data})

        if msg_images or msg_docs:
            found_any = True
            last_images.extend(msg_images)
            last_docs.extend(msg_docs)
        elif found_any:
            break
    except:
        pass

# Nettoyer anciens fichiers temporaires
for pattern in ['/tmp/claude_web_img_*', '/tmp/claude_web_doc_*']:
    for old in glob.glob(pattern):
        os.remove(old)

# Sauvegarder images
for i, img in enumerate(last_images):
    try:
        img_data = base64.b64decode(img['source']['data'])
        media_type = img['source'].get('media_type', 'image/png')
        ext = 'jpg' if 'jpeg' in media_type or 'jpg' in media_type else 'png'
        path = f'/tmp/claude_web_img_{i}.{ext}'
        with open(path, 'wb') as f:
            f.write(img_data)
        print(f"Image: {path} ({len(img_data)} bytes)", file=sys.stderr)
    except Exception as e:
        print(f"Erreur image {i}: {e}", file=sys.stderr)

# Sauvegarder documents dans des fichiers temporaires
for i, doc in enumerate(last_docs):
    title_path = f'/tmp/claude_web_doc_{i}.title'
    data_path = f'/tmp/claude_web_doc_{i}.txt'
    with open(title_path, 'w') as f:
        f.write(doc['title'])
    with open(data_path, 'w') as f:
        f.write(doc['data'])
    print(f"Document: {data_path} — {doc['title']} ({len(doc['data'])} chars)", file=sys.stderr)

print(f"Total: {len(last_images)} images, {len(last_docs)} documents", file=sys.stderr)
PYEOF

# ─── Lister les images extraites ──────────────────────────────────────────────
IMG_FILES=$(ls /tmp/claude_web_img_*.png /tmp/claude_web_img_*.jpg 2>/dev/null | tr '\n' ' ')
echo "Images: $IMG_FILES" >> "$LOG_PATH"

# ─── Construire le prompt final ───────────────────────────────────────────────
FINAL_PROMPT="$PROMPT"

# Ajouter les documents attachés (fichiers temporaires écrits par Python)
for doc_file in /tmp/claude_web_doc_*.txt; do
    [ -f "$doc_file" ] || continue
    title_file="${doc_file%.txt}.title"
    DOC_TITLE=$(cat "$title_file" 2>/dev/null || echo "fichier")
    DOC_DATA=$(cat "$doc_file")
    FINAL_PROMPT="$FINAL_PROMPT

---
# $DOC_TITLE

$DOC_DATA"
    echo "Doc ajouté: $DOC_TITLE ($(wc -c < "$doc_file") bytes)" >> "$LOG_PATH"
done

# Ajouter les fichiers mentionnés par nom dans le prompt
for word in $PROMPT; do
    CLEAN=$(echo "$word" | sed 's/^[^a-zA-Z0-9]*//' | sed 's/[^a-zA-Z0-9]*$//')
    if echo "$CLEAN" | grep -qE '\.(md|js|ts|tsx|jsx|json|py|sh|yaml|yml|txt|env|sql|prisma|css|html)$'; then
        FOUND=""
        if echo "$CLEAN" | grep -q '/'; then
            [ -f "$REPO_ROOT/$CLEAN" ] && FOUND="$REPO_ROOT/$CLEAN"
            [ -z "$FOUND" ] && [ -f "$CLEAN" ] && FOUND="$CLEAN"
        fi
        if [ -z "$FOUND" ]; then
            BASENAME=$(basename "$CLEAN")
            FOUND=$(find "$REPO_ROOT" -maxdepth 8 -name "$BASENAME" \
                -not -path "*/node_modules/*" \
                -not -path "*/.git/*" \
                -not -path "*/.next/*" \
                2>/dev/null | head -1)
        fi
        if [ -n "$FOUND" ]; then
            CONTENT=$(cat "$FOUND")
            LABEL=$(echo "$FOUND" | sed "s|$REPO_ROOT/||")
            FINAL_PROMPT="$FINAL_PROMPT

---
# $LABEL

$CONTENT"
        fi
    fi
done

printf '%s' "$FINAL_PROMPT" | pbcopy

# ─── AppleScript : coller texte + images dans le navigateur ───────────────────
export IMG_FILES

osascript << ASEOF
set imgFilesStr to "$IMG_FILES"
set browserName to "$BROWSER"

delay 0.5
tell application browserName to activate
delay 0.3

set ticks to 0
repeat while ticks < 30
    delay 0.5
    set ticks to ticks + 1
    try
        tell application browserName
            set winTitle to title of active tab of front window
            if winTitle contains "Claude" then
                exit repeat
            end if
        end tell
    end try
end repeat

delay 2

tell application browserName to activate
delay 0.2

-- Coller le texte (+ documents)
tell application "System Events"
    keystroke "v" using command down
    delay 1
end tell

-- Coller les images une par une
if imgFilesStr is not "" then
    set AppleScript's text item delimiters to " "
    set imgList to text items of imgFilesStr
    set AppleScript's text item delimiters to ""

    repeat with imgPath in imgList
        set imgPath to imgPath as string
        if imgPath is not "" then
            try
                set imgExists to do shell script "test -f " & quoted form of imgPath & " && echo yes || echo no"
                if imgExists is "yes" then
                    set imgFile to POSIX file imgPath
                    set the clipboard to (read imgFile as «class PNGf»)
                    delay 0.5
                    tell application "System Events"
                        keystroke "v" using command down
                        delay 0.8
                    end tell
                end if
            end try
        end if
    end repeat
end if

-- Refocus le textarea
delay 0.5
try
    tell application browserName
        execute front window's active tab javascript "
            var el = document.querySelector('div[contenteditable=\"true\"]') || document.querySelector('textarea') || document.querySelector('p[data-placeholder]');
            if (el) { el.focus(); }
        "
    end tell
end try
delay 0.5

-- Envoyer
tell application "System Events"
    key code 36
end tell
ASEOF

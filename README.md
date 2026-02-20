# claude-web-skill

Envoie tes prompts Claude Code vers Claude.ai web en une commande — texte, images, fichiers, tout part automatiquement.

## Pourquoi ?

Claude Code utilise l'API Anthropic. Chaque message coûte des tokens :

| | Claude Code (API) | Claude.ai (Pro) |
|---|---|---|
| **Modèle** | Opus 4.5 / Sonnet 4.5 | Opus / Sonnet |
| **Coût** | $5 / $25 par M tokens (Opus) · $3 / $15 (Sonnet) | 20$/mois, illimité* |
| **Usage typique** | Coder, débugger, refactorer | Expliquer, résumer, discuter |

> *dans les limites d'usage raisonnable · [tarifs API à jour](https://docs.anthropic.com/en/docs/about-claude/pricing)

Quand tu veux juste poser une question, comprendre un bout de code ou demander une explication — pas besoin de brûler des tokens API. `/web` envoie directement sur Claude.ai web, inclus dans ton abonnement Pro.

## Ce que ça fait

Tu tapes `/web` dans Claude Code, et :

1. Un nouvel onglet Claude.ai s'ouvre
2. Le prompt texte est collé
3. Les images jointes (screenshots, drag & drop) sont collées
4. Les fichiers attachés (.ts, .md, .json…) sont inclus
5. Entrée est pressé — Claude.ai répond

### Exemple réel

```
/web c'est quoi cette "licence" ? Par rapport à d'autres ?
```

Avec un screenshot de la licence MIT du projet attaché :

![Source — La licence MIT dans le projet](screenshots/source-licence-mit.png)

Claude Code lance le script et ouvre Claude.ai en arrière-plan :

![Claude Code — la commande /web en action](screenshots/claude-code-web-command.png)

Et Claude.ai reçoit le tout — prompt + image — et répond :

![Claude.ai — réponse sur les licences](screenshots/claude-ai-reponse.png)

## Installation

```bash
git clone https://github.com/alexishessler/claude-web-skill.git
cd claude-web-skill
chmod +x install.sh
./install.sh
```

Ça copie deux fichiers dans `~/.claude/` :
- `web_launcher.sh` — le script principal
- `commands/web.md` — la commande `/web` pour Claude Code

## Utilisation

```
/web explique ce fichier route.ts
```
Le launcher trouve `route.ts` dans ton repo et l'envoie avec le prompt.

```
/web c'est quoi ce bug ?
```
Avec un screenshot collé dans Claude Code, l'image part aussi.

```
/web
```
Sans argument, ouvre juste un nouvel onglet Claude.ai.

Texte + images + fichiers — tout peut être mixé dans le même message.

## Configuration

Le fichier `~/.claude/web_launcher.conf` permet de changer le navigateur :

```bash
# Par défaut : Google Chrome
CLAUDE_WEB_BROWSER="Google Chrome"

# Pour Arc :
CLAUDE_WEB_BROWSER="Arc"

# Pour Safari :
CLAUDE_WEB_BROWSER="Safari"
```

## Prérequis

- macOS (AppleScript pilote le navigateur)
- Python 3
- Claude Code installé et connecté
- Google Chrome, Arc ou Safari

## Comment ça marche

Le JSONL de session Claude Code (dans `~/.claude/projects/`) contient l'historique de conversation, y compris les pièces jointes en base64. Quand tu lances `/web` :

1. Python parse le JSONL le plus récent
2. Extrait les images (base64 → PNG) et les documents du dernier message
3. Bash construit le prompt final (texte + contenu des fichiers)
4. `pbcopy` met le prompt dans le clipboard
5. AppleScript ouvre le navigateur, attend Claude.ai, colle le texte
6. Chaque image est copiée dans le clipboard puis collée via Cmd+V
7. JavaScript refocus le textarea, puis Entrée

## Désinstallation

```bash
./uninstall.sh
```

## Limites connues

- macOS uniquement (pas d'AppleScript sur Linux/Windows)
- Le navigateur doit supporter `execute javascript` via AppleScript (Chrome et Arc oui, Safari partiellement)
- Les fichiers très longs (>100K caractères) peuvent dépasser la limite de l'input Claude.ai
- Si plusieurs sessions Claude Code tournent en parallèle, le launcher prend le JSONL le plus récent

## Licence

MIT

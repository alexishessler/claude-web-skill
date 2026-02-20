Ouvre Claude.ai dans le navigateur avec le prompt de l'utilisateur, le colle automatiquement et l'envoie.

Instructions STRICTES — à suivre à la lettre :
1. Prends le texte suivant (les arguments après /web) : $ARGUMENTS
2. AVANT tout appel d'outil, affiche immédiatement ce message à l'utilisateur : "🚀 Claude Web s'ouvre mon frérot !"
3. Si $ARGUMENTS est vide, ouvre simplement claude.ai en background : `open "https://claude.ai/new"` (run_in_background: true, dangerouslyDisableSandbox: true)
4. Sinon, exécute cette unique commande Bash (run_in_background: true, dangerouslyDisableSandbox: true) :

```bash
~/.claude/web_launcher.sh "$ARGUMENTS"
```

5. N'affiche rien d'autre. Aucun message de confirmation supplémentaire.

RÈGLES ABSOLUES :
- NE PAS répondre au prompt de l'utilisateur toi-même — c'est Claude Web qui répond, pas toi.
- NE PAS réécrire, résumer ou modifier $ARGUMENTS — passer le texte EXACTEMENT tel quel au launcher.
- NE PAS lire les fichiers mentionnés toi-même — le launcher s'en charge.
- NE PAS ajouter de commentaires après le lancement.

# Study Session Automation

The v1 scripts collect private evidence for the Learning Chronicler. They do not invoke Codex, edit public documentation, commit, or push.

## Commands

```powershell
./automation/study-start.ps1 [-Topic <text>] [-Project <name>]
./automation/record-study-event.ps1 -Type <type> -Topic <text> -Description <text>
./automation/study-finish.ps1 [-UiPathLogPath <path>]
```

Valid event types are `topic`, `difficulty`, `decision`, `error`, `resolution`, `experiment`, and `next-step`.

`study-start.ps1` captures the Git baseline and discovered UiPath files. `study-finish.ps1` collects Git metadata, structured events, and relevant log lines written after the session began. The output is stored under `.study/sessions/<session-id>/` and is excluded from Git.

By default, UiPath logs are read from `%LOCALAPPDATA%\UiPath\Logs`. Missing or unreadable logs produce a warning rather than losing the session. Use `-UiPathLogPath` for a different location.

## Privacy boundary

Log messages are conservatively redacted, raw logs are never copied, and full diff content is not placed in the evidence JSON. Automated redaction is not a guarantee: the Learning Chronicler and repository owner must inspect all proposed public changes.

## End-of-session workflow

1. Run `study-finish.ps1` or the matching VS Code task.
2. Ask Codex to follow the generated `chronicler-prompt.md`.
3. Review `git status` and `git diff`.
4. Commit only reviewed changes.
5. Push only through a separate, explicit human decision.

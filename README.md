# UiPath Learning Lab

A public, versioned journal of practical UiPath and RPA learning.

This repository turns small experiments, mistakes, fixes, and projects into evidence of steady technical growth. UiPath Studio remains the place where automations are built and run; VS Code, Git, and Codex provide the surrounding learning system.

## How the lab works

```text
UiPath Studio -- writes XAML and project.json --┐
                                                ├-- Git changes -- Learning Chronicler
Study scripts -- events and sanitized logs ----┘                    │
                                                                    └-- public learning docs
```

Raw conversations, credentials, local paths, and raw execution logs are never intended for publication. The Learning Chronicler converts local evidence into concise, reviewable documentation.

## Current progress

| Area | Status |
| --- | --- |
| Studio foundations | Practicing |
| Variables and arguments | Practicing |
| Control flow | Practicing |
| UI automation | Practicing |
| Data and Excel | Practicing |
| APIs | Planned |
| Orchestrator | Planned |

See the full [learning roadmap](./ROADMAP.md) and the chronological [learning log](./LEARNING_LOG.md).

## Latest projects

### Outlook Email Data to Google Sheets

An original workflow reads selected Outlook messages, extracts structured fields with regular expressions, accumulates them in a DataTable, and appends the results to Google Sheets. The public workflow source is sanitized and includes reviewed visual evidence.

[View the project, setup instructions, and visual evidence](./projects/002-testando_ideias_praticando_a_ferramenta/automaçãoOutlook2sheets/)

### Table Data Extraction for Sales Opportunities to Google Sheets

An introductory UiPath Academy template was configured and run in both Studio Desktop and the cloud environment. The workflow extracts tabular web data, creates a Google spreadsheet, writes the extracted data, and prepares the result for email delivery.

[View the project and visual evidence](./projects/001-aprendendo-templates/TableDataExtractionforSalesOpportunitiestoGoogleSheets/)

## Repository map

| Path | Purpose |
| --- | --- |
| [`notes/`](./notes/) | Consolidated concepts and reusable knowledge |
| [`experiments/`](./experiments/) | Small, focused exercises |
| [`projects/`](./projects/) | Complete UiPath projects and workflows |
| [`challenges/`](./challenges/) | Problem, investigation, resolution, and lesson |
| [`journal/`](./journal/) | Detailed monthly study history |
| [`automation/`](./automation/) | Local study-session tooling |

## Quick start

Prerequisites: PowerShell 7, Git, UiPath Studio, and VS Code.

```powershell
./automation/study-start.ps1 -Topic "Variables and arguments" -Project "001-arguments"
./automation/record-study-event.ps1 -Type difficulty -Topic "Arguments" -Description "Distinguishing In and Out arguments"
./automation/study-finish.ps1
```

The same start and finish commands are available through VS Code tasks. The finish command does not edit public documentation, invoke Codex, commit, or push. Follow the printed Chronicler instruction, review the resulting documentation with `git diff`, and commit only when it is safe and accurate.

## Working agreement

1. Keep UiPath projects inside `projects/` so Studio and Git observe the same files.
2. Use `experiments/` for short exercises and promote only substantial work to `projects/`.
3. Keep session evidence in `.study/`; it is local and ignored by Git.
4. Ask the Learning Chronicler to consolidate a finished session according to [`AGENTS.md`](./AGENTS.md).
5. Always review `git diff` before committing. Never push automatically.

## Contributions

This is a personal learning repository shared as a public portfolio. Suggestions are welcome through issues; learning records and project changes remain curated by the repository owner.

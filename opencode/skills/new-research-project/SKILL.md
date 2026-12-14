---
name: new-research-project
description: Opening a clean research project scaffold that a fresh session then researches freely. Use when the user asks to open a new project for a research idea or direction and hand it to a fresh agent session.
---

# New research project

Such a project hands one fresh session a direction and its starting sources, and nothing
else: no pre-baked method, plan, or project rules, no record of earlier runs, and no
account of why an idea was once dropped. The fresh session chooses its own ideas and
approach, and checks novelty itself. Set it up quickly so the user can start running.

## Folder scaffold

Create `<workspace-root>/<name>` (using the active workspace root from `AGENTS.local.md`,
in kebab-case):

- `BEGIN.md`: `# <name>`, then two or three sentences: the problem or phenomenon and the
  paper or system that shows it; what the project studies. Then list the five or six most
  basic starting papers by title (with arXiv ID if already at hand; do not fetch or
  download them): the one that shows the problem, the closest prior work, and the main
  evidence on each side of the open question. If the user asks for findings instead
  (earlier results, reported problems), give one short item each, two or three sentences,
  with its source. Write open questions as open. Check every number and claim against its
  source (abstract, or full text for any claim the direction rests on).
- `AGENTS.md`: empty (and create no `CLAUDE.md`). The fresh session starts free of
  project-specific guidance; the direction lives in `BEGIN.md`, not here.
- `.gitignore`: ignore temporary logs, `.worktrees/`, checkpoints, and `*.pdf`.
- Initialize git and commit `BEGIN.md`, `AGENTS.md`, and `.gitignore` by path:

  ```bash
  git init
  git add BEGIN.md AGENTS.md .gitignore
  git commit -m "Initialize research project scaffold"
  ```

## Starting the fresh session

Hand the user the new folder path and this ready-to-paste opening prompt for a fresh
OpenCode session opened in that folder:

> Based on BEGIN.md in this project, you are free to choose your own ideas and research
> approaches. Make full use of the available compute resources to conduct experiments,
> gather necessary information, and aim for a strong, publishable technical result. Use
> subagents when parallel exploration or review helps.

# OpenCode Harness

A portable, zero-dependency OpenCode harness for software engineering and ML/systems
research workflows where the agent runs on a local Windows desktop and experiments
execute over SSH on remote Linux compute clusters.

## Layout

- `ONBOARDING.md`: day-1 setup guide covering workspace folder layout, selective import
  of useful skills and factual notes from an existing OpenCode setup, V1/V2 permission
  templates, Windows desktop configuration, and starting your first project.
- `BOOTSTRAP.md`: quick install and one-way upstream update guide.
- `opencode/AGENTS.md`: core global rules (working style, writing standards, project file
  structure, git and worktree habits, harness upkeep).
- `opencode/AGENTS.local.template.md`: local machine/shell/cluster override template,
  copied once to `~/.config/opencode/AGENTS.local.md` and preserved across updates.
- `opencode/agents/`: three isolated subagents (`writer`, `reader`, `cold-reviewer`).
- `opencode/commands/adapt-harness.md`: `/adapt-harness` slash command that runs the
  onboarding and adaptation protocol in chat.
- `opencode/skills/`: 15 on-demand engineering, debugging, cluster, research, writing,
  and slide skills, plus a standalone Python 3 `prose-lint.py` CLI under
  `skills/write-core/scripts/`.
- `install.ps1` / `install.sh`: copy-based installers (no Windows symlink privileges
  required) that automatically back up any overwritten files to
  `~/.config/opencode/_backup/<timestamp>/` and preserve existing provider/model settings
  in `opencode.json`.

## Quick start (Windows + OpenCode Desktop)

1. Clone or download this repository onto the desktop:

   ```powershell
   git clone https://github.com/haolin3/opencode-harness.git
   cd opencode-harness
   ```

2. Run the installer (automatically backs up any pre-existing files before updating; pass
   `-SkipExisting` if you want to inspect prior files first):

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```

   (Or `./install.sh` from Git Bash, WSL, macOS, or Linux.)

3. Reload OpenCode Desktop (or start a new session) and run:

   ```text
   /adapt-harness
   ```

   Follow the numbered prompts in chat to set your workspace root, selectively import
   useful skills and environment facts from any prior OpenCode setup, apply permissions,
   and populate `~/.config/opencode/AGENTS.local.md` and
   `~/.config/opencode/skills/cluster-compute/SKILL.md`. See `ONBOARDING.md` and
   `BOOTSTRAP.md` for details.

## Included skills

| Skill | Purpose |
| --- | --- |
| `debugging` | Deterministic repro, minimization, ranked hypotheses, probes, regression tests |
| `worktrees` | Parallel branch isolation with `git worktree` and per-branch remote run directories |
| `long-jobs` | Non-blocking remote cluster execution over SSH (`tmux`, `nohup`, schedulers, `.exit` markers) |
| `cluster-compute` | Skeleton runbook for SSH aliases, GPUs/NPUs, schedulers, sync, and storage |
| `delegation` | OpenCode subagent orchestration, read-only vs isolated-worktree briefs |
| `research` | Research taste, thinking before GPU/NPU runs, two-stage pilots, baseline discipline |
| `finding-research-ideas` | Workload profiling, gap measurement, candidate screening |
| `write-core` | Reader-first document workflow (`writer` + `reader` subagents + `prose-lint.py`) |
| `write-paper-prep` | Pre-paper storyline alignment, isolated `cold-reviewer`, triage and repair plan |
| `agent-work-audit` | Read-only audit of agent results, baseline fairness, and decisions |
| `slides-design` | Slide deck format, visual defect checks, rendered-page inspection |
| `slides-paper` | Paper presentation content, figure extraction, and default slide structure |
| `slides-speaker-notes` | Paced spoken scripts and word-count budgeting for technical talks |
| `new-research-project` | Minimal research project scaffold (`BEGIN.md` + empty `AGENTS.md`) |
| `teach-agent-english` | Explaining agent-written English passages in project context |

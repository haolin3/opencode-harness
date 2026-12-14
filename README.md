# OpenCode Research Harness

A portable, zero-dependency OpenCode harness for ML and systems research workflows where
the agent runs on a local Windows desktop and experiments execute over SSH on remote
Linux compute clusters.

## Layout

- `opencode/AGENTS.md`: core global rules (working style, writing standards, project file
  structure, git and worktree habits, harness upkeep).
- `opencode/AGENTS.local.template.md`: local machine/shell/cluster override template,
  copied once to `~/.config/opencode/AGENTS.local.md` and preserved across updates.
- `opencode/agents/`: three isolated subagents (`writer`, `reader`, `cold-reviewer`).
- `opencode/commands/adapt-harness.md`: `/adapt-harness` slash command that inspects the
  desktop and SSH cluster setup and populates `AGENTS.local.md` and
  `skills/cluster-compute/SKILL.md`.
- `opencode/skills/`: 15 on-demand research, debugging, cluster, writing, and slide
  skills, plus a standalone Python 3 `prose-lint.py` CLI under `skills/write-core/scripts/`.
- `install.ps1` / `install.sh`: copy-based installers (no Windows symlink privileges
  required) that preserve existing provider/model settings in `opencode.json`.

## Quick start (Windows + OpenCode Desktop)

1. Clone or download this repository onto the desktop:

   ```powershell
   git clone https://github.com/haolin3/opencode-research-harness.git
   cd opencode-research-harness
   ```

2. Run the installer:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```

   (Or `./install.sh` from Git Bash, WSL, macOS, or Linux.)

3. Reload OpenCode Desktop (or start a new session) and run:

   ```text
   /adapt-harness
   ```

   Follow the prompts in chat to let the agent probe your shell and approved SSH cluster
   hosts and fill in `~/.config/opencode/AGENTS.local.md` and
   `~/.config/opencode/skills/cluster-compute/SKILL.md`. See `BOOTSTRAP.md` for details
   and one-way upstream update instructions.

## Included skills

| Skill | Purpose |
| --- | --- |
| `research` | Research taste, thinking before GPU/NPU runs, two-stage pilots, baseline discipline |
| `finding-research-ideas` | Workload profiling, gap measurement, candidate screening |
| `debugging` | Deterministic repro, minimization, ranked hypotheses, probes, regression tests |
| `cluster-compute` | Skeleton runbook for SSH aliases, GPUs/NPUs, schedulers, sync, and storage |
| `long-jobs` | Non-blocking remote cluster execution over SSH (`tmux`, `nohup`, schedulers, `.exit` markers) |
| `worktrees` | Parallel branch isolation with `git worktree` and per-branch remote run directories |
| `delegation` | OpenCode subagent orchestration, read-only vs isolated-worktree briefs |
| `write-core` | Reader-first document workflow (`writer` + `reader` subagents + `prose-lint.py`) |
| `write-paper-prep` | Pre-paper storyline alignment, isolated `cold-reviewer`, triage and repair plan |
| `agent-work-audit` | Read-only audit of agent results, baseline fairness, and decisions |
| `slides-design` | Slide deck format, visual defect checks, rendered-page inspection |
| `slides-paper` | Paper presentation content, figure extraction, and default slide structure |
| `slides-speaker-notes` | Paced spoken scripts and word-count budgeting for technical talks |
| `new-research-project` | Minimal research project scaffold (`BEGIN.md` + empty `AGENTS.md`) |
| `teach-agent-english` | Explaining agent-written English passages in project context |

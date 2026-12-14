# Bootstrapping and adapting this harness in OpenCode

This document is both a checklist for the human user and the bootstrap protocol for an
OpenCode agent setting up this harness on a new Windows desktop that runs experiments
over SSH on a remote cluster.

## 1. Install into `~/.config/opencode/`

From PowerShell on Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Or from Git Bash / WSL / Linux / macOS:

```bash
./install.sh
```

What the installer does:
- Copies `AGENTS.md`, `agents/`, `commands/`, and core `skills/` into
  `%USERPROFILE%\.config\opencode\` (using copies rather than symlinks so Windows does
  not require Developer Mode or elevated privileges).
- Creates `AGENTS.local.md` and `skills/cluster-compute/SKILL.md` only if they do not
  already exist, so pulling future updates to this starter repo never overwrites local
  machine or cluster adaptations.
- Ensures `~/.config/opencode/AGENTS.local.md` is referenced in `opencode.json`
  `instructions` without modifying existing provider, API, or model settings. If you use
  `opencode.jsonc` with comments, the installer leaves it untouched and prints the single
  line to add.

## 2. Run `/adapt-harness` inside OpenCode Desktop

Restart or reload OpenCode Desktop (or start a new session) so it discovers the installed
files, then run:

```text
/adapt-harness
```

If OpenCode has not picked up the slash command yet, paste:

```text
Read BOOTSTRAP.md and follow opencode/commands/adapt-harness.md to inspect this desktop
and adapt ~/.config/opencode/AGENTS.local.md and ~/.config/opencode/skills/cluster-compute/SKILL.md.
```

## 3. What `/adapt-harness` adapts locally

1. **Shell & local tooling (`AGENTS.local.md`)**: records whether OpenCode executes commands
   via PowerShell 5.1, PowerShell 7, Git Bash, or WSL; records Python, Git, SSH, `scp`/`rsync`,
   line-ending config, and timezone.
2. **Cluster runbook (`skills/cluster-compute/SKILL.md`)**: after asking you which SSH hosts
   to inspect, runs read-only probes to document login/compute nodes, accelerators
   (GPU/NPU), job scheduler, `tmux`/`screen` persistence, code sync path, storage/quota
   locations, and Python/conda/container activation.
3. **Subagent permissions & offline mode**: detects OpenCode v1 vs v2 conventions and
   tightens read-only permissions on `writer`, `reader`, and `cold-reviewer` (preferring
   `opencode.json` overrides so local permission rules survive future updates to
   `agents/*.md`), and adjusts `cold-reviewer` / `write-paper-prep` if web search is
   unavailable.
4. **Verification**: tests `prose-lint.py`, confirms `AGENTS.local.md` is loaded in
   `opencode.json`/`opencode.jsonc`, and leaves no `[TBD]` placeholders behind.

## 4. Pulling future upstream updates (one-way workflow)

When bringing a newer version of this starter repo onto the desktop later:
1. Pull or extract the updated repo.
2. Re-run `.\install.ps1` (without `-ForceLocal`).
3. Core rules (`AGENTS.md`), core skills, commands, and `prose-lint.py` update without
   conflict, while `AGENTS.local.md`, `skills/cluster-compute/SKILL.md`, and your
   existing `opencode.json` model/provider settings stay intact.

# Bootstrapping and adapting this harness in OpenCode

This file is the quick installation flow. For full day-1 guidance (workspace layout,
selective import of existing skills/facts, V1/V2 permission templates, Windows setup,
and starting your first project), see `ONBOARDING.md`.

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
- **Automatic backup before overwrite**: if `%USERPROFILE%\.config\opencode\` already
  contains an `AGENTS.md` or same-named agent/command/skill, the pre-existing files are
  backed up to `%USERPROFILE%\.config\opencode\_backup\<timestamp>\` first. Existing
  non-conflicting skills and plugins stay untouched. (Pass `-SkipExisting` /
  `--skip-existing` to leave any pre-existing files in place until you inspect them.)
- Creates `AGENTS.local.md` and `skills/cluster-compute/SKILL.md` only if they do not
  already exist, so future updates never overwrite local machine or cluster adaptations.
- Ensures `~/.config/opencode/AGENTS.local.md` is listed in `opencode.json`
  `instructions` without modifying existing provider, API, or model settings. If you use
  `opencode.jsonc` with comments, the installer leaves it untouched and prints the single
  line to add.

## 2. Run `/adapt-harness` inside OpenCode Desktop

Reload OpenCode Desktop (or start a new session), then run:

```text
/adapt-harness
```

If OpenCode has not picked up the slash command yet, paste:

```text
Read ONBOARDING.md and follow opencode/commands/adapt-harness.md to inspect this desktop,
selectively import useful skills and environment facts from any prior OpenCode config,
configure permissions, and populate AGENTS.local.md and cluster-compute/SKILL.md.
```

## 3. What `/adapt-harness` does

1. **Workspace & local git setup**: checks drive space, agrees on a flat `<Work>` root
   (one folder per project), and initializes `~/.config/opencode/` as a local git repo
   (ignoring `opencode.json*` and `_backup/`) so local harness edits stay tracked.
2. **Selective import (skills + facts only)**: inspects `_backup/` and any existing files
   in `~/.config/opencode/`, `~/.claude/`, and `~/.agents/`; brings over only useful
   skills and concrete environment/cluster/tool facts into `AGENTS.local.md` and
   `cluster-compute/SKILL.md`, leaving old behavioral rules out.
3. **Permissions & Windows baseline**: detects OpenCode V1 vs V2 and applies the agreed
   permission block (`question: deny`, `skill`/`subagent: allow`, `external_directory`
   for `<Work>` and `~/.config/opencode`, secret `read` guards, irreversible `shell`
   prompts, and read-only subagent overrides for `writer`/`reader`/`cold-reviewer`).
4. **Cluster runbook (`skills/cluster-compute/SKILL.md`)**: after you confirm which SSH
   hosts to probe, runs read-only checks to document accelerators (GPU/NPU), scheduler,
   `tmux`/`screen`, code sync, storage paths, and Python environments.
5. **Verification**: tests `prose-lint.py`, verifies `opencode.json`/`opencode.jsonc`,
   and confirms no `[TBD]` placeholders remain.

## 4. Pulling future upstream updates (one-way workflow)

When bringing a newer version of this starter repo onto the desktop later:
1. Pull or extract the updated starter repo.
2. Re-run `powershell -ExecutionPolicy Bypass -File .\install.ps1` (without `-ForceLocal`).
3. Core rules (`AGENTS.md`), core skills, commands, and `prose-lint.py` update without
   conflict (with previous copies backed up to `_backup/`), while `AGENTS.local.md`,
   `skills/cluster-compute/SKILL.md`, any non-conflicting local skills, and your
   `opencode.json` settings stay intact. Run `git -C ~/.config/opencode diff` to review
   exactly what changed.

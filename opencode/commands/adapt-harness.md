---
description: Inspect this Windows desktop and SSH cluster setup, then adapt the installed OpenCode harness locally
---
Read and follow the adaptation protocol below (also stored in `BOOTSTRAP.md` of the
starter repository if present). Work methodically and keep all probes read-only until
the user confirms what to configure.

1. **Check the local OpenCode installation**:
   - Verify `~/.config/opencode/AGENTS.md`, `AGENTS.local.md`, `skills/`, `agents/`, and
     `commands/` are present.
   - Check `opencode --version` if available on PATH, and read `~/.config/opencode/opencode.json`
     or `opencode.jsonc` without overwriting existing provider or model settings.
   - Confirm `~/.config/opencode/AGENTS.local.md` is included in `instructions` (add it
     safely only if missing, preserving existing JSON/JSONC comments and settings).

2. **Probe the local desktop (read-only)**:
   - Detect OS version, which shell this tool runs (PowerShell 5.1, PowerShell 7, Git Bash,
     or WSL), and whether `git`, `python`/`python3`, `ssh`, `scp`, `rsync`, and `tar` are
     available.
   - Check `git config core.autocrlf` and verify whether `python "$HOME/.config/opencode/skills/write-core/scripts/prose-lint.py" --help` runs without errors.
   - If `~/.ssh/config` exists, list only the `Host` alias names (never read or print
     private keys, passphrases, or credentials).

3. **Ask the user once in plain chat text (never use a popup question tool)**:
   Present one numbered list with recommended defaults covering only what cannot be
   determined locally:
   - Which SSH host alias(es) or cluster login nodes should be documented in
     `skills/cluster-compute/SKILL.md`, and whether it is okay to run read-only SSH probes
     (`uname`, accelerator query, scheduler check, `df -h`, `tmux`/`screen` check) on them.
   - Where active research code normally lives (edited locally on Windows and synced to
     the cluster, on a shared mount, or directly on the cluster).
   - Whether web search works in this environment (if offline, `cold-reviewer` and
     `write-paper-prep` will be adjusted to review from provided text and local files
     only).
   - Any timezone, internal git workflow, or model/subagent routing preferences to record
     in `AGENTS.local.md`.

4. **Apply local adaptations after the user replies**:
   - Run the approved read-only SSH probes with bounded timeouts (`ConnectTimeout=10`,
     `BatchMode=yes` when key-based auth is used).
   - Fill in `~/.config/opencode/AGENTS.local.md` (replace every `[TBD]` placeholder with
     observed facts).
   - Fill in `~/.config/opencode/skills/cluster-compute/SKILL.md` with the real SSH
     aliases, hardware (`nvidia-smi` / `npu-smi` / etc.), scheduler commands, code sync
     pattern, storage/scratch paths, environment activation, and known traps.
   - Check OpenCode's version and tighten read-only permissions on `writer`, `reader`,
     and `cold-reviewer` if supported by the installed version (prefer `agents` overrides
     in `opencode.json` using `permissions:` array in OpenCode v2 or `permission:` object
     in v1, so local overrides persist across future `install.ps1` updates). If web
     search is unavailable, record that in `AGENTS.local.md` and adjust `cold-reviewer`
     settings accordingly.
   - Report what was verified, which files were updated, and any remaining items that need
     manual attention.

$ARGUMENTS

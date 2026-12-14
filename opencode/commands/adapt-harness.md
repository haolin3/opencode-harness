---
description: Onboard this Windows desktop and SSH cluster setup, selectively import useful skills/facts from any prior OpenCode config, configure permissions, and adapt AGENTS.local.md and cluster-compute
---
Read `ONBOARDING.md` (if the starter repository is in view) and follow the onboarding
protocol below. Keep all probes read-only until the user confirms the proposed choices.

1. **Check the OpenCode installation and inventory prior config (read-only)**:
   - Verify `~/.config/opencode/AGENTS.md`, `AGENTS.local.md`, `skills/`, `agents/`, and
     `commands/` are present.
   - Check `opencode --version` if available on PATH, and read `~/.config/opencode/opencode.json`
     or `opencode.jsonc` (note whether V2 `permissions`/`shell`/`subagent` or V1
     `permission`/`bash`/`task` schema is in use; never print API keys or tokens).
   - Inventory any pre-existing files in `~/.config/opencode/_backup/` (if created by the
     installer), existing custom skills/agents/commands in `~/.config/opencode/`, and
     OpenCode fallback paths (`~/.claude/CLAUDE.md`, `~/.claude/skills/`,
     `~/.agents/skills/`).
   - Separate what you find into:
     - **Skill-type items** (reusable domain/tool/platform skills worth keeping or
       importing),
     - **Factual/environment info** (hosts, paths, internal mirrors, hardware/tool facts
       worth moving into `AGENTS.local.md` or `skills/cluster-compute/SKILL.md`),
     - **Old behavioral rules/prompts** (leave in `_backup/`; do not merge wholesale
       into `AGENTS.md`).

2. **Probe the local Windows desktop (read-only)**:
   - Check drive free space (`C:` vs `D:` or other mounted volumes), OS version, active
     shell (Git Bash, PowerShell 7, PowerShell 5.1, or WSL), and whether `git`,
     `python`/`python3`, `ssh`, `scp`, `rsync`, and `tar` are available.
   - Check `git config --global core.longpaths`, `git config --global core.autocrlf`,
     `PYTHONUTF8`, and whether
     `python "$HOME/.config/opencode/skills/write-core/scripts/prose-lint.py" --help`
     runs without errors.
   - If `~/.ssh/config` exists, list only the `Host` alias names (never read or print
     private keys, passphrases, or credentials).

3. **Ask the user once in plain chat text (never use a popup question tool)**:
   Present one numbered list with recommended defaults covering only open decisions:
   - **Workspace root (`<Work>`)**: recommend a flat root on the drive with ample space
     (e.g., `D:\Work` or `%USERPROFILE%\Work`), one kebab-case folder per project.
   - **Selective import from prior config** (only if prior items were found): list the
     specific existing skills and concrete environment facts worth importing, and confirm
     leaving old behavioral rules out.
   - **Permissions baseline**: recommend applying the V2 (or V1) template from
     `ONBOARDING.md` (`question: deny`, `skill`/`subagent: allow`, `external_directory`
     for `<Work>` and `~/.config/opencode`, secret `read` guards, routine `shell` allow
     with `ask` on `git push *` / `rm -rf *` / `git reset --hard *` / `scancel *`, and
     read-only overrides on `writer`, `reader`, `cold-reviewer`), plus setting `"shell"`
     to Git Bash or PowerShell 7 if installed.
   - **Local git tracking of `~/.config/opencode/`**: recommend running `git init` in
     `~/.config/opencode/` (ignoring `opencode.json*` and `_backup/`) so future local
     adaptations have full git history.
   - **SSH cluster probing & workflow**: confirm which SSH `Host` alias(es) to probe
     read-only (`uname`, `nvidia-smi`/`npu-smi`, scheduler commands, `df -h`,
     `tmux`/`screen`), where project code normally lives (local Windows synced to cluster,
     shared mount, or directly on cluster), whether web search works here, and timezone.
   - **Optional reminders (Section 6 of `ONBOARDING.md`)**: mention only the ones relevant
     to what you observed (for example: testing non-interactive `ssh -o BatchMode=yes` /
     `ssh-agent`, recording internal package/model mirrors, noting team-repo branch rules,
     or pinning fast vs. strong models per subagent if multiple models are configured).

4. **Apply local adaptations after the user replies**:
   - Run the approved read-only SSH probes with bounded timeouts (`ConnectTimeout=10`,
     `BatchMode=yes` when key-based auth is used).
   - Populate `~/.config/opencode/AGENTS.local.md` (replace every `[TBD]` placeholder
     with observed desktop, workspace root, shell, and imported environment facts).
   - Populate `~/.config/opencode/skills/cluster-compute/SKILL.md` with observed SSH
     aliases, hardware, scheduler, code sync, storage paths, Python/conda activation, and
     known quirks.
   - Import only the confirmed skills and environment facts from prior config; do not
     overwrite existing `provider`, `model`, `mcp`, or `plugin` blocks in `opencode.json`
     / `opencode.jsonc`.
   - Apply the confirmed `instructions`, `shell`, `permissions` (V2) or `permission` (V1),
     and read-only subagent overrides into `opencode.json` / `opencode.jsonc` (saving a
     `.bak` first).
   - If approved, create `~/.config/opencode/.gitignore` (ignoring `opencode.json`,
     `opencode.jsonc`, `*.bak`, `_backup/`, `node_modules/`), initialize git in
     `~/.config/opencode/`, and make an initial local commit.
   - Verify `prose-lint.py` works, confirm no `[TBD]` remains, and report a short summary
     of what was configured and what stays open.

$ARGUMENTS

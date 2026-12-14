# Day-1 Onboarding Guide (Windows + OpenCode Desktop + SSH Clusters)

This guide covers setting up a clean workspace, selectively keeping useful skills and
factual notes from an existing OpenCode installation, configuring OpenCode permissions,
and starting your first project. The `/adapt-harness` command follows this guide
step by step.

---

## 1. Directory layout

Pick one flat, short workspace root on the drive with the most free space (check `C:` vs
`D:` first, e.g., `D:\Work` or `%USERPROFILE%\Work`):

```text
<Work>\
├── opencode-harness\         # Upstream starter repo (pull/extract updates here)
├── <project-a>\              # One folder per project (kebab-case, own git repo)
│   ├── AGENTS.md             # Project-specific rules only (keep short)
│   ├── DESIGN.md             # Goals, architecture, lasting decisions
│   ├── MAP.md                # Where key files and remote paths live
│   ├── STATE.md              # Current status (one line per item)
│   ├── in-progress\          # Detailed notes for active items
│   ├── log\                  # Monthly append-only logs (YYYY-MM.md)
│   └── _archive\             # Finished or retired notes (moved here, never left live)
└── <project-b>\
```

Separate the **upstream starter repo** from OpenCode's **live config directory**:

- **Live OpenCode config**: `%USERPROFILE%\.config\opencode\` (what OpenCode actually
  reads at runtime).
- **Track live config in local git**: initialize git inside `%USERPROFILE%\.config\opencode\`
  so local edits to `AGENTS.local.md`, `skills/cluster-compute/SKILL.md`, and any
  imported skills have full `git diff`, `git blame`, and rollback. Add a `.gitignore`
  there excluding secrets and backups:

  ```gitignore
  opencode.json
  opencode.jsonc
  *.bak
  _backup/
  node_modules/
  ```

- **Mirror paths on the remote Linux cluster**: keep a 1-to-1 layout so commands and
  scripts stay predictable across projects:
  - Local project: `<Work>\<project>\`
  - Remote main workspace: `~/work/<project>/` (or `<cluster-workspace>/<project>/`)
  - Remote branch/experiment run: `<remote-scratch>/<project>-wt-<task>/` (one folder per
    branch so parallel runs never overwrite each other)

---

## 2. Selectively importing from an existing OpenCode setup

If this desktop already has OpenCode configured, do **not** merge old behavioral rules or
system prompts wholesale into the new harness. Use this harness's `AGENTS.md` as the
clean primary ruleset, and bring over **only** two categories from the old setup:

1. **Useful skills** (domain, tool, internal-platform, or framework skills).
2. **Factual / environment information** (SSH hosts, cluster queues, internal URLs,
   mirrors, hardware quirks, directory paths, tool commands).

Recommended sequence:

1. **Inventory what OpenCode currently loads** (read-only):
   - `%USERPROFILE%\.config\opencode\`: `AGENTS.md`, `opencode.json` / `opencode.jsonc`,
     `skills/`, `agents/`, `commands/`, `plugins/`.
   - Fallback paths OpenCode also discovers: `~/.claude/CLAUDE.md`, `~/.claude/skills/`,
     `~/.agents/skills/`.
2. **Back up automatically before installing**: `install.ps1` / `install.sh` saves any
   pre-existing file it overwrites into `%USERPROFILE%\.config\opencode\_backup\<timestamp>\`,
   so nothing is lost. (Pass `-SkipExisting` / `--skip-existing` if you want to inspect
   conflicts before replacing anything.)
3. **Extract facts, drop old behavioral boilerplate**:
   - Read the backed-up old `AGENTS.md` (and `~/.claude/CLAUDE.md` if present).
   - Move **only concrete environment/cluster/tool facts** into `AGENTS.local.md` or
     `skills/cluster-compute/SKILL.md`.
   - Leave old generic coding rules, style prompts, and conflicting agent instructions in
     `_backup/`.
4. **Keep or merge skills selectively**:
   - Non-conflicting existing skills in `~/.config/opencode/skills/` remain untouched by
     the installer; review them and remove any you no longer want loaded on every turn.
   - If an existing skill has the same name as one in this starter repo, inspect the
     backup copy in `_backup/<timestamp>/skills/<name>/` and keep only concrete local
     facts or commands that add value.
   - Leave existing `provider`, `model`, `mcp`, and `plugin` blocks in `opencode.json` /
     `opencode.jsonc` untouched.

---

## 3. Recommended OpenCode permissions

Check `opencode --version` (or your existing `opencode.json` schema) before editing
permissions. OpenCode **V2** and **V1** use different field and action names:

- **V2**: `permissions` (ordered array, last matching rule wins), `shell`, `subagent`
- **V1**: `permission` (object map), `bash`, `task`

Recommended baseline behavior:
- `question`: `deny` — enforces plain-text numbered questions in chat instead of popup
  prompts.
- `skill` & `subagent` (`task`): `allow` — avoids confirmation prompts on every skill
  load or subagent call.
- `external_directory`: `allow` for `<Work>/*` and `~/.config/opencode/*` — lets sessions
  read the global harness and sibling projects without repeated prompts.
- `read`: `allow` generally, `ask` (or `deny`) on secrets (`.env`, `*.pem`, `*.key`,
  `~/.ssh/id_*`).
- `shell` (`bash`): `allow` routine commands, `ask` on irreversible or outward commands
  (`git push *`, `rm -rf *`, `git reset --hard *`, `scancel *`, `kubectl delete *`).
- Isolated subagents (`writer`, `reader`, `cold-reviewer`): deny `edit` and `shell`
  (`bash`), and deny `read`/`glob`/`grep` on `cold-reviewer` so it reviews only the
  provided packet. Putting these overrides in `opencode.json` ensures future updates to
  `agents/*.md` keep your permission rules intact.

### OpenCode V2 snippet (`opencode.json` / `opencode.jsonc`)

Replace `D:/Work/*` with your actual workspace root (always use forward slashes `/` in
JSON):

```jsonc
{
  "instructions": [
    "~/.config/opencode/AGENTS.local.md"
  ],
  "permissions": [
    { "action": "question", "resource": "*", "effect": "deny" },
    { "action": "skill", "resource": "*", "effect": "allow" },
    { "action": "subagent", "resource": "*", "effect": "allow" },
    { "action": "external_directory", "resource": "~/.config/opencode/*", "effect": "allow" },
    { "action": "external_directory", "resource": "D:/Work/*", "effect": "allow" },
    { "action": "read", "resource": "*", "effect": "allow" },
    { "action": "read", "resource": "*.env", "effect": "ask" },
    { "action": "read", "resource": "*.env.*", "effect": "ask" },
    { "action": "read", "resource": "*.pem", "effect": "ask" },
    { "action": "read", "resource": "*.key", "effect": "ask" },
    { "action": "read", "resource": "~/.ssh/id_*", "effect": "deny" },
    { "action": "shell", "resource": "*", "effect": "allow" },
    { "action": "shell", "resource": "git push *", "effect": "ask" },
    { "action": "shell", "resource": "git reset --hard *", "effect": "ask" },
    { "action": "shell", "resource": "rm -rf *", "effect": "ask" },
    { "action": "shell", "resource": "scancel *", "effect": "ask" }
  ],
  "agents": {
    "writer": {
      "permissions": [
        { "action": "edit", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" }
      ]
    },
    "reader": {
      "permissions": [
        { "action": "edit", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" }
      ]
    },
    "cold-reviewer": {
      "permissions": [
        { "action": "edit", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" }
      ]
    }
  }
}
```

### OpenCode V1 snippet (`opencode.json` / `opencode.jsonc`)

```jsonc
{
  "instructions": [
    "~/.config/opencode/AGENTS.local.md"
  ],
  "permission": {
    "question": "deny",
    "skill": "allow",
    "task": "allow",
    "external_directory": {
      "~/.config/opencode/**": "allow",
      "D:/Work/**": "allow"
    },
    "read": {
      "*": "allow",
      "*.env": "ask",
      "*.env.*": "ask",
      "*.pem": "ask",
      "*.key": "ask",
      "~/.ssh/id_*": "deny"
    },
    "bash": {
      "*": "allow",
      "git push *": "ask",
      "git reset --hard *": "ask",
      "rm -rf *": "ask",
      "scancel *": "ask"
    }
  },
  "agent": {
    "writer": {
      "permission": { "edit": "deny", "bash": "deny" }
    },
    "reader": {
      "permission": { "edit": "deny", "bash": "deny" }
    },
    "cold-reviewer": {
      "permission": {
        "edit": "deny",
        "bash": "deny",
        "read": "deny",
        "glob": "deny",
        "grep": "deny"
      }
    }
  }
}
```

*(If web search is unavailable in your environment, also set `websearch` and `webfetch`
to `deny` or note offline mode in `AGENTS.local.md`.)*

---

## 4. Windows desktop setup checklist

- **Default shell for OpenCode**: set `"shell"` in `opencode.json` to Git Bash (e.g.,
  `"C:/Program Files/Git/bin/bash.exe"`) if installed, or PowerShell 7 (`pwsh.exe`), to
  avoid Windows PowerShell 5.1 quoting and encoding quirks.
- **Git settings**:

  ```powershell
  git config --global core.longpaths true
  git config --global core.autocrlf input
  ```

  Keep `.gitattributes` in repos that sync to Linux clusters (`*.sh text eol=lf`,
  `*.py text eol=lf`).
- **Python UTF-8 mode**: set user environment variable `PYTHONUTF8=1` (or invoke with
  `python -X utf8`) so Python scripts and `prose-lint.py` never hit Windows GBK/cp936
  console encoding errors.
- **SSH config (`%USERPROFILE%\.ssh\config`)**: define short `Host` aliases with
  `ServerAliveInterval 30`, `ServerAliveCountMax 3`, and `ConnectTimeout 10`. Avoid
  enabling `ControlMaster` Unix-socket multiplexing with native Windows OpenSSH
  (`C:\Windows\System32\OpenSSH\ssh.exe`), as it is unreliable on Windows.

---

## 5. Starting your first project (5-step loop)

1. Create `<Work>\<project-name>\` (kebab-case) and run `git init -b main`.
2. Add a minimal `.gitignore` (`.worktrees/`, logs, checkpoints, `*.pdf`, `__pycache__/`)
   and `.gitattributes` (`*.sh text eol=lf`, `*.py text eol=lf`).
3. Create `AGENTS.md` (short project basics, remote cluster path, and test command) and
   `STATE.md` (current status and open tasks), and commit them.
4. Create the matching remote directory on the cluster (`~/work/<project-name>/`) and
   verify one short read-only SSH command + code sync round-trip.
5. Open the project folder in OpenCode Desktop; for parallel code changes or branch
   experiments, create a `git worktree` (`worktrees` skill) and run long jobs through the
   remote scheduler or `tmux` (`long-jobs` skill).

---

## 6. Optional checks and reminders

Not every setup needs all of these; check only what applies to your machine and team:

- **Non-interactive SSH verification**: OpenCode runs `ssh` without an interactive TTY,
  so a passphrase prompt or password challenge will hang until timeout. If using SSH
  keys, start the Windows `ssh-agent` service, load your key, and test
  `ssh -o BatchMode=yes -o ConnectTimeout=10 <host> true`. If login requires interactive
  2FA or a jump-host password, note in `AGENTS.local.md` how sessions should connect or
  when to ask the user.
- **Solo repos vs. shared team repos**: the default `worktrees` and git rules assume a
  solo project where merging verified work into `main` locally is fine. Inside a shared
  team repository, override that in the project's `AGENTS.md` (work on a personal feature
  branch, do not merge locally into shared `main`/`dev`, and follow the team's commit or
  review conventions).
- **Internal mirrors and offline caches**: if the desktop or compute nodes cannot reach
  public PyPI, Conda, Docker Hub, or HuggingFace, record the internal mirrors and shared
  weight/dataset cache paths in `AGENTS.local.md` and `skills/cluster-compute/SKILL.md`
  (and disable `websearch`/`webfetch` if offline) so agents do not stall on timeouts.
- **Code sync without `rsync` and keeping large files on the cluster**: Windows rarely
  ships with `rsync`. When there is no shared mount, use an internal git remote or
  `tar --exclude=.git --exclude=.worktrees -cf - . | ssh <host> "tar -xf - -C <dir>"`.
  Keep datasets and checkpoints on cluster scratch, and pull only small logs, tables, or
  plots back to the desktop.
- **Multi-model routing**: if your OpenCode provider offers both a fast model and a
  strong reasoning model, optionally pin `explore` to the fast model and keep the primary
  agent plus `writer`, `reader`, and `cold-reviewer` on the strongest model via the
  `agents` block in `opencode.json`.


# Local machine and environment overrides (OpenCode)

<!--
Populated during `/adapt-harness` (see ONBOARDING.md and BOOTSTRAP.md).
Loaded automatically via `instructions` in `~/.config/opencode/opencode.json`.
Keep machine-, shell-, network-, and cluster-specific facts here so updates to
`AGENTS.md` do not overwrite local adaptations.
-->

## Local desktop

- **OS and shell**: [TBD — e.g., Windows 11, Git Bash / PowerShell 7 / WSL2]
- **Python**: [TBD — command path and version, e.g., `python` 3.11]
- **Git / SSH tools**: [TBD — `git`, `ssh`, `scp`, `rsync`, `tar` availability]
- **Active workspaces root**: [TBD — local directory or mounted path]
- **Timezone**: [TBD — e.g., UTC+8 (CST)]

## OpenCode setup

- **OpenCode version**: [TBD]
- **Web search availability**: [TBD — available / offline or restricted]
- **Model and subagent routing**: [TBD — e.g., default model, read-only subagent permissions]

## Remote clusters

- See the `cluster-compute` skill (`~/.config/opencode/skills/cluster-compute/SKILL.md`)
  for SSH aliases, hardware, schedulers, code sync, and storage rules.
- **Code sync pattern**: [TBD — local edit + sync to cluster / direct edit on cluster / shared mount]

## Local workflow notes

- [Add any workspace-specific conventions, internal git hosts, proxy notes, or project defaults here.]

---
name: worktrees
description: Working on code in an isolated git worktree and merging it into main. Read before editing code in a repo shared by multiple sessions or subagents, before launching a cluster run from a feature branch, or when merging or cleaning up worktrees.
---

# Worktrees

When multiple sessions, subagents, or parallel experiments work in the same repository,
edit code in a dedicated `git worktree` instead of the main checkout. Main holds verified,
merged code so any watcher, test, or cluster sync reading from main sees a coherent tree.

## Start

Create a worktree on a dedicated branch from `HEAD` (keep `.worktrees/` in `.gitignore`
or place worktrees in a sibling folder such as `../<repo>-wt-<task>`):

```bash
git worktree add -b wt/<task> .worktrees/<task> HEAD
```

- **Shared coordination files**: keep `STATE.md`, `log/`, and `in-progress/` in the main
  checkout. Read and commit them directly against the main checkout (`git -C <main> ...`)
  rather than diverging copies on feature branches.
- **Large data, checkpoints, and outputs**: store them in git-ignored folders outside the
  worktree (or under the main checkout / cluster scratch) by explicit path, so removing a
  worktree never deletes results and worktrees stay lightweight.
- **Windows notes**:
  - Enable long paths if the repository is nested deeply (`git config core.longpaths true`).
  - Avoid relying on directory symlinks inside worktrees on Windows unless Developer Mode
    is confirmed; pass explicit config/env paths for virtualenvs and data instead.
  - Ensure scripts committed from Windows keep LF line endings (`.gitattributes` with
    `*.sh text eol=lf` and `*.py text eol=lf`).

## Cluster and long runs

- **Separate remote folders per branch**: any cluster run launched from a feature branch
  syncs into its own remote code directory and uses its own run prefix (for example,
  `<remote-base>/<repo>-wt-<task>/`), so two branches never overwrite each other and a
  queued job never runs another branch's edits.
- **Fixed commit for long runs**: do not run a long local or remote job out of a working
  tree that is actively being edited or merged. Launch from a pinned commit SHA (for
  example, a detached worktree `git worktree add --detach .worktrees/run-<name> <sha>` or
  a commit-tagged remote copy).
- **Relative paths**: scripts that hardcode `cd <main-checkout>` silently run main's code
  instead of the worktree's; make scripts resolve paths relative to their own location.
- Results cited in `STATE.md` or `log/` come from committed, merged code (or explicitly
  cite the commit SHA while in flight).

## Land and clean up

Merge verified work back into `main` (or the repository's default branch) once a task is
checked, before `STATE.md` cites its results, and at least daily:

1. Commit all finished changes in the worktree and run the relevant tests or checks.
2. Bring `main` into your branch inside the worktree first so conflicts are resolved in
   isolation:

   ```bash
   git -C .worktrees/<task> merge main
   ```

   If two sides want different behavior rather than touching adjacent lines, inspect the
   other side's commits; if that does not settle it, ask the user.
3. Re-run the check if a merge brought in changes.
4. Merge your branch into `main` from the main checkout:

   ```bash
   git -C <main> merge --no-ff wt/<task>
   ```

5. Remove the worktree and delete the merged branch:

   ```bash
   git -C <main> worktree remove .worktrees/<task>
   git -C <main> branch -d wt/<task>
   ```

   On Windows, `git worktree remove` fails if any terminal, editor, or Python process has
   an open handle inside the folder; close or leave that directory first, then rerun.
6. To discard an abandoned experiment on purpose:
   `git -C <main> worktree remove --force .worktrees/<task>` and
   `git -C <main> branch -D wt/<task>`.

Each session lands its own branch. Branches edited by subagents you launched are yours to
inspect, verify, merge, and remove.

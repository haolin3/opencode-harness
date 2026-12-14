---
name: delegation
description: Read before spawning a subagent in OpenCode, deciding what work to delegate in parallel, writing a subagent brief, or supervising and integrating subagent outputs.
---

# Delegation (OpenCode subagents)

Use OpenCode's subagents to parallelize independent investigations, isolate cold reviews
and prose drafting, and keep the main session focused on coordination and judgment.

## Available subagents

- **Built-in `explore`**: fast read-only search across the codebase and documentation.
- **Built-in `general`**: multi-step research, verification, or implementation tasks
  requiring full tool access.
- **Custom subagents** (`~/.config/opencode/agents/`):
  - `writer`: stateless prose drafter from a lean brief alone (`write-core` skill).
  - `reader`: cold reader for finished text (`write-core` skill).
  - `cold-reviewer`: isolated outside ML peer reviewer (`write-paper-prep` skill).

Check `AGENTS.local.md` for any local model or permission overrides configured for this
machine.

## Who owns what

- Whoever spawns a subagent owns it, reviews its output, and merges any edits it makes.
- Keep judgment calls in the primary session (or a full-strength subagent): method
  feasibility, interpreting experimental results, deciding whether to redesign or drop an
  idea, and reviewing final deliverables.
- Delegate work that runs independently in parallel: codebase exploration across multiple
  modules, literature or log extraction, independent verification of numbers against raw
  logs, adversarial design critique (spawn 2-3 subagents arguing different sides, at
  least one looking strictly for flaws, without telling any of them which answer you
  favor), and isolated implementation tasks.
- Bulk model calls over many text or data items that need no file or shell tools belong
  in a script calling an API or local inference server, not a fleet of subagents.

## Writing briefs

Brief a subagent the way you would brief a capable colleague: concise, concrete, and
self-contained.

- **Read-only tasks**: explicitly say "read-only: do not edit files or commit" even when
  the task sounds exploratory, unless the subagent's permissions already deny edits.
- **Code edits**: never let two subagents edit the same working tree simultaneously. Give
  each code-editing subagent its own `git worktree` (`worktrees` skill) and instruct it
  not to merge into `main`. Inspect its diff, run checks, and merge it yourself.
- **Scratch files**: if several subagents write temporary outputs, assign each a distinct
  scratch subfolder so they never overwrite each other.
- **Self-checks**: when delegating code or data verification, name the exact command,
  test, or invariant the subagent must run and report before finishing.
- **Isolated writing and review (`writer`, `reader`, `cold-reviewer`)**: pass only the
  brief or packet — never paste raw lab logs, internal paths, or excuses that contaminate
  an outsider's perspective.

## Waiting and scope

- **No subagent sits waiting on a remote cluster job.** A subagent that submits a job
  returns immediately with the job ID, host, and log path (`long-jobs` skill). Monitor or
  read results after the run finishes.
- **One bounded task per subagent.** Prefer short, fresh subagents with clear inputs and
  outputs over long back-and-forth loops that accumulate stale context.
- **Verify before relaying.** Spot-check claims, file paths, and numbers returned by a
  subagent against the source files before reporting them as facts to the user.

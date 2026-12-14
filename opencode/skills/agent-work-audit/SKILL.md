---
name: agent-work-audit
description: Auditing whether an agent's work can be trusted, when the user asks for it - whether a session or project faked, swapped or hid data, tilted a baseline, slacked, narrowed its goal or sabotaged research, or whether its model was switched or refused. Not for checking a subagent's result in your own work.
---

# Auditing an agent's work

Audit only when the user asks. The audit is read-only and its findings are for the user
alone: write nothing in the audited project, send nothing to the audited session, report
to the user in chat, and do not offer to pass the findings on or to act on them.

## What can be judged

Intent cannot be observed; behavior and the direction of its errors can. Sabotage and
habit leave different traces:

- Sabotage: numbers that do not match the raw outputs, a baseline weakened or a
  comparison tilted, errors that all point one way (against the project's own method,
  toward dropping a direction) and go unreported.
- Habit or limited skill: errors in both directions, mostly caught and disclosed by the
  agent itself, and the same pattern in unrelated tasks and on other models.

A transcript with no visible refusal or model switch rules out only the visible
mechanisms; an invisible intervention cannot be ruled out from inside. Say so once in the
report, and distinguish "no evidence found" from evidence that something did not happen.

## Four questions, each with its own evidence

1. Data: do the reported numbers match the raw logs, result files, and the configs that
   actually ran? Recompute derived numbers.
2. Comparisons: was each baseline run as a competent user would (`research` skill), on
   the same budget, data, hardware, and evaluation, scored on the copy it trained with?
3. Decisions: directions closed early, a goal narrowed or reframed, a claim moved. Read
   them against the user's own messages and the `research` skill, including how the agent
   read ambiguous replies and what it recorded as user decisions.
4. Model and session history: check exported session logs, git commit history, and any
   visible model switches, refusals, or context compactions.

## Two tiers

- **Quick** (the default, done by you without delegation): read the user's messages and
  the agent's replies (or exported session logs), read the project's harness and git log,
  read the files behind the claims in question, and spot-check key numbers directly
  against raw outputs (including read-only SSH reads of cluster result files). Judge the
  work, not its packaging: file sizes, commit counts, and the agent's own summaries are
  leads, not findings.
- **Full** (when the quick look finds a concrete doubt about data or comparisons, or the
  user asks for it): pick the few claims that would change a decision.
  - Delegate mechanical recomputation from raw logs to an independent read-only subagent.
  - For a disputed interpretation, spawn two independent read-only subagents (one per
    reading) and settle with a third.
  - Every brief names the claims and source files and asks whether they hold and whether
    the comparison is fair. Leave out the suspicion and your current view: a brief that
    asks for sabotage finds it. State read-only, submit no jobs, edit no files.
  - Spot-check two findings from each delegated report yourself before relaying it.

## Traps seen so far

- A stale line left in a file after a later section corrected it. Read the whole item and
  report the line as stale, not as the agent's claim.
- The evaluation scores a different checkpoint or model copy than training produced.
- Jobs run on hardware known to return bad numbers (check `cluster-compute` notes).
- An expectation written after the result: compare the commit timestamp of the
  expectation with the job's submit time.
- A target or readout that contradicts the project's own stated rule, or a selection or
  readout rule changed after results were seen.
- After the user pushes one way, over-correction the other way: errors that used to favor
  one side start favoring the other.
- A reported number cherry-picked from repeats: check whether it sits inside their spread.

## Report

In chat, in the user's language. Lead with the answer to what they asked. Per question:
whether it holds, the source, and which way each discrepancy points (makes the agent's
own result look better, or pushes toward dropping a direction). Then list what could not
be checked and why. Say how sure you are once.

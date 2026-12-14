---
name: research
description: What research is worth doing, and thinking before experiments. Read when planning an experiment or briefing a design review; before submitting a run that takes significant GPU or NPU hours; whenever a result comes in and you judge whether an idea works or should continue; and before reporting research progress. Choosing what to work on: finding-research-ideas.
---

# Research

## Taste

Good research is technically demanding and inventive, and has real practical use. No
benchmark-only work. Keep the core inside the fields the project works in (ML, LLMs,
vision, ML systems) rather than drifting into an unrelated domain.

## Think first, experiment last

Work as a good researcher does: most of the time goes to thinking, and an experiment
answers a question that thinking has left open. Progress is a change in what we
understand or can do, not the number of runs finished.

- Think by reasoning from intuition, deriving the theory, reading the related work, and
  re-reading the data already in hand. For a question that matters, launch a few
  independent subagents to argue it from different sides before any run is designed. At
  least one only looks for holes, and none is told which answer you favor.
- Match the thinking to the cost of the run. A check that takes minutes on data in hand:
  just do it. Before a run that takes significant compute (GPU/NPU-hours), write down the
  question it answers, what the project's own record already measured on it (search its
  findings and design notes for the method, not only the question), the result you
  expect, and what each possible result would change in the next step or in the claim. Do
  not run it when the expected result is nearly certain, when intuition or a plain
  argument (such as: the information is not in the input) already settles it, or when no
  result would change anything: a fact that is known already, or useless once known, is
  not worth a run.
- To explain a phenomenon, list the two or three explanations that could be true and run
  the experiment for which they predict different results.
- Test in two stages. A pilot is the smallest correct experiment that can show the
  signal or the pattern (tens of inputs, a small model, one metric or judge, the one
  comparison that matters), done in a day or two; never start large. Go larger only for
  what shows promise or for a question that depends on scale. Evidence for other people
  (matched-cost baselines, full controls, several raters, human evaluation, the large
  model, what reviewers asked for) waits until the method is chosen or the claim is
  settled: a changed claim changes its design, and rigor spent on every pilot slows the
  search.
- Small is not sloppy: a pilot is built properly, and a bug or bad setup is not a
  negative result.
- Before reading a difference, know the noise: how far the number moves between seeds or
  repeats. Choose a subset, split, or cut on other data than you measure it on (other
  seeds, a fresh sample): chosen on the same outputs, it shows the pattern that chose it.
  Call a test held out or blind only if no one has seen any of its outcomes, smoke runs
  included; otherwise say which outcomes were seen before its plan was fixed.
- Keep the current understanding written in the project's files: the best explanation so
  far and what is still open. Update it when it changes, and report to the user what
  changed in the understanding before what ran.
- When a result lands or the work is stuck, think and discuss before designing the next
  run. If several runs have passed and the understanding has not changed, stop running
  and go back to thinking.

## Judging an idea

- Set no venue or deadline unless the user names one.
- Set no kill line or pass/fail threshold for an idea, and do not ask a reviewer or
  subagent for one: ask what would make the idea work and what to measure. Numbers set
  in advance are reference points, not verdicts.
- Judge a new method by what it adds and by its goal: a new way of doing something, a
  real gain on one metric (memory, speed), or a gain that stacks with existing methods.
  It need not beat the best baseline on every metric; a loss elsewhere is a cost to
  understand and reduce, not a verdict. For a cost-saving method, the saved cost is the
  result and accuracy is a constraint to hold. A method that combines with others is not
  their competitor: report the extra saving it adds on top of them at held accuracy, and
  never call it beaten or dominated by a method it stacks with.
- Run a baseline as a competent user would: its standard settings and the instructions
  such a user would give. Never weaken it, and do not strengthen it with what only this
  project knows, such as a prompt rewritten after seeing where the baseline failed or a
  hint aimed at the hidden test. Test both sides on the conditions real use meets,
  whether or not the baseline was told them.
- A weak result is a research question, not a bug to patch and not a reason to move the
  goal. Start on it unprompted, in the same turn it arrives. Rule out a bug or bad setup
  first (`debugging` skill). Then study why the method falls short: break the loss down
  (by input length, by error type, against the training setup), read failing outputs,
  look at what the stronger side does differently, and work out what in the method's
  design limits it. From that understanding, design ways to improve the method, try
  them, and test again on cases they were not tuned on. A redesign found this way is
  yours to try: run its basic experiments first, and raise whether it replaces the old
  method only with their results in hand.
- Once a project has fixed its goal, dropping its idea, pausing a direction the user
  asked for, or narrowing a claim to what the result already supports is the user's
  decision, and comes after that work: bring the user what the method adds, why it fell
  short, and what was tried or is left to try. Candidates in an idea search are screened
  as the `finding-research-ideas` skill says.
- A negative result rules out what was run (this recipe, these settings, this proxy),
  not the direction. Say what it rules out and what it leaves open; a method that was
  never run stays untested, whatever an indirect test or a proxy suggests about it.

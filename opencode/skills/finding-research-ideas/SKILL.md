---
name: finding-research-ideas
description: Finding a research idea - choosing the goal to work on, in an idea-search project, at the start of a project opened on a direction, or when a project's goal looks wrong. Read before mapping problems, choosing a workload to reproduce, screening or dropping candidates, and before opening a candidate as its own project.
---

# Finding research ideas

A search ends with a goal: a workload, a gap measured on it, and one line of attack that
has shown a first signal. Once a project fixes its goal, the work is research toward it
under the `research` skill, which also says what is worth doing and how to run the
experiments a search needs.

## From a workload to a goal

A goal names a workload and a number: a pipeline people actually run (model, data,
hardware, settings) and a cost, speed, memory, or accuracy figure that should be
reachable on it and is not now. A topic ("KV reuse") or a method ("use supertokens") is
only a starting point for finding one.

1. Choose a workload that matters now and that others run: a training or serving pipeline
   from a lab's technical report or open recipe, the standard setup of a main training or
   serving stack, or the strongest open system for a capability the field is pushing on.
   Recent reports, issues, and posts point to candidates; the last two to four weeks
   weigh most. Prefer one that is widely used or growing, publishes numbers you can check
   against, and fits the project's compute. A scaled-down version is fine if it keeps the
   part you will measure.
2. Reproduce it: match its published numbers within their noise. A reproduction that
   falls short is something to understand before going on: a setup bug, a missing detail,
   or a claim that does not hold.
3. Measure where it spends or fails. For cost, break time, memory, or bytes down by part
   (prefill, weight reads, KV reads, communication; rollout against training). For
   accuracy, read the failures and sort them by cause. Record the breakdown in the
   project's files. A problem someone reported is a lead until it shows up in your own
   measurement.
4. The goal is a large share of that breakdown, or a large failure class, that no current
   method removes. Write it down: workload, metric, measured value (with its file),
   target, and who would do what differently at the target. Search for papers that report
   this metric on this or a similar workload; if one already reaches the target, take the
   next share.
5. Check that the gap is current. An older setup chosen because it publishes many numbers
   is good for checking your environment, but newer models, engines, and policies often
   remove its gaps: measure the gap on the newest setup of its family that people run
   now before it becomes a goal, and search the last two months' papers and releases for
   a fix. Then ask whether it survives the next model or hardware generation: rerun on a
   larger or newer model when that is cheap, and argue it otherwise.
6. Try a few lines of attack on the goal, each by reading and thinking first, then a
   pilot. Where an attack fails, read recent work on that failure and check novelty on
   the full text of the closest papers.

Example: starting from a prefix-reuse method before profiling can miss where time goes.
If replaying a long-context serving trace puts prefill at 35% of serving time and decode
KV reads at 52%, a prefill-only reuse method has bounded upside; measuring the breakdown
first points the project at KV reads instead.

## Screening candidates

- Consider many workloads and goals in parallel. Parallel means many considered, not many
  runs started.
- Drop a candidate yourself when a fact about its goal settles it: the measured gap is
  small, a paper already reaches the target, or the gap closes on a newer model. Record
  the fact and its source in the project's files.
- A failed pilot rules out that recipe, not the goal. Try another attack, or record the
  candidate as undecided with the test that would decide it.
- A candidate is ready to become a project of its own when its goal is written down, the
  gap is measured on a reproduced workload, and one attack shows a first signal.

## When a project's goal looks wrong

Inside a project the goal stays fixed while methods change. A fact about the goal itself,
such as a breakdown showing the target saves little or a paper that already reaches it,
is a reason to reconsider the goal, not the method. Changing a project's goal is the user's
decision, like dropping its idea: bring the user the fact and a new goal found by the
steps above.

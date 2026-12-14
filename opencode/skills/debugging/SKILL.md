---
name: debugging
description: Finding the cause of a bug when the first look at the error does not show it - code that fails or throws, wrong numbers (a kernel off from its reference, a training run that diverges, a result too good or too bad to be true), or a slowdown. Read before reading code to guess at the cause.
---

# Debugging

Build a repro before forming any theory; a fix made without one lands on a guess.

## 1. Repro

One command (a test, a script on a saved input, a short run) that you have already run,
and that:

- shows the reported symptom itself, so it fails now and will pass once the bug is fixed
  ("runs without error" checks nothing);
- gives the same result every run. Seeds alone do not make accelerator code
  deterministic: enable `torch.use_deterministic_algorithms(True)` (with
  `CUBLAS_WORKSPACE_CONFIG=:4096:8` on CUDA, or the matching deterministic flags for
  your accelerator backend in `cluster-compute`), and pin autotune configs (such as
  Triton autotune), since autotune picking another config is a common source of kernel
  flakes;
- finishes in seconds or a few minutes, with no person in the loop. On a scheduled
  cluster, script the variants to try into one job rather than holding an accelerator
  while you think.

Ways to get one, roughly in this order:

- A failing test at the level where the bug shows.
- The script on a saved input, its output diffed against known-good output.
- A kernel against a plain reference on small random inputs with a fixed seed, forward
  and backward. Compute the reference in fp32 or fp64 and judge the kernel's error
  against the error of the same-dtype framework implementation, not a fixed tolerance;
  compare gradients with the reference's autograd.
- A training problem cut down to the fewest devices that still fail, a tiny config, and a
  few steps. If it shows only late in a run, rerun once with dumps (checkpoint, batch,
  per-rank output) just before the failing step; that rerun falls under the `research`
  skill's rule for runs that take significant compute.
- The same input through two versions, diffed: commits, configs, dtypes, library
  versions, nodes. Between a known-good and a bad commit, script the check and run
  `git bisect run`.
- For a flaky bug, raise the reproduction rate (loop it, add load, narrow the timing)
  until it shows in most runs.

Numbers that change with the node and not the code can be bad hardware or driver skew:
check known node issues and diagnostics in the `cluster-compute` skill.

When no fast repro is possible (a failure that needs scale or hours), form the
hypotheses of step 3 from the logs in hand (loss, grad norms, per-rank output) and design
the cheapest run that tells them apart. Stop and report only when you need access or
permission you do not have.

## 2. Confirm and minimize

Check that the repro shows the failure that was reported, not a different one nearby,
and record the exact symptom (message, numbers, timing) to check the fix against. Then
cut inputs, config, data, and steps one at a time, rerunning after each cut, until every
remaining piece is needed for the failure. The minimal repro narrows the suspects and
becomes the regression test.

## 3. Hypotheses

Write down three to five ranked causes before testing any; with one, you anchor on the
first plausible idea. Each states what it predicts: "if X is the cause, changing Y makes
the failure go away". Sharpen or drop a cause that predicts nothing you can test. Put the
list in your reply or notes, where the user can re-rank it, and go on without waiting.

## 4. Probes

Each probe tests one prediction. Write probe scripts or print at the boundaries that
separate the hypotheses; for a Triton kernel, `TRITON_INTERPRET=1` runs it on the CPU,
where prints and asserts work, and backend memory checkers (such as `compute-sanitizer`
on CUDA) find out-of-bounds access. Tag every debug print with one unique prefix
(`[DBG-a4f2]`) so removing them is one grep. For a slowdown, measure first, with warmup
and repeats (`triton.testing.do_bench`, `torch.profiler`, vendor profilers), and bisect
on the measurement.

## 5. Fix and regression test

Turn the minimal repro into a test where the project keeps its tests, watch it fail, fix,
watch it pass, then rerun the original repro. A project with no tests keeps the repro
script only if someone will rerun it. If the only test you could write sits too shallow
to catch this bug (one caller where the bug needs two, a unit test that misses the chain
that triggered it), write none and report that the design leaves the bug no place to be
tested.

Done when the original repro passes, the regression test is in or its absence is
explained, `grep` finds no debug tag, throwaway scripts are deleted, and the commit
message states the cause that turned out true.

A result that looks wrong is first checked here for a bug or bad setup (leakage, a wrong
split, an eval that differs from training). Explaining why a method behaves as it does
is the `research` skill: list the explanations and run the experiment where they predict
different results.

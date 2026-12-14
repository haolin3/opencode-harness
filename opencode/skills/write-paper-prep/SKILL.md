---
name: write-paper-prep
description: High-level storyline alignment, outside cold peer review, and targeted repair experiments for a research project whose core method and main results are largely complete, before paper drafting (storyline alignment, outside review, paper readiness). Supports interactive Q&A and unattended autonomous runs. Earlier experiment planning: research; prose drafting: write-core.
---

# Pre-paper review

Run this pass after core experiments (`research`) and before paper drafting when a project
is approaching completion. It has two jobs: give the user a jargon-free, high-level grasp
of how the project shapes into a paper, and surface real outside-reviewer objections early
enough to repair them before paper drafting.

## 1. Entry gate

Check project readiness before starting Step 0:

- The main method works and has core results on its main workload or benchmark, plus at
  least initial baseline comparisons.
- If the project is still in idea search, early pilots, unresolved debugging, or has no
  settled main result yet, stop here and tell the user what is missing (`research` or
  `finding-research-ideas`). Do not invent a storyline or run a cold review on
  half-baked pilots.

## 2. Mode selection

Both modes run the exact same Steps 0-4 and write the same review packet
(`reviews/<YYYY-MM-DD>-pre-paper.md`):

- **Interactive (default)**: pause after Step 0, Step 1, Step 2, and Step 4 for the
  user's questions and decisions. The user can hand off to autonomous mode at any step
  (for example, pick a storyline at Step 0 and ask you to finish the rest and start
  repairs).
- **Autonomous**: run when the user says they are stepping away or asks for an unattended
  full pass. Walk through Steps 0-4 without stopping using your recommended default
  storyline, launch only the safe Tier 1 repairs in Section 5, and leave the review
  packet ready for a 3-5 minute review when they return.

## 3. Steps 0-4

### Step 0: Candidate storylines

1. List the project's 3-5 strongest verified ingredients in plain language (zero
   internal run codes, checkpoint tags, or lab-log history).
2. Propose 2-3 realistic storylines depending on what leads the paper. For each, give:
   - a two-sentence pitch;
   - the paper flow (section arc);
   - natural venue fits (do not lock a venue or deadline unless the user named one);
   - current readiness and biggest risk.
3. End with a compact side-by-side comparison table and one clear **recommended default**
   with why.

*Interactive mode: pause here for the user to pick a storyline. Autonomous mode: proceed
with the recommended default.*

### Step 1: Plain-English story and takeaways

Under the chosen (or default) storyline, reduce the entire paper to 4-6 plain sentences
with zero internal jargon:

- **Problem**: what bottleneck or failure matters and why existing methods fall short.
- **Core idea** (and key mechanism/trick if any): how the method works intuitively.
- **Three takeaways** a reviewer should remember.

Keep repo bookkeeping, checkpoint provenance, and raw run variants out of this step.

*Interactive mode: pause here to check intuition and answer questions. Autonomous mode:
continue.*

### Step 2: Stripped-down core evidence (3-5 tables)

Show what the project actually proves in 3-5 compact headline tables (e.g., main
accuracy/cost trade-off, key diagnostic or ablation, stacking or generalization, real
system throughput), each followed by a one-sentence takeaway:

- Strip internal run codes and experiment logs; show only numbers that carry the story.
- Include paired uncertainty, seed spread, or sample counts wherever available.
- Mark scope boundaries directly on the table (in-flight queues, simulated vs.
  hardware-measured numbers, analytical projections).

*Interactive mode: pause here so the user can question anything suspicious or unclear.
Autonomous mode: continue.*

### Step 2.5: Pre-review self-audit (mandatory before Step 3)

Run this check yourself before sending anything to the cold reviewer (essential in
autonomous mode where the user is not inspecting Step 2 live):

1. Verify every number in Steps 1-2 directly against `results/` or project records.
2. Rewrite any difference within noise as "matches baseline" rather than a gain.
3. Align Step 1 claims with Step 2 numbers: remove overstated words ("lossless", "no
   accuracy drift", unattributed combined multipliers) where numbers show drops or
   stacked contributions.
4. Remove insider defensive pre-emptions ("we know X is weak so...") so the cold
   reviewer reacts naturally to the submission as presented.

### Step 3: Isolated outside cold review

Never write Step 3 yourself from repository knowledge. Spawn the isolated `cold-reviewer`
subagent (`~/.config/opencode/agents/cold-reviewer.md`).

Brief the cold reviewer with **only**:
- the audited Step 1 + Step 2 text (verbatim, no edits that leak internal excuses);
- the target venue only if the user explicitly named one (otherwise ask for a standard
  top-tier ML conference review).

Do not pass the repository name, directory path, internal codenames, or hints about
known weaknesses. Keep the cold reviewer's reply unfiltered in the review packet; do not
soften its assessment or drop objections you disagree with. If web search is unavailable
in this environment, keep the cold review focused on claims, evidence, baselines, and
ablations, and note that literature coverage was offline.

### Step 4: Triage and repair plan

Compare the cold review against the actual repository and sort every weakness into three
buckets:

- **Bucket A (Already in repo / framing fix)**: data already measured (just omitted from
  Step 2) or overclaiming to tighten in prose. Cite the exact result file.
- **Bucket B (Real gaps worth repairing)**, ranked by review-impact per compute-hour and
  engineering cost:
  - **Tier 1 (cheap, storyline-invariant, high ROI)**: missing matched-budget baselines,
    cheap isolating ablations, quick sanity/diagnostic checks, or standard production
    baselines whose results stay useful even if the user switches storylines.
  - **Tier 2 (heavier or storyline-specific upgrades)**: larger model scales, new model
    families, new benchmark domains, or larger system builds.
- **Bucket C (Skip / scope boundary)**: low-ROI work better disclosed explicitly in Setup
  or Limitations.

## 4. Review packet (`reviews/<YYYY-MM-DD>-pre-paper.md`)

Write one clean, high-level review packet to `reviews/<YYYY-MM-DD>-pre-paper.md` (using
the local date from the OS clock) and commit it to the project repo.

Structure it so the user can scan the whole packet in 3-5 minutes:

1. **Header**: date, mode (interactive or autonomous), readiness check, and active tracks
   left untouched.
2. **Step 0**: candidate storylines comparison table + chosen default and why.
3. **Step 1**: plain-English story and 3 takeaways.
4. **Step 2**: 3-5 stripped-down core evidence tables.
5. **Step 3**: unfiltered cold review (overall assessment, strengths, ranked weaknesses,
   and literature flagged).
6. **Step 4**: Bucket A/B/C triage, **Tier 1 runs already launched** (worktree, job IDs,
   expected runtime, what weakness each settles), and a **numbered decision list** with
   recommended defaults (confirm storyline, approve Tier 2 runs, approve harness cleanup
   or proceeding to drafting) so a bare `yes` accepts them all.

## 5. Autonomous repair guardrails

In autonomous mode, start **only Tier 1 repairs** that satisfy all four rules:

1. **Storyline-invariant**: the measurement remains valuable even if the user chooses a
   different candidate storyline on return.
2. **Bounded cost**: each run is roughly <= 8 device-hours, the Tier 1 batch finishes
   within about a day, and no unapproved external spend is incurred.
3. **No goal or architecture change**: fixes gaps under the existing method and fixed
   goal without redesigning the core method.
4. **Non-overlapping execution**: never cancel, overwrite, or touch another active
   session's queued jobs or worktrees.

Execution rules for auto-launched repairs:

- Put all code edits in a fresh `git worktree` (`worktrees` skill) and submit runs
  non-blocking with remote persistence (`long-jobs` skill).
- Hold **Tier 2 experiments**, **goal or claim-narrowing decisions** (`research` skill),
  and **destructive harness rewrites** (locking `DESIGN.md`/`AGENTS.md` to an unapproved
  storyline, archiving active tracks, deleting drafts) until the user reviews the packet.
- Record the open review in `STATE.md` (`- Waiting on user: review
  reviews/<YYYY-MM-DD>-pre-paper.md ...`) once the packet is committed and Tier 1 jobs
  are submitted.

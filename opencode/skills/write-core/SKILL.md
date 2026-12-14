---
name: write-core
description: Writing and checking a text a person reads as a finished piece: form fields and applications, pages and reports, review comments, statements, proposals, papers, technical memos, and posts. Read when such a text is the task, before drafting or briefing a subagent to draft, and before giving the user a text to read, approve, or submit. Slides and visual choices: slides-design.
---

# Writing documents

An agent that has read code or experiment logs writes worse: raw notes pull prose into
lab-log dumps and insider jargon. Keep the three roles separate:

- **User**: high-level direction (when open), voice (judged from a short sample when
  new), and real trade-offs (claims boundary, figure concept, page budget).
- **Coordinator (you)**: all grounding and bookkeeping silently in the background (code
  and result checks, internal outlines or fact tables, cuts, notation locks, lean
  briefs, lint, cold read, page check). Never dump internal grounding docs,
  per-paragraph specs, symbol tables, or source-file inventories on the user unless they
  ask to see them.
- **Stateless `writer` subagent**: drafts all non-routine prose from a lean brief alone,
  without reading project notes. Do not draft non-routine prose in the main context.

Match process weight to scope:
- **Short routine text** (2-3 sentence message, short form field, grammar/tone edit of
  the user's own wording): draft directly + `prose-lint.py`. Skip check-in and cold read.
- **Substantial piece** (report, paper section, technical memo, application, rebuttal,
  long or sensitive message): light chat check-in -> lean brief -> cold `writer` ->
  verify + `prose-lint.py` + `reader` -> at most one fix pass.

## 1. Pre-writing check-in

Before full drafting of any non-routine piece, pause with one short chat message (~15
lines or less, plus a sample when needed). Leave out internal paths, code symbols,
checkpoint names, and paragraph-by-paragraph outlines:

1. **Open calls only** (skip anything already fixed by the user's prompt, teammates, or
   `write-paper-prep`): 2-4 plain bullets for angle if open, plus any real trade-off
   (claims boundary, figure idea, target length, format) as numbered defaults so a bare
   `yes` starts drafting.
2. **Calibration sample** (only when voice/genre is new or taste-sensitive): have a
   **cold `writer` subagent** — never the main session — draft 1-2 short representative
   paragraphs (shaped for the actual layout, never crammed into one block), run
   `prose-lint.py` and a fast `reader` check for first-pass clarity, and paste it in chat
   so the user judges voice before full drafting.

Never draft the whole text first and pitch afterward. When scope is already fixed (e.g.,
a teammate-bounded report section), send only the calibration sample plus 1-3 quick
defaults.

## 2. Reader and register

- **Decision-maker** (manager, office, committee): what is asked and why in a few
  sentences, with the 1-2 decisive facts.
- **Form field**: answer only that field's question.
- **Peer review written as reviewer**: 2-3 main weaknesses in plain sentences tied to a
  claim, metric, or table; casual 3-4 sentence summary with few or no numbers; keep code
  checks and long lists in notes.
- **Register**: set by occasion (formal written prose for offices, stakeholders, or
  committees; plain colleague register for peers). Steer between lab-log cataloging and
  inflated rhetoric. Use everyday words or keep the English technical term.
- An agent that only formats or copies a text receives the final text, not notes.

## 3. The brief

The coordinator is an insider, so a careless brief leaks insider bias into a cold
`writer`. Write each brief from a **skimming outsider's** perspective — never paste raw
notes, logs, or paths to project notes:

- **Reader**: who reads it, what they will do with it, and **do not assume they memorized
  earlier sections**; state only the minimum context they hold.
- **Placement, purpose, and physical layout**: state explicitly (1) **where this text
  sits** and what neighbors it (e.g., Section 3 opening of an 8-page two-column paper
  beside Figure 1 after Intro/Background; reply in a thread; one box in a form), (2)
  **what job it does in that slot** (orient the reader and map subsections, get a quick
  approval, report one result), and (3) **how the physical layout governs structure**
  (narrow two-column print needs 3-5 sentence paragraphs and clear breaks or `\paragraph{}`
  lead-ins instead of long inline enumerations; Markdown docs use scannable subheadings;
  messages and forms stay compact with no `#` headings). Name register by occasion, not
  vague adjectives like "polished".
- **Reading order and paragraph slots**: group facts into **one clear job per short
  paragraph**. Put the concrete picture first (what happens normally -> what changes)
  before hardware specs, rules, or implementation details.
- **Plain-verb facts**: translate insider labels and stacked abstract nouns into plain
  action statements before passing them to `writer` (write "the model suggests and fixed
  rules decide", not "separation of proposal and enforcement"). Include exact numbers and
  any verbatim wording from the user.
- **Reference and rough scale**: approved calibration sample or named reference file, and
  **approximate visual scale** ("1-2 short paragraphs", "~0.5 page", "~1.5 columns").
  **Never give a tight word-count window** (`100-150 words`, `120-150 words`): strict
  word boxes trap reasoning writers in word-counting loops.

## 4. Drafting and internal gate

1. Spawn the `writer` subagent (`~/.config/opencode/agents/writer.md`) with the lean
   brief; run independent sections in parallel. If a writer stalls, loosen any tight
   length or fact constraint in the brief and re-dispatch.
2. **Verify facts and numbers** against source files, including any `[MISSING: ...]`. For
   code- or result-backed technical pieces, use an **independent verifier subagent**
   (read-only `general` or `explore`) rather than self-checking alone.
3. Save the draft to a file, run the prose linter:

   ```bash
   python "$HOME/.config/opencode/skills/write-core/scripts/prose-lint.py" <file>
   ```

   Then run the **Cold read** (`reader`, Section 6).
4. Do **at most one** internal fix pass before showing the user (micro fixes in place +
   re-lint; section rewrite via fresh `writer`; structural mismatch -> re-align with the
   user). Exported PDF/DOCX also gets the page check (`slides-design`) plus an
   extracted-text grep for stray markup (`\`, `_`, `{`).

## 5. Editing surface and revising

- Keep one local file (`.tex`, `.md`, or `.txt`) in the workspace as the single source of
  truth. Before handing a draft to the user for manual edits, save a baseline snapshot
  copy (or git commit) so you can diff their changes accurately.
- **Re-read and diff first** against the baseline snapshot before revising so the user's
  manual edits stay intact.
- **Tiered edits**: micro fix (1-2 sentences, word/number fix) -> edit in place +
  `prose-lint.py`; section rewrite -> fresh `writer` (brief, critique, one neighboring
  paragraph each side); whole-piece voice/direction pivot -> confirm a new cold-`writer`
  calibration sample first, then rewrite and re-run `reader`.
- **Ripple check**: update linked spots (Abstract, Intro, captions, notation, headers).
- **Manual edits**: report only objective errors (grammar, factual/cross-section
  contradictions) as a numbered `original -> fix (reason)` list; leave style choices alone.

## 6. Cold read

Spawn the `reader` subagent (`~/.config/opencode/agents/reader.md`) with the text, reader
persona, placement/purpose/layout, 3-5 reader questions, and paths of cited papers or
adjacent sections — none of your notes. Re-run after large rewrites.

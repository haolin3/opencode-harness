---
name: slides-speaker-notes
description: Writing or revising speaker notes (spoken scripts) for technical presentations, paper talks, and group talks. Use whenever slides need speaker notes or a script, or existing notes need a rewrite.
---

# Speaker notes for presentations

## Pacing

Unless the user specifies another pace or language, write English technical scripts for
an ESL technical speaker at about 90-100 words per minute, in clear words they can say
comfortably.

## Length

- Content slide: 75-100 words. Figure or table slide: up to ~110 (the axes need
  explaining). Section divider: 20-40. Cover: ~60. Outline: ~50-70. References: one or
  two sentences.
- Budget from the slot: spoken minutes x 95 words, minus about 15% for pauses, pointing,
  and slide changes. A 45-minute slot with ~5 minutes of questions gives about 3,000
  words for the main slides. Backup slides are extra.
- Report the word count per section and in total when you hand the notes over.

## What each slide's script contains

1. One opening sentence saying what this slide is about ("Now let's look at how to make
   this layer fast.").
2. Guide the eyes: what the axes are, which row of the table to read, what each symbol in
   a formula means. Say what a formula means; do not read it symbol by symbol.
3. The key idea in plain words, and why: what problem it solves, why it is designed this
   way.
4. The key number(s) with their setting, and what they mean ("..., which means...").
5. A one-sentence takeaway ("So the key point is...").
6. A full transition sentence to the next slide ("So that leads us to the next question:
   ..."), never a fragment.

At the end of a section: one sentence summing it up, then the handover. Name the next
speaker only when the group has fixed who presents what.

## Spoken style

- Complete, simple sentences of about 10-18 words. Active voice. Everyday words (use,
  show, keep, change, fast, slow). No long nested clauses, no idioms, no rare words.
- Natural connectors for opening, pointing, explaining, and contrast, about two or three
  per slide and never one in every sentence, as in the example below.
- Match the opening and closing to whether it is a solo or group talk and whether there
  is Q&A ("Thank you. Happy to take questions." when Q&A exists; "That's all for my
  presentation. Thank you for listening." otherwise).

Reference example (a results slide with two plots, ~110 words):

> Alright, so this slide shows the main results of the first paper. On the left, the
> x-axis is training compute, and the y-axis is perplexity, so lower is better. As you
> can see, at 8k context, both test-time layers are as good as, or even better than,
> Mamba with the same compute. Now, on the right, the x-axis is the position of a token in
> a 32k-long text. Basically, tokens later in the text should be easier to predict,
> because the model has already seen more context. And here's the interesting part: the
> Transformer and the new layer keep improving until the end, but Mamba stops improving
> after about 16k tokens. So this is exactly the problem that this design aims to solve.

## Facts

- The script only restates what is on the slide or in the cited source. Never add a claim
  or a number that is not there; numbers keep their setting (model size, dataset, context
  length).
- Keep the presenter's own analysis marked as such ("our reading", "our derivation").
- A rewrite of the notes changes only the notes unless the user asked for slide changes:
  check that every other slide field is unchanged before handing it over.

## Process

1. Before writing or rewriting a whole deck, show the user one or two sample slides in
   the intended style and length, and wait for their OK.
2. One writer handles the whole deck (one subagent or yourself), so the voice stays
   consistent across slides; parallel writers per section drift in style.
3. Hand over: word counts, two short before/after examples if it was a rewrite, and the
   file.

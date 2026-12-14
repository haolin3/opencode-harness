---
name: slides-design
description: Slide decks and visual choices - a deck's format and look, colors, layouts, page and UI design - and the visual page check before handing over an exported PDF, DOCX, or PPTX. Read before building or revising a deck, before any visual choice, and before giving the user a rendered file. What goes on the slides of a paper talk: slides-paper; speaker notes: slides-speaker-notes.
---

# Slides and visual design

## Looks

- Looks are the user's call (`AGENTS.md`). Your part is the checkable defects (overflow,
  overlap, misalignment, uneven spacing, contrast, rule violations): fix them without
  asking, then tell the user what you fixed and show renders.
- The occasion sets the look. For leadership, a stakeholder, or a formal review it is
  calm and restrained, matching formal engineering and research materials: real
  screenshots and plain diagrams, nothing added purely for decoration. The text follows
  the same occasion (`write-core`).
- When the user must choose something visual they cannot describe (colors, a layout, a
  deck style), make one page with 3-4 options drawn on their real data, as it will look
  where they use it, one plain line each; let them pick. That page is the whole choosing
  step: no further sample rounds or blind comparisons unless they ask.

## Decks

- A slide deck is a `.pptx` file unless the user names another format.
- Start from a look the user chose: their template, the project's layout library, or an
  options page as above. A style an agent proposed that the user did not answer is not
  chosen.
- Slide titles are short topic phrases in the deck's formal register ("Simulation
  Environment Evolution", "Training Framework Throughput"). Avoid full-sentence claim
  titles with rhetorical turns ("More Realistic, Yet Heavier"); put the result in the
  slide body or a takeaway line.
- A slide carries only what the audience should read; what serves only the speaker
  (minutes per part, cues, reminders) goes in the notes. When rebuilding someone else's
  deck, weigh each element of the original against this and the occasion instead of
  carrying it over.
- On Windows with PowerPoint installed, verify the finished `.pptx` opens in PowerPoint
  without repair prompts (LibreOffice and XML validators can pass files that PowerPoint
  flags for repair).

## Before handing over a file

- Render every page of the exported file (PDF, DOCX, or PPTX) to images and inspect each
  one for defects and occasion fit; grep extracted text for raw markup (`\`, `_`, `{`).
- Run the text through the `write-core` cold read (`reader` subagent) and `prose-lint.py`.

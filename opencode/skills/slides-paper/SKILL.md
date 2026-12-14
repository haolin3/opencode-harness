---
name: slides-paper
description: What goes on the slides when presenting research papers (reading groups, seminar talks, literature reviews). Use when planning, building, or revising such a deck. Visual format and page check: slides-design; spoken script: slides-speaker-notes.
---

# Slides for a paper presentation

## Content: decide from the audience

Put on a slide only what the audience needs to understand what the paper does, why, and
whether it works. Decide each formula from the audience's point of view; there is no
quota, and no formula at all is fine when words and a picture do the job.

- Use the paper's original figures where they exist (overview, method, results). Do not
  redraw a figure the paper already has.
- A formula stays only when it is the clearest way to show something central and the
  audience can follow it when spoken. Otherwise say it in words.
- No raw code anywhere in the deck, backup included. Pseudocode only as a short algorithm
  box when the algorithm is the paper's main contribution.
- Ask whether the talk has Q&A. Only then add backup slides (derivations, theorems with
  their conditions, kept correct).

## Figures

- Crop from the PDF at about 300 dpi (`pdftoppm -r 300` or PyMuPDF/fitz, then crop), or
  extract raster figures directly. Crop without the caption.
- Each figure slide carries a source line: authors, venue, figure number.
- Check the figure is readable at slide size; crop to the part that matters rather than
  shrinking a full-page figure.

## Default layout

- An outline slide after the cover.
- Section numbers (2.1, 2.2, ...) in the header of every content slide.
- The cover gives each paper's full title, authors, and venue.
- Light backgrounds with theme colors as accents; no large blocks of a strong color on
  the cover or section slides.
- Editable native slide elements, not slides made of full-page images. Format, choosing
  the look, and visual checks before delivery: `slides-design`.

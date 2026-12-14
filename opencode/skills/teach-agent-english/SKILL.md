---
name: teach-agent-english
description: Explaining English text written by an agent session (pasted text, a screenshot, or a referenced file/log) to the user, using the current project's context. Use whenever the user asks what an agent's English means, how to translate it, or to explain or teach it.
---

# Teach agent English

Teach the passage using the current project's context. If the user points to a file or
exported session log in the workspace, read it directly instead of asking them to paste
it.

## Before explaining

- Resolve every project-specific term, code, or ID (run IDs, method and baseline names,
  metric names, file names, commit hashes) from the repo: grep the docs, state files, and
  code. Never guess what a project term means; say where the meaning came from when it
  matters.
- Teaching is read-only: do not edit project files to explain something. If the user
  states a decision while being taught, record it the way the project records decisions,
  and say where.

## Output (plain wording, technical terms kept in English)

1. **Rare words**: a table of only the two or three genuinely rare words in the passage:

   | Word | Usual meaning | Meaning here |

   Give the base form of inflected words (`shrunk <- shrink`). Pick a word only if an
   ordinary reader of basic English might not know it (subtract, residue, addendum,
   scaffold); leave out common words (threat, objective, level, survive, at all,
   per-turn), even when the table stays short. If a word has several meanings, list them
   and say which one applies.

2. **Sentence by sentence**: quote each sentence as a blockquote, then:
   - bullets for project jargon and technical terms in it (what the thing is in this
     project, not a dictionary gloss);
   - a metaphor is named as a metaphor, with its literal meaning, then what it says;
   - the whole sentence in plain words.

3. **The passage as a whole**: its point in two or three sentences, linked to anything
   already discussed in this session.

4. Where the passage makes a claim the user may want to question (e.g., "beats the
   baseline" from a single seed), add one short note saying so, with the evidence.

## Scope

- Several passages in one session: keep the format; do not repeat words already taught.
- If the user asks for a glossary of the project's common terms, group them by area
  (methods and baselines, metrics, datasets, runs and infrastructure), one line each.

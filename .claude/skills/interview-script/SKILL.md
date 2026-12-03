---
name: interview-script
description: Turn written interview answers or STAR stories into a spoken script with natural filler, actor-style breath and pause marks, and bold emphasis, so it sounds like speech when read aloud. Use after interview-prep or star-stories when the user wants a script to rehearse, or asks for conversational filler, pauses or a delivery script. Never use on resume.md or a cover letter.
---

# Spoken script

## Scope

- Use on: `applications/<folder>/script.md` and spoken answers from `interview-prep.md` or `master/stories.md`.
- Never use on `resume.md` or `cover-letter.md`. Those are written text; use `humanize-prose` for the letter.
- This skill sets delivery only. It never changes facts.

## Rules

Follow `AGENTS.md`. These win over any style advice:

- Wording changes are delivery only. Never add, infer or change a fact, number, tool, date, title, employer or outcome. Compare claims before and after.
- Keep `${...}` placeholders and `TODO` markers exactly as written.
- Australian English spelling ("practise" as a verb, "learnt").
- Professional but conversational. Filler stays light: one or two per paragraph, never every sentence.
- Do not turn a personal pronoun change into a new claim. "We" for pair work is fine only if the source says pair or team.
- Spoken blocks only. Leave "Use for" notes, coaching notes and `TODO` lines as plain text.

## Style

### Filler (add sparingly)

- Openers: "So", "And", "Basically".
- Softeners: "actually", "really", "pretty", "completely".
- Signposts: "The problem was that", "In the end", "After that".
- Time anchors: "when COVID-19 hit", "by the end of year one".

Avoid: "um", "like", "you know", slang, fake casualness. Keep one-sentence openers like "So this was a five-person team project".

### Sentence shape

- Short enough to say in one breath (about 20 words).
- Prefer "I built X, so Y" over long relative clauses.
- Do not start a sentence with "I" when a context lead reads naturally ("In the end, I...").
- Numbers and names in a spoken-friendly form ("over 1,000 applicants", "four months").

### Delivery marks

Put one breath per line inside the blockquote. End each line with two spaces so the break shows in Markdown.

Set each `(pause)` on its own line with a blank quote line (`>`) above and below it. The gap breaks the text into visible chunks. The line before the blank keeps its two trailing spaces; the `(pause)` line needs none.

```markdown
> During that time, we prototyped an MVP,  
> so I actually became interested in **learning to code**.  
>
> (pause)
>
> After that, I decided to...
```

| Mark      | Meaning                                          | Use at                              |
| --------- | ------------------------------------------------ | ----------------------------------- |
| new line  | short breath                                     | commas, clause breaks               |
| `(pause)` | full stop and a beat, blank line above and below | idea changes, before a result       |
| `(beat)`  | short hold for emphasis                          | the punchline line, once per script |

### Emphasis (bold)

Bold the word or short phrase the speaker leans on, so the line lands when read aloud.

- Bold: the key action, the result, the number that proves it, the contrast word ("**only** 12", "too **late**", "**doesn't**").
- Two or three bold spans per paragraph, one to four words each. Never a whole line.
- Bold what the listener should remember, not every noun. If every line has bold, none stands out.
- Do not bold filler ("really", "actually") or connectors ("so", "and").
- Numbers: bold the figure with its unit ("**four months**", "**100+ members**").
- Never bold a claim to inflate it. Emphasis is delivery only; the wording and facts stay the same.

Add this legend once, under the title:

> Delivery marks: each line is one breath. `(pause)` = full stop and a beat before the next idea, set off by a blank line above and below. `(beat)` = short hold for emphasis. **Bold** = lean on that word or phrase.

## Workflow

1. Read the target file. Identify the spoken blocks (`>` blockquotes) and the notes to leave alone.
2. Add filler and fix grammar so each block reads as speech.
3. Split each block into breaths and add `(pause)` at idea changes, each with a blank quote line above and below. Use `(beat)` at most once per script.
4. Bold the words or phrases to lean on, per the emphasis rules.
5. Self-check:
   - Can I say each line in one breath?
   - Is filler light, not in every sentence?
   - Is bold limited to key words, two or three per paragraph?
   - Is any fact, number or claim added, dropped or changed? Fix it.
6. Show the user the changes before writing, unless they asked you to apply them.
7. Hand off to `verify-claims`. It stays the final step.

## Output

The revised script, then: filler added, pronoun or verb-tense changes that need a check, and any claim that still needs evidence.

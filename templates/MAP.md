# MAP — Root Index of {{VAULT_NAME}}

> This file is the hand-written index Claude reads at the start of every session.
> It replaces RAG: the LLM uses this map to decide which wiki notes to open.
> Keep entries to one line each. Update on every compile run.

**Last compiled**: {{TODAY}} (initial scaffold — wiki is empty or contains only example notes)

---

## How to use this file

- Browse by section to find what already exists.
- Each entry: `- [filename](path) — one-line hook`
- Entries are ordered by most-recently-updated within each section.

---

## 01 — Literature notes

*One note per source. Grouped by source type. Only `papers/` entries are citable in academic writing — the rest are context and commentary.*

### 📄 Papers (citable academic sources)

Peer-reviewed articles, preprints, and working papers. These have BibTeX entries in Zotero and can be cited formally via `\cite{citekey}`.

_(empty — add entries as `00_inbox/papers/` is compiled)_

### 🐦 Tweets (context, not citable)

X/Twitter threads. Ideas and frames to build thinking on, but not references for formal papers.

_(empty)_

### 📰 News / tech media (background, not citable)

Tech journalism, blog posts, and company writeups. Useful for quickly understanding a new tool or trend, but reporting filters and hype levels vary.

_(empty)_

### 💬 Social (empty)

LinkedIn posts, Reddit discussions, Hacker News threads, etc.

_(empty)_

## 02 — Topics

*Survey-style aggregations of literature on a research theme.*

_(empty)_

## 03 — Methods

*Econometric / ML methods.*

_(empty)_

## 04 — Variables

*Constructs and how they are measured.*

_(empty)_

## 05 — Mechanisms

*Causal / theoretical mechanisms.*

_(empty)_

## 06 — Writing templates

*Paper sections, slide decks, figure scripts.*

_(empty — this directory is reserved for Marp slide decks, paper section drafts, matplotlib figure scripts.)_

## 07 — Advisor feedback

*Comments + responses, dated.* — empty.

## 08 — Active projects

_(empty — create subdirectories under `08_projects/` with README.md for each active research project)_

## 09 — Weekly reviews & lint reports

Empty — first weekly lint not yet run.

---

## Inbox status

- [00_inbox/papers/](00_inbox/papers/) — research PDFs awaiting compile
- [00_inbox/articles/](00_inbox/articles/) — web articles (use Obsidian Web Clipper)
- [00_inbox/repos/](00_inbox/repos/) — GitHub repo notes / READMEs
- [00_inbox/datasets/](00_inbox/datasets/) — dataset descriptions and links
- [00_inbox/images/](00_inbox/images/) — figures referenced by wiki notes
- [00_inbox/clipper/](00_inbox/clipper/) — raw Web Clipper dumps
- [00_inbox/quick_notes/](00_inbox/quick_notes/) — fleeting thoughts to triage

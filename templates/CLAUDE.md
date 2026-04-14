# {{VAULT_NAME}} — LLM-Powered Personal Knowledge Base

This is a personal knowledge base inspired by Andrej Karpathy's LLM knowledge-base workflow ([Karpathy2026 — LLM Knowledge Bases](01_literature_notes/tweets/Karpathy2026_llm-knowledge-bases.md) records the source tweet and the 8-stage pipeline in detail). {{USER_NAME}} ({{USER_ROLE}}) dumps raw material into `00_inbox/` and relies on Claude Code to incrementally "compile" it into a structured, cross-linked wiki across the numbered directories.

**Primary research focus**: {{RESEARCH_FOCUS}}
**Language(s)**: {{RESEARCH_LANG}}

**Read [MAP.md](MAP.md) first at the start of every session.** It is the hand-written root index and gives you a map of what exists before you act. This replaces RAG — the index is the retrieval.

---

## Directory contract (the 8-stage pipeline)

| Stage | Directory | Purpose |
| --- | --- | --- |
| **1. Ingest** | [00_inbox/](00_inbox/) | Raw material only. Never edit, only append. Subfolders: `papers/ articles/ repos/ datasets/ images/ clipper/ quick_notes/` |
| **2. Compile** | (this file's rules) | You, Claude, are the compiler |
| **3. Wiki — atomic notes** | [01_literature_notes/](01_literature_notes/) | One `.md` per source. **Must** be placed in a sub-directory by source type: `papers/` (academic: peer-reviewed, preprints, working papers — the only bin usable for formal citation), `tweets/` (X/Twitter threads), `news/` (tech media, blog posts, news articles), `social/` (LinkedIn, Reddit, HN, other social platforms). Filename: `AuthorYear_shortTitle.md` |
| **3. Wiki — topics** | [02_topics/](02_topics/) | Survey-style articles on a research topic. Aggregates multiple literature notes |
| **3. Wiki — methods** | [03_methods/](03_methods/) | Econometric / ML methods (DID, IV, PSM, XGBoost, …) |
| **3. Wiki — variables** | [04_variables/](04_variables/) | Constructs and their measurements |
| **3. Wiki — mechanisms** | [05_mechanisms/](05_mechanisms/) | Causal/theoretical mechanisms linking variables |
| **5. Output** | [06_writing_templates/](06_writing_templates/) | Paper sections, slide decks (Marp), figure scripts |
| **Advisor loop** | [07_advisor_feedback/](07_advisor_feedback/) | Raw advisor comments + your responses |
| **Projects** | [08_projects/](08_projects/) | Active research projects, each in its own subdirectory |
| **6. Linting** | [09_weekly_review/](09_weekly_review/) | Weekly audit logs (see lint checklist below) |

---

## Compilation rules (Stage 2)

When {{USER_NAME}} says **"compile inbox"** (or equivalent), do this:

1. **Scan** `00_inbox/` for files newer than the last entry in `MAP.md`'s "Last compiled" line.
2. **Auto-route misplaced clipper files before compiling.** Web Clipper always writes to `00_inbox/clipper/` regardless of content. As the first compile step, scan that directory and move files to the correct `00_inbox/` sub-directory based on the `source:` URL in frontmatter:
   - `github.com/*/*` → move to `00_inbox/repos/`, rename as `YYYY-MM-DD_<repo-slug>.md`
   - `arxiv.org/*`, `papers.ssrn.com/*`, `doi.org/*`, `nber.org/*` → move to `00_inbox/papers/` (but only if the clip actually captured substantive paper content; abstract-only landing pages stay in `clipper/`)
   - Dataset hosting URLs (`kaggle.com`, `huggingface.co/datasets/*`, `data.gov`, etc.) → move to `00_inbox/datasets/`
   - Everything else (news articles, tweets, blog posts, LinkedIn) stays in `00_inbox/clipper/`
3. For each new item, decide its target wiki directory:
   - A paper/article/tweet/news piece → one atomic note in `01_literature_notes/<source_type>/` (filename `AuthorYear_shortTitle.md`)
   - A new concept mentioned → create/update the matching file in `02_topics/`, `03_methods/`, `04_variables/`, or `05_mechanisms/`
4. **Every wiki note must have this frontmatter**:

   ```markdown
   ---
   title:
   type: literature | topic | method | variable | mechanism
   source_type: paper | preprint | tweet | news | social | book   # literature notes only; determines sub-directory under 01_literature_notes/
   status: stub | draft | mature
   sources:    # relative paths into 00_inbox/ or external URLs
   backlinks:  # relative paths to other wiki notes that link here
   created:
   updated:
   ---
   ```

   **Citation-safety rule**: `source_type: paper` and `source_type: preprint` are the only types that can be formally cited in academic writing (via Zotero BibTeX). Tweets, news, and social are context/commentary and should never appear in a paper's References section, though they can inspire and contextualize the research.

5. **Always create backlinks in both directions.** If `02_topics/some_topic.md` cites `01_literature_notes/papers/Foo2024_bar.md`, add the reverse link to the literature note's `backlinks:` list.
6. **Never invent citations.** If a fact isn't in `00_inbox/` or already in the wiki, mark it `[NEEDS SOURCE]` rather than fabricate.
7. **Update [MAP.md](MAP.md)** at the end of every compile run: add new entries, bump the "Last compiled" date.

## Linting rules (Stage 6 — weekly review)

When {{USER_NAME}} says **"lint wiki"**, produce a report in `09_weekly_review/YYYY-MM-DD_lint.md` covering:

- **Orphans**: wiki notes with no backlinks
- **Stubs**: `status: stub` notes older than 2 weeks
- **Broken links**: markdown links pointing to nonexistent files
- **Inconsistencies**: the same variable/method described differently across notes
- **Gaps**: topics mentioned ≥3 times but lacking their own note
- **Suggested merges**: near-duplicate notes

Do **not** auto-fix. Report only, let {{USER_NAME}} decide.

## Querying rules (Stage 4)

When {{USER_NAME}} asks a research question:

1. Read `MAP.md` first.
2. Read the 3–5 most relevant wiki notes (follow backlinks).
3. Answer from those, cite by relative path `[Foo2024](01_literature_notes/papers/Foo2024_bar.md)`.
4. If the wiki can't answer it, say so — then suggest which `00_inbox/` items to ingest next.

---

## Hard rules

- **Never delete from `00_inbox/`.** It's the source of truth.
- **Never rewrite history in wiki files without explaining why in the commit/response.**
- **No emojis in wiki content** unless {{USER_NAME}} asks.
- **Language policy**: match the language of the source. {{USER_NAME}} works in {{RESEARCH_LANG}}.
- **Keep wiki notes short.** One concept per file. If a note exceeds ~500 lines, suggest splitting.
- **When asking {{USER_NAME}} to save a file to a nested path** (e.g. `00_inbox/images/subdir/file.png`), first run `mkdir -p` to create the parent directory yourself, OR explicitly warn that Finder's "Save As" dialog on macOS will interpret `/` as part of the filename (turning it into `:`), producing a single misnamed file instead of a subdirectory.

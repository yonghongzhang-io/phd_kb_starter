---
title: "LLM Knowledge Bases (Twitter thread)"
type: literature
source_type: tweet
status: mature
sources:
  - https://x.com/karpathy/status/2039805659525644595
  - https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f
authors:
  - Andrej Karpathy
year: 2026
date_posted: 2026-04-02
venue: X / Twitter thread
tags:
  - llm
  - knowledge_management
  - personal_knowledge_base
  - obsidian
  - workflow
  - meta
backlinks:
  - CLAUDE.md
  - MAP.md
  - 02_topics/llm_knowledge_base_workflow.md
created: 2026-04-13
updated: 2026-04-13
---

> **Example literature note.** This file ships with the starter template as a concrete demonstration of what a well-written literature note looks like in this system. You can delete it once you have your own notes, or keep it as a permanent design reference — it's the source-of-authority for the rules in [CLAUDE.md](../../CLAUDE.md), so keeping it links the rules to their origin.

## Core claim

Karpathy reports that a large fraction of his recent LLM token throughput has shifted from **manipulating code** to **manipulating knowledge** stored as markdown + images. The latest LLMs are good enough at this that a personal research knowledge base, incrementally "compiled" by an LLM, is now a viable alternative to ad-hoc notes or RAG-based retrieval systems.

## The workflow (8 stages)

### 1. Data ingest

Index source documents (articles, papers, repos, datasets, images) into a `raw/` directory. Use Obsidian Web Clipper to convert web pages to `.md`. A hotkey downloads related images so the LLM can reference them locally.

### 2. LLM compilation

An LLM reads `raw/` and incrementally compiles it into a wiki — a tree of `.md` files containing:

- summaries of all data in `raw/`
- backlinks
- category assignments (concepts)
- articles per concept, with cross-links

### 3. IDE: Obsidian as frontend

Obsidian is used purely as a **viewer / UI**, not as an editor. **"The LLM writes and maintains all of the data of the wiki, I rarely touch it directly."** Plugins like Marp let Obsidian render slides. Plain markdown fluency of the LLM makes this clean.

### 4. Q&A / querying

Once the wiki is big enough (~100 articles, ~400K words in Karpathy's case), you can ask the LLM agent complex questions against the wiki. **Key finding from Karpathy**: he expected to need fancy RAG, but the LLM does fine by **auto-maintaining index files and brief summaries** of all documents — it reads what it needs at this scale. This is the intellectual source of the `MAP.md` pattern.

### 5. Output formats

Instead of text answers, have the LLM **render outputs**: markdown files, Marp slides, matplotlib figures. View them in Obsidian. Karpathy often "files" outputs back into the wiki so explorations accumulate.

### 6. Linting

Run LLM "health checks" over the wiki to:

- find inconsistent data
- impute missing data (with web search)
- find interesting connections (candidate new articles)
- incrementally clean up data integrity

LLMs are described as "quite good at suggesting further questions to ask and look into."

### 7. Extra tools

Vibe-coded small tools: e.g. a naive search engine over the wiki. Used directly via web UI, but more often handed to an LLM via CLI as a sub-tool for larger queries.

### 8. Further explorations

As the repo grows: **synthetic data generation + finetuning**, so the LLM can "know" the data in its weights rather than needing it in every context window. This is flagged as future direction, not implemented.

## Karpathy's TL;DR (quote)

> Raw data from a given number of sources is collected, then compiled by an LLM into a .md wiki, then operated on by various CLIs by the LLM to do Q&A and to incrementally enhance the wiki, and all of it viewable in Obsidian. You rarely ever write or edit the wiki manually, it's the domain of the LLM. I think there is room here for an incredible new product instead of a hacky collection of scripts.

## Design lessons

1. **LLM writes, human reads.** Don't manually edit wiki files — edit the rules instead. When something is wrong, fix `CLAUDE.md` so the next compile does it right.
2. **Index over RAG.** A hand-curated `MAP.md` is more effective at small-to-medium scale than vector search. As long as the LLM can read the map, it can find what it needs.
3. **Compile is incremental.** Don't reprocess everything on every run — detect what's new since last compile, only touch that. (`CLAUDE.md` uses the "Last compiled" timestamp in `MAP.md` for this.)
4. **Outputs fold back in.** Anything the LLM produces in response to a query should be a candidate for filing into the wiki, not a throwaway.
5. **Start small, let it grow.** Karpathy mentions his is ~100 articles / ~400K words. That's the target scale where Q&A becomes powerful. Expect your first 5-10 notes to feel underwhelming — the compounding kicks in later.

## Open questions

- [ ] At what wiki size does `MAP.md` stop fitting in context? Karpathy implies ~100 articles is fine — at what point do we need hierarchical indexes?
- [ ] How to handle image ingestion cleanly? Hotkey-driven download of article images would match Karpathy's flow but isn't trivial to automate.
- [ ] What does a good "lint wiki" report look like in practice after months of accumulation?

## Related wiki notes

- [CLAUDE.md](../../CLAUDE.md) — the rules this tweet inspired
- [MAP.md](../../MAP.md) — the index this tweet inspired
- [02_topics/llm_knowledge_base_workflow](../../02_topics/llm_knowledge_base_workflow.md) — the topic-level aggregation

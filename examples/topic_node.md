---
title: LLM Knowledge Base Workflow
type: topic
status: stub
sources:
  - 01_literature_notes/tweets/Karpathy2026_llm-knowledge-bases.md
backlinks:
  - 01_literature_notes/tweets/Karpathy2026_llm-knowledge-bases.md
created: 2026-04-13
updated: 2026-04-13
---

> **Example topic node.** This ships with the starter template as a concrete demonstration of what a topic node looks like. Topic nodes aggregate multiple literature notes into a survey-style article. This one has only one source (the seed tweet) so it's structurally a `stub`. As more sources on LLM-powered knowledge management are ingested, it would grow into a `draft` and eventually `mature`.

## Scope

How LLMs can be used to build and maintain a personal research knowledge base — specifically, workflows where raw source materials are "compiled" by an LLM into a structured, cross-linked wiki that the researcher queries through natural-language questions rather than search or RAG.

## State of the art (as of 2026)

### Popular-audience foundational reference

[Karpathy2026_llm-knowledge-bases](../01_literature_notes/tweets/Karpathy2026_llm-knowledge-bases.md) — Andrej Karpathy's April 2026 X thread describing his personal workflow. The 8-stage pipeline (ingest → compile → IDE → Q&A → output → lint → extra tools → future) became the reference architecture that inspired this very system.

## Two hypotheses about what makes this work

### Hypothesis A — The compounding hypothesis

Small wikis are nearly worthless. Medium wikis (20–50 notes) are useful as personal references. Large wikis (100+ notes) become qualitatively different — the LLM starts surfacing connections you wouldn't have made on your own, and the wiki becomes a **thinking partner** rather than a **storage device**.

### Hypothesis B — The maintenance hypothesis

The hard part isn't building the wiki, it's the **maintenance loop**: staleness detection, delta tracking, health checks that actually change the structure. Without sustained maintenance the wiki becomes a graveyard of outdated markdown within a month. The Stage 6 linting layer in Karpathy's framework is load-bearing.

Both hypotheses can be true simultaneously, and are probably complements.

## Related wiki nodes

- [Karpathy2026_llm-knowledge-bases](../01_literature_notes/tweets/Karpathy2026_llm-knowledge-bases.md)

## Gaps to fill

- [ ] Academic treatments of LLM-powered knowledge management (if any exist yet — this is a young field)
- [ ] Comparative writeups of alternative tools (Feynman, Quill Oracle, AI Scientist)
- [ ] Evidence on the 50-note compounding threshold Karpathy mentions
- [ ] Post-mortems from users whose wikis became "graveyards of .md files"

## Sources

- [Karpathy2026_llm-knowledge-bases](../01_literature_notes/tweets/Karpathy2026_llm-knowledge-bases.md)

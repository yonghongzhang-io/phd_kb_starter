# 00_inbox — Stage 1: Data Ingest

Drop raw material here. **Never edit, only append.** Claude reads this directory when you say "compile inbox" and turns new items into wiki notes under `01_*` through `05_*`.

## Where to put what

| Subfolder | What goes in | How to capture |
| --- | --- | --- |
| `papers/` | Research PDFs + your raw highlights | Drag PDF in. Optional: a sibling `.md` with your highlights |
| `articles/` | Cleaned web articles as `.md` | Use [Obsidian Web Clipper](https://obsidian.md/clipper) |
| `clipper/` | Raw Web Clipper dumps before triage | Auto-saved by Clipper |
| `repos/` | GitHub repos worth remembering | A `.md` with URL + README excerpt + why-it-matters |
| `datasets/` | Datasets you might use | A `.md` with source, schema, access notes |
| `images/` | Figures referenced by wiki notes | Download via hotkey from articles |
| `quick_notes/` | Fleeting thoughts, voice memos | Plain `.md`, dated filename |

## Naming convention

`YYYY-MM-DD_short-slug.ext` — e.g. `2026-04-13_karpathy-llm-kb.md`

The date prefix lets Claude detect "new since last compile" by sorting.

## Auto-routing on compile

Web Clipper writes everything to `clipper/` regardless of content. During the compile step, Claude auto-routes misplaced files based on the `source:` URL in frontmatter:

- GitHub URLs → `repos/`
- arXiv / SSRN / DOI / NBER URLs → `papers/` (if substantive content was captured)
- Dataset hosting URLs → `datasets/`
- Everything else stays in `clipper/`

So you don't need to manually sort — just drop it in via Clipper and say "compile inbox".

## Hard rules

- **Never delete from this directory.** It's the source of truth for the wiki.
- **Don't edit raw clips.** If content is broken or corrupted, note it in the downstream wiki note, don't patch the raw file.

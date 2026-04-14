# UPGRADING.md — How to evolve the rules over time

Your `CLAUDE.md` is not frozen. As you use the wiki, you'll discover edge cases, develop preferences, and want to refine the compile/lint behavior. This doc explains how to evolve the rules without breaking existing notes.

## The mental model

Think of `CLAUDE.md` as a **compiler spec** and wiki notes as **compiler output**. When you change the spec:

1. **Old output is not automatically recompiled** — it still reflects the old rules
2. **New output uses the new rules**
3. Over time, old output drifts from new output, which is fine until it isn't

The lint pass (Stage 6) is how you detect and close that drift.

---

## Types of rule changes and how to handle each

### Type 1: Additive (new rule, no existing notes violate it)

**Example**: Adding a new frontmatter field like `source_type` to the schema.

**Approach**:
1. Add the rule to `CLAUDE.md`
2. Tell Claude "compile inbox" — new notes will have the field
3. For existing notes, either:
   - Let them drift (they won't have the field; fine if the field is optional)
   - Ask Claude "backfill the `source_type` field on all existing literature notes based on their `venue` field"
4. Run `lint wiki` — if you made the field mandatory, lint will flag notes missing it

**Risk**: low. Additive changes don't break anything.

---

### Type 2: Structural (files need to move or be reorganized)

**Example**: Splitting `01_literature_notes/` into sub-bins by `source_type`.

**Approach**:
1. Change `CLAUDE.md` to specify the new structure
2. Tell Claude to **migrate existing notes** explicitly: "move all literature notes into the new sub-bins based on their `source_type`, and update all backlinks accordingly"
3. Run `lint wiki` to verify no broken links remain
4. Commit to git before and after (see below)

**Risk**: medium. Lots of paths change, and broken backlinks are easy to miss. Always commit before structural changes.

---

### Type 3: Substantive (the meaning of a field or the semantics of a rule changes)

**Example**: Redefining `status: draft` to mean "I've verified the claims" instead of "I've made an initial pass."

**Approach**:
1. Write down the new definition in `CLAUDE.md` with an explicit **migration rule** explaining how to map the old meaning to the new
2. Decide on a policy for existing notes: downgrade all `draft` → `stub`, manually review, or leave alone
3. Ask Claude to execute the policy
4. Run `lint wiki` to check the outcome

**Risk**: high. You may lose information (e.g., the "old draft" state) if you're not careful. Commit to git first.

---

### Type 4: Breaking (old notes are genuinely wrong under the new rules)

**Example**: Changing the filename convention from `AuthorYear_shortTitle.md` to `yyyy-mm-dd_slug.md`.

**Approach**:
1. Stop. Think about whether the change is worth the rename cost.
2. If yes, add a `CLAUDE.md` rule that **both** documents the new convention **and** explicitly grants Claude permission to rename existing files
3. Commit to git
4. Ask Claude to do the rename, one file type at a time (literature notes first, then topics, etc.)
5. Run `lint wiki` after each batch
6. Update any hardcoded references in `MAP.md` manually (or let Claude do it as part of the rename)

**Risk**: very high. Filename changes cascade across every backlink in the wiki. Without git, you're flying blind.

---

## The self-improving loop for rules

Rules should come from experience, not from guessing. A good cadence:

1. **Use the wiki for a week with whatever rules you have**
2. **Notice something that annoys you** — Claude putting notes in the wrong bin, generating too many stubs, missing backlinks in a certain way
3. **Write down the annoyance** in `07_advisor_feedback/rules_feedback.md` (not in CLAUDE.md yet)
4. **After 3-5 annoyances accumulate**, sit down and add them to `CLAUDE.md` as a batch
5. **Test the new rules** on the next compile
6. **Iterate**

This batching matters: changing `CLAUDE.md` one rule at a time leads to churn. Batching gives you a chance to think about whether the new rules are coherent with each other.

---

## Version control strongly recommended

Once your wiki has more than ~10 notes, **initialize git** in the vault root:

```bash
cd /path/to/your/knowledge_base
git init
git add .
git commit -m "Initial wiki state"
```

Add a `.gitignore` to exclude Obsidian's working state:

```
.obsidian/workspace*
.obsidian/graph.json
.DS_Store
.trash/
```

Why git matters specifically for this workflow:

1. **`compile inbox` can touch dozens of files at once**. Git gives you an atomic "before" snapshot to revert to if a compile goes wrong.
2. **Rule changes are risky**. Committing before a rule change lets you test and revert without data loss.
3. **`git log` becomes your delta-tracking layer**. Karpathy's Stage 6 linting relies on detecting staleness; git history IS the staleness signal. "This note hasn't been touched in 3 months while its referenced sources changed" is a trivial git query.
4. **Wiki backups come for free**. Push to a private GitHub repo if you want off-machine backup.

---

## CLAUDE.md changes that are dangerous

These are the changes most likely to create quiet bugs. Flag them in the commit message:

- **Changing what counts as a "stub"** — old notes may silently drift
- **Changing the `frontmatter` schema** without also writing a migration query
- **Adding fields that the compile pass should auto-populate** but not also teaching Claude how to populate them
- **Renaming a directory** (always a cascade)
- **Changing the MAP.md format** without regenerating it

Safe rule of thumb: **every CLAUDE.md change should either be accompanied by a migration step, or explicitly marked as "new notes only, old notes drift intentionally"**.

---

## When you outgrow this starter

If you find yourself wanting things this system doesn't give you, consider:

- **A real agentic research tool like [Feynman](https://feynman.is/)** — if you want autonomous web search, paper replication, and automated peer review as first-class features
- **A team-oriented knowledge base** — this design is single-user; team workflows need stronger data contracts and concurrent-edit tolerance
- **A fine-tuned model on your own data** (Karpathy's Stage 8) — nobody I know has done this successfully yet, but it's the natural end point of a mature wiki

But most of the time the answer is: **keep the rules simple, use the wiki more, and let it compound**. The value isn't in the rules — it's in the content.

# Obsidian setup

Obsidian is used as the **viewer and frontend** for this knowledge base. You do not edit wiki files directly in Obsidian; Claude Code writes them. Obsidian is where you *read* and *navigate*.

## 1. Open the vault

1. Download and install [Obsidian](https://obsidian.md/) (free for personal use)
2. Open Obsidian
3. Bottom-left corner → click the vault icon (looks like a safe/chest)
4. **Open folder as vault**
5. Navigate to your target directory from the installer (e.g., `~/knowledge_base`)
6. **Click the folder itself, not into it** — macOS Finder sometimes makes this subtle
7. If prompted, trust the author

You should see the directory tree (`00_inbox/`, `01_literature_notes/`, `CLAUDE.md`, `MAP.md`, etc.) in the left sidebar.

## 2. Set the attachments folder

Prevents pasted/dragged images from polluting wiki directories.

1. Settings (`⌘,` on Mac, `Ctrl+,` on Linux) → **Files and links**
2. **Default location for new attachments** → `In the folder specified below`
3. Path: `00_inbox/images/attachments`

Now when you paste a screenshot (`⌘V`) or drag an image into any note, it goes to `00_inbox/images/attachments/` rather than littering the current directory.

## 3. Configure Graph view

Graph view (`⌘G`) shows your wiki as a force-directed graph. Without filters, it will show raw inbox clips, Obsidian-generated files, and frontmatter "phantom" links, which is ugly and unhelpful.

1. Open Graph view (`⌘G`)
2. Top-right **gear icon** → **Filters** section
3. **Search** box: paste this exactly:

   ```
   -path:"00_inbox" -"Untitled"
   ```

4. Check **"Existing files only"** (hides phantom wikilinks to nonexistent pages)
5. Under **Groups**, optionally set different colors for `01_literature_notes/papers`, `01_literature_notes/tweets`, etc., so source types are visually distinct
6. Under **Display**, consider enabling "Show full path on hover" so two files both named `README.md` can be distinguished

## 4. Recommended plugins

Install via Settings → **Community plugins** → Browse:

- **Marp for Obsidian** — renders `.md` files with Marp frontmatter as slide decks. Used by Stage 5 output workflow.
- **Dataview** (optional) — query wiki frontmatter via SQL-like syntax, useful for "show me all papers with status: draft"
- **Templater** (optional) — if you want faster templating for hand-written notes

## 5. Things NOT to install

Avoid plugins that modify markdown files on their own schedule, particularly:

- **Anything that auto-formats or "cleans" files** — it will fight with Claude Code's writes
- **Sync plugins** (Obsidian Sync is fine; third-party git-sync plugins can conflict with manual git workflows)
- **Daily note automation** — your daily notes go in `00_inbox/quick_notes/`, not the Obsidian default

## 6. Working vs. non-working visible state

Once configured, you should see:

- Left sidebar: clean directory tree, no `.obsidian/` cruft
- Graph view: connected cluster with `MAP` at the center and your concept nodes around it; no raw inbox files, no phantom nodes
- Opening `CLAUDE.md` or `MAP.md`: clickable markdown links to other wiki notes work and resolve correctly

If any of these are off, the most common fix is `⌘P` → "Reload app without saving" to force Obsidian to reindex.

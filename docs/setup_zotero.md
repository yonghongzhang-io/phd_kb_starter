# Zotero setup

Zotero remains the **source of truth for academic citations**. This knowledge base does not replace it — the wiki stores your *thinking* about papers, while Zotero stores the *citation metadata* (BibTeX, DOI, authors) used in LaTeX / Word.

There are two integration paths. Start with Path A (simple); upgrade to Path B if you want automation.

---

## Path A — Simple: export + drag

Works immediately, no plugins required beyond core Zotero.

### Workflow

1. **In Zotero**, select the papers you want the wiki to know about
2. Right-click → **Export Items...**
3. **Format**: `BibTeX` (or `Better BibTeX` if you have it installed)
4. **Destination**: `<your vault>/00_inbox/papers/Exported Items.bib` (overwrite the existing one if present)
5. **Drag PDFs** from Zotero into `<your vault>/00_inbox/papers/` (Zotero keeps the originals; this just copies)
6. **In Claude Code**: say `compile inbox`

During compile, Claude will:

- Read the PDF(s) via pymupdf
- Read the `.bib` file for author / year / DOI / citekey metadata
- Create a literature note under `01_literature_notes/papers/` with the extracted fields populated

### Maintenance

Re-export the `.bib` file whenever you add new papers to Zotero that the wiki should know about. Overwriting is safe because the `.bib` file is just a metadata dump — Claude reads the current version on each compile.

### Pros

- Zero plugin installation
- Works with any Zotero version
- You keep full manual control over which papers enter the wiki

### Cons

- Doesn't sync your PDF highlights or annotations — if you've been highlighting in Zotero, those don't come through
- You have to re-export the `.bib` manually

---

## Path B — Automated: Zotero Integration plugin for Obsidian

Uses the [Zotero Integration](https://github.com/mgmeyers/obsidian-zotero-integration) community plugin (by mgmeyers) to import Zotero items with full metadata + annotations directly into Obsidian as markdown notes.

### Requirements

- **Zotero 7+** (older versions don't expose the needed API)
- **Better BibTeX for Zotero** ([retorquere/zotero-better-bibtex](https://github.com/retorquere/zotero-better-bibtex)) — provides stable citekeys
- **Zotero Integration plugin** (in Obsidian Community Plugins)
- **pdfannots2json** — standalone binary that extracts PDF annotations for the plugin. Download from [mgmeyers/pdfannots2json releases](https://github.com/mgmeyers/pdfannots2json/releases)

### Known issues (as of early 2026)

- **CAYW pick failed**: the plugin sometimes fails to communicate with Better BibTeX's Cite-As-You-Write picker. The fix is usually a Better BibTeX version bump; check the plugin's issue tracker if you hit this.
- If Path B doesn't work on your setup, **fall back to Path A**. Don't spend more than 30 minutes on it — the automation isn't worth a full day of debugging when Path A is functional.

### Installation steps

1. **Install Better BibTeX** in Zotero:
   - Tools → Plugins → Install Plugin From File → select the downloaded `.xpi`
   - Restart Zotero
   - Preferences → Better BibTeX → Citation Keys → Format: `auth.lower + year + shorttitle(1,0)`
   - Click "Refresh" to regenerate all keys

2. **Install Zotero Integration** in Obsidian:
   - Settings → Community plugins → Browse → search "Zotero Integration"
   - Install and enable

3. **Install pdfannots2json**:
   ```bash
   # macOS Apple Silicon example:
   cd ~/Downloads
   tar -xzf pdfannots2json.Mac.M1.tar.gz
   mkdir -p ~/bin
   mv pdfannots2json ~/bin/
   chmod +x ~/bin/pdfannots2json
   xattr -d com.apple.quarantine ~/bin/pdfannots2json 2>/dev/null || true
   ```

4. **Configure Zotero Integration plugin**:
   - Obsidian Settings → Zotero Integration
   - Path to PDF Utility: `/Users/YOURNAME/bin/pdfannots2json` (absolute path)
   - Add an import format with:
     - Name: `phd_kb Literature Note`
     - Output Path: `01_literature_notes/papers/{{citekey}}.md`
     - Image Output Path: `00_inbox/images/{{citekey}}/`
     - Image Base Name: `{{citekey}}-annot`
     - Image Format: `jpg`
     - Image Quality: `90`
     - Template File: pick the template from `.tool_templates/zotero_literature_import.md` (ships with the starter)

5. **Import a paper**:
   - `⌘P` → "Zotero Integration: Import - phd_kb Literature Note"
   - A search panel pops up in Zotero — select the paper, submit
   - The plugin creates a note in `01_literature_notes/papers/`

### Why the template lives in `.tool_templates/`

The Zotero Integration template contains raw Nunjucks syntax like `![[{{annotation.imageRelativePath}}]]` that would otherwise create phantom wikilinks in Obsidian's graph view. Putting it in a dot-prefixed folder hides it from Obsidian's indexer.

If your plugin can't see the template in the dot-folder (some versions of Zotero Integration only scan visible folders), move it to `06_writing_templates/` and add `-path:"06_writing_templates"` to your Graph view filter as compensation.

---

## My recommendation

Start with Path A. Use it for at least 2 weeks. If you find yourself:

- Clipping many papers per week (>5)
- Actively using Zotero highlights and wanting them in Obsidian
- Comfortable debugging plugin issues

then graduate to Path B. Otherwise Path A's manual workflow is perfectly fine and avoids the CAYW plugin friction.

# Obsidian Web Clipper setup

The Obsidian Web Clipper browser extension is how web content (tweets, articles, blog posts, GitHub README pages) lands in your inbox. Without it, you'd be manually copy-pasting.

## 1. Install the extension

1. Chrome / Edge: [Obsidian Web Clipper in the Chrome Web Store](https://chromewebstore.google.com/detail/obsidian-web-clipper)
2. Firefox: [Obsidian Web Clipper on AMO](https://addons.mozilla.org/firefox/addon/web-clipper-obsidian/)
3. Once installed, pin it to the toolbar (`⋮` in the browser → Extensions → pin)

## 2. Register your vault

1. Right-click the Clipper icon → **Options**
2. In **General settings** → **Vaults**
3. Type the exact name of your vault folder (e.g., `knowledge_base`) into the input box and **press Enter**
4. You should see a tag appear below the box confirming the vault was added

**Gotcha**: the vault name is the **folder name**, not the full path. If your vault is at `~/Desktop/knowledge_base`, type `knowledge_base`, not `~/Desktop/knowledge_base`.

## 3. Create the compile-friendly template

In the same Options page, go to **Templates** → **Add Template**.

### Name
`phd_kb` (or whatever you prefer — just pick one)

### Template triggers
Leave blank for now. You can add URL rules later to auto-select this template on specific sites.

### Output Path
```
00_inbox/clipper/{{date|date:"YYYY-MM-DD"}}_{{title|safe_name|replace:" ":"-"|replace:"@":""|lower}}.md
```

This produces filenames like `2026-04-14_karpathy-llm-knowledge-bases.md` that the compile step can detect as "new since last run" and auto-route based on URL.

### Image Output Path
```
00_inbox/images/{{citekey}}/
```

Or, if you don't care about per-source image folders:
```
00_inbox/images/attachments/
```

### Image Base Name
```
{{citekey}}-annot
```

Or just `image` for simpler names.

### Vault
Select the vault you added in step 2 from the dropdown.

### Properties (frontmatter)
Leave the defaults (`title`, `source`, `author`, `published`, `created`, `description`, `tags`) and add:

| Property name | Value |
| --- | --- |
| `type` | `article` |
| `status` | `raw` |

Change the `tags` property value from `clippings` to `inbox/article` if you want to use Obsidian tags for filtering.

### Set as default template
After saving, in the Templates page, find the "Set as default" button for the `phd_kb` template. This ensures the `⌥⇧O` Quick Clip hotkey uses your template instead of Obsidian's generic fallback.

## 4. Hotkeys (already wired in Clipper defaults)

- **`⌘⇧O`** — Open Clipper panel (shows preview, lets you manually select template)
- **`⌥⇧O`** — Quick clip (instant, uses default template)
- **`⌥⇧H`** — Toggle highlighter (clip only your highlighted sections)
- **`⌥⇧R`** — Toggle reader mode (strips UI noise from complex pages like X/Twitter)

**Recommended workflow**:

- **Clean pages (arxiv, Medium, GitHub README)**: `⌥⇧O` — one tap, done
- **Messy pages (X/Twitter, LinkedIn, WeChat)**: `⌥⇧R` first to enter reader mode, *then* `⌥⇧O`
- **Long pages where you only care about a section**: `⌥⇧H` to highlight just that section, *then* `⌥⇧O`

## 5. Test

1. Open any simple page — arxiv.org or a blog post
2. Press `⌥⇧O`
3. The extension should say "Clipped" briefly
4. In Obsidian, look in `00_inbox/clipper/` — you should see a new `.md` file

If the file appears at the vault root instead of in `00_inbox/clipper/`, the Output Path in your template is wrong — it probably didn't save the `00_inbox/clipper/` prefix.

## 6. Template triggers (advanced, optional)

Once the basic setup works, you can add URL rules to `phd_kb` template triggers so specific sites auto-match. Put these in the "Template triggers" box, one per line:

```
https://x.com/
https://twitter.com/
https://arxiv.org/
https://papers.ssrn.com/
https://*.substack.com/
https://*.medium.com/
https://github.com/
```

With triggers set, Clipper will auto-use the `phd_kb` template on these sites even if you change your default.

## 7. Known limitations

- **X/Twitter**: the Clipper often picks up UI noise (follow buttons, profile pictures, retweet counts). Use reader mode (`⌥⇧R`) before clipping to strip this.
- **WeChat articles**: images are lazy-loaded, so often only the first image comes through as a real URL — the rest are SVG placeholders. Scroll through the entire article before clipping if you want all images.
- **LinkedIn**: the Clipper often captures the post body but not the image attachments. Save images manually if you need them.

## 8. The auto-route rule in CLAUDE.md

Remember: Clipper always writes to `00_inbox/clipper/` regardless of what you clipped. The compile step in `CLAUDE.md` auto-moves files to the correct sub-folder based on the `source:` URL:

- GitHub URLs → `00_inbox/repos/`
- arXiv / SSRN / DOI / NBER URLs → `00_inbox/papers/`
- Datasets → `00_inbox/datasets/`
- Everything else stays in `clipper/`

So you don't need to pre-sort manually. Just clip and say `compile inbox`.

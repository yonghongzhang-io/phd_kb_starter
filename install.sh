#!/usr/bin/env bash
# install.sh — Bootstrap an LLM-Powered Personal Knowledge Base
#
# Creates the directory tree, installs templated CLAUDE.md and MAP.md with
# user-specified substitutions, and optionally copies example wiki notes
# so the new vault isn't completely empty on first run.
#
# Usage:
#   ./install.sh                          # interactive, installs to ~/knowledge_base
#   ./install.sh /path/to/vault            # non-interactive target
#   ./install.sh /path/to/vault --no-examples  # skip example notes
#
# Exit codes:
#   0 = success
#   1 = missing dependency
#   2 = target exists and is non-empty and user declined to proceed
#   3 = missing template or example file (broken installer)

set -euo pipefail

# ---------------------------------------------------------------------------
# Locate ourselves (so we can find templates/ and examples/ relative to script)
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/templates"
EXAMPLE_DIR="$SCRIPT_DIR/examples"

if [[ ! -d "$TEMPLATE_DIR" ]]; then
  echo "ERROR: templates/ directory not found next to install.sh." >&2
  echo "       Expected at: $TEMPLATE_DIR" >&2
  exit 3
fi

# ---------------------------------------------------------------------------
# Parse arguments
# ---------------------------------------------------------------------------
TARGET=""
COPY_EXAMPLES="yes"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-examples) COPY_EXAMPLES="no"; shift ;;
    --help|-h)
      sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    -*)
      echo "Unknown flag: $1" >&2
      exit 1
      ;;
    *)
      TARGET="$1"; shift
      ;;
  esac
done

# ---------------------------------------------------------------------------
# Dependency check (warning only — none are strictly required for install)
# ---------------------------------------------------------------------------
echo "== Dependency check =="
for cmd in bash sed awk find mkdir; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "  ✗ $cmd not found (required)" >&2
    exit 1
  fi
done
echo "  ✓ core shell tools present"

check_optional() {
  local cmd="$1"
  local purpose="$2"
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "  ✓ $cmd present ($purpose)"
  else
    echo "  ⚠ $cmd not found — $purpose will not work until installed"
  fi
}

check_optional uv "needed for pymupdf PDF extraction during compile"
check_optional pdfannots2json "optional, needed for Zotero PDF highlight sync"
check_optional git "recommended for versioning wiki changes"
echo

# ---------------------------------------------------------------------------
# Prompt for target + substitution variables
# ---------------------------------------------------------------------------
if [[ -z "$TARGET" ]]; then
  read -rp "Target directory for new knowledge base [~/knowledge_base]: " TARGET
  TARGET="${TARGET:-$HOME/knowledge_base}"
fi

# Expand ~ manually since read doesn't do it
TARGET="${TARGET/#\~/$HOME}"

if [[ -e "$TARGET" ]] && [[ -n "$(ls -A "$TARGET" 2>/dev/null || true)" ]]; then
  echo "⚠  $TARGET exists and is NOT empty."
  read -rp "   Proceed anyway? Files will be created alongside existing content (y/N): " confirm
  if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    echo "Aborted by user."
    exit 2
  fi
fi

read -rp "Vault name [knowledge_base]: " VAULT_NAME
VAULT_NAME="${VAULT_NAME:-knowledge_base}"

read -rp "Your name (for memory/context) [the user]: " USER_NAME
USER_NAME="${USER_NAME:-the user}"

read -rp "Your role [researcher]: " USER_ROLE
USER_ROLE="${USER_ROLE:-researcher}"

read -rp "Research languages (e.g. 'English', 'English and Chinese') [English]: " RESEARCH_LANG
RESEARCH_LANG="${RESEARCH_LANG:-English}"

read -rp "Primary research focus in one short phrase (optional): " RESEARCH_FOCUS

TODAY="$(date +%Y-%m-%d)"

echo
echo "== Plan =="
echo "  Target:          $TARGET"
echo "  Vault name:      $VAULT_NAME"
echo "  User:            $USER_NAME ($USER_ROLE)"
echo "  Language:        $RESEARCH_LANG"
echo "  Focus:           ${RESEARCH_FOCUS:-<none>}"
echo "  Copy examples:   $COPY_EXAMPLES"
echo "  Install date:    $TODAY"
echo
read -rp "Looks right? (Y/n): " go
if [[ "$go" == "n" || "$go" == "N" ]]; then
  echo "Aborted by user."
  exit 0
fi

# ---------------------------------------------------------------------------
# Create directory tree
# ---------------------------------------------------------------------------
echo
echo "== Creating directory tree =="
mkdir -p "$TARGET"
mkdir -p "$TARGET/00_inbox"/{papers,articles,repos,datasets,images,clipper,quick_notes}
mkdir -p "$TARGET/01_literature_notes"/{papers,tweets,news,social}
mkdir -p "$TARGET/02_topics"
mkdir -p "$TARGET/03_methods"
mkdir -p "$TARGET/04_variables"
mkdir -p "$TARGET/05_mechanisms"
mkdir -p "$TARGET/06_writing_templates"
mkdir -p "$TARGET/07_advisor_feedback"
mkdir -p "$TARGET/08_projects"
mkdir -p "$TARGET/09_weekly_review"
mkdir -p "$TARGET/.tool_templates"
echo "  ✓ directory tree created"

# ---------------------------------------------------------------------------
# Template substitution helper
# ---------------------------------------------------------------------------
# Apply {{PLACEHOLDER}} substitutions. Uses sed with | as delimiter to avoid
# collisions with filesystem paths (which contain /).
substitute_template() {
  local src="$1"
  local dest="$2"

  if [[ ! -f "$src" ]]; then
    echo "ERROR: template file missing: $src" >&2
    exit 3
  fi

  # We escape & and | in replacement values because sed treats them as special
  local vault_name_esc user_name_esc user_role_esc research_lang_esc research_focus_esc today_esc
  vault_name_esc=$(printf '%s' "$VAULT_NAME" | sed 's/[&|]/\\&/g')
  user_name_esc=$(printf '%s' "$USER_NAME" | sed 's/[&|]/\\&/g')
  user_role_esc=$(printf '%s' "$USER_ROLE" | sed 's/[&|]/\\&/g')
  research_lang_esc=$(printf '%s' "$RESEARCH_LANG" | sed 's/[&|]/\\&/g')
  research_focus_esc=$(printf '%s' "${RESEARCH_FOCUS:-not specified}" | sed 's/[&|]/\\&/g')
  today_esc="$TODAY"

  sed \
    -e "s|{{VAULT_NAME}}|$vault_name_esc|g" \
    -e "s|{{USER_NAME}}|$user_name_esc|g" \
    -e "s|{{USER_ROLE}}|$user_role_esc|g" \
    -e "s|{{RESEARCH_LANG}}|$research_lang_esc|g" \
    -e "s|{{RESEARCH_FOCUS}}|$research_focus_esc|g" \
    -e "s|{{TODAY}}|$today_esc|g" \
    "$src" > "$dest"
}

# ---------------------------------------------------------------------------
# Install core templates
# ---------------------------------------------------------------------------
echo
echo "== Installing core templates =="

substitute_template "$TEMPLATE_DIR/CLAUDE.md" "$TARGET/CLAUDE.md"
echo "  ✓ CLAUDE.md"

substitute_template "$TEMPLATE_DIR/MAP.md" "$TARGET/MAP.md"
echo "  ✓ MAP.md"

substitute_template "$TEMPLATE_DIR/inbox_README.md" "$TARGET/00_inbox/README.md"
echo "  ✓ 00_inbox/README.md"

# Optional examples
if [[ "$COPY_EXAMPLES" == "yes" ]]; then
  echo
  echo "== Installing example notes =="
  if [[ -f "$EXAMPLE_DIR/literature_note.md" ]]; then
    cp "$EXAMPLE_DIR/literature_note.md" \
       "$TARGET/01_literature_notes/tweets/Karpathy2026_llm-knowledge-bases.md"
    echo "  ✓ example literature note (Karpathy2026)"
  fi
  if [[ -f "$EXAMPLE_DIR/topic_node.md" ]]; then
    cp "$EXAMPLE_DIR/topic_node.md" \
       "$TARGET/02_topics/llm_knowledge_base_workflow.md"
    echo "  ✓ example topic node"
  fi
fi

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------
cat <<EOF

╭──────────────────────────────────────────────────────────────────────╮
│                     Installation complete ✓                          │
╰──────────────────────────────────────────────────────────────────────╯

Your new knowledge base lives at:
  $TARGET

Next steps (all manual, estimated 15 minutes):

  1. OPEN AS OBSIDIAN VAULT
     • Obsidian → left-bottom vault icon → "Open folder as vault"
     • Select: $TARGET
     • Settings → Files and links → "Default location for new attachments"
       → "In the folder specified below" → 00_inbox/images/attachments

  2. CONFIGURE WEB CLIPPER (optional but recommended)
     • Install Obsidian Web Clipper browser extension
     • Add vault "$VAULT_NAME" in General settings
     • Create template with:
         Output Path:       00_inbox/clipper/{{date|date:"YYYY-MM-DD"}}_{{title|safe_name|replace:" ":"-"|replace:"@":""|lower}}.md
         Vault:             $VAULT_NAME
     • See docs/setup_webclipper.md for full details

  3. CONFIGURE GRAPH VIEW (prevents inbox pollution)
     • Obsidian ⌘G → gear icon → Filters → Search box:
         -path:"00_inbox" -"Untitled"
     • Enable "Existing files only"

  4. CONFIGURE ZOTERO (optional, for PDF ingest)
     • Export BibTeX to 00_inbox/papers/Exported Items.bib periodically
     • Drag PDFs directly to 00_inbox/papers/
     • See docs/setup_zotero.md for full details

  5. INSTALL PYMUPDF (needed for PDF compile)
     If uv is available:   uv tool install pymupdf
     Otherwise:            pip install pymupdf

  6. FIRST COMPILE
     Open this vault in Claude Code, then say:
        "compile inbox"
     Claude will read CLAUDE.md and produce your first wiki notes.

Read these next:
  - README.md in this install directory (quick reference)
  - UPGRADING.md (how to evolve CLAUDE.md rules as your workflow matures)

EOF

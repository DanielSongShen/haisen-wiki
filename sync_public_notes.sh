#!/bin/bash
# sync_public_notes.sh
# Copies all Obsidian notes tagged with "public" into Quartz's /content folder safely.

VAULT="$HOME/Desktop/present/Obsidian/DnD"        # Path to your Obsidian vault
SITE="$HOME/Desktop/present/code/quartz/content"  # Path to Quartz content folder
BACKUP="$SITE.backup.$(date +%Y%m%d_%H%M%S)"

echo "🔍 Scanning for public notes in: $VAULT"
echo "📦 Destination: $SITE"

# Step 1. Verify destination
if [[ ! -d "$SITE" ]]; then
  echo "❌ Quartz content folder not found at $SITE"
  exit 1
fi

# Step 2. Backup existing content
echo "📂 Creating backup at $BACKUP"
cp -r "$SITE" "$BACKUP"

# Step 3. Ask for confirmation before cleaning
read -p "⚠️  This will replace files in $SITE. Proceed? (y/N): " confirm
if [[ "$confirm" != "y" ]]; then
  echo "❌ Cancelled."
  exit 0
fi

# Step 4. Only remove files *inside* the content folder
find "$SITE" -mindepth 1 -delete

# Step 5. Find and copy only markdown files tagged with 'public'
echo "🔎 Searching for Markdown files tagged 'public'..."

count=0
# More robust pattern to catch various frontmatter tag formats:
# - tags: public
# - tags: [public, other]
# - tag: public
# - tags:
#   - public
# The pattern searches for "public" in any of these formats, anywhere in the file
while read -r file; do
  relative="${file#$VAULT/}"
  dest="$SITE/$relative"
  mkdir -p "$(dirname "$dest")"
  cp "$file" "$dest"
  echo "✅ Copied: $relative"
  ((count++))
done < <(grep -rliE '^[[:space:]]*(tags?):.*\bpublic\b|^[[:space:]]*-[[:space:]]+public([[:space:]]|$)' "$VAULT" --include="*.md")

echo "📊 Total files copied: $count"

echo "🎉 Sync complete!"
echo "🗄️ Backup of previous site content is at: $BACKUP"

#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/scripts/env.sh"
OUTDIR="${1:-$ROOT/site}"

if ! command -v pandoc >/dev/null 2>&1; then
  echo "Missing pandoc. Install it with: brew install pandoc" >&2
  exit 1
fi

VERSION="$REFERENCE_VERSION"
BUILT_DATE="$(TZ="$REFERENCE_TIMEZONE" date '+%d.%m.%Y')"
rm -rf "$OUTDIR"
mkdir -p "$OUTDIR"
cp "$ROOT/site.css" "$OUTDIR/site.css"
cp "$ROOT/winter.css" "$ROOT/winter.js" "$OUTDIR/"
cp "$ROOT/$REFERENCE_BOOK.pdf" "$ROOT/$REFERENCE_BOOK.epub" "$OUTDIR/" 2>/dev/null || true
cp "$ROOT/favicon.svg" "$OUTDIR/"
cp "$ROOT/og-image.png" "$OUTDIR/" 2>/dev/null || true
for icon in favicon-48.png apple-touch-icon.png; do
  if [ -f "$ROOT/$icon" ]; then cp "$ROOT/$icon" "$OUTDIR/"; fi
done
LANG_DIR="$(mktemp -d)"
trap 'rm -rf "$LANG_DIR"' EXIT
python3 "$ROOT/scripts/build-site.py" "$OUTDIR" "$VERSION" "$BUILT_DATE" "$LANG_DIR"
V="$(cat "$OUTDIR/.asset-v")"
rm -f "$OUTDIR/.asset-v"

# Full-text search index (Pagefind). Optional: without it the search box is hidden.
if command -v npx >/dev/null 2>&1; then
  npx --yes pagefind@1.6.0 --site "$OUTDIR" --output-path "$OUTDIR/pagefind-$V" --force-language ru \
    && npx --yes pagefind@1.6.0 --site "$LANG_DIR" --output-path "$OUTDIR/pagefind-$REFERENCE_LANGUAGE-$V" --force-language "$REFERENCE_LANGUAGE" \
    || echo "Pagefind failed; the site works without search." >&2
else
  echo "npx not found; skipping the search index." >&2
fi

#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/scripts/env.sh"
INPUT="${1:-$ROOT/reference.md}"
OUTPUT="${2:-$ROOT/$REFERENCE_BOOK.epub}"

if ! command -v pandoc >/dev/null 2>&1; then
  echo "Missing pandoc. Install it with: brew install pandoc" >&2
  exit 1
fi


mkdir -p "$(dirname "$OUTPUT")"
pandoc "$INPUT" --from=markdown --lua-filter="$ROOT/build-timestamp.lua" --lua-filter="$ROOT/epub-filter.lua" --lua-filter="$ROOT/inline-svg.lua" --to=epub3 \
  --metadata title="$REFERENCE_TITLE" --metadata lang=ru \
  --toc --toc-depth=2 --split-level=2 --css="$ROOT/epub.css" --output="$OUTPUT"
echo "Created $OUTPUT"

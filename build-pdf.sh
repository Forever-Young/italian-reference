#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/scripts/env.sh"
INPUT="${1:-$ROOT/reference.md}"
OUTPUT="${2:-$ROOT/$REFERENCE_BOOK.pdf}"

if ! command -v pandoc >/dev/null 2>&1; then
  echo "Missing pandoc. Install it with: brew install pandoc" >&2
  exit 1
fi
if ! command -v weasyprint >/dev/null 2>&1; then
  echo "Missing WeasyPrint. See README.md for installation instructions." >&2
  exit 1
fi

mkdir -p "$(dirname "$OUTPUT")"
TEMP_HTML="$(mktemp "${TMPDIR:-/tmp}/reference.XXXXXX")"
trap 'rm -f "$TEMP_HTML"' EXIT


pandoc "$INPUT" --from=markdown --lua-filter="$ROOT/build-timestamp.lua" --lua-filter="$ROOT/build-toc.lua" --lua-filter="$ROOT/inline-svg.lua" --lua-filter="$ROOT/table-widths.lua" --to=html5 --standalone --metadata title="" --metadata pagetitle="$REFERENCE_TITLE" --metadata lang=ru --css="$ROOT/reference.css" --output="$TEMP_HTML"
weasyprint "$TEMP_HTML" "$OUTPUT"
echo "Created $OUTPUT"

#!/usr/bin/env bash
# Regenerates the SVG diagrams from their Graphviz sources (needs graphviz).
# The SVG files are committed, so the book builds do not need graphviz.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../assets"
for src in *.dot; do
  # A file with fixed node positions (pos="x,y!") is laid out with neato -n2.
  if grep -q 'pos="' "$src"; then
    neato -n2 -Tsvg "$src" -o "${src%.dot}.svg"
  else
    dot -Tsvg "$src" -o "${src%.dot}.svg"
  fi
  echo "Created assets/${src%.dot}.svg"
done

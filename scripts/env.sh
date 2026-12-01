# Sourced by the build scripts.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$ROOT/reference.conf"
if [ -x "$ROOT/.venv/bin/python" ]; then
  export PATH="$ROOT/.venv/bin:$PATH"
fi
export REFERENCE_LANGUAGE REFERENCE_LANGUAGE_NAME REFERENCE_TITLE REFERENCE_BOOK REFERENCE_DOMAIN REFERENCE_DESCRIPTION
REFERENCE_VERSION="$(bash "$ROOT/scripts/version.sh")"
export REFERENCE_VERSION
export REFERENCE_BUILT_AT="$(TZ="$REFERENCE_TIMEZONE" date '+%d.%m.%Y %H:%M:%S %Z')"

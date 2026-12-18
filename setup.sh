#!/bin/sh
# Install dependencies for one language in the skeleton and save the choice in
# .interview-language for start-interview. Re-run before the interview to change it.
# This script does not stage, commit, or push anything.

set -eu

SUPPORTED=typescript
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)

die() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

lang=${1:-}
case $lang in
  -h | --help)
    printf 'Usage: ./setup.sh [typescript]\n'
    exit 0
    ;;
  '') lang=$SUPPORTED ;;
esac
[ "$#" -le 1 ] || die "Too many arguments. Usage: ./setup.sh [typescript]."
[ "$lang" = "$SUPPORTED" ] || die "Unknown language '$lang'. Supported: $SUPPORTED."

printf 'WARNING: pick your language from the list in your recruiting coordination instructions.\n' >&2

[ -f "$here/package.json" ] && [ -f "$here/package-lock.json" ] ||
  die "Missing package.json or package-lock.json in $here."
command -v npm >/dev/null 2>&1 || die 'npm was not found. Install Node.js, then rerun.'

echo "Installing typescript dependencies in $here ..."
(cd "$here" && npm ci) || die "'npm ci' failed in $here. Language not saved."

printf '%s\n' "$SUPPORTED" >"$here/.interview-language" ||
  die "Could not write $here/.interview-language."

echo 'Setup complete. Language: typescript (saved in .interview-language).'

#!/usr/bin/env bash
# Checks the tracked files for personal information and invisible Unicode characters.
# Run from the repository root: bash .github/scripts/check-public-files.sh
set -euo pipefail

status=0

# Email addresses other than GitHub noreply addresses, and absolute paths under /home.
emails=$(git grep -hoE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}' -- . \
  | grep -vE '@users\.noreply\.github\.com$|^noreply@github\.com$' || true)
if [ -n "$emails" ]; then
  echo "Found email addresses other than GitHub noreply addresses:"
  git grep -nE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}' -- . \
    | grep -vE '@users\.noreply\.github\.com|noreply@github\.com' || true
  status=1
fi
if git grep -nE '/home/[a-z]' -- .; then
  echo "Found absolute paths under /home."
  status=1
fi

# Bidirectional control characters and zero-width characters, which can hide text from reviewers:
# U+200B-200F, U+202A-202E, U+2060-2064, U+2066-2069 and U+FEFF, matched as UTF-8 bytes.
# LC_ALL=C keeps the match independent of the locale (in a non-UTF-8 locale, \x{...} above U+00FF is an error).
# git grep exits 0 when it finds a match, 1 when it finds none, and more than 1 on an error.
invisible='\xE2\x80[\x8B-\x8F\xAA-\xAE]|\xE2\x81[\xA0-\xA4\xA6-\xA9]|\xEF\xBB\xBF'
rc=0
LC_ALL=C git grep -nP "$invisible" -- . || rc=$?
if [ "$rc" -eq 0 ]; then
  echo "Found invisible Unicode characters (bidi controls or zero-width characters)."
  status=1
elif [ "$rc" -gt 1 ]; then
  echo "Could not check for invisible Unicode characters (git grep exited with $rc)."
  status=1
fi

exit "$status"

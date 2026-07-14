#!/usr/bin/env bash
#
# Part 2 demo runner — proves the custom pre-commit hook blocks secrets.
# Creates a THROWAWAY git repo in a temp dir, installs the hook, and shows a
# blocked commit followed by a clean commit. Safe to run repeatedly.
#
# Usage:  bash demo.sh
set -u

HERE="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d 2>/dev/null || echo "${TEMP:-/tmp}/gitdemo.$$")"
mkdir -p "$TMP"
echo "== Throwaway repo: $TMP =="
cd "$TMP"

git init -q
git config user.email demo@example.com
git config user.name  demo
cp "$HERE/hooks/pre-commit" .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit

echo ""
echo "== 1) Try to commit a file that contains a secret (should be BLOCKED) =="
echo "aws_secret_access_key = AKIAIOSFODNN7EXAMPLE" > test.txt
git add test.txt
if git commit -m "adding a secret" ; then
  echo ">> UNEXPECTED: commit succeeded"
else
  echo ">> Commit correctly blocked. ✅"
fi

echo ""
echo "== 2) Remove the secret and commit again (should SUCCEED) =="
echo "just some normal config" > test.txt
git add test.txt
if git commit -m "clean commit" ; then
  echo ">> Commit correctly allowed. ✅"
else
  echo ">> UNEXPECTED: clean commit was blocked"
fi

echo ""
echo "Done. Delete the throwaway repo with:  rm -rf \"$TMP\""

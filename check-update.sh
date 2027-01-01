#!/bin/sh
# Prints a line only if this copy is out of date or can't be checked. It changes nothing.
# It asks GitHub for the newest version number without signing in, and sends nothing from this folder.
url=https://api.github.com/repos/connorgroyp/mcenteevault/commits/main

cd "$(dirname "$0")" || exit 0
if [ ! -e .git ] || ! git rev-parse -q --verify HEAD >/dev/null 2>&1; then
    echo "UNKNOWN: this copy was not made with git clone, so its version can't be checked."
    exit 0
fi
latest=$(curl -q -fsS -m 8 -H "Accept: application/vnd.github.sha" "$url" 2>/dev/null)
if ! printf '%s' "$latest" | grep -Eqx '[0-9a-f]{40}'; then
    echo "UNKNOWN: GitHub didn't answer, or the repository is private."
elif ! git merge-base --is-ancestor "$latest" HEAD 2>/dev/null; then
    echo "OUTDATED: a newer version is on GitHub."
fi

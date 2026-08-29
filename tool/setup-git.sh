#!/bin/sh
# One-time setup for a fresh clone. Safe to re-run.
set -e
cd "$(dirname "$0")/.."

git config core.hooksPath .githooks
git config pull.rebase true

echo "core.hooksPath = .githooks   Conventional Commits hook is active"
echo "pull.rebase    = true        pulls rebase instead of merging"

---
name: Git Review Checkpoint
description: Use before staging, committing, or publishing project changes to maintain a reviewable public Git history
---

## Required review

1. Run `git status --short --branch`.
2. Inspect the exact staged file list and `git diff --cached --stat`.
3. Read the full staged diff; run `git diff --cached --check`.
4. Run `scripts/git-preflight.sh`.
5. Confirm no APK/XAPK/APKS/AAB, decompilation output, packet captures, local secrets/configuration, or identifying data is staged.
6. Ask the owner to approve the exact commit contents before committing or pushing to a public remote.

Never use `git add -A` as a substitute for reviewing files. Never commit, push, force-push, amend, or rewrite history without explicit authorization. The preflight script is a guardrail, not a guarantee.

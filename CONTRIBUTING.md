# Contributing to KLEAN

## Setup

Once per clone:

```bash
tool/setup-git.sh
```

It points `core.hooksPath` at `.githooks/` and sets `pull.rebase true`. Without
it the commit-message check does not run — git only reads hooks it has been
told about, and `.git/hooks/` is not versioned.

## Branching

Trunk-based, with short-lived branches off `main`:

```
main                    always releasable, protected
├── feat/<slug>
├── fix/<slug>
└── chore/<slug>
```

Rebase onto `main` rather than merging it in. `tool/setup-git.sh` sets
`pull.rebase true` so `git pull` does this by default — the history that
prompted this rule had `resolve conflict` as its own commit three times and
four `Merge branch 'main'` commits in thirty.

## Commits

[Conventional Commits](https://www.conventionalcommits.org). `.githooks/commit-msg`
rejects anything else:

```
<type>(<optional scope>): <subject>

<body: why, not what -- the diff already says what>

Refs: <finding id>
```

Types: `build` `chore` `ci` `docs` `feat` `fix` `perf` `refactor` `revert`
`style` `test`. Append `!` before the colon for a breaking change.

```
✓ feat(reviews): compute rating aggregates in a Cloud Function
✓ fix(router): guard extra casts on map and verification routes
✓ chore: apply dart format across lib/

✗ final code
✗ resolve conflict
✗ profile page done
```

There is no subject-length cap. Say the whole thing.

Cite the audit finding a change addresses (`Refs: M-15`) so
`git log --grep="M-15"` works. See `docs/APP_AUDIT.md`.

`git commit --no-verify` bypasses the hook. It exists for emergencies; CI does
not honour it.

## Pull requests

- No direct pushes to `main`.
- At least one approval.
- CI green.
- **Squash-merge**, so each PR lands as one commit on `main`.

  One exception: `chore/phase-1-critical` carries the Phase 1–3 refactor and
  its commit bodies are the record of why each change was made — the ARGB table
  in `80e7018`, the deviation notes in `9f8855c`. Merge that branch with its
  history intact. Squash-merge is the rule for feature PRs from here on.

Before pushing:

```bash
flutter analyze --no-pub
dart format --output=none --set-exit-if-changed lib test
flutter test
```

## Branch protection

Not yet enabled — it needs repo admin on `SophalChanrat/KLEAN-App`, and the
four rules above are unenforced until it is. Either **Settings → Branches → Add
rule** for `main`, or:

```bash
gh api -X PUT repos/SophalChanrat/KLEAN-App/branches/main/protection \
  -F required_pull_request_reviews[required_approving_review_count]=1 \
  -F enforce_admins=true \
  -F required_status_checks[strict]=true \
  -F 'required_status_checks[contexts][]=build' \
  -F restrictions=null
```

Then **Settings → General → Pull Requests** and leave only *Allow squash
merging* checked.

The `build` context assumes the CI workflow from roadmap item 38 (Phase 5); add
it after that workflow exists, or the branch blocks on a check that never runs.

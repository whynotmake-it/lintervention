---
name: merge
description: >-
  Merge the current lintervention change into main on GitHub
  (whynotmake-it/lintervention) via a squash-merged pull request, then bump the
  version with melos, push the release commit and tag, and publish to pub.dev
  when pub credentials are present. Only invoke when the user has explicitly
  requested merging or landing the change (for example via Merge Change or
  /merge), not merely for review, preparation, passing checks, or skill
  installation.
disable-model-invocation: true
metadata:
  delta-action: land
---

# Merge a change into lintervention `main`

Invoking this skill (including a visible `/merge`) is the explicit merge
request. Do not ask again whether to merge and do not reply that you are waiting
for an explicit merge request. Proceed through the workflow; stop only for
genuine blockers or unresolved scope.

Repository facts (verify at run time, do not assume they never change):

- Remote `origin` = `git@github.com:whynotmake-it/lintervention.git`, default branch `main`.
- Only squash merges are allowed; remote branches are deleted on merge
  (`gh api repos/whynotmake-it/lintervention --jq '{allow_squash_merge,allow_merge_commit,allow_rebase_merge,delete_branch_on_merge}'`).
- `main` has no branch protection, so this skill enforces the checks itself.
- CI: `.github/workflows/main.yaml` (runs `semantic_pull_request` on PRs to `main`).
- Dart SDK `^3.14.0` (`pubspec.yaml`); `dart` comes from fvm. `melos` is a dev
  dependency and is not on `PATH`: always call it as `dart run melos …`.
- Releases are fully managed by melos (config under `melos: command: version:`
  in `pubspec.yaml`): it prepends the `CHANGELOG.md` entry, bumps `pubspec.yaml`,
  runs the `preCommit` hook `tool/sync_preset_versions.dart` (syncs and stages
  the presets' `version: ^…` plugin constraints in `lib/*.yaml`), commits, and
  tags. The root package uses plain `v<version>` tags; older releases used
  `lintervention-v<version>`, which melos still reads. Never hand-edit a release
  commit, changelog, or tag: fix the melos config instead.

Conflict preference: **resolve automatically when the intended result is
clear**. Always preserve unrelated work. Pause and report on ambiguous intent,
failed checks, or unsafe changes.

## 1. Preflight

1. `gh auth status` must show an authenticated account with push access to the
   repo. If not, stop: nothing merged.
2. `git fetch origin --tags --prune`.
3. Determine scope: `git status --short`, `git log origin/main..HEAD`, current
   branch, and any open PR for it (`gh pr view --json number,state,headRefName,baseRefName`).
   The change being merged is the user's current work in this worktree. If
   unrelated or unexpected changes are mixed in and the intent is unclear, stop
   and ask which to include. Never discard or stash-away-and-forget user work.

## 2. Branch and commit

1. If on `main` (or detached), create a branch named after the change in the
   repo's style: `feat/<slug>`, `fix/<slug>`, `docs/<slug>`, `chore/<slug>`, or
   with `!` for breaking changes (e.g. `feat!/<slug>`):
   `git switch -c <branch>`.
2. Stage only the in-scope files (`git add <paths>`, including deletions and new
   files) and commit non-interactively with a Conventional Commit message
   (`git commit -m "<type>(<scope>)?!?: <summary>"`). Mark breaking changes with
   `!` — melos uses this to pick the version bump.

## 3. Local verification

Run from the repo root and require success:

```sh
dart pub get
dart analyze . --fatal-infos   # pubspec.yaml melos script `analyze`
dart test                      # pubspec.yaml melos script `test:select`
dart format --set-exit-if-changed <changed .dart files>
```

On failure, fix it when the correct fix is clear (commit the fix), otherwise
stop and report; nothing merged.

Contribution checklist (`.github/PULL_REQUEST_TEMPLATE.md`), applied
conditionally:

- PR title is a Conventional Commit (always; enforced by CI).
- Newly added or changed public API is documented with dartdoc.
- Behavioural changes (new/changed rules, presets, plugin logic) have tests.
  Docs-, CI-, or chore-only changes need no new tests.

If an applicable item is unmet, add it or stop and report the gap.

## 4. Pull request

1. `git push -u origin <branch>`.
2. If no PR exists, create one non-interactively:
   `gh pr create --base main --head <branch> --title "<conventional title>" --body-file <file>`
   where the body follows `.github/PULL_REQUEST_TEMPLATE.md` (`## Description`
   with a real description, `## Checklist` ticking only items that are true).
   If a PR exists, make sure its base is `main` and its title is a valid
   Conventional Commit (`gh pr edit --title …` if needed).

## 5. Required checks

1. Get the PR head SHA (`gh pr view <n> --json headRefOid`) and confirm it equals
   the local branch HEAD you verified.
2. Wait for checks: `gh pr checks <n> --watch --fail-fast`, then confirm with
   `gh pr checks <n> --json name,state,bucket` that every check reports `pass`
   (or `skipping`) for that head SHA, and that `semantic_pull_request` is
   present. Pending, failing, missing, or unverifiable checks are not success.
3. On failure, inspect (`gh run view <id> --log-failed`), fix when clear, push,
   and re-verify. Otherwise stop: nothing merged.

## 6. Keep up to date with `main`

If `origin/main` is not an ancestor of the branch
(`git merge-base --is-ancestor origin/main HEAD` fails):

1. `git rebase origin/main` (non-interactive).
2. On conflicts, resolve automatically when the intended result is clear,
   `git add` the files and `git rebase --continue` (use
   `GIT_EDITOR=true git rebase --continue`). If the intent is ambiguous,
   `git rebase --abort` and stop, describing the conflict; nothing merged.
3. Re-run step 3, `git push --force-with-lease`, and repeat step 5 for the new
   head SHA.

## 7. Merge

1. `gh pr merge <n> --squash --match-head-commit <verified head SHA> --subject "<PR title> (#<n>)" --body ""`
   (do not pass `--delete-branch`; the repo deletes it, and the local branch
   is removed below).
2. Verify: `gh pr view <n> --json state,mergeCommit` shows `MERGED`, then
   `git fetch origin` and confirm the merge commit is on `origin/main`
   (`git merge-base --is-ancestor <mergeCommit> origin/main`).
3. `git switch main && git merge --ff-only origin/main`, then
   `git branch -D <branch>` (only the branch created/used for this change).

If anything stops the workflow before this step succeeds, report clearly that
the change has **not** been merged and why.

## 8. Version bump and release (every merge to `main`)

Runs on the updated local `main` with a clean working tree.

1. Choose flags from the current `version:` in `pubspec.yaml`:
   - prerelease (contains `-`, e.g. `1.0.0-dev.0`):
     `dart run melos version --yes --prerelease --preid dev`
   - stable: `dart run melos version --yes`
   - Only use `--graduate` when the user explicitly asks to go stable.
   (Flags verified with `dart run melos version --help`, melos 8.10.x.)
   If melos reports `No packages were found that required versioning` (e.g. a
   `chore:`/`docs:`/`ci:`-only merge), there is nothing to release: skip steps
   8–9 and report that.
2. melos creates the `chore(release): publish packages` commit and an annotated
   tag `v<version>`. Inspect `git show --stat HEAD`, the new top
   `CHANGELOG.md` entry, and `git tag --points-at HEAD`. Expected: the commit
   touches exactly `CHANGELOG.md`, `pubspec.yaml`, and the `lib/*.yaml`
   presets whose plugin `version:` changed (all at `^<version>`); the
   changelog starts with `## <version>` (no dated workspace section); the tag
   is `v<version>`; the working tree is clean. If anything differs (e.g.
   unexpected major/graduation, missing tag, unstaged preset changes, unrelated
   files), do not patch it by hand: undo locally with `git tag -d <tag>` and
   `git reset --hard origin/main`, then stop and report that the change is
   merged but unreleased and what melos got wrong.
3. Re-run `dart analyze . --fatal-infos` and `dart test`.
4. `git push origin main` then `git push origin v<version>`.
   Verify both on the remote (`git ls-remote origin refs/heads/main refs/tags/v<version>`).
   If the push of `main` is rejected because `origin/main` moved, stop and
   report; do not force-push `main`.

## 9. Publish to pub.dev (only when signed in)

1. Signed-in check: the file
   `~/Library/Application Support/dart/pub-credentials.json` exists
   (`test -f`). Never print or read its contents. If absent, skip publishing and
   report that version `<version>` is tagged but not published.
2. `dart pub publish --dry-run` must succeed with no warnings. Publishing is
   irreversible: on any warning or error, stop and report.
3. `dart pub publish --force`. `--force` only skips pub's interactive
   confirmation prompt, which this non-interactive shell cannot answer; errors
   still block. The dry run above is the safety check, so never skip it.
4. Verify: `curl -s https://pub.dev/api/packages/lintervention` lists
   `<version>` in `versions`.

## Report

State: PR number and merge commit on `main`, new version and tag, whether it
was published to pub.dev, and any step that did not complete (with the reason).

# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## 1.0.0-dev.1

> Note: This release has breaking changes.

 - **BREAKING** **FIX**: address false positives and preset merging from first app rollout ([#28](https://github.com/whynotmake-it/lintervention/issues/28)).

## 1.0.0-dev.0

> Note: This release has breaking changes.

 - **BREAKING** **FEAT**: rebrand `lintervention` 1.0.0 as a self-contained agentic analyzer plugin (#27).
   - Drop `very_good_analysis` dependency and vendor curated Dart SDK lint rules in `analysis_options.1.0.0.yaml` (requires Dart `^3.14.0`).
   - Add native `analysis_server_plugin` with custom Dart soundness, Flutter/hooks guardrail, comment/doc, and `polish.yaml` rules.
   - Add `polish.yaml` opt-in preset alongside updated `app.yaml` and `package.yaml` presets.

## 2025-09-30

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`lintervention` - `v0.4.0+1`](#lintervention---v0401)

---

#### `lintervention` - `v0.4.0+1`

 - **FIX**: remove lints that were added erroneously.

## 0.4.0+1

 - **FIX**: remove lints that were added erroneously.



## 0.4.0

> Note: This release has breaking changes.

 - **BREAKING** **FEAT**: split up linter rules into `app.yaml` and `package.yaml`.

## 0.3.1

 - **FIX**: tightened very_good_analysis dependency.

## 0.3.0

> Note: This release has breaking changes.

 - **BREAKING** **FEAT**: bump dart SDK to 3.8.0.
 - **BREAKING** **FEAT**: preserve trailing commas.
 - **BREAKING** **FEAT**: removed unnecessary_await_in_return (#4).


## 2023-10-06

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`lintervention` - `v0.1.1`](#lintervention---v011)

---

#### `lintervention` - `v0.1.1`

 - **FEAT**: initial commit.
 - **DOCS**: add badge to README (#1).

## 0.1.1

 - **FEAT**: initial commit.
 - **DOCS**: add badge to README (#1).

# 0.1.0+1

- feat: initial commit 🎉

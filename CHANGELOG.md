## 1.0.0-dev.3

> Note: This release has breaking changes.

 - **BREAKING** **FEAT**: add require_debug_label and exempt test directories from UI-only rules ([#31](https://github.com/whynotmake-it/lintervention/issues/31)). ([1195aae5](https://github.com/whynotmake-it/lintervention/commit/1195aae5d9eccd1f325f10f4fe4bf6662231db4e))

## 1.0.0-dev.2

> Note: This release has breaking changes.

 - **BREAKING** **FEAT**: catch microtask deferrals in avoid_frame_deferral and fix its ignore hint ([#30](https://github.com/whynotmake-it/lintervention/issues/30)). ([69f0b642](https://github.com/whynotmake-it/lintervention/commit/69f0b6426f0451c27ce2c253908fdabcc634cb6c))

## 1.0.0-dev.1

> Note: This release has breaking changes.

 - **BREAKING** **FIX**: address false positives and preset merging from first app rollout ([#28](https://github.com/whynotmake-it/lintervention/issues/28)).

## 1.0.0-dev.0

> Note: This release has breaking changes.

 - **BREAKING** **FEAT**: rebrand `lintervention` 1.0.0 as a self-contained agentic analyzer plugin (#27).
   - Drop `very_good_analysis` dependency and vendor curated Dart SDK lint rules in `analysis_options.1.0.0.yaml` (requires Dart `^3.14.0`).
   - Add native `analysis_server_plugin` with custom Dart soundness, Flutter/hooks guardrail, comment/doc, and `polish.yaml` rules.
   - Add `polish.yaml` opt-in preset alongside updated `app.yaml` and `package.yaml` presets.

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

## 0.1.1

 - **FEAT**: initial commit.
 - **DOCS**: add badge to README (#1).

# 0.1.0+1

- feat: initial commit 🎉

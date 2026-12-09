# lintervention

[![lints by lintervention][badge]][repo_link]

Deterministic Dart & Flutter lint rules and an `analysis_server_plugin` built for the **agentic era** by [whynotmake.it][website].

## Why?

When AI coding agents write most of your code, linters have a new job:

1. **Lints beat `AGENTS.md` prose.** Written instructions burn context, drift, and get ignored. Analyzer rules run on every edit with zero variance.
2. **Error messages are just-in-time prompts.** Every custom rule in `lintervention` explains *why* the pattern is banned and *what to use instead*, right at the moment the agent makes the mistake.
3. **Stop workaround propagation.** One shortcut or justifying comment left in the repo becomes an in-context example for every future agent run. `lintervention` blocks comments, type-safety escape hatches, lifecycle hacks, and resource leaks at the gate.
4. **Zero stylistic noise.** Formatting belongs to `dart format`. Rules that only policed human typing habits (quotes, line length, import sorting, etc.) are dropped so agents spend cycles on correctness, not nitpicks.
5. **Self-contained.** No upstream lint-package dependency — all Dart SDK rules are curated and vendored directly so upgrades never surprise you.

---

## Quick Start

Requires **Dart `^3.14.0`**.

```sh
dart pub add dev:lintervention
# or
flutter pub add dev:lintervention
```

Include a preset in `analysis_options.yaml`:

```yaml
# For apps (bans all comments + agentic guardrails)
include: package:lintervention/app.yaml
```

```yaml
# For published packages (allows & requires dartdoc on exported public APIs only)
include: package:lintervention/package.yaml
```

```yaml
# Apps with maximum visual & motion polish (superellipses, Motor 2.0, Heroine, a11y)
include: package:lintervention/app_polish.yaml
```

```yaml
# Published packages with maximum polish
include: package:lintervention/package_polish.yaml
```

Include exactly one preset. The analyzer doesn't merge plugin `diagnostics:` maps across includes: the last one wins and replaces the others completely. So listing two lintervention presets, or adding your own `plugins: lintervention: diagnostics:` block, silently turns off every rule you didn't list there. To change the rule set, copy the preset's full `diagnostics:` list into your `analysis_options.yaml` and edit it there.

Then run `dart analyze --fatal-infos` (or restart the Dart Analysis Server in your IDE).

To suppress a custom rule, prefix it with the plugin name: `// ignore: lintervention/avoid_frame_deferral`. The unprefixed `// ignore: avoid_frame_deferral` has no effect. Dart SDK lints like `empty_catches` take no prefix.

---

## Presets

| Preset | Purpose |
|---|---|
| `app.yaml` | Apps. Strict Dart soundness + all agentic Dart/Flutter guardrails + `no_comments`. |
| `package.yaml` | Published packages. Same guardrails, but swaps `no_comments` for `no_internal_comments` + `exported_api_docs` (only exported public APIs may—and must—have `///` docs; `lib/src/` internals stay comment-free). |
| `app_polish.yaml` | `app.yaml` plus the polish rules for whynotmake.it UI craft: superellipses, `package:motor` 2.0 + `package:motor_widgets`, `package:heroine`, GPU blur caps, and accessible tap controls. |
| `package_polish.yaml` | `package.yaml` plus the same polish rules. |

---

## Custom Plugin Rules

All custom rules run natively inside `dart analyze` via Dart's `analysis_server_plugin`.

### Comments & Public API Docs
| Rule | Preset | What it enforces |
|---|---|---|
| `no_comments` | `app.yaml` | Bans all comments (`//`, `/* */`, `///`, `/** */`) except standard Dart directives (`// ignore:`, `// ignore_for_file:`, `// coverage:ignore-*`, `// @dart=`). |
| `no_internal_comments` | `package.yaml` | Bans all non-doc comments everywhere, and bans doc comments everywhere except exported public API declarations. |
| `exported_api_docs` | `package.yaml` | Requires `///` docs on exported public API declarations without flagging unexported `lib/src/` internals. |

### Dart Soundness & Correctness (`app.yaml` & `package.yaml`)
| Rule | What it enforces |
|---|---|
| `no_default_on_closed_type` | Bans `default:` and untyped `_ =>` catch-alls when switching on an `enum` or `sealed` class. |
| `no_dynamic` | Bans explicit `dynamic` annotations (outside `test/` and `@override` signatures). |
| `no_cast_from_untyped` | Bans unsafe `as` casts and `.cast()` calls on `dynamic` or `Object?` values (outside `test/`). |
| `avoid_non_null_assertion` | Bans postfix `!` non-null assertions (outside `test/`). |
| `avoid_direct_collection_equality` | Bans `==` / `!=` on `List`, `Set`, and `Map` (which check identity, not contents). |

### Flutter & Hooks Guardrails (`app.yaml` & `package.yaml`)
*All Flutter rules resolve actual `package:flutter` / `dart:ui` types, so they never false-positive in pure Dart packages.*

| Rule | What it enforces |
|---|---|
| `avoid_frame_deferral` | Bans `addPostFrameCallback`, `scheduleFrameCallback`, `scheduleFrame`, and `endOfFrame`, plus the usual workarounds inside `State` and `RenderObject` classes: `scheduleMicrotask`, `Future.microtask`, `Future(...)`, `Timer.run`, and zero-delay `Future.delayed` / `Timer` (outside `test/`). |
| `avoid_future_and_stream_builders` | Bans `FutureBuilder` and `StreamBuilder` in favor of managing async state outside the widget tree. |
| `dispose_fields` | Requires owned disposable fields in `State` to be disposed in `dispose()`. Borrowed references (assigned from `widget.*` or looked up through `context`) and framework-owned `State`/`Route`/`Element` objects are exempt. |
| `avoid_disposing_late_fields` | Bans disposing `late` fields in `State.dispose()` unless they have an initializer or `initState()` always assigns them. |
| `always_remove_listener` | Requires `addListener()` calls in `State` to be removed (or their controller disposed) in `dispose()`. |
| `avoid_unremovable_callbacks_in_listeners` | Bans inline closures in `void`-returning `addListener()` / `removeListener()` (outside `test/`). |
| `avoid_mounted_in_setstate` | Bans checking `mounted` inside a `setState()` callback instead of before calling it. |
| `avoid_inherited_widget_in_initstate` | Bans static `InheritedWidget` lookups (`Theme.of`, `MediaQuery.of`, `dependOnInheritedWidgetOfExactType`) in `initState()`. |
| `avoid_shrink_wrap_in_lists` | Bans `shrinkWrap: true` in scrollable lists and grids. |
| `use_dedicated_media_query_methods` | Prefers `MediaQuery.<prop>Of(context)` over `MediaQuery.of(context).<prop>`. |
| `require_debug_label` | Requires a non-empty `debugLabel` on `GlobalKey`, `FocusNode`, `FocusScopeNode`, `Ticker`, `addPostFrameCallback`, `scheduleTask`, `compute`, and the `flutter_hooks` `useFocusNode` / `useFocusScopeNode` hooks, and a `debugName` on `Isolate.run` / `spawn` / `spawnUri`, so exceptions, logs, and DevTools point back to the call site (outside `test/`). Still applies where `avoid_frame_deferral` is ignored. |
| `avoid_conditional_hooks` | Enforces the Rules of Hooks (no hooks in conditionals, loops, short-circuit RHS, or after early returns). |

### Polish Rules (`app_polish.yaml` & `package_polish.yaml`)
| Rule | What it enforces |
|---|---|
| `prefer_superellipse_shapes` | Bans `RoundedRectangleBorder`, `ClipRRect`, `RRect`, `BoxDecoration(borderRadius: ...)`, `Material(borderRadius: ...)`, `InkWell`/`InkResponse(borderRadius: ...)`, `PhysicalModel(borderRadius: ...)`, and `drawRRect`/`clipRRect`/`addRRect` in favor of superellipses. |
| `prefer_motor_animations` | Bans constructing `AnimationController`, `TweenAnimationBuilder`, `ReorderableListView`, and Flutter `Animated*` widgets in favor of `package:motor` 2.0 and `package:motor_widgets` (outside `test/`). |
| `prefer_heroine` | Bans `Hero` and `HeroController` in favor of `Heroine` and `HeroineController` from `package:heroine` (outside `test/`). |
| `avoid_heavy_blur` | Bans `ImageFilter.blur` with `sigmaX` or `sigmaY` > 20. |
| `avoid_gesture_detector_for_tap` | Bans `GestureDetector` tap handlers without an enclosing `Semantics` or `FocusableActionDetector`. |

---

## Badge

```md
[![lints by lintervention](https://img.shields.io/badge/lints_by-lintervention-3A5A40)](https://github.com/whynotmake-it/lintervention)
```

[website]: https://whynotmake.it
[badge]: https://img.shields.io/badge/lints_by-lintervention-3A5A40
[repo_link]: https://github.com/whynotmake-it/lintervention

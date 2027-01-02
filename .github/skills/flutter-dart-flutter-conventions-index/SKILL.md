---
name: flutter-dart-flutter-conventions-index
description: The repo front-door for a Flutter/Dart app Ã¢â‚¬â€ the cross-cutting house rules (feature-first layered MVVM, immutable state with a single write path, Riverpod 3.x for state + DI, typed Result/Failure errors, dumb widgets, injected side effects, complexity limits) plus a routing table that sends each task to its deep-dive skill and a recommended feature build order. Use at the start of any Flutter/Dart work, before writing or reviewing a feature, when deciding which layer or package code belongs in, when unsure which skill governs a task (architecture, state, widgets, persistence, testing, i18n, design), or when onboarding to the conventions.
---

# Flutter Conventions Ã¢â‚¬â€ Index

The front door for this Flutter/Dart app. It states the cross-cutting **house rules** every task obeys, then **routes each concern to a focused skill**. For any non-trivial task: apply the rules here, then open the specialized skill for depth. This is the only skill that names every other skill in the library.

Assumes a **single-package Flutter app** by default. Monorepo / pub-workspace guidance is fenced inside the skills that own it (`flutter-dart-project-structure-and-packages`, `flutter-dart-codegen-and-toolchain`) Ã¢â‚¬â€ never required for a small app.

## Non-negotiable rules

1. **Feature-first, layered, downward-only.** Group by feature (a folder), then by layer: View Ã¢â€ â€™ ViewModel Ã¢â€ â€™ Repository Ã¢â€ â€™ Service/data. Lower layers never import upward; the dependency graph is a strict DAG. WHY: an acyclic downward graph is the only structural guard against a big ball of mud. *(`flutter-dart-flutter-architecture`, `flutter-dart-project-structure-and-packages`)*
2. **Widgets are dumb.** No business logic, data access, math, or formatting in a widget Ã¢â‚¬â€ it reads state and renders. WHY: logic in `build()` is untestable and rebuilds unpredictably. *(`flutter-dart-widget-composition`)*
3. **One ViewModel per screen, over immutable state.** A single `Notifier`/`AsyncNotifier` owns private mutable state and exposes it as an immutable value with value equality; a transition assigns a new state, never mutates in place. WHY: immutable value + single owner makes every change diffable and testable. *(`flutter-dart-state-management-riverpod`)*
4. **Riverpod 3.x is state + DI.** Modern `Notifier`/`AsyncNotifier`/`Future`/`Stream` providers only; providers are the DI container. No `get_it`, no `package:provider`, no legacy `StateProvider`/`StateNotifierProvider`/`ChangeNotifierProvider`. WHY: one composition model, no second DI framework to reconcile. *(`flutter-dart-state-management-riverpod`, `flutter-dart-app-startup-and-bootstrap`)*
5. **Single write path.** A widget or ViewModel never mutates persisted state directly; every mutation is a repository method that persists first, then republishes via a stream. WHY: one durable, observable route means state is never half-written. *(`flutter-dart-state-management-riverpod`, `flutter-dart-persistence-drift`)*
6. **Derive, don't store; depend on abstractions.** Compute derived values on read instead of caching a second copy; program against interfaces you inject, not concretes. WHY: a duplicated source of truth drifts out of sync; injected seams keep code testable. *(`flutter-dart-flutter-architecture`, `flutter-dart-service-boundary-and-native`)*
7. **Immutable models, typed errors.** Domain and UI state are `freezed`/sealed value types with `copyWith` and value equality. Pure functions are **total** Ã¢â‚¬â€ they return uncertainty, never throw. Recoverable I/O returns a sealed `Result<T, F extends Failure>`, switched exhaustively; never a swallowed `catch (_) {}`. WHY: the compiler enforces every case; failures carry a stable code, not a localized string. *(`flutter-dart-error-handling-typed-results`, `flutter-dart-dart3-idioms-and-coding-standards`)*
8. **Side effects behind injected interfaces.** Every platform/native effect (clock, notifications, share, analytics, storage) is a Dart interface behind a provider, overridden once at the composition root, faked in tests. Read "now" from an injected `Clock`, never `DateTime.now()`. WHY: a global side effect is a non-deterministic, untestable dependency. *(`flutter-dart-service-boundary-and-native`, `flutter-dart-value-objects-money-and-units`)*
9. **Async is never silent.** `await` everything or handle the `Future` explicitly; no fire-and-forget arrow callbacks. Guard `BuildContext`/`mounted` after every `await`; dispose controllers, subscriptions, timers, and sinks. WHY: a dropped `Future` swallows errors no lint catches. *(`flutter-dart-async-safety`)*
10. **Small units, extracted widget classes.** Keep to the complexity-limit table owned by `flutter-dart-dart3-idioms-and-coding-standards` (method Ã¢â€°Â¤30, `build()` Ã¢â€°Â¤80, file Ã¢â€°Â¤300, positional params Ã¢â€°Â¤3, logic nesting Ã¢â€°Â¤3 Ã¢â‚¬â€ widget build trees may nest to Ã¢â€°Â¤5 as the stated exception). Extract `const` `StatelessWidget` classes, never `_buildX()` methods; `const` everywhere legal. WHY: small const subtrees rebuild less and read faster. *(`flutter-dart-dart3-idioms-and-coding-standards`, `flutter-dart-widget-composition`, `flutter-dart-flutter-performance`)*
11. **Names carry roles.** `Ã¢â‚¬Â¦Screen`/`Ã¢â‚¬Â¦Notifier`/`Ã¢â‚¬Â¦Repository`/`Ã¢â‚¬Â¦Service`/`Ã¢â‚¬Â¦Failure`; Effective-Dart casing verbatim; full words with units in the name; file named after its primary declaration. WHY: a grep or a filename should reveal the layer. *(`flutter-dart-naming-conventions`)*
12. **RTL and a11y by construction.** Use directional (`start`/`end`) geometry only, never hardcoded left/right; every user string comes from an ARB via `gen_l10n`; label and role every semantic node; never clamp the text scaler or rely on color alone. WHY: correctness properties are cheap to build in and expensive to retrofit. *(`flutter-dart-i18n-rtl-l10n`, `flutter-dart-accessibility-as-code`)*
13. **Test the shape of the code, not a fixed ratio.** Pure core: fast, clock-injected `package:test` + property invariants. Everything else: `flutter_test` + `mocktail`, `ProviderContainer.test()` + `overrideWith` Ã¢â‚¬â€ fake the repository/services, not the `Notifier`. One acceptance test anchors the whole app. WHY: tests follow risk; the pure core carries the invariants. *(`flutter-dart-testing-strategy`, `flutter-dart-widget-golden-and-a11y-testing`)*
14. **Strict lint is the floor; format is not negotiable.** `dart format` clean and `dart analyze --fatal-infos` green before every PR, on a version-pinned `very_good_analysis` include with `strict-casts`/`strict-raw-types`. WHY: a green analyzer is the cheapest correctness signal you have. *(`flutter-dart-lint-and-style-config`, `flutter-dart-dependency-hygiene`)*

## Route to the right skill

| When you areÃ¢â‚¬Â¦ | Open |
|---|---|
| Orienting, unsure which skill governs the task | `flutter-dart-flutter-conventions-index` (this) |
| Deciding layers, features-vs-packages, the dependency DAG | `flutter-dart-flutter-architecture` |
| Scaffolding packages, barrels, `lib/` vs `lib/src/`, workspace layout | `flutter-dart-project-structure-and-packages` |
| Writing `main()`, error handlers, DI overrides, warm-up, app-lifecycle flush-on-background/resume | `flutter-dart-app-startup-and-bootstrap` |
| Writing a `Notifier`/`AsyncNotifier`, `family`/`autoDispose`, the single write path | `flutter-dart-state-management-riverpod` |
| Building or refactoring UI, writing `build()`, layout/insets | `flutter-dart-widget-composition` |
| Designing or improving a screen's hierarchy, visual polish, component inventory, states, and overall experience | `flutter-dart-ui-ux` |
| Configuring the app router, redirects/auth guards, deep links, nav shells, transitions, PopScope, 404 | `flutter-dart-navigation-and-routing` |
| Building a `Form`, sync/async field validation, focus traversal, keyboard actions, input formatters | `flutter-dart-forms-and-input` |
| Rendering loading/empty/error states, snackbars, banners, dialogs, Undo, retry | `flutter-dart-ui-states-and-feedback` |
| Responsive breakpoints, large-screen/tablet/foldable master-detail, `NavigationRail`-vs-`BottomNavigationBar` by width | `flutter-dart-adaptive-layout` |
| Choosing a Dart 3 construct (sealed, records, class modifiers) | `flutter-dart-dart3-idioms-and-coding-standards` |
| Naming a class/file/variable/boolean | `flutter-dart-naming-conventions` |
| Configuring `analysis_options.yaml`, lint severity | `flutter-dart-lint-and-style-config` |
| Fixing jank, narrowing rebuilds, lazy lists, off-isolate work | `flutter-dart-flutter-performance` |
| Writing `///` doc comments on the public surface | `flutter-dart-dartdoc-conventions` |
| Writing async code, guarding `context`/`mounted`, disposal | `flutter-dart-async-safety` |
| Modeling errors, `Result`/`Failure`, never-lose-data flows | `flutter-dart-error-handling-typed-results` |
| Writing unit/widget tests, setting up fakes | `flutter-dart-testing-strategy` |
| Writing golden, layout, RTL, or accessibility widget tests | `flutter-dart-widget-golden-and-a11y-testing` |
| Adding a Drift table, DAO, or `.watch` stream | `flutter-dart-persistence-drift` |
| Writing a forward-only schema migration | `flutter-dart-run-migration` |
| Exporting, backing up, sharing, importing, or restoring user data | `flutter-dart-data-export-and-restore` |
| Setting up `build_runner`, `build.yaml`, generated-code policy | `flutter-dart-codegen-and-toolchain` |
| Running codegen before analyze | `flutter-dart-run-codegen` |
| Writing the GitHub Actions CI pipeline and gates | `flutter-dart-ci-pipeline-and-gates` |
| Adding ARB strings, ICU plurals, RTL geometry | `flutter-dart-i18n-rtl-l10n` |
| Authoring `Semantics`, targets, traversal, text scaling | `flutter-dart-accessibility-as-code` |
| Modeling money, units, dates in a pure core | `flutter-dart-value-objects-money-and-units` |
| Building on-device reminders/notifications | `flutter-dart-local-notifications-scheduler` |
| Writing a `CustomPainter` + gesture hit-testing | `flutter-dart-custom-canvas-and-gestures` |
| Adding an animation, a haptic, a celebration, or a success/error moment | `flutter-dart-motion-and-haptics` |
| Generating content from a seed or date every device must reproduce identically | `flutter-dart-seeded-determinism-and-golden-vectors` |
| Adding ads, a rewarded earn loop, a paywall, or an entitlement gate | `flutter-dart-ads-and-iap-monetization` |
| Wiring a native channel or platform side effect | `flutter-dart-service-boundary-and-native` |
| Editing `pubspec`/lockfile, auditing a new dependency | `flutter-dart-dependency-hygiene` |
| Scaffolding a whole feature module end to end | `flutter-dart-scaffold-feature-module` |
| Structuring tokens Ã¢â€ â€™ theme Ã¢â€ â€™ components (no aesthetic values) | `flutter-dart-design-system-structure` |
| Re-baselining committed golden images | `flutter-dart-run-goldens-rebaseline` |
| Running the once-per-app design/QA review before release | `flutter-dart-design-review` |
| Cutting a release: versioning, signing, symbols, store declarations, rollout | `flutter-dart-release-and-store-shipping` |

## Recommended order when building a feature

1. **Model + pure functions** Ã¢â‚¬â€ immutable value types; total, clock-injected core Ã¢â€ â€™ `flutter-dart-dart3-idioms-and-coding-standards`, `flutter-dart-value-objects-money-and-units`
2. **Data layer** Ã¢â‚¬â€ repository = single source of truth / single write path; Drift table + DAO if persisted Ã¢â€ â€™ `flutter-dart-persistence-drift`, `flutter-dart-error-handling-typed-results`
3. **Service seams** Ã¢â‚¬â€ every side effect behind an injected interface Ã¢â€ â€™ `flutter-dart-service-boundary-and-native`
4. **ViewModel** Ã¢â‚¬â€ `Notifier`/`AsyncNotifier`, `family`/`autoDispose`, intent methods Ã¢â€ â€™ `flutter-dart-state-management-riverpod`
5. **View + widgets** Ã¢â‚¬â€ define the screen hierarchy and visual contract, then build dumb `ConsumerWidget` views from small `const` widget classes, forms, responsive layout, RTL-safe geometry, and the loading/empty/error states before the happy path is called done Ã¢â€ â€™ `flutter-dart-ui-ux`, `flutter-dart-widget-composition`, `flutter-dart-ui-states-and-feedback`, `flutter-dart-forms-and-input`, `flutter-dart-adaptive-layout`, `flutter-dart-i18n-rtl-l10n`, `flutter-dart-accessibility-as-code`
6. **Wire DI + routing** Ã¢â‚¬â€ providers overridden at the composition root; the feature route registers into the single `go_router` Ã¢â€ â€™ `flutter-dart-app-startup-and-bootstrap`, `flutter-dart-navigation-and-routing`, `flutter-dart-scaffold-feature-module`
7. **Docs + tests** Ã¢â‚¬â€ `///` on the public surface; core invariants + container/widget tests with fakes Ã¢â€ â€™ `flutter-dart-dartdoc-conventions`, `flutter-dart-testing-strategy`, `flutter-dart-widget-golden-and-a11y-testing`
8. **Profile, then the CI gate** Ã¢â‚¬â€ measure in profile mode; format/analyze/codegen/test green Ã¢â€ â€™ `flutter-dart-flutter-performance`, `flutter-dart-codegen-and-toolchain`, `flutter-dart-ci-pipeline-and-gates`
9. **Review, then ship** Ã¢â‚¬â€ one end-of-build design/QA pass, then the release artifact: versioning, signing, archived symbols, store declarations, staged rollout Ã¢â€ â€™ `flutter-dart-design-review`, `flutter-dart-release-and-store-shipping`

Throughout: `flutter-dart-naming-conventions` and `flutter-dart-lint-and-style-config` keep every line honest.

## Baseline project setup

```yaml
# analysis_options.yaml
include: package:very_good_analysis/analysis_options.yaml   # pin the version in pubspec
analyzer:
  language:
    strict-casts: true
    strict-raw-types: true
```

```bash
# The PR gate (mirror in CI Ã¢â‚¬â€ see flutter-dart-ci-pipeline-and-gates)
dart run build_runner build --delete-conflicting-outputs   # if the app uses codegen
dart format --set-exit-if-changed .
dart analyze --fatal-infos --fatal-warnings
flutter test
```

## The shape every feature repeats

```dart
// Repository = the SINGLE WRITE PATH: persist first, then observers re-emit.
class OrderRepository {
  OrderRepository(this._db, this._clock);
  final AppDatabase _db;
  final Clock _clock;

  /// The only route an order reaches storage. Returns a typed Result, never throws.
  Future<Result<void, PersistFailure>> place(OrderDraft draft) async {
    try {
      await _db.transaction(() async {
        await _db.orderDao.insert(draft.toRow(_clock.now())); // durable FIRST
      });
      return const Ok(null); // watchers over the DAO re-emit on commit
    } on DriftException catch (e, s) {
      return Err(PersistFailure.write(cause: e, stack: s));
    }
  }
}

// ViewModel = one StreamNotifier per screen; state tracks EVERY DAO emission.
// Riverpod 3.x: extend the unified base class, opt into autoDispose on the provider.
class OrderListNotifier extends StreamNotifier<List<Order>> {
  @override
  Stream<List<Order>> build() =>
      ref.watch(orderRepositoryProvider).recent(); // re-emits on every commit

  Future<void> place(OrderDraft draft) async {
    final result = await ref.read(orderRepositoryProvider).place(draft);
    switch (result) {
      case Ok():        break;            // the watched stream re-emits the new state
      case Err(:final failure): state = AsyncError(failure, StackTrace.current);
    }
  }
}

final orderListProvider =
    StreamNotifierProvider.autoDispose<OrderListNotifier, List<Order>>(
  OrderListNotifier.new,
);

// View = dumb ConsumerWidget: reads one notifier, renders, no logic.
class OrderListScreen extends ConsumerWidget {
  const OrderListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(orderListProvider).when(
      loading: () => const _OrdersSkeleton(),
      error: (e, _) => _RetryView(onRetry: () => ref.invalidate(orderListProvider)),
      data: (orders) => _OrderListView(orders: orders),
    );
  }
}
```

## Anti-patterns

- Data access or business logic inside a widget, a god-`build()`, or `_buildXxx()` helper methods Ã¢â‚¬â€ untestable and rebuild-unfriendly.
- `setState` for app/shared state; a mutable model edited by the UI Ã¢â‚¬â€ breaks the single owner + immutable-state rule.
- `get_it`/`package:provider`/legacy `StateProvider`/`StateNotifierProvider`/`ChangeNotifierProvider` Ã¢â‚¬â€ a second DI/state framework to reconcile.
- A widget or ViewModel writing a DAO directly, or "republish then persist" Ã¢â‚¬â€ bypasses the single write path and can expose half-written state.
- `DateTime.now()` in domain code Ã¢â‚¬â€ a non-deterministic dependency; inject a `Clock`.
- A swallowed error (`catch (_) {}`), an untyped exception leaking to the UI, or a fire-and-forget `Future` Ã¢â‚¬â€ silent failure no lint catches.
- Hardcoded left/right, a raw digit string, or a user-facing literal in a widget Ã¢â‚¬â€ breaks RTL and localization by construction.
- `!`/`late`/`dynamic` to dodge honest types; blanket `// ignore`; fighting `dart format` Ã¢â‚¬â€ hides the real defect.
- Optimizing without profiling, or profiling in debug mode Ã¢â‚¬â€ measures the wrong thing.

## Definition of done

- [ ] Code sits in the correct feature/layer; the dependency graph only points downward (rules 1, 6).
- [ ] The View is dumb; one `Notifier`/`AsyncNotifier` owns immutable state; no legacy provider or extra DI container (rules 2Ã¢â‚¬â€œ4).
- [ ] Every mutation goes through a repository's single write path Ã¢â‚¬â€ persist, then republish (rule 5).
- [ ] Models immutable with value equality; pure functions total; recoverable I/O is `Result` + sealed `Failure`, exhaustively switched; no swallowed errors (rule 7).
- [ ] Side effects are behind injected interfaces; "now" comes from a `Clock` (rule 8).
- [ ] Async is awaited/handled; `context`/`mounted` guarded after awaits; controllers and subscriptions disposed (rule 9).
- [ ] Units within limits; widget *classes* extracted; `const` applied; names carry role + units (rules 10Ã¢â‚¬â€œ11).
- [ ] RTL-safe geometry; strings in ARB; semantics labeled; text scaler not clamped (rule 12).
- [ ] Public surface has `///` docs; core invariants + container/widget tests with fakes pass (rule 13).
- [ ] `dart format` + `dart analyze --fatal-infos` clean on a pinned lint include (rule 14).
- [ ] The right specialized skill was consulted for the depth of the task.

## Related skills

Every skill in this table is a sibling; open the one the routing table points to. Start with `flutter-dart-flutter-architecture` for where code goes, `flutter-dart-state-management-riverpod` for how state flows, and `flutter-dart-error-handling-typed-results` for the `Result`/`Failure` spine.

## References

- Effective Dart Ã¢â‚¬â€ https://dart.dev/effective-dart
- Flutter architecture recommendations Ã¢â‚¬â€ https://docs.flutter.dev/app-architecture
- Riverpod Ã¢â‚¬â€ https://riverpod.dev
- very_good_analysis Ã¢â‚¬â€ https://pub.dev/packages/very_good_analysis
- Flutter internationalization Ã¢â‚¬â€ https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization

# AGENTS.md — Flutter / Dart Engineering Guidelines

## 1. Scope and priorities

These instructions apply to all human- and agent-authored changes in this repository. Follow more specific instructions in nested `AGENTS.md` files where applicable. Use the project's existing SDK constraints, architecture, conventions, and tooling unless the task explicitly authorizes changing them.

Treat MUST/MUST NOT as requirements and SHOULD as a default requiring justification to override. Prioritize correctness, security, accessibility, maintainability, and compatibility. Prefer simple, idiomatic, testable solutions over clever abstractions. Deliver the smallest coherent change that solves the actual problem. Do not treat this document as authorization to rewrite unrelated legacy code.

## 2. Agent workflow and change discipline

Before editing:

1. Read applicable repository instructions, `README.md`, `pubspec.yaml`, `analysis_options.yaml`, SDK pinning files, and relevant CI configuration.
2. Inspect the affected feature, its callers, existing tests, state-management patterns, and public contracts. Search for existing utilities and components before creating new ones.
3. Check the working tree (`git status --short`) if Git is available. Preserve unrelated and uncommitted user changes.
4. Identify the root cause, supported platforms, edge cases, and the smallest appropriate implementation. For nontrivial changes, identify the validation strategy before editing.

During implementation:

- Follow the current architecture; do not introduce a second state-management, routing, dependency-injection, or networking framework merely because it is familiar.
- Keep behavior changes, refactors, dependency upgrades, and mass formatting separate unless required by the task.
- Fix the underlying defect rather than masking it with delays, retries, forced rebuilds, blanket exception handlers, or analyzer suppression.
- Do not invent APIs, package versions, file paths, capabilities, test results, or platform behavior. Check the installed SDK and package APIs or official documentation.
- Do not overwrite user changes, reset branches, remove unrelated files, commit, push, publish, deploy, or perform destructive migrations without explicit authorization.
- Do not leave placeholders, fake production data, commented-out implementations, or unfinished TODOs as substitutes for requested behavior. Document intentional deferrals and why they exist.
- Do not manually modify generated files when their source of truth can be changed and regenerated. Follow repository conventions for committing generated outputs.

After editing, run the relevant verification commands in Section 20, inspect the diff, and report changes, tests actually run, unresolved issues, and any consequential assumptions. Never imply a command passed if it was not executed or did not succeed.

After every change to the app's code, assets or dependencies, MUST also build the app and open it, so the change can be seen running. Build for the host platform (on macOS: `flutter build macos --release`) after the checks above pass, then open the built app (on macOS: `open -n "build/macos/Build/Products/Release/ADB Dashboard.app"`). If the build fails, fix it and say so instead of opening an old build. Do not kill an instance the user already has running; stop only one that you started. Changes that touch no app code (for example, this file or the README) do not need a build. If the app's saved data was cleared for a fresh start, opening it uses up the first-launch state, so ask first.

## 3. Architecture and separation of concerns

For an existing application, preserve its architecture. For new features, prefer feature-oriented UI/data boundaries; add a domain layer only if justified.

Illustrative structure (not a mandatory migration):

```text
lib/
  main.dart
  app/
    app.dart
    router/
    theme/
    configuration/
  core/                      # Truly shared infrastructure and primitives
    errors/
    networking/
    logging/
  features/
    example/
      presentation/
        screens/
        widgets/
        state/
      domain/                # Optional: entities, policies, use cases, contracts
      data/                  # Repository implementations, DTOs, data sources
  shared/                    # Reusable UI and cross-feature utilities
  l10n/                      # Or the repository's existing ARB location
test/                        # Mirror lib/ where practical
integration_test/
```

- UI renders state and forwards user intent. Keep persistence, HTTP requests, platform calls, parsing, and business policy outside widget build methods.
- Controllers, ViewModels, notifiers, or BLoCs coordinate presentation state and actions. They delegate data access and reusable business logic rather than accumulating unrelated responsibilities.
- Repositories expose meaningful application data and coordinate sources, cache policy, and synchronization as appropriate. Services/data sources encapsulate external IO, SDKs, and platform integrations.
- Keep pure business logic independent of Flutter UI, `BuildContext`, and concrete infrastructure where practical. In a layered design with domain contracts, infrastructure implements those contracts; it must not reverse the dependency direction.
- Introduce interfaces at meaningful boundaries (IO, replaceable implementations, domain contracts, test seams), not for every class. Avoid pass-through layers that add no behavior, isolation, or useful contract.
- Use constructor injection for required dependencies. Assemble concrete implementations at an appropriate composition root or feature scope. Make ownership and lifetime explicit.
- Avoid circular imports, feature-to-feature imports of private implementation details, global mutable singletons, and catch-all `utils.dart`, `helpers.dart`, or `manager.dart` files.
- Share code only when it represents a genuine shared responsibility. Prefer local feature code over premature generalization. Avoid deep inheritance; favor composition.

## 4. File, class, and function organization

Optimize for cohesion, navigability, and clear ownership. Apply the following repository defaults to human-authored Dart code. These are project review thresholds, not official Flutter SDK limits. An existing stricter repository policy takes precedence.

| Unit | Preferred size | Review required | Exception required |
| --- | --- | --- | --- |
| Source line | Up to 80 characters | Above 80 | Only justified unbreakable content |
| Dart source file | 100–300 lines | Above 400 lines | Above 500 lines |
| Class | Up to 200 lines | Above 200 lines | Above 300 lines |
| Function/method | Up to 40 lines | Above 40 lines | Above 60 lines |
| Widget `build()` method | Up to 60 lines | Above 60 lines | Above 100 lines |
| Control-flow nesting | Up to 3 levels | Above 3 levels | Above 4 levels |

- Count physical lines after formatting, including comments and blank lines; count a class or method from its declaration to its closing delimiter. Measure control-flow nesting separately from declarative widget composition.
- MUST review new or substantially changed code that exceeds a review threshold. MUST split code beyond the exception threshold unless a cohesive, documented reason makes splitting worse. Explain the exception in the handoff; follow any existing CI allowlist policy.
- Do not grow an already oversized file or method without checking whether the new responsibility can be extracted. Do not rewrite unrelated legacy code merely to meet a numerical threshold; report affected legacy violations and avoid worsening them where feasible.
- Extract by responsibility, lifecycle, and ownership rather than splitting every N lines. Generated files, declarative configuration, exhaustive mappings, test fixtures, and cohesive algorithms may legitimately exceed size thresholds. Generated code is not manually reformatted or split.
- Keep closely related small private types and helpers together. Do not require one file per trivial widget or class. No minimum file length is enforced.
- Prefer private widget classes for independently meaningful UI sections; use separate files when the extracted component is complex, independently testable, or reused. Simple local helper methods are acceptable when they do not obscure behavior or rebuild boundaries.
- Split large screens into content sections, dialogs, controls, and state holders as needed. Split logic away from rendering before merely moving widget code around.
- Use guard clauses and well-named intermediate values to reduce nesting. Avoid boolean parameter combinations that encode multiple behaviors; prefer a meaningful enum, state type, or separate operations.
- Never game limits by removing useful comments, compressing multiple statements, moving logic to giant helper files, introducing artificial `part` files, or creating pass-through wrappers. The resulting code must be easier to understand and test.
- Standard Dart lints enforce style and selected correctness checks, not all file/class/function size or complexity budgets. Use existing repository metrics tooling, custom analyzer rules, or a CI size check when available. For new enforcement, use syntax-aware analysis for declaration lengths and nesting rather than regex-based guesses; keep generated and explicitly approved exceptions separate. Do not add a metrics dependency without authorization.

## 5. Dart naming, style, and formatting

- Remove unused code and imports. Use interpolation, guard clauses, and collection literals when clearer; avoid dense expressions.

- Use `UpperCamelCase` for types and extensions; `lowerCamelCase` for variables, functions, methods, enum values, and constants; `lowercase_with_underscores` for files, directories, libraries, and import prefixes.
- Use leading `_` for private declarations. Do not make an implementation public merely to test it; test through its public behavior or extract a meaningful boundary.
- Choose names that express domain meaning. Use positive boolean names such as `isLoading`, `hasPermission`, and `canSubmit`. Prefer explicit units when they matter (`timeoutMs`, `distanceMeters`). Avoid redundant type suffixes and unexplained abbreviations.
- Use `dart format` as the source of truth. Respect the repository's formatter configuration; do not manually align whitespace or format entire unrelated directories as a side effect.
- Default to an 80-character line width, including indentation and comments, unless the repository explicitly selects another width. Configure `formatter.page_width: 80` on supported SDKs and enable `lines_longer_than_80_chars` for the 80-column policy. The formatter is not a hard line-length validator; the lint covers additional cases.
- Wrap long comments and documentation at the configured width. Break long ordinary string literals into adjacent literals only when the runtime value remains identical, including whitespace. Prefer localized strings for user-facing content. URLs, paths, required identifiers, and semantically significant multiline strings may warrant exceptions; preserve exact content and follow the lint's documented exceptions.
- Never disable formatting for readability preferences, manually pack statements into one line, or shorten meaningful names solely to satisfy a metric. Use trailing commas according to the pinned formatter's behavior. Preserve an existing intentional formatter override; do not introduce per-file overrides to evade policy.
- Group imports in Dart SDK, package, and relative sections, following existing lint rules for ordering. Use one consistent intra-package import convention. Never import another package's `lib/src/` internals.

## 6. Type safety, null safety, and immutability

- Use meaningful named parameters, `required` where necessary, and named types for domain invariants.

- Use sound null safety. Declare nullable types only when absence is a valid state, and handle absence explicitly. Do not use `!`, `late`, unchecked casts, or dummy defaults to silence a type error.
- Use `final` for bindings not reassigned and `const` for compile-time values and eligible widgets. Remember that a final reference does not make its object or collection immutable.
- Prefer immutable domain models and published UI state. Defensively copy collections when needed; expose unmodifiable collections when callers must not mutate them. Avoid mutating state in place when observers rely on replacement or equality.
- Use explicit parameter, return, field, and generic types at public or important architectural boundaries. Allow inference for obvious local values. Avoid `dynamic` and raw generics in application logic.
- Use `Object?` for unknown external values, then validate and narrow them. Restrict unavoidable `dynamic` to interoperating boundaries, such as raw JSON or plugin APIs.
- Prefer enums for finite categories and sealed types for mutually exclusive states or results when supported by the pinned SDK. Use exhaustive switches where practical. Do not add a wildcard solely to hide a missing case.
- Provide consistent value equality and `hashCode` where equality matters. Preserve equality semantics when changing models. Use existing serialization and immutable model tooling rather than introducing redundant generators.

## 7. State management and data flow

- Never retain `BuildContext` in long-lived state objects or repositories.

- Use the repository's existing mechanism (Riverpod, BLoC/Cubit, Provider, ChangeNotifier, ValueNotifier, or equivalent). Keep ephemeral state local when it is only relevant to one widget subtree.
- Give each piece of state a clear owner and a single authoritative source. Derive computed values rather than maintaining redundant synchronized copies.
- Model initial, loading, success, empty, and failure states where applicable; represent refreshing, submitting, pagination, or stale data separately when they have distinct UI semantics. Avoid contradictory flags such as loading and completed without an explicit invariant.
- Keep state transitions predictable, observable, and testable. Prefer immutable state snapshots and explicit actions over arbitrary public field mutation.
- Separate persistent render state from one-time effects (navigation, dialogs, snackbars). Do not trigger effects on every rebuild. Use the framework's intended listener/effect mechanism or an explicit user action.
- Scope subscriptions and providers to the smallest useful boundary. Select only the state a widget needs when the chosen framework supports it. Avoid listening to an entire application state for one property.
- Handle concurrent operations intentionally: prevent unintended duplicate submissions, reject stale responses, and choose cancellation, sequencing, deduplication, or latest-wins semantics according to the operation.

## 8. Flutter widget and UI implementation

- Prefer `StatelessWidget` when local mutable lifecycle state is not needed. Use `StatefulWidget` for legitimate ephemeral state, controller ownership, and lifecycle management. Do not move trivial UI state into global state just to avoid a stateful widget.
- Declare immutable widget configuration as final fields. Supply a `const` constructor when possible and forward `key` using the project's supported Dart syntax.
- Keep `build()` declarative and free of application side effects. Do not perform HTTP calls, storage writes, navigation, controller creation, subscription registration, analytics, or state mutation as a consequence of a normal rebuild.
- Start one-time work in an appropriate lifecycle hook or state owner. React to changing widget inputs in `didUpdateWidget` or the corresponding framework mechanism. When inherited dependencies are required, use the appropriate dependency lifecycle rather than accessing them too early.
- Use stable semantic keys for reorderable/stateful list items and identity-sensitive widgets. Avoid unnecessary `GlobalKey`s and never create a new `UniqueKey` on every rebuild to repair state problems.
- Use `Theme.of(context)`, `ColorScheme`, `TextTheme`, existing tokens, and reusable components. Avoid duplicating hard-coded colors, typography, spacing, shadows, and radii. Introduce new tokens only for meaningful repeated concepts.
- Prefer constraints-aware layouts (`LayoutBuilder`, flex widgets, sensible width limits) over device-specific magic dimensions. Account for safe areas, keyboard insets, orientation, split screen, desktop resizing, RTL, and large text.
- Provide deliberate loading, empty, error, retry, disabled, and success experiences. Preserve user input and focus on recoverable failures. Avoid layout jumps when content changes unless intentional.

## 9. Lifecycle and resource ownership

The code that creates a disposable resource owns its cleanup unless ownership is explicitly transferred.

- Dispose owned text, focus, scroll, animation, and other controllers; close owned streams/sinks and sockets; cancel timers, subscriptions, and observers. Use the correct lifecycle API for the chosen framework.
- Do not dispose resources injected by another owner unless the contract explicitly transfers ownership. Document shared resource lifetime where it is not obvious.
- Do not call `setState()` after disposal. After an async gap, check `mounted` or `context.mounted` as appropriate before using widget state or context. Checking mounted does not replace cancellation or cleanup.
- Keep the `setState` callback synchronous and limit it to the state mutation itself. Perform async work outside the callback.
- When inputs or dependencies change, detach obsolete listeners and attach new ones safely. Avoid repeated registrations across rebuilds or dependency changes.
- Handle app backgrounding, foregrounding, window lifecycle, and interruptions when the feature requires it. Release or pause sensitive/expensive resources according to explicit ownership and product policy.

## 10. Async programming, streams, and isolates

- Prefer `async`/`await` for sequential IO. Await futures whose results or failures affect the current operation. Use `Future<void>` for asynchronous operations without results; avoid `async void` where the callback contract allows a future.
- Use `unawaited()` only for intentional fire-and-forget work with an explicit error-handling strategy and no requirement to await completion. It does not handle failures itself.
- Use `Future.wait` for independent operations when concurrency is appropriate. Do not parallelize operations with ordering or transaction dependencies, or start unbounded batches.
- Make timeouts, cancellation, retry policies, backpressure, and ordering explicit where relevant. A future timing out does not necessarily stop the underlying operation; cancel through a supported mechanism when necessary.
- Prevent stale async results from overwriting new state using cancellation, generation tokens, request identity, or another appropriate mechanism. Check validity before publishing results.
- Avoid constructing a new future or stream in every build when using `FutureBuilder` or `StreamBuilder`; obtain it in a suitable lifecycle or state owner.
- Keep CPU-heavy parsing, image processing, and expensive computation off the UI isolate when measurement justifies it. Use supported isolate APIs, `compute`, or a worker strategy, considering serialization overhead and platform differences (Flutter web does not gain a separate isolate from `compute`).

## 11. Error handling, validation, and logging

- Assertions are developer checks, not release-mode validation or authorization.

- Validate untrusted input at boundaries (network payloads, user input, deep links, files, platform messages). UI validation improves UX; security and business invariants must also be enforced at their authoritative boundary.
- Distinguish expected failures (offline, permission denied, invalid input, expired session, not found) from unexpected programming errors. Use the project's established exceptions or typed result mechanism consistently.
- Catch specific expected exceptions where the code can recover, translate, or add context. Preserve the original cause and stack trace; use `rethrow` when propagating the same exception. Avoid swallowing errors or returning misleading success values.
- Catch broadly only at appropriate reporting, isolation, or recovery boundaries; preserve diagnostic information and do not hide defects. Clean up resources in `finally` where appropriate.
- Map technical failures to actionable, localized UI messages. Do not expose raw stack traces, server internals, or sensitive data to users.
- Use the established structured logging and crash-reporting mechanisms. No stray `print()` calls in production paths. Include useful operation context and safe identifiers; never log credentials, tokens, personal content, or full sensitive request bodies.

## 12. Networking, storage, and offline behavior

- Coordinate token refresh; avoid refresh storms. Define timestamp/time-zone and numeric precision semantics at boundaries.

- Centralize HTTP configuration, timeouts, authentication, and error translation in the existing networking layer. Keep endpoint details out of widgets.
- Use typed DTOs or validated parsing at transport boundaries. Handle absent fields, invalid types, unknown enum values, malformed JSON, and non-success HTTP responses according to the API contract.
- Use TLS and normal certificate/hostname validation. Never disable certificate verification, accept every certificate, or downgrade to cleartext to make a connection work.
- Retry only suitable transient failures with a bounded policy and backoff (with jitter where appropriate). Respect rate limits and `Retry-After`. Do not blindly retry non-idempotent writes; use explicit idempotency mechanisms where available.
- Define cache ownership, freshness, invalidation, offline behavior, and conflict handling according to feature requirements. Never silently treat stale data as freshly verified. Do not add a database or offline sync system without a real requirement.
- Store preferences in appropriate preference storage; structured persistent data in the existing database/storage layer; credentials using platform-appropriate secure storage. Do not treat ordinary preferences or local browser storage as a secure vault.
- Make schema migrations explicit and test upgrades from supported previous versions. Avoid destructive fallback migrations that erase user data unless explicitly approved and justified.

## 13. Security and privacy

- Keep mock accounts, test endpoints, and insecure debug flags out of release builds.

- Never hardcode or commit secrets, signing keys, access tokens, private certificates, production credentials, or sensitive fixtures. Do not print them in agent output. Client-bundled `.env` files and `--dart-define` values are not secret storage.
- Keep privileged API keys and security-sensitive enforcement on a trusted backend. Client checks are UX safeguards, not authorization controls.
- Request only necessary platform permissions, at a meaningful time, with clear user-facing purpose. Handle denial, restriction, and revocation without crashing or repeatedly nagging.
- Validate deep-link schemes/hosts/paths, external URLs, native messages, and file destinations. Avoid arbitrary URL execution, unsafe WebView bridges, path traversal, and injection via untrusted inputs. Parameterize database queries.
- Use established, reviewed cryptographic libraries and OS facilities; do not implement custom cryptography or invent security protocols.
- Minimize collection, persistence, and transfer of sensitive information. Respect consent, retention, and deletion requirements. Avoid adding analytics or third-party tracking without authorization.

## 14. Performance and resource efficiency

- Measure before optimizing. Use Flutter DevTools, profile builds, representative data, and supported target devices. Do not infer release performance solely from debug behavior.
- Reduce unnecessary rebuild scope with local state, selectors, and stable/const subtrees where useful. Do not cache widgets or add manual memoization indiscriminately.
- Use lazy builders/slivers for long or unbounded collections. Avoid building an entire large list up front, unnecessary nested scrolling, and expensive `shrinkWrap` layouts when a bounded or sliver layout is suitable.
- Keep expensive computation, parsing, sorting, filtering, and IO out of repeated build/layout paths. Cache derived data only when invalidation is well defined.
- Size and decode images appropriately for their display usage and platform capabilities. Bound caches and pagination; avoid retaining large byte buffers and unbounded histories.
- Be cautious with intrinsic measurements, frequent opacity layers, clipping, blur, offscreen rendering, and unnecessary compositing. Optimize them based on profiling rather than blanket prohibition.
- Use `RepaintBoundary` selectively for measured repaint isolation; excessive boundaries can cost memory and compositing work. Prefer efficient animations and limit their rebuild/repaint scope.

## 15. Accessibility, localization, and responsiveness

- Never rely on color alone to convey meaning.

- Accessibility is part of acceptance criteria, not optional polish. Use standard accessible widgets and provide semantic labels for meaningful custom controls, icons, and images. Exclude purely decorative semantics where appropriate.
- Maintain readable contrast, visible focus, logical traversal order, keyboard operability, screen-reader behavior, and adequate touch targets (use at least 48 logical pixels for Material touch targets where practical; respect platform guidance).
- Respect user text scaling, reduced-motion preferences, high-contrast settings where supported, and system theme. Do not globally clamp text scaling or disable accessibility settings to fix layout overflow.
- Use the existing localization system for all new user-facing text, including semantics, error messages, and tooltips. Do not concatenate translatable phrases; use placeholders and locale-aware pluralization/formatting.
- Use directional padding/alignment where appropriate. Test long translations, RTL layouts, large text, and narrow/wide viewport sizes for affected UI. Format numbers, currencies, and dates according to locale and product semantics.

## 16. Platform compatibility and navigation

- Respect the application's declared support matrix. Do not assume a feature works on Android, iOS, web, Windows, macOS, or Linux merely because it compiles on one target.
- Isolate platform-specific APIs behind appropriate adapters or conditional imports. Use compile-time-safe boundaries; a runtime `kIsWeb` check alone does not make unsupported imports safe.
- Check plugin support, minimum OS/API levels, permission declarations, entitlements, manifests, and build configuration when modifying native integration. Handle missing or unsupported capabilities explicitly.
- Keep platform channels typed where practical, validate incoming values, handle native errors, and preserve compatible channel contracts. Prefer an existing typed channel solution if the project uses one.
- Use the existing navigation approach consistently. Keep route definitions and guards in the established routing layer. Validate deep links and route parameters; make authentication redirects and back behavior predictable.
- Handle browser history, system back, restoration, app resume, and unsaved changes when relevant. Avoid duplicate navigation from repeated events. Check context validity after async gaps.

## 17. Dependencies, SDKs, and code generation

- Check `pubspec.yaml`, resolved dependencies, and SDK pinning before selecting APIs. Use the pinned Flutter/Dart toolchain (FVM, mise, or repository scripts if configured) rather than silently switching versions.
- Prefer SDK capabilities and existing dependencies when sufficient. New packages must solve a real problem and be evaluated for maintenance, compatibility, platform support, license, security, and transitive cost.
- Use appropriate version constraints consistent with project policy. Do not upgrade unrelated packages, override resolution, change minimum platform/SDK versions, or switch to prerelease packages without a task-specific justification and authorization for breaking changes.
- For Flutter applications, keep `pubspec.lock` versioned and review intentional resolution changes. For reusable packages, follow the repository's package lockfile policy and supported version ranges.
- Do not hand-edit generated code or run a generator with destructive/conflicting-output flags without checking what will be replaced. Review generated changes and retain only intended outputs.

## 18. Testing strategy and regression prevention

Add or update tests for meaningful behavior changes and bug fixes. A bug fix should have a regression test when feasible; if it cannot be automated, explain why and give reproducible manual verification steps.

- **Unit tests:** pure logic, validation, state transitions, repositories, services, mapping, retry and cache policies, error translation, and concurrency semantics.
- **Widget tests:** visible rendering, user interactions, forms, loading/empty/error states, navigation behavior, accessibility, and responsive layout where relevant.
- **Integration tests:** critical end-to-end journeys and platform/IO behavior not adequately covered at lower levels. Use representative supported targets for native integrations.
- **Golden tests:** use when the project already relies on visual regression tests or the feature warrants them. Stabilize fonts, surface sizes, themes, and locale. Never regenerate baselines just to conceal unintended changes.
- Prefer deterministic fakes or small mocks at external boundaries. Inject clocks, IO, and randomness as needed. Do not use real production services, credentials, wall-clock sleeps, or external network access in ordinary unit/widget tests.
- Test boundary conditions and failures, not only the happy path: null/empty input, malformed data, permission denial, network loss, duplicate taps, stale responses, rapid state changes, and disposal during pending work when relevant.
- Avoid testing private implementation details, over-mocking internals, fragile widget-tree assumptions, and meaningless coverage assertions. Assert observable contracts and user behavior.
- Use `pump` with explicit durations or `pumpAndSettle` only when the UI will settle; perpetual animations can make the latter time out. Control async work deterministically rather than adding arbitrary waits.

## 19. Documentation and public API compatibility

- Explain why, not what, in comments; update relevant README, changelog and migration notes.

- Write `///` documentation for non-obvious public APIs, complex invariants, ownership/lifetime, errors, side effects, units, and concurrency expectations. Use Dartdoc references (`[Type]`, `[member]`) where helpful.
- Preserve existing public APIs, wire formats, persistence semantics, route contracts, and supported behavior unless the requested change requires breaking them. Document intentional compatibility changes and migration steps.

## 20. Static analysis, formatting, and verification

Use the repository's scripts and CI configuration as the canonical commands. For a conventional Flutter app, typical checks are:

```bash
# Inspect environment and working tree when available.
flutter --version
git status --short

# Resolve packages when required (use the project's pinned toolchain).
flutter pub get

# Format edited Dart files; substitute the actual paths.
dart format lib/path/to/changed_file.dart test/path/to/changed_file_test.dart

# Verify formatting for applicable tracked source directories.
dart format --output=none --set-exit-if-changed lib test

# Static analysis and tests.
flutter analyze --fatal-infos --fatal-warnings
flutter test

# Optional targeted checks; substitute real paths and supported targets.
flutter test test/features/example/example_test.dart
flutter test integration_test -d <device-id>

# Only when used by this repository:
dart run build_runner build
flutter gen-l10n

# Inspect the final patch.
git diff --check
git diff --stat
```

- Replace example paths and device IDs with real targets; skip irrelevant commands and run generation before analysis. For pure Dart packages use `dart pub get`, `dart analyze`, and `dart test`.
- Run a relevant build or smoke test for changed platform code, dependencies, assets, routes, and release-sensitive behavior when the environment permits. Do not imply that a successful Android build proves iOS/web compatibility.
### 20.1 Linting and analyzer policy

- Use the repository's established lint baseline, normally `flutter_lints` for Flutter applications or `lints/recommended.yaml` for pure Dart packages. Keep `analysis_options.yaml` at the appropriate package root and respect package-specific overrides in a monorepo.
- MUST NOT introduce analyzer errors, warnings, informational lint findings, or formatting failures. In a clean repository, CI MUST fail on all analyzer severities. For legacy repositories, distinguish baseline findings from new findings and do not claim the repository is clean when it is not. Do not change diagnostic severity merely to make a build pass.
- Prefer strict casts, inference, and raw-type checking for new projects. Resolve type problems at the source instead of using `dynamic`, unchecked casts, null assertions, or broad exclusions as workarounds.
- Treat lint findings as design feedback: fix ownership and lifecycle issues, await or explicitly handle asynchronous work, use safe types, and simplify unreadable code. A lint-clean result does not substitute for tests or review.
- Do not weaken `analysis_options.yaml`, suppress a diagnostic, exclude handwritten source, add broad `ignore_for_file`, or bypass CI to hide a defect. A narrow `// ignore: diagnostic_name` is acceptable only for a genuine false positive or unavoidable interoperability requirement, with an adjacent explanation. Do not suppress correctness or security findings just to achieve zero diagnostics.
- Exclude generated outputs only under an established generator/repository policy, using precise patterns. Do not exclude test, feature, or platform-facing handwritten code. Exclusions do not excuse generated code from compiling or passing relevant tests.
- Use `dart fix --dry-run` to inspect automated suggestions. Do not run repository-wide `dart fix --apply` or bulk formatting unless the task authorizes it; apply only relevant fixes and review their behavior and diff.
- Prefer a single consistent rule set over contradictory or redundant style packages. Check rule names, stability, compatibility, and options against the pinned SDK. Retain existing import conventions rather than enabling competing import rules.

### 20.2 Recommended strict analysis_options.yaml

For a new Flutter repository or an explicitly requested lint-hardening change, use the following as a starting point. Install a compatible `flutter_lints` development dependency if needed. Merge rather than overwrite existing configuration; verify all rules and formatter options against the pinned SDK. For a width other than 80, omit the fixed-width lint and use the repository's matching enforcement instead.

```yaml
include: package:flutter_lints/flutter.yaml

formatter:
  page_width: 80

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true

linter:
  rules:
    # Readability and maintainability
    lines_longer_than_80_chars: true
    always_declare_return_types: true
    avoid_multiple_declarations_per_line: true
    directives_ordering: true
    prefer_final_locals: true
    prefer_single_quotes: true
    curly_braces_in_flow_control_structures: true

    # Type safety and correctness
    avoid_dynamic_calls: true
    avoid_returning_null_for_void: true
    exhaustive_cases: true
    only_throw_errors: true

    # Async and resource ownership
    await_only_futures: true
    cancel_subscriptions: true
    close_sinks: true
    discarded_futures: true
    unawaited_futures: true

    # Flutter and production quality
    avoid_print: true
    avoid_unnecessary_containers: true
    prefer_const_constructors: true
    prefer_const_declarations: true
    prefer_const_literals_to_create_immutables: true
    sized_box_for_whitespace: true
    use_build_context_synchronously: true
    use_key_in_widget_constructors: true
```

- Some rules are already inherited from `flutter_lints`; explicit entries document policy. The exact inherited set varies with the dependency version. Strict options can expose real issues in older code; introduce them intentionally, not as a side effect of a feature task. Use the SDK-supported formatter configuration for older toolchains.
- The 80-column rule is fixed, not a configurable max-line-length lint. Source-file, declaration-length, and nesting limits in Section 4 are separate maintainability requirements and need review or dedicated tooling to enforce.

### 20.3 CI quality gates

- Run the pinned toolchain, resolve dependencies, and perform required generation before verification. CI must check formatting without writing files, run analysis with fatal warnings and infos, and run relevant tests. Include integration tests and target builds in appropriate jobs.
- Format-check all applicable source directories, including `integration_test/` when present, or use the repository's explicit handwritten-source list. Respect deliberate generator formatting policies without hiding ordinary source. Do not assume every project has `lib/`, `test/`, and `integration_test/`.
- Fail CI on nonzero verification exit codes; never append `|| true`, silently discard diagnostics, or bypass a failing check. When a line-size or complexity gate exists, run it as well and report any approved exceptions.
- Use the repository's existing CI and pre-commit tooling. Local pre-commit hooks are useful but do not replace CI. Do not install hooks or introduce new CI dependencies without authorization.
- If tools, dependencies, credentials, devices, network, or platform SDKs are unavailable, run the checks that are possible and state exactly what remains unverified. Do not fabricate output or mark an unverified task complete.

## 21. Definition of done and agent handoff

Before finishing, verify the following for the affected scope:

- [ ] The requested behavior is implemented and root cause addressed.
- [ ] Existing architecture, SDK constraints, API contracts, and unrelated user changes are respected.
- [ ] New code is readable, cohesive, typed, and free of unnecessary abstractions and dead code; source lines and declaration sizes meet Section 4 or have documented exceptions.
- [ ] State ownership, async races, error paths, and resource cleanup are handled.
- [ ] Security, privacy, accessibility, localization, and supported platforms were considered where relevant.
- [ ] Relevant tests were added or updated; formatting, fatal-info/fatal-warning analysis, tests, and appropriate build/size checks were run where possible. No new lint findings or undocumented suppressions remain.
- [ ] The diff contains no unintended generated outputs, dependency changes, secrets, or unrelated formatting.
- [ ] Documentation and migration notes are updated where necessary.

In the final handoff, summarize the changes and why, identify relevant files, list verification commands and their actual results, and disclose unresolved failures, limitations, or assumptions. Keep the handoff proportionate to the task; do not claim full platform or release validation without evidence.

## 22. Authoritative references

Use the documentation for the repository's supported Flutter/Dart versions when APIs differ. The following are starting points, not permission to migrate the project or override its explicit conventions.

- Effective Dart: https://dart.dev/effective-dart
- Dart static analysis: https://dart.dev/tools/analysis
- Dart linter rules: https://dart.dev/tools/linter-rules
- Dart formatter: https://dart.dev/tools/dart-format
- 80-character lint: https://dart.dev/tools/linter-rules/lines_longer_than_80_chars
- Flutter application architecture: https://docs.flutter.dev/app-architecture
- Flutter architecture recommendations: https://docs.flutter.dev/app-architecture/recommendations
- Flutter performance practices: https://docs.flutter.dev/perf/best-practices
- Flutter testing: https://docs.flutter.dev/testing/overview
- Flutter accessibility: https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility
- Flutter internationalization: https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization
- Flutter AI tooling: https://docs.flutter.dev/ai/get-started

## 23. Git Workflows
- Make sure you don't add yourself as co-author.
- A sample commit message would look like this: "    telecom: system call log: keep Viora's calls out of the phone app
    
    Why: every connected call was written into the phone's call log, so rooms
    showed up in the Phone app.
    
    What changed:
    - Finished calls are no longer written there, and the WRITE_CALL_LOG
      permission is gone with its Settings row, banner and request.
    - Telecom calls set isLogExcluded, honoured from Android 16.1, in place
      of deleting the entry afterwards.
    - The first-visit card of recent calls only explains transcripts.
    
    Tested: standardDebug build, checks and unit tests; tried on a device.
    Older Android and Android Auto were not checked."
    
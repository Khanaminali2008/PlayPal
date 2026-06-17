# PlayPal — Coding Rules

These rules are **mandatory**. Every file generated for this project must follow them.

---

## 1. Architecture — Feature-First Clean Architecture

Every feature lives under `lib/features/<feature_name>/` and is split into three layers:

```
lib/features/<feature>/
  ├── data/
  │   ├── datasources/       # Remote (Supabase) and local data sources
  │   ├── models/            # DTOs — JSON serialization/deserialization
  │   └── repositories/      # Concrete implementations of domain repositories
  ├── domain/
  │   ├── entities/          # Pure Dart business objects (no JSON logic)
  │   ├── repositories/      # Abstract repository interfaces
  │   └── usecases/          # Single-responsibility use case classes
  └── presentation/
      ├── screens/           # Full-page screen widgets
      ├── widgets/           # Feature-scoped reusable widgets
      └── providers/         # Riverpod providers (StateNotifier / AsyncNotifier)
```

### Shared & Core
- `lib/core/` — infrastructure: errors, extensions, network, storage, utils, validators, base widgets
- `lib/shared/` — cross-feature: enums, shared models, shared providers, shared widgets
- `lib/app/` — application setup: app.dart, router.dart, routes.dart, theme.dart, constants.dart, env.dart

---

## 2. Naming Conventions

| Item | Convention | Example |
|---|---|---|
| Files | `snake_case.dart` | `venue_card.dart` |
| Classes | `PascalCase` | `VenueCard` |
| Variables / params | `camelCase` | `venueId` |
| Constants | `camelCase` inside `const` class | `AppConstants.spacingMd` |
| Riverpod providers | `camelCase` + `Provider` suffix | `venueListProvider` |
| Use cases | `PascalCase` + `UseCase` suffix | `GetVenueListUseCase` |
| Repositories (abstract) | `PascalCase` + `Repository` suffix | `VenueRepository` |
| Repositories (impl) | `PascalCase` + `RepositoryImpl` suffix | `VenueRepositoryImpl` |
| Entities | `PascalCase` + no suffix | `Venue` |
| DTOs / Models | `PascalCase` + `Model` suffix | `VenueModel` |
| Screens | `PascalCase` + `Screen` suffix | `VenueListScreen` |
| Providers file | `snake_case_provider.dart` | `venue_provider.dart` |
| Enums | `PascalCase` for type, `camelCase` for values | `BookingStatus.pending` |
| Route paths | lowercase with hyphens | `/owner-dashboard` |

---

## 3. Dart & Flutter Code Style

- Always declare return types on all functions and methods.
- Prefer `const` constructors everywhere possible.
- Use `super.key` pattern for widget constructors: `const MyWidget({super.key})`.
- Use `super` parameters instead of explicit `this.field` where possible.
- Never use `dynamic` unless absolutely unavoidable — prefer explicit types.
- Avoid `print()` — use `debugPrint()` only, or a logger service.
- Always use named parameters for widget constructors with more than one param.
- Never put business logic inside widgets or screen files.
- Screens only call provider methods and render state.

---

## 4. State Management (Riverpod)

- Use `AsyncNotifier` for async operations (data loading, mutations).
- Use `Notifier` for synchronous state.
- Use `Provider` for read-only derived/computed state.
- Use `StreamProvider` for real-time Supabase subscriptions.
- Providers must be defined in `presentation/providers/` of their feature.
- Shared/global providers live in `lib/shared/providers/`.
- Always use `ref.watch` inside `build`, `ref.read` inside callbacks.
- Never put `ref.watch` inside callbacks, event handlers, or futures.

---

## 5. Routing (GoRouter)

- All route path strings are defined as `static const` in `lib/app/routes.dart`.
- The `GoRouter` instance is defined in `lib/app/router.dart`.
- Use `ShellRoute` for layouts with persistent navigation (bottom nav bar).
- Route guards (auth redirects) are implemented using `redirect` in GoRouter.
- Navigation always uses `context.go()`, `context.push()` — never `Navigator.push()`.

---

## 6. Error Handling

- Use sealed `Failure` classes from `lib/core/errors/failures.dart`.
- Repository methods return `Either<Failure, T>` (or `AsyncValue<T>` via Riverpod).
- Never swallow exceptions silently — always propagate or log them.
- Display user-friendly error messages in the UI via `AsyncValue.error`.

---

## 7. File & Folder Rules

- One class per file.
- Barrel exports (`index.dart`) are allowed only at the feature level, not inside sub-layers.
- Do not create files that are not needed yet — generate only what the prompt requires.
- Always add a `// ignore_for_file:` comment if a lint suppression is absolutely required.

---

## 8. Asset & Theme Rules

- Colors are never hardcoded inline — always reference `Theme.of(context).colorScheme.*`.
- Spacing uses values from `AppConstants` — never hardcoded pixel values.
- Text styles come from `Theme.of(context).textTheme.*` — never inline `TextStyle`.
- All assets are declared in `pubspec.yaml` before use.
- SVG icons use `flutter_svg`. PNG/JPEG use `cached_network_image` for remote images.

---

## 9. Supabase Rules

- The Supabase client is accessed only through `lib/shared/providers/supabase_provider.dart`.
- All Supabase queries live in `data/datasources/` — never in providers or screens.
- Row-Level Security (RLS) is enforced at the database level.
- Auth state is observed via `supabase.auth.onAuthStateChange` stream.

---

## 10. What NOT to Do

- ❌ No business logic in widgets or screens
- ❌ No hardcoded strings visible to users (use constants or l10n)
- ❌ No `BuildContext` usage across async gaps without `mounted` check
- ❌ No `setState` — all state goes through Riverpod
- ❌ No direct `Supabase.instance.client` calls outside datasources
- ❌ No `Navigator.push` — always use GoRouter
- ❌ No `dynamic` types without a comment justifying it
- ❌ No generating code beyond what the current prompt requests

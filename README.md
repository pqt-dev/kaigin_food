# Kaigin Food

**Kaigin Food** is a home-food ordering app for the Vietnamese market — order
freshly cooked meals from home kitchens near you, priced in VND (₫). Built on
Clean Architecture with BLoC/Cubit, dependency injection (`get_it` +
`injectable`), routing (`go_router`), and localization (`easy_localization`;
follows the device language), generated from the
[flutter-clean-bloc-skeleton](../flutter-clean-bloc-skeleton).

> Package `kaiginfood` · bundle id `com.kaiginfood.app`.

> The data layer is backed by **in-memory mocks** (`*_datasource_mock.dart`,
> `*_datasource_local.dart`) — no live backend. Swap a mock for a remote
> datasource (using the existing `ApiClient`) without touching the domain or
> presentation layers.

## Architecture

```
lib/
├── core/            # Config, constants, DI, SessionManager (router gate)
├── data/            # Datasources (mock/local), models, mappers, repo impls
├── domain/          # Entities, repository contracts, use cases, Result/AppError
└── presentation/    # Features, routing, theme, shared widgets
```

Every feature flows **UseCase → Repository → Datasource**, blocs inject a
UseCase (never a repository), and results cross layers as `Result<T>` /
`AppError` (never thrown exceptions). See `CLAUDE.md` for the full conventions.

## Features implemented (vertical slice)

| Flow             | Layers                                                        |
| ---------------- | ------------------------------------------------------------- |
| **Onboarding**   | 3-page intro, "seen" flag persisted (`OnboardingRepository`)  |
| **Auth**         | Login / Sign-up / OTP verify, session persisted; router-gated |
| **Home**         | Nearby kitchens list (`HomeCubit`), category chips, search UI |
| **Kitchen menu** | Kitchen detail + menu tabs, add-to-cart steppers              |
| **Cart**         | `CartBloc` (event-driven, `sequential()`), persisted, checkout|
| **Orders / Profile** | Bottom-nav tabs; profile shows session + theme/language   |

**Navigation gate** — `SessionManager` (a `ChangeNotifier`, hydrated at
startup) drives `go_router`'s `redirect`: unseen → onboarding, signed-out →
login, signed-in → the bottom-nav shell (Near me / Orders / Cart / Profile).

**Demo credentials** — any phone with a 4+ character password logs in; the
sign-up OTP is `1234`.

## Getting started

```bash
make all          # check SDK, clean, pub get, generate l10n + code
flutter run
```

This project pins the Flutter SDK via FVM (`.fvmrc`). If `flutter` is not on
your PATH: `export PATH="$PWD/.fvm/flutter_sdk/bin:$PATH"`.

## Useful commands

| Command             | Description                                        |
| ------------------- | -------------------------------------------------- |
| `make pub_get`      | `flutter pub get`                                  |
| `make l10n`         | Regenerate localization from `assets/translations` |
| `make build_runner` | Run code generation (freezed, json, injectable)    |
| `make all`          | Run the full setup pipeline                        |

## Localization

Add keys to `assets/translations/*.json` (en-US / vi-VN / ja-JP), then run
`make l10n` to regenerate `LocaleKeys` and the codegen loader.

## Code generation

After editing any `freezed` / `json_serializable` / `injectable` annotated
file, run `make build_runner`.

## Tests

```bash
flutter test
```

Unit tests cover the cart use case, the auth cubit (session integration), and
the home cubit.

# Trinetra Command Center — rules for AI assistants

Flutter **web** app (deployed as WASM) for the Shankar Energy Command Center.
Backend is a REST API (FastAPI-style, errors come back as `{"detail": "..."}`).

- Packages: `flutter_bloc` / `bloc` (Cubits), `dartz` (`Either`), `http`,
  `shared_preferences`, `shimmer`, `dartx`.
- Run: `flutter run -d chrome` · Check: `flutter analyze` · Test: `flutter test`
- Git: work on `dev`. Pushing/merging to `main` triggers the live deploy
  (GitHub Actions) — never push to `main` unless the user asks.

---

## 1. Architecture: one feature at a time (feature-first)

From now on **every new piece of functionality is a feature** under
`lib/features/<feature_name>/`. A feature owns everything it needs: its bloc,
repository, models, controller, and UI. Work on **one feature at a time** —
finish it (bloc → repository → UI wired up → `flutter analyze` clean) before
starting the next.

```
lib/
├── main.dart                     # app root, theme, app-wide BlocProviders only
├── utils/                        # SHARED code used by every feature
│   ├── api.dart                  #   all endpoint URLs (baseUrl + paths)
│   ├── storage_manager.dart      #   token storage (SharedPreferences)
│   ├── theme.dart                #   AppColors
│   ├── form_widgets.dart         #   shared form pieces for dialogs
│   ├── invite_problem.dart       #   invite error text -> what to do next
│   └── util.dart                 #   small shared helpers
├── features/                     # NEW: one folder per feature
│   ├── invite/                   #   invite user (dashboard card 1)
│   ├── invite_cart/              #   list of all invites (card 3, Superadmin only)
│   ├── invite_verify/            #   onboarding step 1: check the invite code
│   ├── invite_accept/            #   onboarding step 2: create the password
│   └── all_users/                #   ← first feature (dashboard card 2)
│       ├── bloc/
│       │   ├── all_users_cubit.dart
│       │   └── all_users_state.dart
│       ├── repository/
│       │   └── all_users_repository.dart
│       ├── models/
│       │   └── all_users_model.dart
│       ├── controller/
│       │   └── all_users_controller.dart
│       └── presentation/
│           ├── all_users_view.dart     # feature entry widget (provides its cubit)
│           └── widgets/                # small private pieces of this feature
│               └── user_tile.dart
└── presentation/                 # SCREENS: pages that compose features
    └── initials/pages/...        #   dashboard, login, homepage
```

### Layer responsibilities

| Layer | Folder | Does | Must NOT |
|---|---|---|---|
| Model | `models/` | JSON ↔ Dart (`fromJson` / `toJson`) | contain logic or HTTP |
| Repository | `repository/` | HTTP calls, parse JSON, return `Either` | emit states, touch widgets |
| Bloc | `bloc/` | Cubit: call repository, emit states | import Flutter widgets, call `http` directly |
| Controller | `controller/` | Plain Dart logic for the feature: input validation, filtering/sorting/searching lists, formatting, mapping | import `package:flutter/material.dart`, call HTTP |
| Presentation | `presentation/` | Feature's widgets; `BlocProvider` + `BlocBuilder`/`BlocConsumer` | call the repository directly, hold business logic |
| Screen | `lib/presentation/...` | Layout a page by placing feature views (e.g. `AllUsersView()` inside the dashboard) | re-implement a feature's logic |

Dependency direction: `presentation → bloc → repository → models`,
`presentation/bloc → controller`, everything may use `utils/`.

### Features are independent
- A feature **never imports another feature's bloc, repository, or widgets.**
  If two features need the same thing, move it to `lib/utils/` (or ask the user).
- Name every model class with the feature prefix so names never collide
  (e.g. `AllUsersUser`, not `User` — there are already two different `User`
  classes in `models/auth/`).
- A screen can use many features; a feature does not know which screen hosts it.

---

## 2. Bloc pattern (copy exactly — this is how the project already works)

Use **Cubit** (no Bloc events). State file is a `part` of the cubit file and
uses a **sealed** class with these four states: `Initial`, `Loading`,
`Success(data)`, `Error(message)`.

`bloc/all_users_state.dart`
```dart
part of 'all_users_cubit.dart';

sealed class AllUsersState {}

final class AllUsersInitial extends AllUsersState {}

final class AllUsersLoading extends AllUsersState {}

final class AllUsersSuccess extends AllUsersState {
  final AllUsersModel data;
  AllUsersSuccess(this.data);
}

final class AllUsersError extends AllUsersState {
  final String message;
  AllUsersError(this.message);
}
```

`bloc/all_users_cubit.dart`
```dart
import 'package:bloc/bloc.dart';
import 'package:trinetra_command_center/features/all_users/models/all_users_model.dart';
import 'package:trinetra_command_center/features/all_users/repository/all_users_repository.dart';

part 'all_users_state.dart';

class AllUsersCubit extends Cubit<AllUsersState> {
  AllUsersCubit() : super(AllUsersInitial());

  final AllUsersRepository _repository = AllUsersRepository();

  Future<void> fetchAllUsers() async {
    emit(AllUsersLoading());
    final result = await _repository.fetchAllUsers();
    result.fold(
      (error) => emit(AllUsersError(error)),
      (data) => emit(AllUsersSuccess(data)),
    );
  }
}
```

Rules:
- One cubit per concern. If a feature needs a second independent async action
  with its own loading/error UI (e.g. delete user), give it its own cubit in
  the same `bloc/` folder (`delete_user_cubit.dart` + state).
- Method names are lowerCamelCase (`fetchAllUsers`, not `get_all_users`).
- Use the `Error` suffix with a `message` field (older `MyCredFailed` /
  `errorMsg` is legacy; don't copy it).

### Where the cubit is provided
- **Feature cubits are provided by the feature's own entry widget**, not in
  `main.dart`:
  ```dart
  class AllUsersView extends StatelessWidget {
    const AllUsersView({super.key});
    @override
    Widget build(BuildContext context) => BlocProvider(
          create: (_) => AllUsersCubit()..fetchAllUsers(),
          child: const _AllUsersBody(),
        );
  }
  ```
  Then inside use `BlocBuilder<AllUsersCubit, AllUsersState>` /
  `context.read<AllUsersCubit>()`. `BlocProvider` closes the cubit for you.
- Only truly app-wide state (auth) goes in `MultiBlocProvider` in `main.dart`.
- In builders, switch on the sealed state: Loading → `Shimmer` placeholder,
  Success → content, Error → show `state.message`, Initial →
  `SizedBox.shrink()`.
- Navigation / snackbars after a state change go in a `BlocListener` or the
  `listener` of `BlocConsumer` (see `login.dart`), never inside `builder`.

---

## 3. Repository pattern

Returns `Future<Either<String, Model>>` — `Left` = user-readable error
message, `Right` = parsed model. Never throws.

```dart
import 'dart:convert';
import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:trinetra_command_center/utils/api.dart' as api;
import 'package:trinetra_command_center/utils/storage_manager.dart';
import 'package:trinetra_command_center/features/all_users/models/all_users_model.dart';

class AllUsersRepository {
  Future<Either<String, AllUsersModel>> fetchAllUsers() async {
    try {
      final token = await StorageManager.get(StorageManager.tokenKey);
      if (token == null || token.isEmpty) return const Left('Not logged in');

      final response = await http.get(
        Uri.parse(api.allUsers),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      log('allUsers status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        return Right(AllUsersModel.fromJson(body));
      }
      final error = jsonDecode(response.body) as Map<String, dynamic>;
      return Left('${error["detail"] ?? "Request failed (${response.statusCode})"}');
    } catch (e) {
      log('fetchAllUsers error: $e');
      return const Left('No internet or server not reachable');
    }
  }
}
```

Rules:
- New feature repositories read the token themselves from `StorageManager`
  (screens should not fetch tokens and pass them around).
- For non-2xx responses return `Left(apiErrorMessage(response))` from
  `lib/utils/util.dart` — it handles FastAPI `detail` as a string or a 422
  list. Don't re-write error parsing per feature.
- `baseUrl` in `api.dart` MUST end with `/` (endpoints are `'${baseUrl}path'`).
- Check the real path/body in the backend docs (`http://localhost:8000/docs`,
  spec at `/openapi.json`) — e.g. invite is `POST /invite/` with
  `{email, user_type_id}`.
- Use `log()` from `dart:developer`, not `print()`. Never log the token or
  passwords.
- Every endpoint URL lives in `lib/utils/api.dart` as a top-level
  lowerCamelCase string built from `baseUrl`:
  `String allUsers = '${baseUrl}user/all';` (confirm the real path with the
  user — don't guess API paths).

## 4. Models
- Same style as `lib/models/auth/`: nullable fields, `Model.fromJson(Map)`
  named constructor, `toJson()`. Generated-from-JSON style is fine.
- Ask the user for a sample JSON response before writing a model; don't invent
  fields.

## 5. Controller
- Plain Dart (no Flutter imports), pure functions or a small class with no
  state of its own. Examples: `validateEmail(String)`,
  `filterUsers(List<AllUsersUser>, String query)`, `userTypeLabel(int id)`.
- Widgets call controller functions; cubits may too.
- `lib/controller/login/login_controller.dart` is legacy and not used.

## 6. UI rules
- Colors from `AppColors` (`lib/utils/theme.dart`); prefer `Theme.of(context)`
  text styles. No hard-coded new colors unless the user asks.
- Loading = `Shimmer.fromColors(baseColor: Color(0xFFE0ECF2), highlightColor: Colors.white, ...)`.
- It is a web/desktop app: design for wide layouts; screens below the min
  width show a notice (see `login.dart` `_WidthNotice`).
- Split big widgets into `presentation/widgets/` files; keep each file
  focused (the old `homepage.dart` at ~2900 lines is what to avoid).

## Features so far
- `all_users` — searchable list of all users (dialog from the dashboard).
- `invite` — send an invite (dialog from the dashboard).
- `invite_cart` — view-only list of invites (dialog from the dashboard):
  search, status filter, pull to refresh. Its dashboard card only shows when `GET /user/me` returns
  `user_type` "Superadmin".

- `invite_verify` + `invite_accept` — onboarding for invited users. The two
  features don't know each other; `login/widgets/invite_onboarding_dialog.dart`
  connects them. Opened from "Use your invite code" on the login page, and
  signs the user in when the account is created.

Simple features like these open as a **dialog** from a dashboard card
(`show<Feature>Dialog`), not as a separate page. Cards are two per row.

## Endpoints
- `POST /user/login` {email, password} → token
- `GET  /user/me`      (token) → {user: {id, email, user_type_id, user_type}}
- `GET  /user-types/`  → {count, data: [{id, name, desc}]}
- `GET  /all-users/`   (token) → {count, data: [{id, email, user_type_id, user_type, created_at}]}
- `POST /invite/`      (Superadmin token) {email, user_type_id} → one invite per email, 400 if one is still pending
- `GET  /invite-cart/` (Superadmin token) → {count, data: [{id, email, user_type_id, user_type, invited_by_id, invited_by_email, is_used, is_expired, expires_at, created_at}]}
- `POST /invite/verify` (no token, NO slash at the end) {email, code} → {email, user_type}; creates nothing
- `POST /invite/accept` (no token, NO slash at the end) {email, code, password} → {user: {id, email, user_type_id}}; creates the account

Shared rules for these:
- Invite code: 8 letters and numbers, case sensitive. Password: 8 characters to
  72 bytes, never trimmed.
- Login is case sensitive for email: after accept, log in with `user.email`
  from the response, not with what the user typed.
- Dates are UTC without a `Z`: parse with `parseUtcDate()` (`utils/util.dart`)
  and call `.toLocal()` only for display.
- Check roles by name with `isSuperadmin()` (`utils/util.dart`), never by id.
- 401 = session over: the feature reports it through an `onSessionExpired`
  callback and the hosting screen clears the token and opens `LoginPage` (see
  `dashboard_home_page.dart`). 403 = show the detail, keep the user logged in.

## 7. Legacy code (before feature-first)
`lib/blocs/`, `lib/repository/`, `lib/models/`, `lib/controller/` hold the
**auth** and **my_cred** code in the old layer-first layout. Leave them working
as they are. Do **not** move them into `lib/features/` unless the user asks;
when asked, migrate one at a time and update every import.
`lib/presentation/initials/pages/filler.dart` is commented-out scratch code —
ignore it.

## Growth tracker
When the user says "update growth tracker", run
`dart run tool/growth_tracker.dart` and tell them the new totals. It rewrites
`GROWTH_TRACKER.md` from git history and counts committed code only; if it
notes uncommitted changes, say so. Never edit `GROWTH_TRACKER.md` by hand.
It tracks this Flutter app only, never the backend (separate project). Keep
the file minimal: icons, short tables, no paragraphs.

## 8. Checklist for every new feature
1. Ask the user: endpoint path + method, sample response JSON, which screen
   it goes on.
2. Add the URL to `lib/utils/api.dart`.
3. `models/` → `repository/` → `bloc/` (cubit + state) → `controller/` (if
   needed) → `presentation/` (entry view + widgets).
4. Place the feature's entry view in the target screen.
5. Run `flutter analyze` and fix new issues in the files you touched.
6. Don't commit unless the user asks; commit on `dev`.

# CLAUDE.md

Rules for changing code in this repository. Architecture and setup: `README.md`.

## Project

Linux Gaming is a desktop UI over `umu-run`: it runs Windows games (`.exe`) through Proton or Wine, and Android apps (`.apk`) in an Android environment. It is a **Flutter app** (repo root) with Clean Architecture (`domain` / `external` / `ui`) plus a Dart workspace in `packages/`. No server.

Planned, in this order (decided with the user; ask before reordering):
The app opens on the **Library** (`ui/library`), its home: the games added, or an empty screen with "Choose a .exe or .apk". Choosing a file opens **Setup** (`ui/setup`, `/setup?path=…`), the first-open page: name, icon (pulled from the `.exe`/`.apk`, or an image), runner or Android environment (MenuAnchor menus with a section per location or kind), and whether to keep the game where it is or copy its folder into the Games folder (`LinuxGamingSettings.gamesFolder`, `~/Games` by default; the original is never deleted). Setup fits the window without scrolling: a fixed header (icon, name, Look for its icon in the file, Choose image), tabs (General; Window and performance; Advanced; App details for APKs; the selected tab in the store) and a fixed footer. Fields never appear or move with a choice: unused ones are disabled. Files over 256 MB are searched for their icon only when asked (`SetupIconController`). For Windows games it also sets the launch options (`GameLaunchOptionsEntity`, saved with the game and shown again by Set up again): window (as the game wants, a fixed-size Wine virtual desktop, or Gamescope, with its size), MangoHud, GameMode, launch arguments and environment variables; a tool that isn't installed fails at launch with `LaunchToolMissingFailure`, never checked beforehand. A game already in the library gets **Save changes** and **Play** (saves, then plays) instead. It ends with three actions: **Add to library**, **Just play** (nothing saved) and **Add and play**. The library is saved as JSON in `shared_preferences` (`LibraryDatasource`), icons as base64 text in the app data folder (`GameIconDatasource`). Clicking a card opens its Setup; only its Play button plays. A card always shows Play: it plays through `umu-run` in its own prefix (`<app data>/prefixes/<game id>`), or opens Setup when the game lacks a runner or environment. Running games live in `RunningGamesStore`, watched as a stream by any page. The custom file picker shows `.exe`/`.apk` icons, with a badge on files already in the library (`GameFileIconReader`).

**Every path the app uses is shown, with Show in files** (`FolderPathWidget`, `DesktopRepository.showInFiles`: freedesktop `FileManager1.ShowItems`, else `xdg-open`). Anything needing root is **shown as commands to copy, never run** (`SetupCommandEntity`, per distribution from `/etc/os-release`).

**Nothing is detected on its own** (the user's rule): runners and Android environments are searched only when a button asks, and the last search is saved (`SavedRunnersDatasource`, `SavedAndroidEnvironmentsDatasource`). The one exception, the user's choice: **Settings → Runners → Find runners at startup** (`LinuxGamingSettings.findsRunnersAtStartup`, on by default; `AppController.findRunnersIfAsked`), so builds umu-run downloads show up. **Settings → Background** has "Keep running in the background" (tray icon, closing hides the window; ported from vaibe_piano's tray) and "Start at login" (`~/.config/autostart/linux_gaming.desktop`, started with `--background`), both in `LinuxGamingSettings`.

1. **Runners** (done: found in the app folder, Steam, Flatpak Steam and the system; `umu-run` checked; Steam builds can be copied into `<app data>/runners` with `cp -a`, and those copies removed). Next: download builds and check for updates.
2. **Launching**: one Wine prefix per game, launched through `umu-run` (`PROTONPATH`, `WINEPREFIX`, `GAMEID`).
3. **Open with** (`feature_open_with`) for `.exe` and `.apk`. The **first open of an unknown file shows the app, not the game**: the setup page, suggesting adding it to the library, where its saves go, window size, runner, prefix, moving it into a games folder and its icon. Known files launch directly.
4. **Custom save paths**: the usual save folders inside the prefix are symlinked to the chosen folder.
5. **Android** (first pass done): the Android Emulator (AVDs read from `~/.android/avd`) and Waydroid, behind `AndroidEnvironmentEntity`, on the **Android** page. The APK's manifest is read in pure Dart (`ApkInfoReader`): `minSdk` rules environments out, ARM-only code and Play Services only warn. Emulators are recommended before Waydroid (provisional, the user hasn't chosen). Each AVD has launch options (GPU, memory, cores, cold boot, snapshot saving, boot animation, sound, extra arguments; `EmulatorLaunchOptionsEntity`, saved per device), used whenever the app starts it. Which devices are already running is read on the Android page and in Setup, so Setup says plainly whether the app opens in the running device or starts it first. Start counts down 3 seconds with Cancel; Stop (`adb emu kill`, Waydroid `session stop`) and Force stop are always shown, since a device started elsewhere (Android Studio) shares the same `adb`; Force stop (asks first; `pkill -KILL -f '-avd <name>'`). Each AVD and Waydroid has a Start button on the Android page (boots the AVD and waits; `waydroid show-full-ui`). Launch: boot the AVD if needed, `adb install -r`, `monkey -p`; or `waydroid session start`, `app install`, `app launch`. A running AVD's screen can be shown **inside the app** (`ui/emulator_screen`, `/emulator-screen?device=<AVD name>`, opened from its tile on the Android page; `AndroidEnvironmentEntity.emulatorDeviceName`). It comes from `feature_android_emulator` and `feature_android_emulator_components` (`../feature_lib/packages/`, see their READMEs; change them there): frames and touches over the emulator's own gRPC port, several fingers at once (Ctrl+click holds a finger, Shift+click and a key binds that key to a spot, Esc lifts them; not saved yet), Back/Home/Recents (key names `GoBack`, `GoHome`, `AppSwitch`) and Turn the screen, since a game that turns itself to landscape still comes as an upright frame. It's the base for touch controls and macros (keys or a gamepad as fingers), the next steps there. Next: creating AVDs from the app (`sdkmanager`, `avdmanager`); Waydroid's root setup only after asking.
- **Virtual machines** (QEMU/KVM) are for later. Don't build them unasked.

Domain vocabulary is **English**:
- **Runner**: a Proton or Wine build that runs Windows programs (`RunnerEntity`, `RunnerKindEnum`). Where it was found is its **location** (`RunnerLocationEnum`: the app folder, Steam, the system).
- **umu-launcher** (`umu-run`): the launcher that runs a Proton runner outside Steam.
- **Prefix**: a Wine prefix, the fake Windows drive a game runs in.
- **Android environment**: an AVD or Waydroid, where APKs run.

Name new identifiers in the language of their neighbours.

## Existing code is the standard, read with context

The hand-written base (`ui/app`, `ui/runners`, `ui/settings`, `ui/splash`, `domain`, `external`, and `packages/`) is the reference; `ui/runners`, `ui/library` and `ui/setup` are full examples of every layer. vaibe_piano (`../vaibe_piano`) is a mature app on the same architecture: look there for patterns not yet here (tray, open with, `external/stores/`).
- Known gaps, to fix when asked: `app_design_system`'s `*Builder` widgets and `ThemeRegistryWidget.of` break `class_says_what` / `avoid_widget_methods` / `avoid_nested_ternary`, and `app_assets`' barrel has a doc comment `doc_comment_shape` flags.
- `ui/splash` and `ui/settings` came from the template; `SettingsStore` and `SplashStore` don't implement `ValueListenable` like the others.
- When a pattern conflicts with these rules or doesn't fit the need, point it out instead of quietly repeating or diverging from it.
- **Making later refactoring easy is the goal.** When it's unclear how something will scale, build it to come apart easily: small pieces, constructor-injected dependencies, nothing tangled with other features.
- Don't start unrequested refactors. Suggest them and let the user decide.

## Commands

```bash
flutter pub get
dart analyze                      # also runs architecture_lints; 7 known issues: 3 in packages/app_design_system and app_assets (see above), 2 setter `value`s (a lint bug) and `copyGameFolder`'s `onProgress` (see lint_implementation.md)
flutter test                      # all passing
flutter test --update-goldens
python3 tool/make_app_icon.py     # redraws the app icon for every platform, and the tray icon
flutter run -d linux --dart-define-from-file=.env
flutter build web                 # must keep building: see Platform
cd packages/app_l10n && flutter gen-l10n
cd packages/app_assets && dart run scripts/generate_sources.dart   # after adding an asset folder, also list it in app_assets' pubspec
```

Verify with `dart analyze` (`flutter analyze` leaves out `architecture_lints`) and the tests; say when a change isn't exercised by tests.

## Layer rules (non-negotiable)

- `ui` imports only `domain` and workspace packages, never `external/`. Sole exception: `ui/app/app_dependencies.dart` (composition root).
- `domain` never imports `external/` or `ui/`.
- `external` implements domain contracts and is the only layer touching SDKs and I/O (Dio, file system, platform channels, clipboard…). Static/singleton SDK calls go behind a class.
- Constructor parameters are interface types, never `*Impl`.

## Platform

Linux desktop is the target: running games needs Linux. **Like every project of this user, it must also build and run on the web**, where what needs the machine fails with a state of its own (`UnsupportedPlatformFailure` → "Running games needs Linux"), never a crash.
- **`dart:io` is imported by `support_lib`'s `platform_io` alone** (`avoid_dart_io`), not even in datasources. Datasources receive its `FileSystemDatasource`, `ProcessDatasource`, `HostPlatformDatasource` and `BackgroundWorkDatasource`, registered as lazy singletons in `AppDependencies`. Platform checks (`host.platform`) live only in `external/`.
- Folders are browsed and shown with `support_lib`'s file packages (`feature_custom_file_picker`'s components, `feature_file_picker`). **When this app needs something they or `platform_io` lack, warn the user** instead of working around it here; those changes are made in `support_lib`. Known gaps: the executable's own path (read from `/proc/self/cmdline` in `LoginStartDatasource` meanwhile), folder copy with progress and symlinks (game folders are copied file by file in `GameFolderDatasource` meanwhile), moving a folder across disks, free disk space, symlinks (a Proton build holds ~2000), writing bytes (icons saved as base64 text meanwhile), reading part of a file (the whole `.exe` is read for its icon), a process's working directory (`env -C` in `GameLaunchDatasource` meanwhile). `LocalProcessException.exitCode` is the system's error number when a command can't start, not the 0 its doc says; tools are looked up with `command -v` first. The lints have no suffix for a `FilePickerPlugin`, so the app's is a `Reader` with its cache in a store. The user expects to split the file picker into a file manager and its components.

## Workspace packages (`packages/`)

Each package is built to be **exported to another project as is**.

| Package | Holds | Depends on |
| --- | --- | --- |
| `app_l10n` | Strings (`.arb`) and `context.l10n` | — |
| `app_assets` | Images, fonts and other assets | — |
| `app_design_system` | Design-system widgets | `app_assets` |

`error_handler_with_result` (`Result<T>`, the `Failure` hierarchy) and `custom_go_router` (typed routes over `go_router`) come from `../support_lib/packages/`, by path, shared with other projects. Don't change them from here: that repository has its own `CLAUDE.md`.

- A package never imports the app (`package:linux_gaming/...`, renamed per project) or another package's `lib/src`. Edges only along the table; keep the graph shallow and acyclic and justify new edges.
- Each package is complete: own `pubspec.yaml` (`resolution: workspace`), `README.md`, `CHANGELOG.md`, barrel file `lib/<package>.dart`, and code generation run from inside it. None has a `CHANGELOG.md` so far; add one when touching them.
- Reusable-outside-the-app things (strings, assets, generic widgets, infrastructure) belong in packages; app business logic stays in `lib/`.
- Use the packages: UI text goes in **both** `packages/app_l10n/lib/src/l10n/intl_en.arb` and `intl_pt.arb` via `context.l10n.<key>` (no hard-coded strings); assets go in `app_assets`, not the app `pubspec.yaml`; prefer design-system components and theme values over inline ones.
- **Strings (l10n):**
  - Name each key after its English text, written out literally in snake_case (`url_cannot_be_empty`, `sent_url_is_invalid`). "Could not load saved items" → `could_not_load_saved_items`, not `library_load_error`. Prefixed keys (`home_*`, `*_label`, `delete_item_title`) are legacy style; never copy them.
  - Use `x`, `y`, `z`, `w` for variables, in that order, both in the key and in the placeholder: "Page {x}" → `page_x`; "{x} of {y} items" → `x_of_y_items`.
  - For long texts, keep the key literal but shorten it: keep the words that identify the text and drop filler. Add a suffix such as `_title` or `_message` only when the same text needs two keys.
  - **Automate it:** the agent may move any hard-coded UI string in its own diff into both `.arb` files and run `flutter gen-l10n` without asking.
- Don't extract new packages unasked. Suggest it when it clearly fits.

## Required patterns

### Repository chain
```
domain/repositories/x_repository.dart       abstract interface class XRepository { Future<Result<T>> ... }
external/datasources/x_datasource.dart      class XDatasource { Future<T> ... }   // throws
external/repositories/x_repository_impl.dart  try { return Result.success(await datasource.m()); } catch (e, s) { return Result.failureFromCatch(e, s); }
```
- Entities and params live in `domain/dto/entities/<feature>/` and `domain/dto/params/<feature>/` (`entities/runners/runner_entity.dart`); JSON parsing lives in `external/dto/models` (`XModel` → `XEntity`).
- **Datasources are the backend:** all I/O (HTTP, files, local storage, SDKs) happens there and nowhere else.
- **Repositories own business logic and composition** and may combine many datasources into one object.
- When a controller combines several repositories to build one thing, weigh (case by case) a single repository returning the finished object.
- Use `error_handler_with_result`'s failures where they fit (`UnsupportedPlatformFailure`). New failures extend `Failure` and set `isFatal`, in `domain/failures/`.
- **Nothing mutable, static or private hides in repositories** (`architecture_lints` warns): no private methods; what one keeps in memory (a subscription, a running process) goes in a plain class under `external/stores/`, as in vaibe_piano.

### UI feature
Layout per feature: `ui/<feature>/<feature>_route.dart`, `controllers/`, `pages/`, `components/` (reference: `ui/runners`).
- `XStore extends ChangeNotifier implements ValueListenable<XStoreState>`, with a **sealed** `XStoreState` and a factory constructor per state (`RunnersStore`).
- **A state is a screen, not a variant** (the Cubit pattern, without the package). Each state is one distinct thing the page shows, paired with its own component (`runners_<state>_component.dart`): `initial`, `loading`, `empty`, `success`, `failure`. A route opened without a valid id is a `failure` (`InvalidRouteParamsFailure`), and what a page shows in several ways once loaded is a nested sealed class under `success`. Data lives only in the state where it exists (`success(List<X> items)`), so nothing is `late` or nullable waiting for a load: "items is null" can't happen. Never split one screen into several states that build the same component with small changes (`successSaving`, `editing`, `loadingMore`): that difference is data inside the state (`isSaving`, a mode enum) or a nested store. Two states that build the same component are one state.
- **A store with states always starts in `initial`** (`XStoreState _state = XStoreState.initial();`), the page before the controller has acted: an empty form, or a blank frame on a page that loads on open. Only the controller moves it on (`init()` → `loading` → `success` / `empty` / `failure`).
- **Plain fields sit next to the states** (MobX-style observable fields with `notifyListeners`, without the package) for what exists whatever the state is: the selected tab, a filter, form controllers. A value that only exists once loaded goes in its state instead. A page with a single screen has fields only, no sealed state: don't invent `initial` / `success` just to have a pair; add the sealed state when a second screen appears.
- **Constructors run no logic**, in any class (stores, controllers, routes, repositories, datasources, widgets): they only assign fields and create the objects the class owns in field initializers (a store's `TextEditingController`). No loading, I/O, subscriptions, listeners, `init()` calls, computation or branching; that starts in an explicit method (`controller.init()`, called by the page after the first frame).
- **The store holds all state** that affects what the user sees or submits: data, form values, tabs, filters, toggles, expanded items, and any controller (`TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode`, form keys…) needed to restore the widget as the user left it (a setup page's store holds its text fields' controllers). The store creates and disposes those controllers; pages and components keep no variables of their own.
- **A small widget may keep a controller that only animates what the store already says.** A button's expand `AnimationController` can live in the button, as long as `isExpanded` is in the store.
- **Per-item state goes in nested stores.** A `ProductPageStore` (or its success state) holds a list of `ProductItemStore`s, each with its own `isExpanded`, and its controller too when that matters.
- When unsure, ask.
- **Controllers are `const`, stateless plain classes** (`RunnersController`): only `final` injected dependencies (repositories positional, stores as `required` named, child controllers). No mutable fields, `late`, caches, flags, timers or subscriptions. They set `store.state` and nothing else UI-related.
- On failure: `store.state = XStoreState.failure(result.failure); result.failure.throwError();`. Never swallow errors; the global handler reports them.
- `XPage` is a `StatefulWidget` that calls `controller.init()` in a post-frame callback, then switches exhaustively over the state (`ValueListenableBuilder` / `ListenableBuilder`): one component per state, one state per component.
- Widgets for one feature go in its `components/`; design-system ones in `packages/app_design_system`.
- Naming: `XComponent` is a page section owned by that page (`UmuLauncherStatusComponent`); `XWidget` is a small reusable piece. Role suffixes `_dialog`, `_tile`, `_modal`, `_builder` stay.

### Routing
Every screen must open from a URL alone, like a web app.
- Inputs are primitives in path/query params. Never feed a screen objects via `extra`, constructors or globals. Detail screens take an **id** and load in their controller.
- `getRouteFromParams` rebuilds the full route from params only. Params are nullable and parsed leniently (`int.tryParse(params['id'] ?? '')`).
- **Expect missing or invalid params.** `hasValidParams` is never called by the router, so every screen that takes params must cope: the controller sets a failure state with `InvalidRouteParamsFailure`, and the page gives it its own text.
- Each feature has `XRouteConfig extends AppRouteConfig` (static `basePath`, `hasValidParams`, `getRouteFromParams`) and `XRoute extends AppRoute` (`toPath`, `toScreen`), registered in `ui/app/app_routes.dart`. The route builds the stores and controllers (`RunnersRoute`).
- Top-level pages are branches of the side rail's `StatefulShellRoute` (`ui/shell/shell_routes.dart`), with their section in `ShellSectionEnum`: each branch keeps its page and store alive while another is shown. Pages opened over them (Setup) are routes of their own in `app_routes.dart`, pushed on top.
- Navigate with typed routes (`context.goToRoute(XRoute(...))`, `context.pushRoute(...)`), never raw paths.

### Dependency injection
- Register datasources and repositories in `AppDependencies._registerAll` as `registerFactory<Interface>(() => Impl(i.get(), ...))`. Never controllers or stores; routes build those, and `main.dart` the app-wide ones.
- Debug/mock variants are chosen at registration by an `EnvironmentSettings` flag, never `if (mock)` inside production classes.
- **Scoped containers:** a route group can own a `GetIt.asNewInstance()` container for things shared only within it, in `<context>_dependencies.dart` next to its routes file.
- **Locator-resolved dependencies are positional, interface-typed params** in every layer: `RunnerRepositoryImpl(locator.get(), locator.get(), locator.get())`, `RunnersController(AppDependencies.get(), store: store)`. Everything the caller builds or chooses (stores, child controllers, `appController`, route params) is `required` named.
- **Only routes use a service locator.** Exceptions: the containers' own registration and bootstrap in `main.dart`. Deeper dependencies are passed through constructors from the route.
- **Defaults come through the constructor, not from statics.** A value a class uses that could ever vary (a timeout, a page size, a delay) is a constructor parameter with a default (`this.pageSize = 20`), not a `static const` read inside the class, so callers and tests can change it.

### Settings
- Saved settings (theme, language and the app's own) go through `feature_settings` (`../feature_lib/packages/`, see its `README.md`): typed values, defaults, saving and changes as streams. Don't write a settings store, repository or storage by hand.
- The app declares its own in one `SettingsPlugin` in `domain/settings/` (`LinuxGamingSettings`, added to the `plugins` in `AppDependencies`; none yet). To add one, declare it there and list it in `settings`; read it with `settings.get(...)`, change it with `settings.set(...)`, and react to it with `settings.watch(...)`.
- There is one `Settings`, a singleton in `AppDependencies`, loaded in `main.dart` before the first frame. `AppWidget` saves what waits before the app closes.
- The page is the app's own (`ui/settings`), built from `feature_settings_components`: rows, groups and layouts that take values and callbacks and know nothing about `feature_settings`. Use its rows before writing one; when one is missing, suggest adding it there.

### Configuration
- Compile-time only, via `EnvironmentSettings` (`lib/src/domain/environment_settings.dart`, `String/bool.fromEnvironment`) fed by `--dart-define-from-file=.env`. New keys go in `.env` and `example.env`.
- Keys: `IS_PRODUCTION`.

### Tests
- Mirror `lib/` under `test/src/`. Name tests `given ... when ... then ...`.
- Widget tests inject fake repositories and stores (`mocktail`); no real backend.
- Visual checks may render scratch goldens outside the repo; don't commit new goldens unasked.

## Readability

The most important rules in this file: code is read far more often than it is written.

- **Names say what the thing is or does.** Variables, functions, classes, files, l10n keys: a reader should know the purpose from the name alone, without opening it. Never ambiguous, never abbreviated to save space; a long, exact name beats a short, vague one (`isLocationInAcceptedRange`, not `ok` or `geoFlag`). If a name needs a comment to explain it, rename it.
- **Simple logic over clever logic.** Don't compress conditions into one dense expression that needs careful reading. Give each condition a named variable, then combine the names:
  ```dart
  // ✗
  if (!(f && !(t < s || t > e)) != g) ...

  // ✓
  final isFormFilled = ...;
  final isWithinAllowedHours = ...;
  final isLocationInAcceptedRange = ...;
  final canCheckout = isFormFilled && isWithinAllowedHours && isLocationInAcceptedRange;

  if (canCheckout) {
    checkout();
    return;
  }
  ```
- **Keep files short; delegate.** When a file grows, split it: page sections into `components/`, behaviour into controllers, I/O into datasources, per-item state into nested stores. Small single-purpose classes; split rather than grow. The folder tree should explain the feature before any file is opened.

## Code style

- Follow `analysis_options.yaml` (relative imports, single quotes, trailing commas, `prefer_final_locals`, `unawaited_futures`, no `print`).
- **No comments**, except `// BUG:`, `// TODO:` and `// REFACTOR:`, and `///` before a declaration for something truly non-obvious (a quirk, a measured threshold, a workaround).
- `dart analyze` also runs `architecture_lints` (`../support_lib`, its README lists every rule): new code follows them.
- Enum types end with `Enum` and live in a file named after them: `ColorModeEnum` in `color_mode_enum.dart` (values stay plain: `ColorModeEnum.dark`). Generated code is exempt.
- Prefer `const` constructors and immutable state.

## Coupling and duplication

A guide, not a rule: don't duplicate or extract by reflex. Validated code (a page, a datasource, a feature folder) should be liftable and copyable with little untangling.
- **Duplicate rather than tie together.** When two segments need the same few lines, copying is often better than a shared helper both now depend on.
- **Extract only with a real purpose:** a meaningful named operation, hidden complexity, or a true single point of change.
- **No webs of calls:** no features reaching into each other's controllers, stores or components. Dependencies flow one way, through constructors. Copy, or point out that it belongs in a shared place.
- **Share what must have one source of truth** (domain contracts, `Result`/`Failure`, routing, design system, API formats) in a domain contract or a package, never via a helper borrowed from another feature.

## Domain-specific rules

- **Never lose a player's files.** Moving a game, redirecting saves or removing a prefix or runner copies first and deletes only after the copy is checked, and asks before deleting anything the app didn't create.
- **Don't touch Steam's own folders**: runners found there are read, or copied out, never changed or moved.
- Anything that needs root (Waydroid's setup) asks first and says what it will run.

## Don't touch without asking

- `.env` and any secrets or signing files (`key.properties`, `*.jks`).
- Version in `pubspec.yaml`.
- The user's games, prefixes, saves and runners outside what the app created (`~/.local/share/Steam`, `~/Games`, any `WINEPREFIX`).

## Git

- **Commit only when the current request asks for it.**

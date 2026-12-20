# Linux Gaming

A desktop UI over `umu-run`: Windows games through Proton or Wine, and Android
apps, on Linux. Layered architecture (domain / external / ui), a Dart pub workspace
of local packages, dependency injection, routing, localization and tests.
Rules for changing the code are in `CLAUDE.md`.

It needs `umu-launcher` and a Proton build (for example GE-Proton through Steam),
or Wine.

## Project structure

```
lib/
  main.dart
  src/
    domain/      # entities, params, repository contracts, EnvironmentSettings
    external/    # datasources, models, repository implementations, interceptors
    ui/          # app shell, routes, pages, controllers/stores, components
packages/
  app_assets/                # images and other assets + generated accessors
  app_design_system/         # shared widgets (atoms)
  app_l10n/                  # ARB files + generated localizations
test/                        # unit and golden tests mirroring lib/src
icons/                       # launcher icons for Android / iOS / Web
```

`custom_go_router` (typed routes), `error_handler_with_result` (`Result` / `Failure`)
and `platform_io` (files and processes, the only place `dart:io` is used) are shared with other projects, as are `feature_settings` and `feature_settings_components`: clone
`feature_support_lib` and `feature_lib` next to this folder.

## Getting started

```bash
flutter pub get
flutter run -d linux
```

Runtime configuration is read with `String.fromEnvironment` in
`lib/src/domain/environment_settings.dart` (for example `--dart-define=BASE_URL=...`).
`example.env` lists the expected keys.

### Tests

```bash
flutter test                    # all tests
flutter test --update-goldens   # regenerate golden images
```

### Localization

Edit the ARB files in `packages/app_l10n/lib/src/l10n/`, then run:

```bash
cd packages/app_l10n && flutter gen-l10n
```

### Assets

Put files in `packages/app_assets/assets/<folder>/`, then regenerate the accessors:

```bash
cd packages/app_assets && dart run scripts/generate_sources.dart
```

## Starting a new project from this template

1. Clone the repo into a new folder and reset the git history if you want:
   `rm -rf .git && git init`.
2. Rename the app. Replace these placeholders with your own values:
   | Placeholder | Where |
   |---|---|
   | `linux_gaming` (Dart package name) | `pubspec.yaml` and every `package:linux_gaming/` import |
   | `com.example.linux_gaming` | `android/app/build.gradle.kts` (`namespace`, `applicationId`) and the Kotlin package folder `android/app/src/main/kotlin/com/example/linux_gaming/` |
   | `com.example.linuxGaming` | `PRODUCT_BUNDLE_IDENTIFIER` in `ios/Runner.xcodeproj/project.pbxproj` |
   | `Linux Gaming` | Display name in `ios/Runner/Info.plist`, the app title in `lib/src/ui/app/app_widget.dart` and `app_title` in the ARB files |
   | `linux_gaming` (label) | `android:label` in `android/app/src/main/AndroidManifest.xml` |
3. Replace the launcher icons in `icons/` and the platform folders.
4. Remove or replace the example URL shortener feature (`lib/src/**/shorten*`,
   `lib/src/ui/home`, `lib/src/ui/history` and their tests).

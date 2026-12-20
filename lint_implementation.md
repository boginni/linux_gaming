# Implementing the new architecture_lints

Date: 2026-12-20. Checked against `feature_support_lib` at commit `8f8b434`.

## What changed here

- Turned on the four rules this project was missing: `repository_takes_no_functions`, `data_store_holds_state`, `factory_without_io` and `repository_methods_return_future`. Every other rule in the README was already on.
- `name_what_it_is` now wants a bool to start with a question word. I renamed 32 locals and parameters (`usesGamescope` → `isInGamescope`, `startsAtLogin` → `shouldStartAtLogin`, `showsCopyButton` → `isCopyButtonShown`…). Fields, getters, settings keys and entity/JSON fields stay as they were, since the rule doesn't check fields.
- `repository_methods_return_future`:
  - `TrayRepository.hidesOnExitRequest` is now `Future<Result<bool>> hidesOnExitRequest()`. `AppController.init` reuses `hideInsteadOfQuitting()`, which does the same check.
  - `GameLaunchRepository.runningGameIds` (a synchronous getter) is gone. `watchRunningGameIds()` now gives the current set first (`Stream.multi` + `addStream`). `async*` lost the events added between its first `yield` and the `yield*`, and the existing test caught it. New test: `given a game already starting when its running games are watched then the first event holds it`.
- `data_store_holds_state`: `RunningGamesStore.announceRunningGameIds()` is gone. The repository adds to `runningGameIdsChanges` itself.
- `factory_without_io`: no `…Factory` classes, so nothing to change.
- `dart analyze`: 7 issues, all listed below. `flutter test`: 124 passing.

## Left as they were

1. **`repository_takes_no_functions` on `GameFileRepository.copyGameFolder(onProgress:)`.** The copy is one sequential step: progress while it runs, then the copied path, then the controller adds the game. As a `Stream`, the listener could cancel it partway (for example, a `notifyListeners` after the store is disposed throws in debug and cancels the `await for`). In an `async*` datasource, cancelling skips the `on Object` that deletes the half-done copy, so it would be left in `~/Games`. Doing it safely needs a done flag in a `finally`, plus a second call or a sealed step entity to carry the result path. Suggestion: the lint could allow a progress callback (a parameter named `on…Progress`), or the README could give the pattern for a long job that reports progress and returns a result.
2. **`name_what_it_is` on a setter's `value`** (`SettingsStore.selectedSection`, `SplashStore.state`). The README says an empty noun is "fine as a setter's value", but `checkParameter` in `name_what_it_is.dart` gets `isOfSetter` and never uses it. That's a lint bug. A one-line fix there: `if (isOfSetter && emptyNouns.contains(name.lexeme)) return;`.
3. The 3 known `app_design_system` / `app_assets` issues are already listed in CLAUDE.md.

## Notes on the rules

- Bool names: 3rd-person verbs (`usesX`, `showsX`, `startsAtLogin`) read well and are common in Flutter (`showCursor`, `autofocus`), but the rule only allows `is/has/can/should/was/were/does/did/will/needs`. Parameters ended up as `should…` and locals as `is…Shown` / `isIn…`. The rule also flags `set usesMangoHud(bool usesMangoHud)` but not the field `usesMangoHud`, so a setter's parameter can't share its field's name. If that's not intended, setters could be exempted for bools too.
- Overridden parameters aren't reported (`LoginStartRepositoryImpl.setStartsAtLogin`, `NativeTrayDatasource.showIcon`). I renamed them anyway so they match their interface.
- `repository_methods_return_future` turns trivial in-memory flags into `Future<Result<bool>>` with a try/catch around code that can't throw. That follows the rule's intent (callers don't know where the answer comes from), but it adds boilerplate for tray state.

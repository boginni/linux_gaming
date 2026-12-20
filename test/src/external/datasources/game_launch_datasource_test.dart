import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_file_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_launch_options_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/library_game_entity.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/window_mode_enum.dart';
import 'package:linux_gaming/src/domain/failures/launch_tool_missing_failure.dart';
import 'package:linux_gaming/src/external/datasources/app_folders_datasource.dart';
import 'package:linux_gaming/src/external/datasources/game_launch_datasource.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockProcessDatasource extends Mock implements ProcessDatasource {}

class MockFileSystemDatasource extends Mock implements FileSystemDatasource {}

class MockAppFoldersDatasource extends Mock implements AppFoldersDatasource {}

void main() {
  final game = LibraryGameEntity(
    id: 'hollow-1',
    path: '/games/Hollow/Game.exe',
    name: 'Hollow',
    kind: GameFileKindEnum.windows,
    addedAt: DateTime(2026),
    runnerFolder: '/runners/GE-Proton',
  );
  final startedProcess = StartedProcessEntity(
    stdout: const Stream.empty(),
    stderr: const Stream.empty(),
    stdin: StreamController<List<int>>(),
    exitCode: Completer<int>().future,
    kill: () => true,
  );

  late MockProcessDatasource processes;
  late MockFileSystemDatasource files;
  late GameLaunchDatasource datasource;

  setUp(() {
    processes = MockProcessDatasource();
    files = MockFileSystemDatasource();

    final appFolders = MockAppFoldersDatasource();

    datasource = GameLaunchDatasource(processes, files, appFolders);

    when(
      () => appFolders.prefixFolderOf('hollow-1'),
    ).thenReturn('/data/prefixes/hollow-1');
    when(() => files.parentOf(game.path)).thenReturn('/games/Hollow');
    when(() => files.join(any(), any())).thenAnswer(
      (call) => '${call.positionalArguments[0]}/${call.positionalArguments[1]}',
    );
    when(() => files.createFolder(any())).thenAnswer((_) async {});
    when(
      () => processes.start(
        any(),
        any(),
        environment: any(named: 'environment'),
      ),
    ).thenAnswer((_) async => startedProcess);
  });

  test(
    'given a Proton runner when starting a game then umu-run runs it from its folder in its own prefix',
    () async {
      when(
        () => files.fileExists('/runners/GE-Proton/proton'),
      ).thenReturn(true);

      await datasource.startGame(
        gameId: game.id,
        gamePath: game.path,
        runnerFolder: '/runners/GE-Proton',
      );

      verify(() => files.createFolder('/data/prefixes/hollow-1'));
      verify(
        () => processes.start(
          'env',
          ['-C', '/games/Hollow', 'umu-run', game.path],
          environment: {
            'WINEPREFIX': '/data/prefixes/hollow-1',
            'PROTONPATH': '/runners/GE-Proton',
            'GAMEID': 'umu-default',
          },
        ),
      );
    },
  );

  test(
    'given a Wine runner when starting a game then its wine runs it',
    () async {
      when(() => files.fileExists(any())).thenReturn(false);

      await datasource.startGame(
        gameId: game.id,
        gamePath: game.path,
        runnerFolder: '/runners/wine',
      );

      verify(
        () => processes.start(
          'env',
          ['-C', '/games/Hollow', '/runners/wine/bin/wine', game.path],
          environment: {'WINEPREFIX': '/data/prefixes/hollow-1'},
        ),
      );
    },
  );

  test(
    'given GameMode and Gamescope when starting a game then they wrap the runner',
    () async {
      when(() => files.fileExists(any())).thenReturn(true);
      when(() => processes.run('sh', any())).thenAnswer(
        (_) async =>
            const ProcessResultEntity(exitCode: 0, stdout: '', stderr: ''),
      );

      await datasource.startGame(
        gameId: game.id,
        gamePath: game.path,
        runnerFolder: '/runners/GE-Proton',
        launchOptions: const GameLaunchOptionsEntity(
          windowMode: WindowModeEnum.gamescope,
          windowWidth: 1280,
          windowHeight: 720,
          usesGameMode: true,
          launchArguments: '-windowed',
        ),
      );

      final startedArguments =
          verify(
                () => processes.start(
                  'env',
                  captureAny(),
                  environment: any(named: 'environment'),
                ),
              ).captured.single
              as List<String>;

      expect(startedArguments, [
        '-C',
        '/games/Hollow',
        'gamemoderun',
        'gamescope',
        '-W',
        '1280',
        '-H',
        '720',
        '-w',
        '1280',
        '-h',
        '720',
        '--',
        'umu-run',
        game.path,
        '-windowed',
      ]);
    },
  );

  test(
    'given MangoHud is not installed when starting a game with it then it fails naming it',
    () async {
      when(() => files.fileExists(any())).thenReturn(true);
      when(() => processes.run('sh', any())).thenAnswer(
        (_) async =>
            const ProcessResultEntity(exitCode: 1, stdout: '', stderr: ''),
      );

      await expectLater(
        datasource.startGame(
          gameId: game.id,
          gamePath: game.path,
          runnerFolder: '/runners/GE-Proton',
          launchOptions: const GameLaunchOptionsEntity(usesMangoHud: true),
        ),
        throwsA(
          isA<LaunchToolMissingFailure>().having(
            (failure) => failure.toolName,
            'toolName',
            'mangohud',
          ),
        ),
      );
      verifyNever(
        () => processes.start(
          any(),
          any(),
          environment: any(named: 'environment'),
        ),
      );
    },
  );
}

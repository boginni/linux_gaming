import 'package:platform_io/platform_io.dart';

import '../../domain/dto/entities/library/game_launch_options_entity.dart';
import '../../domain/failures/launch_tool_missing_failure.dart';
import '../dto/models/launch_command_model.dart';
import 'app_folders_datasource.dart';

class GameLaunchDatasource {
  const GameLaunchDatasource(
    this.processes,
    this.files,
    this.appFolders, {
    this.umuLauncherCommand = 'umu-run',
    this.umuGameId = 'umu-default',
  });

  final ProcessDatasource processes;
  final FileSystemDatasource files;
  final AppFoldersDatasource appFolders;
  final String umuLauncherCommand;
  final String umuGameId;

  /// Starts the game at [gamePath] with [runnerFolder] in its own Wine prefix.
  Future<StartedProcessEntity> startGame({
    required String gameId,
    required String gamePath,
    required String runnerFolder,
    GameLaunchOptionsEntity launchOptions = const GameLaunchOptionsEntity(),
  }) async {
    final launchCommand = buildLaunchCommand(
      gameId: gameId,
      gamePath: gamePath,
      runnerFolder: runnerFolder,
      launchOptions: launchOptions,
    );

    for (final toolName in launchCommand.toolsThatMustBeInstalled) {
      final lookupResult = await processes.run('sh', [
        '-c',
        r'command -v "$1"',
        'sh',
        toolName,
      ]);

      if (lookupResult.exitCode != 0) {
        throw LaunchToolMissingFailure(toolName, StackTrace.current);
      }
    }

    await files.createFolder(appFolders.prefixFolderOf(gameId));

    return processes.start(
      launchCommand.program,
      launchCommand.arguments,
      environment: launchCommand.environment,
    );
  }

  /// Returns the command [startGame] runs, without running it.
  LaunchCommandModel buildLaunchCommand({
    required String gameId,
    required String gamePath,
    required String runnerFolder,
    required GameLaunchOptionsEntity launchOptions,
  }) {
    final prefixFolder = appFolders.prefixFolderOf(gameId);
    final isProtonRunner = files.fileExists(files.join(runnerFolder, 'proton'));
    final wineBinary = files.join(files.join(runnerFolder, 'bin'), 'wine');

    return LaunchCommandModel.forGame(
      gamePath: gamePath,
      gameFolder: files.parentOf(gamePath),
      runnerCommand: [if (isProtonRunner) umuLauncherCommand else wineBinary],
      runnerEnvironment: {
        'WINEPREFIX': prefixFolder,
        if (isProtonRunner) 'PROTONPATH': runnerFolder,
        if (isProtonRunner) 'GAMEID': umuGameId,
      },
      launchOptions: launchOptions,
    );
  }
}

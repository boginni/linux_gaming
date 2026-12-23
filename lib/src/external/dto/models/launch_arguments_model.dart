/// The [LaunchArgumentsModel.parse]d launch arguments field, like Steam's.
///
/// ```
/// WINEDLLOVERRIDES="version=n,b" strace -f %command% -windowed
/// ```
///
/// Without `%command%`, the leading `NAME=value` words are [environment] and
/// the rest are [gameArguments]. With it, what comes before is [environment]
/// then a [wrapperCommand], and what comes after is [gameArguments].
class LaunchArgumentsModel {
  const LaunchArgumentsModel({
    required this.environment,
    required this.wrapperCommand,
    required this.gameArguments,
  });

  final Map<String, String> environment;
  final List<String> wrapperCommand;
  final List<String> gameArguments;

  factory LaunchArgumentsModel.parse(
    String launchArguments, {
    String commandPlaceholder = '%command%',
  }) {
    final words = splitWords(launchArguments);
    final commandIndex = words.indexOf(commandPlaceholder);
    final hasCommandPlaceholder = commandIndex >= 0;
    final wordsBeforeGame = hasCommandPlaceholder
        ? words.sublist(0, commandIndex)
        : words;
    final environment = <String, String>{};
    var variableCount = 0;

    for (final word in wordsBeforeGame) {
      if (isEnvironmentAssignment(word) == false) {
        break;
      }

      final equalsIndex = word.indexOf('=');

      environment[word.substring(0, equalsIndex)] = word.substring(
        equalsIndex + 1,
      );
      variableCount++;
    }

    final wordsAfterVariables = wordsBeforeGame.sublist(variableCount);

    return LaunchArgumentsModel(
      environment: environment,
      wrapperCommand: hasCommandPlaceholder ? wordsAfterVariables : const [],
      gameArguments: hasCommandPlaceholder
          ? words.sublist(commandIndex + 1)
          : wordsAfterVariables,
    );
  }

  static bool isEnvironmentAssignment(String word) =>
      RegExp('^[A-Za-z_][A-Za-z0-9_]*=').hasMatch(word);

  /// Splits [text] into words like a shell, keeping backslashes.
  ///
  /// QUIRK: quoted parts join the text next to them (`A="b c"` is `A=b c`),
  /// and backslashes are not escapes, so Windows paths stay as typed.
  static List<String> splitWords(String text) {
    final words = <String>[];
    final currentWord = StringBuffer();
    var isInWord = false;
    String? openQuote;

    for (final character in text.split('')) {
      final isQuote = character == '"' || character == "'";
      final isSpace = character.trim().isEmpty;

      if (openQuote != null) {
        if (character == openQuote) {
          openQuote = null;
        } else {
          currentWord.write(character);
        }
      } else if (isQuote) {
        openQuote = character;
        isInWord = true;
      } else if (isSpace) {
        if (isInWord) {
          words.add(currentWord.toString());
          currentWord.clear();
          isInWord = false;
        }
      } else {
        currentWord.write(character);
        isInWord = true;
      }
    }

    if (isInWord) {
      words.add(currentWord.toString());
    }

    return words;
  }
}

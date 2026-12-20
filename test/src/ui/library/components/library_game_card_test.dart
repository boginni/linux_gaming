import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/game_file_kind_enum.dart';
import 'package:linux_gaming/src/domain/dto/entities/library/library_game_entity.dart';
import 'package:linux_gaming/src/ui/library/components/library_game_card.dart';

import '../../../../material_app_testing.dart';

void main() {
  final game = LibraryGameEntity(
    id: 'hollow-1',
    path: '/games/Hollow/Game.exe',
    name: 'Hollow',
    kind: GameFileKindEnum.windows,
    addedAt: DateTime(2026),
    runnerFolder: '/runners/GE-Proton',
  );

  Future<List<String>> tapOn(WidgetTester tester, Finder target) async {
    final calls = <String>[];

    await tester.pumpWidget(
      MaterialAppTesting(
        builder: (context) {
          return SizedBox(
            width: 220,
            height: 300,
            child: LibraryGameCard(
              game: game,
              isRunning: false,
              onPlay: () => calls.add('play'),
              onSetUp: () => calls.add('set up'),
              onRemove: () => calls.add('remove'),
              onShowInFiles: (path) => calls.add('show'),
            ),
          );
        },
      ),
    );
    await tester.tap(target);

    return calls;
  }

  testWidgets(
    'given a game card when the card is clicked then Setup opens',
    (tester) async {
      expect(await tapOn(tester, find.text('Hollow')), ['set up']);
    },
  );

  testWidgets(
    'given a game card when Play is clicked then the game plays',
    (tester) async {
      expect(await tapOn(tester, find.text('Play')), ['play']);
    },
  );
}

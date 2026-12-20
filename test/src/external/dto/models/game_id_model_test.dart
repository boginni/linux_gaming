import 'package:flutter_test/flutter_test.dart';
import 'package:linux_gaming/src/external/dto/models/game_id_model.dart';

void main() {
  test('given a path when making its id then it starts readable', () {
    final gameId = const GameIdModel(
      '/games/Hollow Knight/Hollow Knight.exe',
    ).id;

    expect(gameId, startsWith('hollow-knight-'));
    expect(gameId, matches(RegExp(r'-[0-9a-f]{8}$')));
  });

  test('given the same path twice when making ids then they match', () {
    expect(
      const GameIdModel('/games/Game.exe').id,
      const GameIdModel('/games/Game.exe').id,
    );
  });

  test('given two folders with the same file name then the ids differ', () {
    expect(
      const GameIdModel('/games/one/Game.exe').id,
      isNot(const GameIdModel('/games/two/Game.exe').id),
    );
  });

  test('given "a" when hashing then it is the known FNV-1a value', () {
    expect(const GameIdModel('a').id, 'a-e40c292c');
  });
}

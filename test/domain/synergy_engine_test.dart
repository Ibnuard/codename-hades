import 'package:codename_zeus/domain/board/board.dart';
import 'package:codename_zeus/domain/cards/card.dart';
import 'package:codename_zeus/domain/cards/card_values.dart';
import 'package:codename_zeus/domain/cards/faction.dart';
import 'package:codename_zeus/domain/combat/synergy_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = SynergyEngine();

  GameCard mk(Faction f, {int t = 5, int r = 5, int b = 5, int l = 5}) =>
      GameCard(
        id: 'test_${f.name}',
        name: 'T',
        faction: f,
        values: CardValues(top: t, right: r, bottom: b, left: l),
      );

  test('no synergy with single faction member', () {
    var board = Board.empty();
    board = board.withCell(
      0,
      BoardCell(card: mk(Faction.olympian, t: 5), owner: PlayerSide.player),
    );

    final result = engine.evaluate(board);

    expect(result[0]!.top, 5); // no boost, only 1 olympian
  });

  test('olympian synergy: +1 highest edge with >=2 olympians', () {
    var board = Board.empty();
    board = board.withCell(
      0,
      BoardCell(
        card: mk(Faction.olympian, t: 7, r: 5, b: 5, l: 5),
        owner: PlayerSide.player,
      ),
    );
    board = board.withCell(
      1,
      BoardCell(card: mk(Faction.olympian, t: 3), owner: PlayerSide.player),
    );

    final result = engine.evaluate(board);

    // cell0 highest = top(7) -> becomes 8
    expect(result[0]!.top, 8);
    // cell1 highest = top(3)... but all equal at 5? no: t=3,r=5,b=5,l=5 -> highest=5 (right)
    expect(result[1]!.right, 6);
  });

  test('underworld synergy does not add an undocumented value bonus', () {
    var board = Board.empty();
    board = board.withCell(
      0,
      BoardCell(card: mk(Faction.underworld, b: 5), owner: PlayerSide.player),
    );
    board = board.withCell(
      2,
      BoardCell(card: mk(Faction.underworld, b: 3), owner: PlayerSide.player),
    );

    final result = engine.evaluate(board);

    expect(result[0]!.bottom, 5);
    expect(result[2]!.bottom, 3);
  });

  test('monster fear: two controlled monsters debuff adjacent enemies', () {
    var board = Board.empty();
    // monster at 4 (player), enemy olympian at 1 (adjacent)
    board = board.withCell(
      4,
      BoardCell(card: mk(Faction.monster), owner: PlayerSide.player),
    );
    board = board.withCell(
      8,
      BoardCell(card: mk(Faction.monster), owner: PlayerSide.player),
    );
    board = board.withCell(
      1,
      BoardCell(
        card: mk(Faction.olympian, t: 5, r: 5, b: 5, l: 5),
        owner: PlayerSide.enemy,
      ),
    );

    final result = engine.evaluate(board);

    // cell1 adjacent to enemy monster -> -1 all edges
    expect(result[1]!.top, 4);
    expect(result[1]!.right, 4);
    expect(result[1]!.bottom, 4);
    expect(result[1]!.left, 4);
  });

  test('monster does not debuff same-owner cards', () {
    var board = Board.empty();
    board = board.withCell(
      4,
      BoardCell(card: mk(Faction.monster), owner: PlayerSide.player),
    );
    board = board.withCell(
      8,
      BoardCell(card: mk(Faction.monster), owner: PlayerSide.player),
    );
    board = board.withCell(
      1,
      BoardCell(card: mk(Faction.olympian, t: 5), owner: PlayerSide.player),
    );

    final result = engine.evaluate(board);

    expect(result[1]!.top, 5); // same owner, no debuff
  });

  test('values clamped to 1-10 range', () {
    var board = Board.empty();
    board = board.withCell(
      0,
      BoardCell(card: mk(Faction.monster), owner: PlayerSide.player),
    );
    board = board.withCell(
      3,
      BoardCell(card: mk(Faction.monster), owner: PlayerSide.player),
    );
    board = board.withCell(
      1,
      BoardCell(
        card: mk(Faction.olympian, t: 1, r: 1, b: 1, l: 1),
        owner: PlayerSide.enemy,
      ),
    );

    final result = engine.evaluate(board);

    // 1 - 1 = 0, clamped to 1
    expect(result[1]!.top, 1);
  });

  test('opponent faction cards do not activate player synergy', () {
    var board = Board.empty();
    board = board.withCell(
      0,
      BoardCell(
        card: mk(Faction.olympian, t: 7),
        owner: PlayerSide.player,
      ),
    );
    board = board.withCell(
      1,
      BoardCell(
        card: mk(Faction.olympian, t: 7),
        owner: PlayerSide.enemy,
      ),
    );

    final result = engine.evaluate(board);

    expect(result[0]!.top, 7);
    expect(result[1]!.top, 7);
  });
}

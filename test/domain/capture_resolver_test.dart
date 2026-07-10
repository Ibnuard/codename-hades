import 'package:codename_zeus/domain/board/board.dart';
import 'package:codename_zeus/domain/cards/card.dart';
import 'package:codename_zeus/domain/cards/card_values.dart';
import 'package:codename_zeus/domain/cards/faction.dart';
import 'package:codename_zeus/domain/combat/capture_resolver.dart';
import 'package:codename_zeus/domain/combat/synergy_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// All test cards use Faction.hero — no synergy effects, isolating capture
/// logic. Synergy tested separately in synergy_engine_test.dart.
void main() {
  const synergy = SynergyEngine();
  const resolver = CaptureResolver(synergy);

  GameCard mk({int t = 5, int r = 5, int b = 5, int l = 5}) => GameCard(
    id: 'test_$t$r$b$l',
    name: 'T',
    faction: Faction.hero,
    values: CardValues(top: t, right: r, bottom: b, left: l),
  );

  test('direct capture: higher edge captures lower opposing edge', () {
    var board = Board.empty();
    board = board.withCell(
      1,
      BoardCell(card: mk(b: 5), owner: PlayerSide.enemy),
    );
    board = board.withCell(
      4,
      BoardCell(card: mk(t: 9), owner: PlayerSide.player),
    );

    final (newBoard, result) = resolver.resolve(board, 4, PlayerSide.player);

    expect(result.captures.length, 1);
    expect(newBoard.ownerAt(1), PlayerSide.player);
    expect(result.chainDepth, 1);
  });

  test('no capture when placed edge is lower', () {
    var board = Board.empty();
    board = board.withCell(
      1,
      BoardCell(card: mk(b: 9), owner: PlayerSide.enemy),
    );
    board = board.withCell(
      4,
      BoardCell(card: mk(t: 5), owner: PlayerSide.player),
    );

    final (newBoard, result) = resolver.resolve(board, 4, PlayerSide.player);

    expect(result.captures, isEmpty);
    expect(newBoard.ownerAt(1), PlayerSide.enemy);
  });

  test('captures multiple neighbors in one placement', () {
    var board = Board.empty();
    board = board.withCell(
      1,
      BoardCell(card: mk(b: 1), owner: PlayerSide.enemy),
    );
    board = board.withCell(
      3,
      BoardCell(card: mk(r: 1), owner: PlayerSide.enemy),
    );
    board = board.withCell(
      5,
      BoardCell(card: mk(l: 1), owner: PlayerSide.enemy),
    );
    board = board.withCell(
      7,
      BoardCell(card: mk(t: 1), owner: PlayerSide.enemy),
    );
    board = board.withCell(
      4,
      BoardCell(card: mk(t: 9, r: 9, b: 9, l: 9), owner: PlayerSide.player),
    );

    final (newBoard, result) = resolver.resolve(board, 4, PlayerSide.player);

    expect(result.captures.length, 4);
    expect(newBoard.countFor(PlayerSide.player), 5);
  });

  test('chain capture: newly captured card captures its neighbors', () {
    // Layout (row-major):
    //   [0]            [1 enemy t:1 b:9]  [2]
    //   [3]            [4 enemy t:1 b:9]  [5]
    //   [6]            [7 player t:9]     [8]
    //
    // Player places at 7 (top=9). Cell 4 has bottom=9... no.
    // Chain: player at 7 (top=9) captures cell 4 (bottom=1).
    // Cell 4 has top=9 → captures cell 1 (bottom=1) via chain.
    var board = Board.empty();
    board = board.withCell(
      1,
      BoardCell(card: mk(t: 9, b: 1), owner: PlayerSide.enemy),
    );
    board = board.withCell(
      4,
      BoardCell(card: mk(t: 9, b: 1), owner: PlayerSide.enemy),
    );
    board = board.withCell(
      7,
      BoardCell(card: mk(t: 9), owner: PlayerSide.player),
    );

    final (newBoard, result) = resolver.resolve(board, 7, PlayerSide.player);

    expect(result.captures.length, 2);
    expect(result.chainDepth, 2);
    expect(newBoard.ownerAt(4), PlayerSide.player);
    expect(newBoard.ownerAt(1), PlayerSide.player);
    expect(result.captures.first.chainLevel, 1);
    expect(result.captures.last.chainLevel, 2);
  });

  test('chain depth 3: vertical cascade', () {
    // Player at cell 1 (top-middle, bottom=9). Captures cell 4 (enemy, top=1).
    // Cell 4 has bottom=9 → captures cell 7 (enemy, top=1).
    // Chain: 1→4→7, depth 3 (1=direct, 2=chain, 3=chain).
    //
    // BUT: cell 4 bottom=9 vs cell 7 top=1. Cell 7 has no occupied neighbors
    // below (row 2 is last), so chain stops. Depth = 2 (level 1 + level 2).
    //
    // Wait — the placed card at 1 captures cell 4 (chainLevel 1, direct).
    // Then cell 4 captures cell 7 (chainLevel 2). chainDepth = 2.
    // For depth 3 we need a 4th cell. Max 3x3 = 9 cells, vertical chain
    // max 3 cells (rows 0,1,2) = depth 2 (placed + 2 captured).
    //
    // Actually: placed card IS depth 1. First capture = chainLevel 1.
    // Second capture (from first captured card) = chainLevel 2.
    // Third capture (from second captured card) = chainLevel 3.
    // For 3 captures we need 4 cells in a line — but 3x3 only has 3 rows.
    // Use horizontal: cells 3→4→5→... no, 4 is the placer.
    // Use L-shape or diagonal? No, captures are directional.
    //
    // Simplest depth-3: place at corner, chain around the edge.
    // Place at 0 (top-left, right=9). Captures 1 (left=1). 1 has right=9 → captures 2 (left=1). Depth=2.
    // That's only depth 2. For depth 3:
    // Place at 0, captures 1, 1 captures 2, 2 captures... nothing (end of row).
    //
    // Actually chainDepth = max(chainLevel). With 2 captures:
    //   capture 1: chainLevel 1 (direct from placed card)
    //   capture 2: chainLevel 2 (from first captured card)
    //   chainDepth = 2.
    //
    // For chainDepth 3, need 3 captures with chainLevels 1,2,3.
    // Place at 0, right=9. Cell 1 enemy left=1 (captured, lvl 1). Cell 1 right=9. Cell 2 enemy left=1 (captured, lvl 2). Cell 2 bottom=9. Cell 5 enemy top=1 (captured, lvl 3). Chain!
    var board = Board.empty();
    board = board.withCell(
      1,
      BoardCell(card: mk(l: 1, r: 9), owner: PlayerSide.enemy),
    );
    board = board.withCell(
      2,
      BoardCell(card: mk(l: 1, b: 9), owner: PlayerSide.enemy),
    );
    board = board.withCell(
      5,
      BoardCell(card: mk(t: 1), owner: PlayerSide.enemy),
    );
    board = board.withCell(
      0,
      BoardCell(card: mk(r: 9), owner: PlayerSide.player),
    );

    final (newBoard, result) = resolver.resolve(board, 0, PlayerSide.player);

    expect(result.captures.length, 3);
    expect(result.chainDepth, 3);
    expect(newBoard.ownerAt(1), PlayerSide.player);
    expect(newBoard.ownerAt(2), PlayerSide.player);
    expect(newBoard.ownerAt(5), PlayerSide.player);
  });

  test(
    'soulDrag passive: captured underworld drags adjacent enemy card back',
    () {
      final hades = GameCard(
        id: 'hades_test',
        name: 'Hades',
        faction: Faction.underworld,
        values: const CardValues(top: 2, right: 2, bottom: 2, left: 2),
        passive: const CardPassive(
          id: 'soul_drag',
          description: 'drag',
          type: PassiveType.soulDrag,
        ),
      );
      final strongPlayer = mk(b: 9);

      var board = Board.empty();
      board = board.withCell(
        4,
        BoardCell(card: hades, owner: PlayerSide.enemy),
      );
      board = board.withCell(
        1,
        BoardCell(card: strongPlayer, owner: PlayerSide.player),
      );

      final (newBoard, result) = resolver.resolve(board, 1, PlayerSide.player);

      expect(result.captures.length, 1);
      expect(newBoard.ownerAt(4), PlayerSide.player);
      // soulDrag: Hades drags an adjacent player card back to enemy.
      expect(newBoard.ownerAt(1), PlayerSide.enemy);
    },
  );

  test('two Underworld cards activate mutual-capture synergy', () {
    final underworld = GameCard(
      id: 'shade_test',
      name: 'Shade',
      faction: Faction.underworld,
      values: const CardValues(top: 2, right: 2, bottom: 2, left: 2),
    );
    var board = Board.empty();
    board = board.withCell(
      4,
      BoardCell(card: underworld, owner: PlayerSide.enemy),
    );
    board = board.withCell(
      8,
      BoardCell(card: underworld, owner: PlayerSide.enemy),
    );
    board = board.withCell(
      1,
      BoardCell(card: mk(b: 9), owner: PlayerSide.player),
    );

    final (newBoard, result) = resolver.resolve(board, 1, PlayerSide.player);

    expect(result.totalCaptured, 1);
    expect(newBoard.ownerAt(4), PlayerSide.player);
    expect(newBoard.ownerAt(1), PlayerSide.enemy);
  });
}

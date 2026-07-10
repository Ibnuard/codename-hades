import 'package:codename_zeus/domain/board/board.dart';
import 'package:codename_zeus/domain/cards/card.dart';
import 'package:codename_zeus/domain/cards/card_values.dart';
import 'package:codename_zeus/domain/cards/faction.dart';
import 'package:codename_zeus/domain/combat/battle_simulator.dart';
import 'package:codename_zeus/domain/combat/battle_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sim = BattleSimulator();

  GameCard mk({int t = 5, int r = 5, int b = 5, int l = 5}) => GameCard(
    id: 't_$t$r$b$l',
    name: 'T',
    faction: Faction.hero,
    values: CardValues(top: t, right: r, bottom: b, left: l),
  );

  test('placeCard removes card from hand and places on board', () {
    final state = sim.start(
      playerHand: [mk(t: 9)],
      enemyHand: [],
      firstTurn: Turn.player,
    );

    final next = sim.placeCard(state, 0, 0);

    expect(next.playerHand, isEmpty);
    expect(next.board.cardAt(0), isNotNull);
    expect(next.board.ownerAt(0), PlayerSide.player);
  });

  test('placeCard captures adjacent enemy card', () {
    final enemyCard = mk(b: 1);
    final playerCard = mk(t: 9);

    final state = sim
        .start(playerHand: [playerCard], enemyHand: [], firstTurn: Turn.player)
        .copyWith(
          board: Board.empty().withCell(
            1,
            BoardCell(card: enemyCard, owner: PlayerSide.enemy),
          ),
        );

    final next = sim.placeCard(state, 0, 4);

    expect(next.board.ownerAt(1), PlayerSide.player); // captured
  });

  test('turn switches after placement', () {
    final state = sim.start(
      playerHand: [mk(), mk()],
      enemyHand: [mk(), mk()],
      firstTurn: Turn.player,
    );

    final next = sim.placeCard(state, 0, 0);

    expect(next.turn, Turn.enemy);
  });

  test('battle ends in playerWin when board full + player has more cards', () {
    final playerCards = List.generate(5, (i) => mk(t: 5));
    final enemyCards = List.generate(4, (i) => mk(t: 5));

    var state = sim.start(
      playerHand: playerCards,
      enemyHand: enemyCards,
      firstTurn: Turn.player,
    );

    state = sim.placeCard(state, 0, 0); // p
    state = sim.placeCard(state, 0, 1); // e
    state = sim.placeCard(state, 0, 2); // p
    state = sim.placeCard(state, 0, 3); // e
    state = sim.placeCard(state, 0, 4); // p
    state = sim.placeCard(state, 0, 5); // e
    state = sim.placeCard(state, 0, 6); // p
    state = sim.placeCard(state, 0, 7); // e
    state = sim.placeCard(state, 0, 8); // p — board full

    expect(state.board.isFull(), isTrue);
    expect(state.isOver, isTrue);
    expect(state.status, BattleStatus.playerWin);
    expect(state.playerScore, greaterThan(state.enemyScore));
  });

  test('placeCard is immutable — original state unchanged', () {
    final state = sim.start(
      playerHand: [mk()],
      enemyHand: [],
      firstTurn: Turn.player,
    );

    final next = sim.placeCard(state, 0, 0);

    expect(state.playerHand.length, 1);
    expect(next.playerHand.length, 0);
    expect(state.board.cardAt(0), isNull);
  });

  test('cannot place on occupied cell — returns unchanged state', () {
    final state = sim.start(
      playerHand: [mk(), mk()],
      enemyHand: [],
      firstTurn: Turn.player,
    );

    final first = sim.placeCard(state, 0, 4);
    final second = sim.placeCard(first, 0, 4); // occupied

    expect(second, same(first)); // no-op
  });

  test('out-of-range cell is rejected without throwing', () {
    final state = sim.start(
      playerHand: [mk()],
      enemyHand: [mk()],
      firstTurn: Turn.player,
    );

    expect(sim.placeCard(state, 0, -1), same(state));
    expect(sim.placeCard(state, 0, 9), same(state));
  });

  test('battle collections cannot be mutated from outside', () {
    final state = sim.start(
      playerHand: [mk()],
      enemyHand: [mk()],
      firstTurn: Turn.player,
    );

    expect(() => state.playerHand.add(mk()), throwsUnsupportedError);
    expect(
      () => state.board.cells[0] = BoardCell(
        card: mk(),
        owner: PlayerSide.player,
      ),
      throwsUnsupportedError,
    );
  });
}

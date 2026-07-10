import 'package:codename_zeus/domain/board/board.dart';
import 'package:codename_zeus/domain/ai/heuristic_ai.dart';
import 'package:codename_zeus/domain/cards/card.dart';
import 'package:codename_zeus/domain/cards/card_values.dart';
import 'package:codename_zeus/domain/cards/faction.dart';
import 'package:codename_zeus/domain/combat/battle_simulator.dart';
import 'package:codename_zeus/domain/combat/battle_state.dart';
import 'package:codename_zeus/domain/entities/enemy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ai = HeuristicAI();
  final sim = BattleSimulator();

  GameCard mk({int t = 5, int r = 5, int b = 5, int l = 5}) => GameCard(
    id: 't_$t$r$b$l',
    name: 'T',
    faction: Faction.hero,
    values: CardValues(top: t, right: r, bottom: b, left: l),
  );

  test('AI returns a valid move when enemy turn + hand non-empty', () {
    final state = sim.start(
      playerHand: [],
      enemyHand: [mk(t: 9), mk(t: 3)],
      firstTurn: Turn.enemy,
    );

    final enemy = Enemy(
      id: 'test',
      name: 'Test',
      faction: Faction.monster,
      deck: [],
    );

    final move = ai.chooseMove(state, enemy);

    expect(move, isNotNull);
    expect(move!.handIndex, inInclusiveRange(0, 1));
    expect(move.cellIndex, inInclusiveRange(0, 8));
  });

  test('AI returns null when battle is over', () {
    final state = sim.start(
      playerHand: [mk()],
      enemyHand: [mk()],
      firstTurn: Turn.player,
    );

    final overState = state.copyWith(status: BattleStatus.playerWin);
    final enemy = Enemy(id: 't', name: 'T', faction: Faction.monster, deck: []);

    expect(ai.chooseMove(overState, enemy), isNull);
  });

  test('AI returns null when not enemy turn', () {
    final state = sim.start(
      playerHand: [mk()],
      enemyHand: [mk()],
      firstTurn: Turn.player,
    );

    final enemy = Enemy(id: 't', name: 'T', faction: Faction.monster, deck: []);

    expect(ai.chooseMove(state, enemy), isNull);
  });

  test('aggressive AI prefers move with most captures', () {
    // Enemy has one strong card. Player has weak card at cell 1.
    // AI should place where it captures.
    final playerWeakCard = mk(b: 1);
    final enemyStrongCard = mk(t: 9);

    final baseState = sim.start(
      playerHand: [],
      enemyHand: [enemyStrongCard],
      firstTurn: Turn.enemy,
    );

    // Pre-place player weak card at cell 4 (center).
    final state = baseState.copyWith(
      board: baseState.board.withCell(
        4,
        BoardCell(card: playerWeakCard, owner: PlayerSide.player),
      ),
    );

    final enemy = Enemy(
      id: 't',
      name: 'T',
      faction: Faction.monster,
      deck: [],
      personality: AiPersonality.aggressive,
    );

    final move = ai.chooseMove(state, enemy);

    expect(move, isNotNull);
    // Should place adjacent to cell 4 (at 1, 3, 5, or 7) to capture it.
    expect({1, 3, 5, 7}, contains(move!.cellIndex));
  });
}

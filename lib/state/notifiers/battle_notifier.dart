import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/rng.dart';
import '../../domain/ai/heuristic_ai.dart';
import '../../domain/cards/card.dart';
import '../../domain/cards/card_pool.dart';
import '../../domain/combat/battle_simulator.dart';
import '../../domain/combat/battle_state.dart';
import '../../domain/entities/enemy.dart';

/// Owns the battle lifecycle and delegates all rule changes to the pure domain.
class BattleNotifier extends Notifier<BattleState?> {
  late final BattleSimulator _sim;
  late final HeuristicAI _ai;
  late final GameRng _rng;

  Enemy? _enemy;
  bool _enemyThinking = false;

  @override
  BattleState? build() {
    _sim = BattleSimulator();
    _ai = HeuristicAI();
    _rng = GameRng();
    return null;
  }

  /// Starts a deterministic battle when a seeded [rng] is supplied.
  void startBattle(
    Enemy enemy, {
    Turn? firstTurn,
    GameRng? rng,
    List<GameCard>? playerDeck,
  }) {
    final random = rng ?? _rng;
    final playerHand = random.shuffle(playerDeck ?? CardPool.all);
    _enemy = enemy;

    state = _sim.start(
      playerHand: playerHand.take(5).toList(),
      enemyHand: enemy.deck.take(5).toList(),
      firstTurn: firstTurn ?? (random.nextBool() ? Turn.player : Turn.enemy),
    );

    if (state!.turn == Turn.enemy) {
      unawaited(_executeEnemyTurn());
    }
  }

  void placeCard(int handIndex, int cellIndex) {
    final current = state;
    if (current == null || current.isOver || !current.isPlayerTurn) return;

    state = _sim.placeCard(current, handIndex, cellIndex);
    if (!state!.isOver && state!.turn == Turn.enemy) {
      unawaited(_executeEnemyTurn());
    }
  }

  /// A short delay keeps the enemy turn readable and leaves room for juice.
  Future<void> _executeEnemyTurn() async {
    if (_enemyThinking) return;
    _enemyThinking = true;
    await Future<void>.delayed(const Duration(milliseconds: 550));

    final current = state;
    final enemy = _enemy;
    if (current == null ||
        current.isOver ||
        enemy == null ||
        current.turn != Turn.enemy) {
      _enemyThinking = false;
      return;
    }

    final move = _ai.chooseMove(current, enemy);
    if (move != null) {
      state = _sim.placeCard(current, move.handIndex, move.cellIndex);
    }
    _enemyThinking = false;
  }

  void endBattle() {
    _enemy = null;
    _enemyThinking = false;
    state = null;
  }
}

import '../combat/battle_simulator.dart';
import '../combat/battle_state.dart';
import '../combat/capture_resolver.dart';
import '../combat/combo_calculator.dart';
import '../combat/synergy_engine.dart';
import '../entities/enemy.dart';

/// A chosen enemy move: handIndex → cellIndex.
class EnemyMove {
  const EnemyMove({required this.handIndex, required this.cellIndex});
  final int handIndex;
  final int cellIndex;

  @override
  String toString() => 'EnemyMove(hand=$handIndex, cell=$cellIndex)';
}

/// Heuristic AI (architecture §1.6, §4.5). Scores each playable
/// (card, cell) by simulating the placement + counting captures + chain.
/// Personality tweaks the scoring weights.
///
/// ponytail: minimax depth 2-3 for bosses. Add MinimaxAI when boss balance
/// needs it. Upgrade: lookahead with alpha-beta on BattleSimulator.
class HeuristicAI {
  HeuristicAI({
    SynergyEngine? synergy,
    CaptureResolver? resolver,
    ComboCalculator? combo,
  }) : _sim = BattleSimulator(
         synergy: synergy,
         resolver: resolver,
         combo: combo,
       );

  final BattleSimulator _sim;

  /// Returns the best move, or null if enemy can't act.
  EnemyMove? chooseMove(BattleState state, Enemy enemy) {
    if (state.isOver || state.turn != Turn.enemy) return null;
    if (state.enemyHand.isEmpty) return null;

    EnemyMove? best;
    double bestScore = double.negativeInfinity;

    for (var h = 0; h < state.enemyHand.length; h++) {
      for (var cell = 0; cell < 9; cell++) {
        if (!state.board.cellAt(cell).isEmpty) continue;

        final score = _scoreMove(state, h, cell, enemy);
        if (score > bestScore) {
          bestScore = score;
          best = EnemyMove(handIndex: h, cellIndex: cell);
        }
      }
    }
    return best;
  }

  double _scoreMove(
    BattleState state,
    int handIndex,
    int cellIndex,
    Enemy enemy,
  ) {
    final next = _sim.placeCard(state, handIndex, cellIndex);
    final result = next.lastPlacement;
    if (result == null) return _personalityBase(enemy);

    final captures = result.totalCaptured.toDouble();
    final chain = result.chainDepth.toDouble();
    final boardControl = next.enemyScore - next.playerScore;

    switch (enemy.personality) {
      case AiPersonality.aggressive:
        // Maximize immediate captures + chain potential.
        return captures * 2 + chain + boardControl * 0.5;
      case AiPersonality.defensive:
        // Prefer corner/edge cells + minimize player's capture potential.
        final positional = _positionalValue(cellIndex);
        return captures + positional + boardControl;
      case AiPersonality.synergyAware:
        // Favor faction adjacency (approx via captures + control).
        return captures * 1.5 + chain * 0.5 + boardControl * 0.8;
    }
  }

  /// Corners (4) are safest (2 exposed edges); edges (4) medium; center (1)
  /// riskiest (4 exposed edges). Defensive AI leans safe.
  double _positionalValue(int cellIndex) {
    final corners = {0, 2, 6, 8};
    final edges = {1, 3, 5, 7};
    if (corners.contains(cellIndex)) return 2.0;
    if (edges.contains(cellIndex)) return 1.0;
    return 0.0; // center
  }

  double _personalityBase(Enemy enemy) =>
      enemy.personality == AiPersonality.defensive ? 1.0 : 0.0;
}

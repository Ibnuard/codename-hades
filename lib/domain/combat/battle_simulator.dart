import '../board/board.dart';
import '../cards/card.dart';
import 'battle_state.dart';
import 'capture_resolver.dart';
import 'combo_calculator.dart';
import 'synergy_engine.dart';

/// Pure-function battle engine. State in → state out. No Flutter/Flame.
/// Per architecture §4.2 pipeline: place → capture → chain → synergy →
/// recalc score → switch turn OR end battle.
class BattleSimulator {
  BattleSimulator({
    SynergyEngine? synergy,
    CaptureResolver? resolver,
    ComboCalculator? combo,
  }) : _synergy = synergy ?? const SynergyEngine(),
       _resolver = resolver ?? CaptureResolver(synergy ?? const SynergyEngine()),
       _combo = combo ?? const ComboCalculator();

  final SynergyEngine _synergy;
  final CaptureResolver _resolver;
  final ComboCalculator _combo;

  /// Starts a battle with the given hands + first-turn coin flip result.
  BattleState start({
    required List<GameCard> playerHand,
    required List<GameCard> enemyHand,
    required Turn firstTurn,
  }) {
    return BattleState(
      board: Board.empty(),
      playerHand: List.unmodifiable(playerHand),
      enemyHand: List.unmodifiable(enemyHand),
      enemyDeckSize: 0,
      turn: firstTurn,
      status: BattleStatus.ongoing,
      turnCount: 0,
    );
  }

  /// Places the card at [handIndex] onto [cellIndex] for the current side.
  /// Returns new state with captures applied, turn switched, status updated.
  BattleState placeCard(BattleState state, int handIndex, int cellIndex) {
    if (state.isOver) return state;
    if (cellIndex < 0 || cellIndex >= state.board.cells.length) return state;
    if (state.turn == Turn.player &&
        (handIndex < 0 || handIndex >= state.playerHand.length)) {
      return state;
    }
    if (state.turn == Turn.enemy &&
        (handIndex < 0 || handIndex >= state.enemyHand.length)) {
      return state;
    }
    if (!state.board.cellAt(cellIndex).isEmpty) return state;

    final isPlayer = state.turn == Turn.player;
    final hand = isPlayer ? state.playerHand : state.enemyHand;
    final card = hand[handIndex];
    final placer = isPlayer ? PlayerSide.player : PlayerSide.enemy;

    // 1+2. place on board
    final placedBoard = state.board.withCell(
      cellIndex,
      BoardCell(card: card, owner: placer),
    );

    // 3+4. resolve captures + chain (synergy effective values computed inside)
    final (newBoard, result) = _resolver.resolve(
      placedBoard,
      cellIndex,
      placer,
    );

    // 5. remove card from hand
    final newHand = [...hand]..removeAt(handIndex);
    final newPlayerHand = isPlayer ? newHand : state.playerHand;
    final newEnemyHand = isPlayer ? state.enemyHand : newHand;

    // 6. recalc score + 7. switch turn or end battle
    final nextTurn = isPlayer ? Turn.enemy : Turn.player;
    final status = _resolveStatus(newBoard, newPlayerHand, newEnemyHand);

    return state.copyWith(
      board: newBoard,
      playerHand: newPlayerHand,
      enemyHand: newEnemyHand,
      turn: status == BattleStatus.ongoing ? nextTurn : state.turn,
      status: status,
      turnCount: state.turnCount + 1,
      lastPlacement: result,
    );
  }

  /// Win condition (architecture §1.2): grid full → most cards wins.
  BattleStatus _resolveStatus(
    Board board,
    List<GameCard> playerHand,
    List<GameCard> enemyHand,
  ) {
    // Battle ends when board is full OR both hands empty.
    if (!board.isFull() && (playerHand.isNotEmpty || enemyHand.isNotEmpty)) {
      return BattleStatus.ongoing;
    }
    final p = board.countFor(PlayerSide.player);
    final e = board.countFor(PlayerSide.enemy);
    if (p > e) return BattleStatus.playerWin;
    if (e > p) return BattleStatus.enemyWin;
    return BattleStatus.draw;
  }

  /// Exposes the combo calculator for UI (floating "×2!" popups).
  ComboCalculator get combo => _combo;
  CaptureResolver get resolver => _resolver;
  SynergyEngine get synergy => _synergy;
}

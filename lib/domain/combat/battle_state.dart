import '../board/board.dart';
import '../cards/card.dart';
import 'placement_result.dart';

/// Who acts next.
enum Turn { player, enemy }

/// Win/loss/in-progress flag for a battle.
enum BattleStatus { ongoing, playerWin, enemyWin, draw }

/// Immutable snapshot of a battle. Every action returns a new instance.
/// Per architecture §4.2: state is immutable → undo/replay/AI-sim trivial.
class BattleState {
  BattleState({
    required this.board,
    required List<GameCard> playerHand,
    required List<GameCard> enemyHand,
    required this.enemyDeckSize,
    required this.turn,
    required this.status,
    required this.turnCount,
    this.lastPlacement,
  }) : playerHand = List<GameCard>.unmodifiable(playerHand),
       enemyHand = List<GameCard>.unmodifiable(enemyHand);

  final Board board;

  /// Player's visible hand (drawn from deck at battle start). 5 cards.
  final List<GameCard> playerHand;

  /// Enemy hand — cards are present but hidden until played. 5 cards.
  final List<GameCard> enemyHand;

  /// Remaining cards in enemy deck (for UI count). 0 in MVP (fixed 5-hand).
  final int enemyDeckSize;

  final Turn turn;
  final BattleStatus status;
  final int turnCount;
  final PlacementResult? lastPlacement;

  int get playerScore => board.countFor(PlayerSide.player);
  int get enemyScore => board.countFor(PlayerSide.enemy);

  bool get isOver => status != BattleStatus.ongoing;
  bool get isPlayerTurn => turn == Turn.player;

  BattleState copyWith({
    Board? board,
    List<GameCard>? playerHand,
    List<GameCard>? enemyHand,
    int? enemyDeckSize,
    Turn? turn,
    BattleStatus? status,
    int? turnCount,
    PlacementResult? lastPlacement,
  }) {
    return BattleState(
      board: board ?? this.board,
      playerHand: playerHand ?? this.playerHand,
      enemyHand: enemyHand ?? this.enemyHand,
      enemyDeckSize: enemyDeckSize ?? this.enemyDeckSize,
      turn: turn ?? this.turn,
      status: status ?? this.status,
      turnCount: turnCount ?? this.turnCount,
      lastPlacement: lastPlacement ?? this.lastPlacement,
    );
  }
}

import 'dart:collection';

import '../../core/constants.dart';
import '../board/board.dart';
import '../cards/card.dart';
import '../cards/card_values.dart';
import '../cards/faction.dart';
import 'placement_result.dart';
import 'synergy_engine.dart';

/// Resolves captures for a card placement: direct 4-direction captures plus
/// chain cascades. Synergy effective values are computed once at resolution
/// start and held fixed for the whole chain (deterministic, cheap).
///
/// ponytail: re-eval synergy per chain hop when faction-count drift mid-chain
/// starts mattering (Underworld soul-drag ownership flips). Add when balance
/// demands it. Upgrade: recompute on each flip.
class CaptureResolver {
  const CaptureResolver(this.synergy);
  final SynergyEngine synergy;

  /// [board] must already contain [card] placed at [cellIndex] owned by
  /// [placer]. Returns the board with captures applied + a PlacementResult.
  (Board, PlacementResult) resolve(
    Board board,
    int cellIndex,
    PlayerSide placer,
  ) {
    final effective = synergy.evaluate(board);
    final captures = <CaptureRecord>[];
    final flipped = HashSet<int>.of([cellIndex]);
    final frontier = Queue<int>();
    int maxChainLevel = 1;

    // Direct captures: 4 neighbors of the placed card.
    final direct = _captureNeighbors(
      board,
      cellIndex,
      placer,
      effective,
      captures,
      flipped,
      chainLevel: 1,
    );
    for (final c in direct) {
      frontier.add(c);
    }

    // Chain: each newly captured card re-evaluates its neighbors.
    while (frontier.isNotEmpty) {
      final current = frontier.removeFirst();
      final level = _chainLevelOf(current, captures) + 1;
      if (level > GameConstants.maxChainDepth) continue;

      final chained = _captureNeighbors(
        board,
        current,
        placer,
        effective,
        captures,
        flipped,
        chainLevel: level,
      );
      // Only bump chain depth when a chain capture actually occurs.
      if (chained.isNotEmpty) {
        if (level > maxChainLevel) maxChainLevel = level;
        for (final c in chained) {
          frontier.add(c);
        }
      }
    }

    var newBoard = board;
    for (final cap in captures) {
      final cell = newBoard.cellAt(cap.cellIndex);
      newBoard = newBoard.withCell(cap.cellIndex, cell.copyWith(owner: placer));
    }

    // Underworld synergy: when its previous owner controls at least two
    // Underworld cards, a captured one drags an adjacent capturer card back.
    // Hades' soulDrag passive guarantees the effect on its own.
    for (final cap in captures) {
      final card = board.cardAt(cap.cellIndex);
      if (card == null) continue;
      final underworldCount = _factionCount(
        board,
        card.faction,
        cap.previousOwner,
      );
      final hasSoulDrag = card.passive?.type == PassiveType.soulDrag;
      final hasUnderworldSynergy =
          card.faction == Faction.underworld &&
          underworldCount >= GameConstants.minSynergyCount;
      if (hasSoulDrag || hasUnderworldSynergy) {
        final victim = _firstAdjacentOwnedBy(newBoard, cap.cellIndex, placer);
        if (victim != null) {
          final cell = newBoard.cellAt(victim);
          newBoard = newBoard.withCell(
            victim,
            cell.copyWith(owner: cap.previousOwner),
          );
        }
      }
    }

    return (
      newBoard,
      PlacementResult(
        placedIndex: cellIndex,
        placer: placer,
        captures: captures,
        chainDepth: maxChainLevel,
      ),
    );
  }

  /// Attempts to capture enemy neighbors of [sourceIndex] in all 4 dirs.
  /// Appends CaptureRecords + returns the list of captured cell indices.
  List<int> _captureNeighbors(
    Board board,
    int sourceIndex,
    PlayerSide placer,
    Map<int, CardValues> effective,
    List<CaptureRecord> captures,
    HashSet<int> flipped, {
    required int chainLevel,
  }) {
    final captured = <int>[];
    final sourceValues =
        effective[sourceIndex] ?? board.cardAt(sourceIndex)!.values;

    for (final dir in Direction.values) {
      final neighborIdx = Board.neighborOf(sourceIndex, dir);
      if (neighborIdx == null) continue;
      if (flipped.contains(neighborIdx)) continue;

      final neighbor = board.cellAt(neighborIdx);
      if (neighbor.isEmpty) continue;
      if (neighbor.owner == placer) continue;

      final myEdge = sourceValues.valueFor(dir);
      final theirEdge = (effective[neighborIdx] ?? neighbor.card!.values)
          .valueFor(dir.opposite);

      if (myEdge > theirEdge) {
        captures.add(
          CaptureRecord(
            cellIndex: neighborIdx,
            previousOwner: neighbor.owner!,
            chainLevel: chainLevel,
          ),
        );
        flipped.add(neighborIdx);
        captured.add(neighborIdx);
      }
    }
    return captured;
  }

  int _chainLevelOf(int cellIndex, List<CaptureRecord> captures) {
    for (final c in captures) {
      if (c.cellIndex == cellIndex) return c.chainLevel;
    }
    return 1;
  }

  int? _firstAdjacentOwnedBy(Board board, int index, PlayerSide side) {
    for (final dir in Direction.values) {
      final n = Board.neighborOf(index, dir);
      if (n == null) continue;
      if (board.ownerAt(n) == side) return n;
    }
    return null;
  }

  int _factionCount(Board board, Faction faction, PlayerSide owner) {
    var count = 0;
    for (final cell in board.cells) {
      if (cell.owner == owner && cell.card?.faction == faction) count++;
    }
    return count;
  }
}

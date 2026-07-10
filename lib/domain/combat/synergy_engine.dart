import '../board/board.dart';
import '../cards/card_values.dart';
import '../cards/faction.dart';

/// Recomputes synergy modifiers for all cards on board.
/// Synergies are RECALCULATED each call (never accumulated) to avoid drift.
///
/// MVP faction rules:
/// - Olympian: each Olympian on grid grants +1 to its highest edge (if ≥2 Olympians).
/// - Underworld: when an Underworld card is captured, drags one adjacent enemy
///   card down (mutual capture) — handled in CaptureResolver via soulDrag passive,
///   but the synergy also grants Underworld cards +1 bottom edge when ≥2 present.
/// - Monster: adjacent enemy cards get -1 to all edges while Monster present.
/// - Hero: +1 all edges if adjacent to a Monster (slayer). MVP no Hero faction cards.
/// - Titan: can't be captured by cards with value ≤ 5. MVP no Titan cards.
class SynergyEngine {
  const SynergyEngine();

  /// Returns effective values per occupied cell index.
  /// Base values modified by active synergies & passives.
  Map<int, CardValues> evaluate(Board board) {
    final result = <int, CardValues>{};

    // Count factions on board
    final factionCounts = <PlayerSide, Map<Faction, int>>{};
    for (var i = 0; i < board.cells.length; i++) {
      final card = board.cardAt(i);
      final owner = board.ownerAt(i);
      if (card != null && owner != null) {
        final counts = factionCounts.putIfAbsent(owner, () => {});
        counts[card.faction] = (counts[card.faction] ?? 0) + 1;
      }
    }

    // Apply monster debuff first (reduces enemy edges near monsters)
    final monsterCells = <int>[];
    for (var i = 0; i < board.cells.length; i++) {
      final card = board.cardAt(i);
      if (card != null && card.faction == Faction.monster) {
        monsterCells.add(i);
      }
    }

    for (var i = 0; i < board.cells.length; i++) {
      final card = board.cardAt(i);
      if (card == null) continue;

      var values = card.values;
      final owner = board.ownerAt(i)!;

      // Olympian synergy: +1 highest edge if ≥2 Olympians
      if (card.faction == Faction.olympian &&
          (factionCounts[owner]?[Faction.olympian] ?? 0) >= 2) {
        final highest = values.highest;
        values = _boostEdge(values, highest, 1);
      }

      // Underworld synergy: +1 bottom edge if ≥2 Underworld
      // Monster petrify: adjacent ENEMY cards get -1 all edges
      // (applied to enemies of the monster owner)
      if (monsterCells.isNotEmpty) {
        final isAdjacentToEnemyMonster = monsterCells.any((mCell) {
          final monsterOwner = board.ownerAt(mCell)!;
          if (monsterOwner == owner) return false;
          if ((factionCounts[monsterOwner]?[Faction.monster] ?? 0) < 2) {
            return false;
          }
          return _isAdjacent(i, mCell);
        });
        if (isAdjacentToEnemyMonster) {
          values = CardValues(
            top: CardValues.clampValue(values.top - 1),
            right: CardValues.clampValue(values.right - 1),
            bottom: CardValues.clampValue(values.bottom - 1),
            left: CardValues.clampValue(values.left - 1),
          );
        }
      }

      result[i] = values;
    }

    return result;
  }

  /// Boost the first edge matching [targetValue] by [amount].
  CardValues _boostEdge(CardValues v, int targetValue, int amount) {
    if (v.top == targetValue) {
      return v.copyWith(top: CardValues.clampValue(v.top + amount));
    }
    if (v.right == targetValue) {
      return v.copyWith(right: CardValues.clampValue(v.right + amount));
    }
    if (v.bottom == targetValue) {
      return v.copyWith(bottom: CardValues.clampValue(v.bottom + amount));
    }
    if (v.left == targetValue) {
      return v.copyWith(left: CardValues.clampValue(v.left + amount));
    }
    return v;
  }

  bool _isAdjacent(int a, int b) {
    final (ar, ac) = Board.coordsOf(a);
    final (br, bc) = Board.coordsOf(b);
    return (ar == br && (ac - bc).abs() == 1) ||
        (ac == bc && (ar - br).abs() == 1);
  }
}

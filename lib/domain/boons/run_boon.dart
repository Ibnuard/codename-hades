import '../cards/card.dart';
import '../cards/card_values.dart';
import '../cards/faction.dart';

enum BoonKind {
  olympianFavor,
  underworldPact,
  monsterInstinct,
  temperedEdges,
  goldenBlood,
}

/// Run-scoped modifier kept pure so battles and simulations share the rule.
class RunBoon {
  const RunBoon({
    required this.id,
    required this.name,
    required this.description,
    required this.kind,
  });

  final String id;
  final String name;
  final String description;
  final BoonKind kind;

  GameCard apply(GameCard card) {
    final values = card.values;
    final modified = switch (kind) {
      BoonKind.olympianFavor when card.faction == Faction.olympian =>
        _boostHighest(values),
      BoonKind.underworldPact when card.faction == Faction.underworld =>
        values.copyWith(bottom: CardValues.clampValue(values.bottom + 1)),
      BoonKind.monsterInstinct when card.faction == Faction.monster =>
        _boostLowest(values),
      BoonKind.temperedEdges => CardValues(
        top: _raiseWeak(values.top),
        right: _raiseWeak(values.right),
        bottom: _raiseWeak(values.bottom),
        left: _raiseWeak(values.left),
      ),
      BoonKind.goldenBlood when card.rarity == Rarity.legendary => CardValues(
        top: CardValues.clampValue(values.top + 1),
        right: CardValues.clampValue(values.right + 1),
        bottom: CardValues.clampValue(values.bottom + 1),
        left: CardValues.clampValue(values.left + 1),
      ),
      _ => values,
    };
    return identical(values, modified) ? card : card.copyWith(values: modified);
  }

  CardValues _boostHighest(CardValues values) {
    final target = values.highest;
    if (values.top == target) {
      return values.copyWith(top: CardValues.clampValue(values.top + 1));
    }
    if (values.right == target) {
      return values.copyWith(right: CardValues.clampValue(values.right + 1));
    }
    if (values.bottom == target) {
      return values.copyWith(bottom: CardValues.clampValue(values.bottom + 1));
    }
    return values.copyWith(left: CardValues.clampValue(values.left + 1));
  }

  CardValues _boostLowest(CardValues values) {
    final target = values.lowest;
    if (values.top == target) {
      return values.copyWith(top: CardValues.clampValue(values.top + 1));
    }
    if (values.right == target) {
      return values.copyWith(right: CardValues.clampValue(values.right + 1));
    }
    if (values.bottom == target) {
      return values.copyWith(bottom: CardValues.clampValue(values.bottom + 1));
    }
    return values.copyWith(left: CardValues.clampValue(values.left + 1));
  }

  int _raiseWeak(int value) => value <= 3 ? 5 : value;
}

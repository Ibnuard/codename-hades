import 'faction.dart';
import 'card_values.dart';

enum Rarity { common, rare, legendary }

/// Optional passive ability on a card. Resolved by SynergyEngine while card on board.
/// MVP: simple flag-based passives. Extend to data-driven system later.
/// ponytail: ceiling — full passive DSL; upgrade when >10 unique passives.
class CardPassive {
  const CardPassive({
    required this.id,
    required this.description,
    required this.type,
  });

  final String id;
  final String description;
  final PassiveType type;
}

enum PassiveType {
  /// Olympian Zeus: immune to Titan capture once per turn.
  thunderbolt,

  /// Underworld Hades: when captured, drag down one adjacent enemy card.
  soulDrag,

  /// Monster Medusa: adjacent enemy cards get -1 all edges while present.
  petrify,

  /// Hero Heracles: +1 all edges if adjacent to a Monster.
  slayer,

  /// Titan Kronos: cannot be captured by cards with value <= 5.
  timeless,
}

/// A Triple Triad card definition (immutable).
class GameCard {
  const GameCard({
    required this.id,
    required this.name,
    required this.faction,
    required this.values,
    this.rarity = Rarity.common,
    this.passive,
  });

  final String id;
  final String name;
  final Faction faction;
  final CardValues values;
  final Rarity rarity;
  final CardPassive? passive;

  GameCard copyWith({
    String? id,
    String? name,
    Faction? faction,
    CardValues? values,
    Rarity? rarity,
    CardPassive? passive,
  }) {
    return GameCard(
      id: id ?? this.id,
      name: name ?? this.name,
      faction: faction ?? this.faction,
      values: values ?? this.values,
      rarity: rarity ?? this.rarity,
      passive: passive ?? this.passive,
    );
  }

  @override
  String toString() => '$name(${faction.name}) $values';
}

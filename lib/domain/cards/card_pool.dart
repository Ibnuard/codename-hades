import 'card.dart';
import 'card_values.dart';
import 'faction.dart';

/// All MVP card definitions: 5 per faction × 3 factions = 15 cards.
/// Mix of rarities; legendaries carry passives (architecture §1.3, §4.1).
///
/// ponytail: JSON data files + loader when content exceeds ~30 cards.
/// Upgrade: move to data/cards/*.json + CardPool.fromAssets().
class CardPool {
  const CardPool._();

  static const olympian = <GameCard>[
    GameCard(
      id: 'zeus_001',
      name: 'Zeus',
      faction: Faction.olympian,
      rarity: Rarity.legendary,
      values: CardValues(top: 9, right: 8, bottom: 7, left: 8),
      passive: CardPassive(
        id: 'thunderbolt',
        description: 'Immune to Titan capture once per turn.',
        type: PassiveType.thunderbolt,
      ),
    ),
    GameCard(
      id: 'hera_001',
      name: 'Hera',
      faction: Faction.olympian,
      rarity: Rarity.rare,
      values: CardValues(top: 6, right: 7, bottom: 5, left: 6),
    ),
    GameCard(
      id: 'athena_001',
      name: 'Athena',
      faction: Faction.olympian,
      rarity: Rarity.rare,
      values: CardValues(top: 5, right: 8, bottom: 6, left: 7),
    ),
    GameCard(
      id: 'apollo_001',
      name: 'Apollo',
      faction: Faction.olympian,
      rarity: Rarity.common,
      values: CardValues(top: 4, right: 6, bottom: 5, left: 5),
    ),
    GameCard(
      id: 'artemis_001',
      name: 'Artemis',
      faction: Faction.olympian,
      rarity: Rarity.common,
      values: CardValues(top: 7, right: 4, bottom: 3, left: 6),
    ),
  ];

  static const underworld = <GameCard>[
    GameCard(
      id: 'hades_001',
      name: 'Hades',
      faction: Faction.underworld,
      rarity: Rarity.legendary,
      values: CardValues(top: 7, right: 7, bottom: 8, left: 6),
      passive: CardPassive(
        id: 'soul_drag',
        description: 'When captured, drags one adjacent enemy card down.',
        type: PassiveType.soulDrag,
      ),
    ),
    GameCard(
      id: 'persephone_001',
      name: 'Persephone',
      faction: Faction.underworld,
      rarity: Rarity.rare,
      values: CardValues(top: 5, right: 6, bottom: 7, left: 4),
    ),
    GameCard(
      id: 'thanatos_001',
      name: 'Thanatos',
      faction: Faction.underworld,
      rarity: Rarity.rare,
      values: CardValues(top: 6, right: 5, bottom: 8, left: 5),
    ),
    GameCard(
      id: 'shade_001',
      name: 'Shade',
      faction: Faction.underworld,
      rarity: Rarity.common,
      values: CardValues(top: 3, right: 4, bottom: 5, left: 3),
    ),
    GameCard(
      id: 'cerberus_001',
      name: 'Cerberus',
      faction: Faction.underworld,
      rarity: Rarity.common,
      values: CardValues(top: 8, right: 4, bottom: 6, left: 7),
    ),
  ];

  static const monster = <GameCard>[
    GameCard(
      id: 'medusa_001',
      name: 'Medusa',
      faction: Faction.monster,
      rarity: Rarity.legendary,
      values: CardValues(top: 5, right: 6, bottom: 7, left: 5),
      passive: CardPassive(
        id: 'petrify',
        description: 'Adjacent enemy cards get -1 to all edges.',
        type: PassiveType.petrify,
      ),
    ),
    GameCard(
      id: 'typhon_001',
      name: 'Typhon',
      faction: Faction.monster,
      rarity: Rarity.rare,
      values: CardValues(top: 9, right: 7, bottom: 6, left: 5),
    ),
    GameCard(
      id: 'hydra_001',
      name: 'Hydra',
      faction: Faction.monster,
      rarity: Rarity.rare,
      values: CardValues(top: 6, right: 8, bottom: 7, left: 6),
    ),
    GameCard(
      id: 'minotaur_001',
      name: 'Minotaur',
      faction: Faction.monster,
      rarity: Rarity.common,
      values: CardValues(top: 7, right: 5, bottom: 4, left: 8),
    ),
    GameCard(
      id: 'chimera_001',
      name: 'Chimera',
      faction: Faction.monster,
      rarity: Rarity.common,
      values: CardValues(top: 5, right: 7, bottom: 6, left: 4),
    ),
  ];

  static const all = <GameCard>[...olympian, ...underworld, ...monster];

  /// Faction-organized deck builder for MVP enemies.
  static const byFaction = <Faction, List<GameCard>>{
    Faction.olympian: olympian,
    Faction.underworld: underworld,
    Faction.monster: monster,
  };

  static GameCard byId(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    throw ArgumentError('Unknown card id: $id');
  }
}

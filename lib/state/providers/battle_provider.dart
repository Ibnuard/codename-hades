import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/cards/card_pool.dart';
import '../../domain/cards/faction.dart';
import '../../domain/combat/battle_state.dart';
import '../../domain/entities/enemy.dart';
import '../notifiers/battle_notifier.dart';

/// Current battle state. Null when not in a battle.
final battleProvider = NotifierProvider<BattleNotifier, BattleState?>(
  BattleNotifier.new,
);

/// MVP enemy pool: one per faction. More added in Phase 10.
final enemyPoolProvider = Provider<List<Enemy>>((ref) {
  return [
    Enemy(
      id: 'olympian_scout',
      name: 'Olympian Scout',
      faction: Faction.olympian,
      deck: CardPool.olympian,
      personality: AiPersonality.aggressive,
    ),
    Enemy(
      id: 'underworld_raider',
      name: 'Underworld Raider',
      faction: Faction.underworld,
      deck: CardPool.underworld,
      personality: AiPersonality.defensive,
    ),
    Enemy(
      id: 'monster_pack',
      name: 'Monster Pack',
      faction: Faction.monster,
      deck: CardPool.monster,
      personality: AiPersonality.synergyAware,
    ),
  ];
});

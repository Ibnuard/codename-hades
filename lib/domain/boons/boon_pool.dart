import 'run_boon.dart';

class BoonPool {
  const BoonPool._();

  static const all = <RunBoon>[
    RunBoon(
      id: 'olympian_favor',
      name: 'Favor of Olympus',
      description: '+1 to the highest edge of every Olympian.',
      kind: BoonKind.olympianFavor,
    ),
    RunBoon(
      id: 'underworld_pact',
      name: 'Pact of Styx',
      description: '+1 to the bottom edge of every Underworld card.',
      kind: BoonKind.underworldPact,
    ),
    RunBoon(
      id: 'monster_instinct',
      name: 'Primal Instinct',
      description: '+1 to the weakest edge of every Monster.',
      kind: BoonKind.monsterInstinct,
    ),
    RunBoon(
      id: 'tempered_edges',
      name: 'Fate Tempered',
      description: 'Every edge valued 3 or less becomes 5.',
      kind: BoonKind.temperedEdges,
    ),
    RunBoon(
      id: 'golden_blood',
      name: 'Golden Ichor',
      description: 'Legendary cards gain +1 on every edge.',
      kind: BoonKind.goldenBlood,
    ),
  ];
}

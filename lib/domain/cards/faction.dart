/// Card factions — each has a distinct synergy rule applied by SynergyEngine.
enum Faction { olympian, titan, underworld, monster, hero }

/// MVP subset — only 3 factions active.
const List<Faction> mvpFactions = [
  Faction.olympian,
  Faction.underworld,
  Faction.monster,
];

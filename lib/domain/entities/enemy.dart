import '../cards/card.dart';
import '../cards/faction.dart';

/// AI personality (architecture §1.6). MVP: aggressive + defensive only.
enum AiPersonality { aggressive, defensive, synergyAware }

/// An enemy encounter: themed deck + AI personality.
class Enemy {
  const Enemy({
    required this.id,
    required this.name,
    required this.faction,
    required this.deck,
    this.personality = AiPersonality.aggressive,
    this.isBoss = false,
  });

  final String id;
  final String name;
  final Faction faction;
  final List<GameCard> deck;
  final AiPersonality personality;
  final bool isBoss;
}

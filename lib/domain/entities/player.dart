import '../cards/card.dart';

/// Run-scoped player state: deck + (later) boons, items, lives.
/// MVP: deck only. Boons/items added when run layer built (Phase 9).
class Player {
  const Player({required this.deck, this.lives = 3});

  final List<GameCard> deck;
  final int lives;

  Player copyWith({List<GameCard>? deck, int? lives}) =>
      Player(deck: deck ?? this.deck, lives: lives ?? this.lives);
}

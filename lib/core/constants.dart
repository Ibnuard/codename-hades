/// Central game constants. Single source of truth for tunable values.
class GameConstants {
  GameConstants._();

  // Board
  static const int gridRows = 3;
  static const int gridCols = 3;
  static const int totalCells = gridRows * gridCols;

  // Hand / deck
  static const int handSize = 5;
  static const int maxDeckSize = 15;

  // Items
  static const int maxItemSlots = 2;
  static const int maxItemCharges = 1; // per battle

  // Boons
  static const int maxBoons = 5;
  static const int boonRewardChoices = 3;

  // Card values
  static const int minValue = 1;
  static const int maxValue = 10; // "A"

  // Combos
  static const int maxChainDepth = 5;
  static const int minSynergyCount = 2; // cards of same faction needed

  // Run (MVP: 1 act)
  static const int mvpActNodes = 4; // battles before boss
  static const int maxHp = 3; // run lives; lose 1 per battle loss
}

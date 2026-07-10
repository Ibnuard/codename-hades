import '../board/board.dart';

/// Result of placing a card — used for animations & combo calculation.
class PlacementResult {
  const PlacementResult({
    required this.placedIndex,
    required this.placer,
    required this.captures,
    required this.chainDepth,
    this.synergiesTriggered = const [],
  });

  /// Cell where card was placed.
  final int placedIndex;
  final PlayerSide placer;

  /// Cells captured, in chain order (first = direct, later = chain).
  final List<CaptureRecord> captures;

  /// Max chain depth reached (1 = direct only, 2+ = chains).
  final int chainDepth;

  /// Faction synergies that activated this placement.
  final List<String> synergiesTriggered;

  bool get hasChain => chainDepth >= 2;
  int get totalCaptured => captures.length;
}

/// One capture event within a placement.
class CaptureRecord {
  const CaptureRecord({
    required this.cellIndex,
    required this.previousOwner,
    required this.chainLevel,
  });

  final int cellIndex;
  final PlayerSide previousOwner;

  /// 1 = direct capture, 2 = first chain hop, etc.
  final int chainLevel;
}

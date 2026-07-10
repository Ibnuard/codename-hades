import '../../core/constants.dart';

/// The 4 directional values of a Triple Triad card.
/// Stored clockwise: top, right, bottom, left.
/// Range 1–10 (10 displayed as "A").
class CardValues {
  const CardValues({
    required this.top,
    required this.right,
    required this.bottom,
    required this.left,
  }) : assert(top >= GameConstants.minValue && top <= GameConstants.maxValue),
       assert(
         right >= GameConstants.minValue && right <= GameConstants.maxValue,
       ),
       assert(
         bottom >= GameConstants.minValue && bottom <= GameConstants.maxValue,
       ),
       assert(left >= GameConstants.minValue && left <= GameConstants.maxValue);

  final int top;
  final int right;
  final int bottom;
  final int left;

  int valueFor(Direction dir) {
    switch (dir) {
      case Direction.top:
        return top;
      case Direction.right:
        return right;
      case Direction.bottom:
        return bottom;
      case Direction.left:
        return left;
    }
  }

  int get highest => [top, right, bottom, left].reduce((a, b) => a > b ? a : b);
  int get lowest => [top, right, bottom, left].reduce((a, b) => a < b ? a : b);

  /// Returns a copy with one edge replaced.
  CardValues copyWith({int? top, int? right, int? bottom, int? left}) {
    return CardValues(
      top: top ?? this.top,
      right: right ?? this.right,
      bottom: bottom ?? this.bottom,
      left: left ?? this.left,
    );
  }

  /// Clamp helper for synergies/boons that modify edges.
  static int clampValue(int v) =>
      v.clamp(GameConstants.minValue, GameConstants.maxValue);

  @override
  String toString() => 'T$top R$right B$bottom L$left';
}

/// 4 directions on the grid, matching card edges.
enum Direction {
  top,
  right,
  bottom,
  left;

  /// The opposite direction (used for edge comparison between neighbors).
  Direction get opposite {
    switch (this) {
      case Direction.top:
        return Direction.bottom;
      case Direction.right:
        return Direction.left;
      case Direction.bottom:
        return Direction.top;
      case Direction.left:
        return Direction.right;
    }
  }
}

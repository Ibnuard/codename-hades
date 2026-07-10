import 'dart:math';

/// Seedable RNG wrapper for deterministic tests & reproducible runs.
class GameRng {
  GameRng([int? seed]) : _random = Random(seed);
  final Random _random;

  int nextInt(int max) => _random.nextInt(max);
  bool nextBool() => _random.nextBool();
  double nextDouble() => _random.nextDouble();

  /// Fisher-Yates shuffle returning a new list (immutable).
  List<T> shuffle<T>(List<T> items) {
    final copy = List<T>.of(items);
    for (var i = copy.length - 1; i > 0; i--) {
      final j = _random.nextInt(i + 1);
      final tmp = copy[i];
      copy[i] = copy[j];
      copy[j] = tmp;
    }
    return copy;
  }

  T pick<T>(List<T> items) => items[_random.nextInt(items.length)];
}

import 'placement_result.dart';

/// Combo/score math for a placement. Per architecture §1.3:
/// `scoreGain = baseCaptures × chainDepth`.
///
/// chainDepth is the max chain level reached (1 = direct only). A single
/// placement that captures 2 cards directly = 2×1 = 2. A placement that
/// captures 1 direct + 1 chain hop = 1×2 + 1×1 (direct)... no — plan says
/// baseCaptures × chainDepth as a flat multiplier on the whole placement.
///
/// ponytail: per-chain-level weighted scoring when balance needs finer
/// reward curves. Add when degenerate chains appear in simulation. Upgrade:
/// sum(chainLevel) per capture instead of flat multiplier.
class ComboCalculator {
  const ComboCalculator();

  /// Net board-control swing for [result]: captures gained, minus any
  /// soul-drag retaliation. Since CaptureResolver already mutated the board,
  /// the score delta is just `captures.length` (+ chain multiplier for the
  /// juice popup, not the actual card count).
  int scoreGain(PlacementResult result) {
    if (result.captures.isEmpty) return 0;
    return result.totalCaptured * result.chainDepth;
  }

  /// The combo multiplier label shown as floating "×2!" text.
  int multiplier(PlacementResult result) => result.chainDepth;

  /// True when the placement warrants hit-stop + heavy shake (chain ≥3).
  bool isBigPlay(PlacementResult result) => result.chainDepth >= 3;
}

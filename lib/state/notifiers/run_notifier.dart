import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/boons/run_boon.dart';
import '../../domain/run/run_state.dart';

class RunNotifier extends Notifier<RunState?> {
  @override
  RunState? build() => null;

  void startRun() {
    state = RunState(nodeIndex: 0, boons: const [], status: RunStatus.active);
  }

  void claimBoon(RunBoon boon) {
    final current = state;
    if (current == null || current.status != RunStatus.active) return;
    if (current.boons.any((owned) => owned.id == boon.id)) return;
    state = current.copyWith(
      nodeIndex: current.nodeIndex + 1,
      boons: [...current.boons, boon],
    );
  }

  void completeRun() {
    final current = state;
    if (current != null) state = current.copyWith(status: RunStatus.victory);
  }

  void loseRun() {
    final current = state;
    if (current != null) state = current.copyWith(status: RunStatus.defeated);
  }

  void endRun() => state = null;
}

import 'package:codename_zeus/domain/boons/boon_pool.dart';
import 'package:codename_zeus/domain/cards/card_pool.dart';
import 'package:codename_zeus/domain/run/run_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('run boon changes battle deck without mutating card definitions', () {
    final base = CardPool.olympian.first;
    final run = RunState(
      nodeIndex: 1,
      boons: [BoonPool.all.first],
      status: RunStatus.active,
    );

    final modified = run.applyBoons([base]).single;

    expect(modified.values.top, base.values.top + 1);
    expect(base.values.top, 9);
  });

  test('boon collection is immutable', () {
    final run = RunState(
      nodeIndex: 0,
      boons: const [],
      status: RunStatus.active,
    );

    expect(() => run.boons.add(BoonPool.all.first), throwsUnsupportedError);
  });
}

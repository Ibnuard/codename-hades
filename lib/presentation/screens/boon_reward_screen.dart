import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/boons/boon_pool.dart';
import '../../domain/boons/run_boon.dart';
import '../../state/providers/run_provider.dart';
import '../widgets/game_backdrop.dart';

class BoonRewardScreen extends ConsumerWidget {
  const BoonRewardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final run = ref.watch(runProvider);
    if (run == null) return const Scaffold(body: SizedBox.shrink());
    final owned = run.boons.map((boon) => boon.id).toSet();
    final available = BoonPool.all.where((boon) => !owned.contains(boon.id)).toList();
    final choices = <RunBoon>[];
    for (var offset = 0; offset < available.length && choices.length < 3; offset++) {
      choices.add(available[(run.nodeIndex + offset) % available.length]);
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: GameBackdrop(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Column(
              children: [
                const Icon(Icons.auto_awesome, color: GameTheme.accentBright, size: 38),
                const SizedBox(height: 8),
                const Text(
                  'DIVINE OFFERING',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Choose one boon. It lasts until this run ends.',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 22),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final boon in choices)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: _BoonChoice(
                            boon: boon,
                            onTap: () {
                              HapticFeedback.heavyImpact();
                              ref.read(runProvider.notifier).claimBoon(boon);
                              Navigator.pop(context);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const Text(
                  'BOONS  ·  1 OF 5 SLOTS',
                  style: TextStyle(
                    color: Colors.white30,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BoonChoice extends StatelessWidget {
  const _BoonChoice({required this.boon, required this.onTap});

  final RunBoon boon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380, minHeight: 116),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3D245C), Color(0xFF1A0D31)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: GameTheme.accent.withValues(alpha: 0.7), width: 1.4),
          boxShadow: [
            BoxShadow(
              color: GameTheme.accent.withValues(alpha: 0.12),
              blurRadius: 18,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 76,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [GameTheme.accentBright, Color(0xFF9D5A14)],
                ),
              ),
              child: const Icon(Icons.auto_awesome, color: GameTheme.voidColor, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    boon.name.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    boon.description,
                    style: const TextStyle(color: Colors.white60, height: 1.35),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: GameTheme.accentBright),
          ],
        ),
      ),
    );
  }
}

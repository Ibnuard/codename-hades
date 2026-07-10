import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../state/providers/battle_provider.dart';
import '../../state/providers/run_provider.dart';
import '../widgets/game_backdrop.dart';
import '../widgets/game_button.dart';
import 'battle_screen.dart';
import 'run_map_screen.dart';

class MainMenuScreen extends ConsumerWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rivals = ref.watch(enemyPoolProvider);
    return Scaffold(
      body: GameBackdrop(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const _ZeusMark(),
              const SizedBox(height: 18),
              const Text(
                'CODENAME',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 7,
                ),
              ),
              const Text(
                'ZEUS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 54,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 8,
                  shadows: [
                    Shadow(color: GameTheme.accent, blurRadius: 22),
                    Shadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 3)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'CLAIM THE BOARD · DEFY FATE',
                style: TextStyle(
                  color: GameTheme.accentBright,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                ),
              ),
              const Spacer(flex: 2),
              GameButton(
                label: 'Begin Run',
                icon: Icons.bolt_rounded,
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  ref.read(runProvider.notifier).startRun();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RunMapScreen()),
                  );
                },
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: () {
                  final enemy = rivals.first;
                  ref.read(battleProvider.notifier).startBattle(enemy);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BattleScreen(enemy: enemy),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Text(
                    'QUICK DUEL',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              const Text(
                'RIVALS OF OLYMPUS',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final rival in rivals)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Tooltip(
                        message: rival.name,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: GameTheme.colorFor(rival.faction).withValues(alpha: 0.28),
                            border: Border.all(
                              color: GameTheme.colorFor(rival.faction),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            rival.name.substring(0, 1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZeusMark extends StatelessWidget {
  const _ZeusMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      height: 82,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFFFE990), Color(0xFFD49A25), Color(0xFF6D3A0D)],
        ),
        border: Border.all(color: Colors.white70, width: 2),
        boxShadow: [
          BoxShadow(
            color: GameTheme.accent.withValues(alpha: 0.48),
            blurRadius: 28,
          ),
        ],
      ),
      child: const Icon(Icons.bolt_rounded, size: 54, color: GameTheme.voidColor),
    );
  }
}

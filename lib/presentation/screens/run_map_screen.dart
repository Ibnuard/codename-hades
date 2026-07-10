import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/cards/card_pool.dart';
import '../../domain/cards/faction.dart';
import '../../domain/entities/enemy.dart';
import '../../domain/run/run_state.dart';
import '../../state/providers/battle_provider.dart';
import '../../state/providers/run_provider.dart';
import '../widgets/game_backdrop.dart';
import '../widgets/game_button.dart';
import 'battle_screen.dart';

class RunMapScreen extends ConsumerWidget {
  const RunMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final run = ref.watch(runProvider);
    if (run == null) return const Scaffold(body: SizedBox.shrink());

    final enemy = _enemyForNode(run.nodeIndex, ref.watch(enemyPoolProvider));
    return PopScope(
      canPop: run.status != RunStatus.active,
      child: Scaffold(
        body: GameBackdrop(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            ref.read(runProvider.notifier).endRun();
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.close_rounded, color: Colors.white70),
                        ),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'THE ASCENT',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.5,
                                ),
                              ),
                              Text(
                                'ACT I · PATH OF THUNDER',
                                style: TextStyle(
                                  color: GameTheme.accentBright,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _BoonStrip(boons: run.boons.map((b) => b.name).toList()),
                    const SizedBox(height: 12),
                    Expanded(child: _RunPath(currentNode: run.nodeIndex)),
                    if (run.status == RunStatus.active) ...[
                      Text(
                        run.isBossNode ? 'THE FINAL TRIAL' : enemy.name.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        run.isBossNode
                            ? 'The god-king waits beyond the storm.'
                            : 'Win to claim one of three divine boons.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: GameButton(
                          label: run.isBossNode ? 'Face the Boss' : 'Enter Battle',
                          icon: run.isBossNode
                              ? Icons.warning_amber_rounded
                              : Icons.shield_outlined,
                          onPressed: () => _startBattle(context, ref, run, enemy),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (run.status != RunStatus.active)
                _RunEndOverlay(
                  victory: run.status == RunStatus.victory,
                  onExit: () {
                    ref.read(runProvider.notifier).endRun();
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _startBattle(
    BuildContext context,
    WidgetRef ref,
    RunState run,
    Enemy enemy,
  ) {
    final deck = run.applyBoons(CardPool.all);
    ref.read(battleProvider.notifier).startBattle(enemy, playerDeck: deck);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BattleScreen(
          enemy: enemy,
          runBattle: true,
          isBoss: run.isBossNode,
        ),
      ),
    );
  }

  Enemy _enemyForNode(int node, List<Enemy> pool) {
    if (node < RunState.totalNodes - 1) return pool[node % pool.length];
    return Enemy(
      id: 'zeus_final_trial',
      name: 'Zeus, God-King',
      faction: Faction.olympian,
      deck: [
        CardPool.olympian[0],
        CardPool.underworld[0],
        CardPool.monster[0],
        CardPool.monster[2],
        CardPool.olympian[2],
      ],
      personality: AiPersonality.synergyAware,
      isBoss: true,
    );
  }
}

class _RunPath extends StatelessWidget {
  const _RunPath({required this.currentNode});

  final int currentNode;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 45,
              bottom: 45,
              child: Container(
                width: 3,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      GameTheme.accent,
                      GameTheme.accent.withValues(alpha: 0.12),
                    ],
                  ),
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var display = RunState.totalNodes - 1; display >= 0; display--)
                  _PathNode(
                    index: display,
                    current: display == currentNode,
                    completed: display < currentNode,
                    boss: display == RunState.totalNodes - 1,
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _PathNode extends StatelessWidget {
  const _PathNode({
    required this.index,
    required this.current,
    required this.completed,
    required this.boss,
  });

  final int index;
  final bool current;
  final bool completed;
  final bool boss;

  @override
  Widget build(BuildContext context) {
    final color = completed
        ? const Color(0xFF75D99B)
        : current
        ? GameTheme.accentBright
        : Colors.white24;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: boss ? 76 : 62,
      height: boss ? 76 : 62,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: GameTheme.surfaceDeep,
        border: Border.all(color: color, width: current ? 3 : 1.5),
        boxShadow: current
            ? [BoxShadow(color: color.withValues(alpha: 0.42), blurRadius: 20)]
            : null,
      ),
      child: Icon(
        completed
            ? Icons.check_rounded
            : boss
            ? Icons.bolt_rounded
            : Icons.shield_outlined,
        color: color,
        size: boss ? 34 : 28,
      ),
    );
  }
}

class _BoonStrip extends StatelessWidget {
  const _BoonStrip({required this.boons});

  final List<String> boons;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 5; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Tooltip(
                message: i < boons.length ? boons[i] : 'Empty boon slot',
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < boons.length
                        ? GameTheme.accent.withValues(alpha: 0.24)
                        : Colors.black26,
                    border: Border.all(
                      color: i < boons.length ? GameTheme.accent : Colors.white12,
                    ),
                  ),
                  child: Icon(
                    i < boons.length ? Icons.auto_awesome : Icons.add,
                    size: 15,
                    color: i < boons.length ? GameTheme.accentBright : Colors.white24,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RunEndOverlay extends StatelessWidget {
  const _RunEndOverlay({required this.victory, required this.onExit});

  final bool victory;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: GameTheme.voidColor.withValues(alpha: 0.92),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              victory ? Icons.bolt_rounded : Icons.blur_off_rounded,
              color: victory ? GameTheme.accentBright : GameTheme.enemyTint,
              size: 72,
            ),
            const SizedBox(height: 16),
            Text(
              victory ? 'FATE CONQUERED' : 'RUN ENDED',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.5,
              ),
            ),
            const SizedBox(height: 28),
            GameButton(label: 'Return to Olympus', onPressed: onExit),
          ],
        ),
      ),
    );
  }
}

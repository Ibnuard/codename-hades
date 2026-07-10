import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../domain/board/board.dart';
import '../../domain/combat/battle_state.dart';
import '../../domain/combat/synergy_engine.dart';
import '../../domain/entities/enemy.dart';
import '../../state/providers/battle_provider.dart';
import '../../state/providers/run_provider.dart';
import '../widgets/card_widget.dart';
import '../widgets/game_backdrop.dart';
import '../widgets/game_button.dart';
import 'boon_reward_screen.dart';

class BattleScreen extends ConsumerStatefulWidget {
  const BattleScreen({
    super.key,
    this.enemy,
    this.runBattle = false,
    this.isBoss = false,
  });

  final Enemy? enemy;
  final bool runBattle;
  final bool isBoss;

  @override
  ConsumerState<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends ConsumerState<BattleScreen> {
  static const _synergy = SynergyEngine();

  int? _selectedHandIndex;
  String? _feedback;
  Timer? _feedbackTimer;
  bool _resultVisible = false;

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<BattleState?>(battleProvider, _onBattleChanged);
    final battle = ref.watch(battleProvider);

    if (battle == null) {
      return const Scaffold(body: GameBackdrop(child: SizedBox.shrink()));
    }
    final effectiveValues = _synergy.evaluate(battle.board);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _retreat();
      },
      child: Scaffold(
        body: GameBackdrop(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Column(
                children: [
                  _BattleHud(
                    battle: battle,
                    enemyName: widget.enemy?.name ?? 'Unknown Rival',
                    isBoss: widget.isBoss,
                    onBack: _retreat,
                  ),
                  _EnemyHand(
                    count: battle.enemyHand.length,
                    factionColor: widget.enemy == null
                        ? GameTheme.enemyTint
                        : GameTheme.colorFor(widget.enemy!.faction),
                  ),
                  Expanded(
                    child: _buildBoard(battle, effectiveValues),
                  ),
                  _buildPlayerHand(battle),
                  SizedBox(
                    height: math.max(
                      8,
                      MediaQuery.viewPaddingOf(context).bottom,
                    ),
                  ),
                ],
              ),
              IgnorePointer(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutBack,
                    ),
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: _feedback == null
                      ? const SizedBox.shrink()
                      : Center(
                          key: ValueKey(_feedback),
                          child: _ComboBurst(text: _feedback!),
                        ),
                ),
              ),
              if (_resultVisible)
                _BattleResultOverlay(
                  status: battle.status,
                  isBoss: widget.isBoss,
                  onContinue: () => _finishBattle(battle.status),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBoard(
    BattleState battle,
    Map<int, dynamic> effectiveValues,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dimension = math.min(
          constraints.maxWidth - 24,
          constraints.maxHeight - 8,
        );
        return Center(
          child: Container(
            width: dimension,
            height: dimension,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: GameTheme.accent.withValues(alpha: 0.28),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.36),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: GridView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 5,
                crossAxisSpacing: 5,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                final cell = battle.board.cellAt(index);
                final isTarget =
                    _selectedHandIndex != null &&
                    cell.isEmpty &&
                    battle.isPlayerTurn;
                final isLastPlaced =
                    battle.lastPlacement?.placedIndex == index;
                final wasCaptured = battle.lastPlacement?.captures.any(
                      (capture) => capture.cellIndex == index,
                    ) ??
                    false;

                return GestureDetector(
                  onTap: isTarget ? () => _placeCard(index) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isTarget
                            ? [
                                GameTheme.accent.withValues(alpha: 0.2),
                                GameTheme.surface.withValues(alpha: 0.48),
                              ]
                            : [
                                GameTheme.surface.withValues(alpha: 0.34),
                                GameTheme.voidColor.withValues(alpha: 0.72),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isLastPlaced || wasCaptured
                            ? GameTheme.accentBright
                            : isTarget
                            ? GameTheme.accent.withValues(alpha: 0.72)
                            : Colors.white.withValues(alpha: 0.1),
                        width: isLastPlaced || wasCaptured ? 2 : 1,
                      ),
                      boxShadow: isLastPlaced || wasCaptured
                          ? [
                              BoxShadow(
                                color: GameTheme.accent.withValues(alpha: 0.34),
                                blurRadius: 12,
                              ),
                            ]
                          : null,
                    ),
                    child: cell.isEmpty
                        ? AnimatedOpacity(
                            opacity: isTarget ? 1 : 0.18,
                            duration: const Duration(milliseconds: 160),
                            child: Center(
                              child: Icon(
                                Icons.add_rounded,
                                color: isTarget
                                    ? GameTheme.accentBright
                                    : Colors.white24,
                                size: 24,
                              ),
                            ),
                          )
                        : LayoutBuilder(
                            builder: (context, cardConstraints) {
                              return AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                transitionBuilder: (child, animation) {
                                  return ScaleTransition(
                                    scale: Tween<double>(begin: 0.72, end: 1)
                                        .animate(
                                          CurvedAnimation(
                                            parent: animation,
                                            curve: Curves.easeOutBack,
                                          ),
                                        ),
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  );
                                },
                                child: Center(
                                  key: ValueKey(
                                    '${cell.card!.id}-${cell.owner!.name}',
                                  ),
                                  child: CardWidget(
                                    card: cell.card!,
                                    effectiveValues: effectiveValues[index],
                                    size: cardConstraints.maxWidth - 8,
                                    ownerTint: cell.owner == PlayerSide.player
                                        ? GameTheme.playerTint
                                        : GameTheme.enemyTint,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlayerHand(BattleState battle) {
    return SizedBox(
      height: 134,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = battle.playerHand.length;
          if (count == 0) return const SizedBox.shrink();
          const cardWidth = 76.0;
          final available = constraints.maxWidth - 20;
          final spacing = count == 1
              ? 0.0
              : math.min(cardWidth * 0.78, (available - cardWidth) / (count - 1));
          final totalWidth = cardWidth + spacing * (count - 1);
          final start = (constraints.maxWidth - totalWidth) / 2;
          final center = (count - 1) / 2;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (var index = 0; index < count; index++)
                Positioned(
                  left: start + spacing * index,
                  top: 10 + (index - center).abs() * 3,
                  child: Transform.rotate(
                    angle: (index - center) * 0.035,
                    child: CardWidget(
                      card: battle.playerHand[index],
                      size: cardWidth,
                      selected: _selectedHandIndex == index,
                      onTap: battle.isPlayerTurn && !_resultVisible
                          ? () => _selectHandCard(index)
                          : null,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _onBattleChanged(BattleState? previous, BattleState? next) {
    if (next == null || !mounted) return;
    if (next.turnCount != previous?.turnCount && next.lastPlacement != null) {
      final placement = next.lastPlacement!;
      final captures = placement.totalCaptured;
      final text = placement.chainDepth >= 2
          ? 'CHAIN  ×${placement.chainDepth}'
          : captures > 0
          ? 'CAPTURE  +$captures'
          : next.isPlayerTurn
          ? 'YOUR TURN'
          : 'RIVAL TURN';
      _feedbackTimer?.cancel();
      setState(() => _feedback = text);
      _feedbackTimer = Timer(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _feedback = null);
      });
      if (captures > 0) {
        unawaited(HapticFeedback.mediumImpact());
      }
    }
    if (next.isOver && previous?.isOver != true && !_resultVisible) {
      setState(() => _resultVisible = true);
      unawaited(HapticFeedback.heavyImpact());
    }
  }

  void _selectHandCard(int index) {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _selectedHandIndex = _selectedHandIndex == index ? null : index;
    });
  }

  void _placeCard(int cellIndex) {
    final handIndex = _selectedHandIndex;
    if (handIndex == null) return;
    unawaited(HapticFeedback.lightImpact());
    ref.read(battleProvider.notifier).placeCard(handIndex, cellIndex);
    setState(() => _selectedHandIndex = null);
  }

  void _finishBattle(BattleStatus status) {
    ref.read(battleProvider.notifier).endBattle();
    if (!widget.runBattle) {
      Navigator.pop(context);
      return;
    }

    if (status != BattleStatus.playerWin) {
      ref.read(runProvider.notifier).loseRun();
      Navigator.pop(context);
      return;
    }
    if (widget.isBoss) {
      ref.read(runProvider.notifier).completeRun();
      Navigator.pop(context);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const BoonRewardScreen()),
    );
  }

  void _retreat() {
    ref.read(battleProvider.notifier).endBattle();
    if (widget.runBattle) ref.read(runProvider.notifier).loseRun();
    Navigator.pop(context);
  }
}

class _BattleHud extends StatelessWidget {
  const _BattleHud({
    required this.battle,
    required this.enemyName,
    required this.isBoss,
    required this.onBack,
  });

  final BattleState battle;
  final String enemyName;
  final bool isBoss;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          _RoundHudButton(icon: Icons.close_rounded, onTap: onBack),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBoss ? 'BOSS · $enemyName' : enemyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isBoss ? GameTheme.accentBright : Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Text(
                    battle.isPlayerTurn ? 'YOUR TURN' : 'RIVAL THINKING',
                    key: ValueKey(battle.turn),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _ScoreCrest(
            playerScore: battle.playerScore,
            enemyScore: battle.enemyScore,
          ),
        ],
      ),
    );
  }
}

class _RoundHudButton extends StatelessWidget {
  const _RoundHudButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.28),
          border: Border.all(color: Colors.white24),
        ),
        child: Icon(icon, color: Colors.white70, size: 21),
      ),
    );
  }
}

class _ScoreCrest extends StatelessWidget {
  const _ScoreCrest({required this.playerScore, required this.enemyScore});

  final int playerScore;
  final int enemyScore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: GameTheme.accent.withValues(alpha: 0.42)),
      ),
      child: Row(
        children: [
          Text(
            '$playerScore',
            style: const TextStyle(
              color: GameTheme.accentBright,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 7),
            child: Text('—', style: TextStyle(color: Colors.white38)),
          ),
          Text(
            '$enemyScore',
            style: const TextStyle(
              color: GameTheme.enemyTint,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _EnemyHand extends StatelessWidget {
  const _EnemyHand({required this.count, required this.factionColor});

  final int count;
  final Color factionColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 68,
      child: Center(
        child: SizedBox(
          width: math.max(48, 34 + count * 26),
          child: Stack(
            alignment: Alignment.center,
            children: [
              for (var index = 0; index < count; index++)
                Positioned(
                  left: index * 26,
                  top: 8 + (index - (count - 1) / 2).abs() * 1.5,
                  child: Transform.rotate(
                    angle: (index - (count - 1) / 2) * 0.045,
                    child: Container(
                      width: 43,
                      height: 57,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            factionColor.withValues(alpha: 0.86),
                            GameTheme.surfaceDeep,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.52),
                          width: 1.3,
                        ),
                        boxShadow: const [
                          BoxShadow(color: Colors.black45, blurRadius: 5),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Ω',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComboBurst extends StatelessWidget {
  const _ComboBurst({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.035,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFE275), Color(0xFFE18B20)],
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: const [
            BoxShadow(color: Colors.black54, blurRadius: 16, offset: Offset(0, 6)),
          ],
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: GameTheme.voidColor,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

class _BattleResultOverlay extends StatelessWidget {
  const _BattleResultOverlay({
    required this.status,
    required this.isBoss,
    required this.onContinue,
  });

  final BattleStatus status;
  final bool isBoss;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final victory = status == BattleStatus.playerWin;
    final title = victory
        ? isBoss
              ? 'ACT CONQUERED'
              : 'VICTORY'
        : status == BattleStatus.draw
        ? 'STALEMATE'
        : 'FATE DENIED';
    return ColoredBox(
      color: GameTheme.voidColor.withValues(alpha: 0.88),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                victory ? Icons.bolt_rounded : Icons.broken_image_outlined,
                color: victory ? GameTheme.accentBright : GameTheme.enemyTint,
                size: 64,
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                victory ? 'The gods acknowledge your play.' : 'The run ends here.',
                style: const TextStyle(color: Colors.white60, fontSize: 14),
              ),
              const SizedBox(height: 30),
              GameButton(
                label: victory && !isBoss ? 'Claim Reward' : 'Continue',
                icon: victory ? Icons.auto_awesome : Icons.arrow_forward,
                onPressed: onContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

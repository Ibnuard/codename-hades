import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../domain/cards/card.dart';
import '../../domain/cards/card_values.dart';
import '../../domain/cards/faction.dart';

/// A code-drawn game card: readable at board size, expressive in the hand,
/// and able to show effective (synergy/boon modified) values.
class CardWidget extends StatelessWidget {
  const CardWidget({
    super.key,
    required this.card,
    this.effectiveValues,
    this.size = 80,
    this.ownerTint,
    this.selected = false,
    this.onTap,
  });

  final GameCard card;
  final CardValues? effectiveValues;
  final double size;
  final Color? ownerTint;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final values = effectiveValues ?? card.values;
    final factionColor = GameTheme.colorFor(card.faction);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        offset: selected ? const Offset(0, -0.08) : Offset.zero,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          scale: selected ? 1.06 : 1,
          child: SizedBox(
            width: size,
            height: size * 1.38,
            child: CustomPaint(
              painter: _CardFramePainter(
                factionColor: factionColor,
                rarity: card.rarity,
                selected: selected,
                ownerTint: ownerTint,
              ),
              child: Padding(
                padding: EdgeInsets.all(size * 0.055),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(size * 0.09),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              factionColor.withValues(alpha: 0.94),
                              Color.lerp(factionColor, GameTheme.voidColor, 0.7)!,
                            ],
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _CardSigilPainter(
                            color: Colors.white.withValues(alpha: 0.13),
                          ),
                        ),
                      ),
                      Center(
                        child: Container(
                          width: size * 0.46,
                          height: size * 0.46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.18),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _factionGlyph(card.faction),
                            style: TextStyle(
                              fontSize: size * 0.24,
                              height: 1,
                              fontWeight: FontWeight.w900,
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: size * 0.03,
                        left: size * 0.04,
                        child: Text(
                          card.faction.name.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            fontSize: size * 0.1,
                            fontWeight: FontWeight.w900,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      Align(
                        alignment: const Alignment(0, -0.9),
                        child: _ValueBadge(
                          value: values.top,
                          baseValue: card.values.top,
                          size: size,
                        ),
                      ),
                      Align(
                        alignment: const Alignment(-0.88, -0.02),
                        child: _ValueBadge(
                          value: values.left,
                          baseValue: card.values.left,
                          size: size,
                        ),
                      ),
                      Align(
                        alignment: const Alignment(0.88, -0.02),
                        child: _ValueBadge(
                          value: values.right,
                          baseValue: card.values.right,
                          size: size,
                        ),
                      ),
                      Align(
                        alignment: const Alignment(0, 0.67),
                        child: _ValueBadge(
                          value: values.bottom,
                          baseValue: card.values.bottom,
                          size: size,
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: size * 0.035),
                          color: Colors.black.withValues(alpha: 0.62),
                          child: Text(
                            card.name.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.fade,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: size * 0.095,
                              letterSpacing: size * 0.008,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _factionGlyph(Faction faction) => switch (faction) {
    Faction.olympian => 'Ω',
    Faction.underworld => 'Ψ',
    Faction.monster => '◆',
    Faction.titan => 'Δ',
    Faction.hero => 'Λ',
  };
}

class _ValueBadge extends StatelessWidget {
  const _ValueBadge({
    required this.value,
    required this.baseValue,
    required this.size,
  });

  final int value;
  final int baseValue;
  final double size;

  @override
  Widget build(BuildContext context) {
    final changed = value != baseValue;
    final color = value > baseValue
        ? const Color(0xFF8CF0A5)
        : value < baseValue
        ? const Color(0xFFFF8E8E)
        : Colors.white;
    return Container(
      constraints: BoxConstraints(minWidth: size * 0.2),
      padding: EdgeInsets.symmetric(
        horizontal: size * 0.045,
        vertical: size * 0.018,
      ),
      decoration: BoxDecoration(
        color: changed
            ? color.withValues(alpha: 0.24)
            : Colors.black.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(size * 0.06),
        border: Border.all(
          color: changed ? color : Colors.white.withValues(alpha: 0.2),
          width: changed ? 1.4 : 0.7,
        ),
      ),
      child: Text(
        value == 10 ? 'A' : '$value',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: size * 0.13,
          height: 1,
          fontWeight: FontWeight.w900,
          color: color,
          shadows: const [Shadow(color: Colors.black, blurRadius: 2)],
        ),
      ),
    );
  }
}

class _CardFramePainter extends CustomPainter {
  const _CardFramePainter({
    required this.factionColor,
    required this.rarity,
    required this.selected,
    required this.ownerTint,
  });

  final Color factionColor;
  final Rarity rarity;
  final bool selected;
  final Color? ownerTint;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = Radius.circular(size.width * 0.13);
    final rrect = RRect.fromRectAndRadius(rect.deflate(1.5), radius);
    final frameColor = switch (rarity) {
      Rarity.legendary => GameTheme.accentBright,
      Rarity.rare => const Color(0xFFD9E3FF),
      Rarity.common => Color.lerp(factionColor, Colors.white, 0.15)!,
    };

    if (selected || ownerTint != null || rarity == Rarity.legendary) {
      canvas.drawRRect(
        rrect.inflate(selected ? 3 : 1),
        Paint()
          ..color = (ownerTint ?? frameColor).withValues(
            alpha: selected ? 0.52 : 0.28,
          )
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            selected ? 9 : 5,
          ),
      );
    }
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.fill
        ..color = GameTheme.voidColor,
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rarity == Rarity.legendary ? 3.2 : 2
        ..color = frameColor,
    );
  }

  @override
  bool shouldRepaint(covariant _CardFramePainter oldDelegate) =>
      oldDelegate.selected != selected ||
      oldDelegate.ownerTint != ownerTint ||
      oldDelegate.factionColor != factionColor ||
      oldDelegate.rarity != rarity;
}

class _CardSigilPainter extends CustomPainter {
  const _CardSigilPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final center = size.center(Offset.zero);
    canvas.drawCircle(center, size.shortestSide * 0.32, paint);
    canvas.drawCircle(center, size.shortestSide * 0.22, paint);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(0.785);
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset.zero,
        width: size.shortestSide * 0.44,
        height: size.shortestSide * 0.44,
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CardSigilPainter oldDelegate) =>
      oldDelegate.color != color;
}

import 'package:flutter/material.dart';

import '../../core/theme.dart';

class GameButton extends StatelessWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onPressed,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: onPressed == null ? 0.4 : 1,
          child: Container(
            constraints: BoxConstraints(
              minWidth: compact ? 132 : 210,
              minHeight: compact ? 44 : 56,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 18 : 28,
              vertical: compact ? 11 : 15,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD968), Color(0xFFB87818)],
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFFE9A2), width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: GameTheme.accent.withValues(alpha: 0.28),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
                const BoxShadow(
                  color: Color(0xFF5A3100),
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: GameTheme.voidColor, size: 20),
                  const SizedBox(width: 9),
                ],
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color: GameTheme.voidColor,
                    fontSize: compact ? 13 : 15,
                    fontWeight: FontWeight.w900,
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

import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../domain/entities/skill_level.dart';

/// A compact badge that displays a [SkillLevel] with a matching color.
class SkillLevelBadge extends StatelessWidget {
  final SkillLevel level;

  const SkillLevelBadge({super.key, required this.level});

  Color _badgeColor() {
    switch (level) {
      case SkillLevel.beginner:
        return const Color(0xFF16A34A); // green
      case SkillLevel.intermediate:
        return AppTheme.primaryTeal;
      case SkillLevel.advanced:
        return AppTheme.secondaryOrange;
      case SkillLevel.expert:
        return const Color(0xFF7C3AED); // purple
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _badgeColor().withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _badgeColor().withOpacity(0.4)),
      ),
      child: Text(
        level.label,
        style: TextStyle(
          color: _badgeColor(),
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../app/theme.dart';

/// Circular avatar displaying the user's initials.
///
/// Falls back to a person icon when no name is available.
class ProfileAvatar extends StatelessWidget {
  final String? name;
  final double radius;

  const ProfileAvatar({
    super.key,
    this.name,
    this.radius = 48,
  });

  String _initials() {
    final trimmed = (name ?? '').trim();
    if (trimmed.isEmpty) return '';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _initials();

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [AppTheme.primaryTeal, Color(0xFF0F766E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: initials.isEmpty
            ? Icon(Icons.person_rounded, color: Colors.white, size: radius)
            : Text(
                initials,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: radius * 0.72,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
      ),
    );
  }
}

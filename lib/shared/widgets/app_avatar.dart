import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Circular avatar widget with network image support and initials fallback.
///
/// Sizes:
/// - [AppAvatar.small]  — 32 px
/// - [AppAvatar.medium] — 48 px
/// - [AppAvatar.large]  — 80 px
enum AvatarSize { small, medium, large }

class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final AvatarSize size;

  const AppAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = AvatarSize.medium,
  });

  const AppAvatar.small({super.key, this.imageUrl, this.name})
      : size = AvatarSize.small;

  const AppAvatar.medium({super.key, this.imageUrl, this.name})
      : size = AvatarSize.medium;

  const AppAvatar.large({super.key, this.imageUrl, this.name})
      : size = AvatarSize.large;

  double get _diameter => switch (size) {
        AvatarSize.small => 32,
        AvatarSize.medium => 48,
        AvatarSize.large => 80,
      };

  double get _fontSize => switch (size) {
        AvatarSize.small => 13,
        AvatarSize.medium => 18,
        AvatarSize.large => 28,
      };

  String get _initials {
    if (name == null || name!.trim().isEmpty) return '?';
    final parts = name!.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _diameter,
      height: _diameter,
      child: ClipOval(
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                width: _diameter,
                height: _diameter,
                fit: BoxFit.cover,
                placeholder: (_, __) => _placeholder(),
                errorWidget: (_, __, ___) => _placeholder(),
              )
            : _placeholder(),
      ),
    );
  }

  Widget _placeholder() => Container(
        color: AppColors.primary,
        alignment: Alignment.center,
        child: Text(
          _initials,
          style: TextStyle(
            fontSize: _fontSize,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnPrimary,
          ),
        ),
      );
}

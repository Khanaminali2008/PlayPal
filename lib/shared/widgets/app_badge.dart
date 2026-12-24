import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Pill-shaped badge for venue cards indicating popularity/trend/newness.
///
/// Types:
/// - [AppBadge.popular]  — teal  + flame icon
/// - [AppBadge.trending] — orange + trending-up icon
/// - [AppBadge.newVenue] — green  + star icon
enum _BadgeType { popular, trending, newVenue }

class AppBadge extends StatelessWidget {
  final _BadgeType _type;

  const AppBadge._({required _BadgeType type, super.key})
      : _type = type;

  /// Teal badge — "Popular"
  const AppBadge.popular({Key? key}) : this._(key: key, type: _BadgeType.popular);

  /// Orange badge — "Trending"
  const AppBadge.trending({Key? key})
      : this._(key: key, type: _BadgeType.trending);

  /// Green badge — "New"
  const AppBadge.newVenue({Key? key})
      : this._(key: key, type: _BadgeType.newVenue);

  Color get _color => switch (_type) {
        _BadgeType.popular => AppColors.badgePopular,
        _BadgeType.trending => AppColors.badgeTrending,
        _BadgeType.newVenue => AppColors.badgeNew,
      };

  IconData get _icon => switch (_type) {
        _BadgeType.popular => Icons.local_fire_department_rounded,
        _BadgeType.trending => Icons.trending_up_rounded,
        _BadgeType.newVenue => Icons.star_rounded,
      };

  String get _label => switch (_type) {
        _BadgeType.popular => 'Popular',
        _BadgeType.trending => 'Trending',
        _BadgeType.newVenue => 'New',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Text(
            _label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/skill_level.dart';
import '../../domain/entities/user_sport.dart';
import '../providers/profile_provider.dart';

/// Main profile screen.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String? _userId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;
    _userId = user.id;
    ref.read(profileNotifierProvider.notifier).loadProfile(user.id);
    ref.read(userSportsNotifierProvider.notifier).loadSports(user.id);
  }

  Future<void> _refresh() async {
    if (_userId != null) {
      ref.read(profileNotifierProvider.notifier).loadProfile(_userId!);
      ref.read(userSportsNotifierProvider.notifier).loadSports(_userId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileNotifierProvider);
    final sportsAsync = ref.watch(userSportsNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Profile',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          profileAsync.maybeWhen(
            data: (p) => IconButton(
              icon: const Icon(Icons.edit_rounded, color: AppColors.primary),
              onPressed: () => context.push(AppRoutes.editProfile, extra: p),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),

              // ── Header card (teal) ─────────────────────────────────────────
              _HeaderCard(
                profileAsync: profileAsync,
                sportsAsync: sportsAsync,
                onEdit: () => context.push(
                  AppRoutes.editProfile,
                  extra: profileAsync.valueOrNull,
                ),
              ),
              const SizedBox(height: 16),

              // ── My Sports card ─────────────────────────────────────────────
              _MySportsCard(
                sportsAsync: sportsAsync,
                onAddSport: () => context.push(AppRoutes.addSport),
                onEditSport: (s) => context.push(AppRoutes.addSport, extra: s),
              ),
              const SizedBox(height: 16),

              // ── Quick links card ───────────────────────────────────────────
              _QuickLinksCard(
                onBookings: () => context.go(AppRoutes.bookings),
                onMatches: () => context.go(AppRoutes.matches),
                onEditProfile: () => context.push(
                  AppRoutes.editProfile,
                  extra: profileAsync.valueOrNull,
                ),
              ),
              const SizedBox(height: 16),

              // ── Sign Out ───────────────────────────────────────────────────
              Center(
                child: TextButton.icon(
                  onPressed: () async {
                    await ref.read(authControllerProvider.notifier).logout();
                  },
                  icon: const Icon(Icons.logout_rounded, color: AppColors.error, size: 18),
                  label: Text(
                    'Sign Out',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Header Card ───────────────────────────────────────────────────────────────

class _HeaderCard extends StatelessWidget {
  final AsyncValue<Profile?> profileAsync;
  final AsyncValue<List<UserSport>> sportsAsync;
  final VoidCallback onEdit;

  const _HeaderCard({
    required this.profileAsync,
    required this.sportsAsync,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F7F5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: profileAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
        error: (e, _) => Center(
          child: Text(e.toString(),
              style: GoogleFonts.inter(color: AppColors.error, fontSize: 13)),
        ),
        data: (profile) => Column(
          children: [
            // Avatar with edit icon
            Stack(
              alignment: Alignment.center,
              children: [
                _ProfileAvatar(name: profile?.fullName, radius: 40),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Name
            Text(
              profile?.fullName?.isNotEmpty == true ? profile!.fullName! : 'No name set',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),

            // City
            if (profile?.city?.isNotEmpty == true) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on_rounded, size: 13, color: AppColors.primary),
                  const SizedBox(width: 3),
                  Text(
                    profile!.city!,
                    style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),

            // Stats row
            sportsAsync.maybeWhen(
              data: (sports) => _StatsRow(sportsCount: sports.length),
              orElse: () => const _StatsRow(sportsCount: 0),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final int sportsCount;
  const _StatsRow({required this.sportsCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const _StatItem(value: '0', label: 'Matches'),
          _divider(),
          const _StatItem(value: '0', label: 'Teams'),
          _divider(),
          _StatItem(value: '$sportsCount', label: 'Sports'),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 32, color: const Color(0xFFB2DFDB));
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── My Sports Card ────────────────────────────────────────────────────────────

class _MySportsCard extends StatelessWidget {
  final AsyncValue<List<UserSport>> sportsAsync;
  final VoidCallback onAddSport;
  final ValueChanged<UserSport> onEditSport;

  const _MySportsCard({
    required this.sportsAsync,
    required this.onAddSport,
    required this.onEditSport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Text(
                'My Sports',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onAddSport,
                child: Text(
                  '+ Add Sport',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Sports list
          sportsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            error: (e, _) => Text(e.toString(),
                style: GoogleFonts.inter(fontSize: 13, color: AppColors.error)),
            data: (sports) {
              if (sports.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'No sports added yet',
                      style: GoogleFonts.inter(fontSize: 13, color: AppColors.textHint),
                    ),
                  ),
                );
              }
              return Column(
                children: sports
                    .map((s) => _SportRow(sport: s, onEdit: () => onEditSport(s)))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SportRow extends StatelessWidget {
  final UserSport sport;
  final VoidCallback onEdit;
  const _SportRow({required this.sport, required this.onEdit});

  String _emojiFor(String name) {
    return switch (name.toLowerCase()) {
      'football' => '⚽',
      'cricket' => '🏏',
      'basketball' => '🏀',
      'tennis' => '🎾',
      'badminton' => '🏸',
      'volleyball' => '🏐',
      'hockey' => '🏑',
      'swimming' => '🏊',
      'running' => '🏃',
      'table tennis' => '🏓',
      _ => '🏆',
    };
  }

  Color _badgeColor(SkillLevel level) {
    return switch (level) {
      SkillLevel.beginner => const Color(0xFF9E9E9E),
      SkillLevel.intermediate => const Color(0xFF1565C0),
      SkillLevel.advanced => const Color(0xFFE65100),
      SkillLevel.expert => AppColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(_emojiFor(sport.sportName), style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              sport.sportName,
              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _badgeColor(sport.skillLevel).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              sport.skillLevel.label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _badgeColor(sport.skillLevel),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onEdit,
            child: const Icon(Icons.edit_outlined, size: 16, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}

// ── Quick Links Card ──────────────────────────────────────────────────────────

class _QuickLinksCard extends StatelessWidget {
  final VoidCallback onBookings;
  final VoidCallback onMatches;
  final VoidCallback onEditProfile;

  const _QuickLinksCard({
    required this.onBookings,
    required this.onMatches,
    required this.onEditProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          _QuickLinkTile(
            icon: Icons.calendar_today_rounded,
            label: 'My Bookings',
            onTap: onBookings,
            isFirst: true,
          ),
          const _TileDivider(),
          _QuickLinkTile(
            icon: Icons.sports_rounded,
            label: 'My Matches',
            onTap: onMatches,
          ),
          const _TileDivider(),
          _QuickLinkTile(
            icon: Icons.edit_rounded,
            label: 'Edit Profile',
            onTap: onEditProfile,
          ),
          const _TileDivider(),
          _QuickLinkTile(
            icon: Icons.settings_rounded,
            label: 'Settings',
            onTap: () {},
          ),
          const _TileDivider(),
          _QuickLinkTile(
            icon: Icons.help_outline_rounded,
            label: 'Help & Support',
            onTap: () {},
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _QuickLinkTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isFirst;
  final bool isLast;

  const _QuickLinkTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.vertical(
        top: isFirst ? const Radius.circular(16) : Radius.zero,
        bottom: isLast ? const Radius.circular(16) : Radius.zero,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.vertical(
          top: isFirst ? const Radius.circular(16) : Radius.zero,
          bottom: isLast ? const Radius.circular(16) : Radius.zero,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 16, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textHint),
            ],
          ),
        ),
      ),
    );
  }
}

class _TileDivider extends StatelessWidget {
  const _TileDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, indent: 60, endIndent: 0, color: Color(0xFFF0F0F0));
  }
}

// ── Profile Avatar ────────────────────────────────────────────────────────────

class _ProfileAvatar extends StatelessWidget {
  final String? name;
  final double radius;

  const _ProfileAvatar({this.name, required this.radius});

  String get _initials {
    if (name == null || name!.trim().isEmpty) return '?';
    final words = name!.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return words[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary,
      child: Text(
        _initials,
        style: GoogleFonts.inter(
          fontSize: radius * 0.6,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

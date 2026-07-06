import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../app/theme.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/user_sport.dart';
import '../providers/profile_provider.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/sport_card.dart';

/// Main profile screen.
///
/// - Loads profile + sports on first render via [profileNotifierProvider] and
///   [userSportsNotifierProvider].
/// - Displays user info and a list of sports.
/// - FAB navigates to [EditProfileScreen].
/// - Each sport card has an edit button that opens [AddSportScreen] in edit
///   mode.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  String? _userId;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();

    // Trigger data load after first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _loadData() {
    final authState = ref.read(authStateProvider);
    final user = authState.valueOrNull;
    if (user == null) return;

    _userId = user.id;
    ref.read(profileNotifierProvider.notifier).loadProfile(user.id);
    ref.read(userSportsNotifierProvider.notifier).loadSports(user.id);
  }

  void _navigateToEditProfile(Profile? current) {
    context.push(AppRoutes.editProfile, extra: current);
  }

  void _navigateToAddSport({UserSport? sport}) {
    context.push(AppRoutes.addSport, extra: sport);
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileNotifierProvider);
    final sportsAsync = ref.watch(userSportsNotifierProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          'Profile',
          style: theme.textTheme.titleLarge,
        ),
        actions: [
          // Edit profile action
          profileAsync.maybeWhen(
            data: (profile) => IconButton(
              icon: Icon(Icons.edit_rounded, color: cs.primary),
              tooltip: 'Edit profile',
              onPressed: () => _navigateToEditProfile(profile),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_sport_fab',
        onPressed: () => _navigateToAddSport(),
        backgroundColor: cs.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Sport'),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: RefreshIndicator(
            color: cs.primary,
            onRefresh: () async {
              if (_userId != null) {
                ref
                    .read(profileNotifierProvider.notifier)
                    .loadProfile(_userId!);
                ref
                    .read(userSportsNotifierProvider.notifier)
                    .loadSports(_userId!);
              }
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // ── Profile header ───────────────────────────────────────────
                SliverToBoxAdapter(
                  child: _buildProfileHeader(
                    context,
                    profileAsync,
                    isDark,
                    cs,
                    theme,
                  ),
                ),

                // ── Sports section ───────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.sports_rounded,
                          color: cs.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'My Sports',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        sportsAsync.maybeWhen(
                          data: (s) => Text(
                            '${s.length} sport${s.length == 1 ? '' : 's'}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurface.withOpacity(0.5),
                            ),
                          ),
                          orElse: () => const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),

                _buildSportsList(context, sportsAsync, theme),

                const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    AsyncValue<Profile?> profileAsync,
    bool isDark,
    ColorScheme cs,
    ThemeData theme,
  ) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: profileAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(),
          ),
        ),
        error: (e, _) => _ErrorTile(message: e.toString()),
        data: (profile) => _ProfileInfo(
          profile: profile,
          theme: theme,
          cs: cs,
        ),
      ),
    );
  }

  Widget _buildSportsList(
    BuildContext context,
    AsyncValue<List<UserSport>> sportsAsync,
    ThemeData theme,
  ) {
    return sportsAsync.when(
      loading: () => const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _ErrorTile(message: e.toString()),
        ),
      ),
      data: (sports) {
        if (sports.isEmpty) {
          return SliverToBoxAdapter(
            child: _EmptySportsPlaceholder(theme: theme),
          );
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SportCard(
                sport: sports[index],
                onEdit: () => _navigateToAddSport(sport: sports[index]),
              ),
            ),
            childCount: sports.length,
          ),
        );
      },
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _ProfileInfo extends StatelessWidget {
  final Profile? profile;
  final ThemeData theme;
  final ColorScheme cs;

  const _ProfileInfo({
    required this.profile,
    required this.theme,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ProfileAvatar(name: profile?.fullName, radius: 44),
        const SizedBox(height: 16),
        Text(
          profile?.fullName?.isNotEmpty == true
              ? profile!.fullName!
              : 'No name set',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        if (profile?.city?.isNotEmpty == true) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_on_rounded, size: 14, color: cs.primary),
              const SizedBox(width: 4),
              Text(
                profile!.city!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        const Divider(height: 1),
        const SizedBox(height: 20),
        _InfoRow(
          icon: Icons.phone_rounded,
          label: 'Phone',
          value: profile?.phone,
        ),
        const SizedBox(height: 12),
        _InfoRow(
          icon: Icons.location_city_rounded,
          label: 'City',
          value: profile?.city,
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;

  const _InfoRow({
    required this.icon,
    required this.label,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final hasValue = value?.isNotEmpty == true;

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: cs.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: cs.primary, size: 17),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurface.withOpacity(0.5),
                fontSize: 11,
              ),
            ),
            Text(
              hasValue ? value! : '—',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: hasValue
                    ? cs.onSurface
                    : cs.onSurface.withOpacity(0.4),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EmptySportsPlaceholder extends StatelessWidget {
  final ThemeData theme;

  const _EmptySportsPlaceholder({required this.theme});

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.sports_rounded,
            size: 56,
            color: cs.onSurface.withOpacity(0.2),
          ),
          const SizedBox(height: 14),
          Text(
            'No sports added yet',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: cs.onSurface.withOpacity(0.4),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap "Add Sport" to get started.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurface.withOpacity(0.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorTile extends StatelessWidget {
  final String message;

  const _ErrorTile({required this.message});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: cs.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: cs.error, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

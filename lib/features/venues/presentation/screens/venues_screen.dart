import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../app/theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/venue.dart';
import '../providers/venue_provider.dart';
import '../widgets/city_search_bar.dart';
import '../widgets/venue_card.dart';

/// Venue listing screen with city search and popular city chips.
class VenuesScreen extends ConsumerStatefulWidget {
  const VenuesScreen({super.key});

  @override
  ConsumerState<VenuesScreen> createState() => _VenuesScreenState();
}

class _VenuesScreenState extends ConsumerState<VenuesScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _activeCity = '';

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;

  // Preset popular cities — update this list as needed.
  static const _popularCities = [
    'Mumbai',
    'Delhi',
    'Bangalore',
    'Hyderabad',
    'Chennai',
    'Pune',
    'Kolkata',
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) => _loadVenues());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _loadVenues({String? city}) {
    ref.read(venuesNotifierProvider.notifier).loadVenues(city: city);
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      setState(() => _activeCity = value.trim());
      _loadVenues(city: value.trim().isEmpty ? null : value.trim());
    });
  }

  void _onClear() {
    _searchController.clear();
    setState(() => _activeCity = '');
    _loadVenues();
  }

  void _onCityChipTap(String city) {
    if (_activeCity == city) {
      // Deselect — show all.
      _searchController.clear();
      setState(() => _activeCity = '');
      _loadVenues();
    } else {
      _searchController.text = city;
      setState(() => _activeCity = city);
      _loadVenues(city: city);
    }
  }

  @override
  Widget build(BuildContext context) {
    final venuesAsync = ref.watch(venuesNotifierProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text('Venues', style: theme.textTheme.titleLarge),
        actions: [
          // Profile
          IconButton(
            icon: const Icon(Icons.person_rounded),
            tooltip: 'Profile',
            onPressed: () => context.push(AppRoutes.profile),
          ),
          // Logout
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Log out',
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: RefreshIndicator(
          color: cs.primary,
          onRefresh: () async {
            _loadVenues(
                city: _activeCity.isEmpty ? null : _activeCity);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── Search bar ────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: CitySearchBar(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    onClear: _onClear,
                  ),
                ),
              ),

              // ── Popular cities ────────────────────────────────────────────
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _popularCities.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final city = _popularCities[i];
                      final selected = _activeCity == city;
                      return GestureDetector(
                        onTap: () => _onCityChipTap(city),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? cs.primary
                                : (isDark
                                    ? AppTheme.darkSurface
                                    : Colors.white),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? cs.primary
                                  : (isDark
                                      ? AppTheme.borderDark
                                      : AppTheme.borderLight),
                            ),
                          ),
                          child: Text(
                            city,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : cs.onSurface.withOpacity(0.7),
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // ── Results header ─────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Row(
                    children: [
                      Text(
                        _activeCity.isEmpty
                            ? 'All Venues'
                            : 'Venues in $_activeCity',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      venuesAsync.maybeWhen(
                        data: (v) => Text(
                          '${v.length} found',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurface.withOpacity(0.45),
                          ),
                        ),
                        orElse: () => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Venue list ─────────────────────────────────────────────────
              _buildVenueList(venuesAsync, theme, cs),

              const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVenueList(
    AsyncValue<List<Venue>> venuesAsync,
    ThemeData theme,
    ColorScheme cs,
  ) {
    return venuesAsync.when(
      loading: () => const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => SliverFillRemaining(
        hasScrollBody: false,
        child: _ErrorState(message: e.toString(), onRetry: _loadVenues),
      ),
      data: (venues) {
        if (venues.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyState(city: _activeCity),
          );
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: VenueCard(venue: venues[index]),
            ),
            childCount: venues.length,
          ),
        );
      },
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final String city;
  const _EmptyState({required this.city});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.stadium_outlined, size: 64,
                color: cs.onSurface.withOpacity(0.2)),
            const SizedBox(height: 16),
            Text(
              city.isEmpty ? 'No venues found' : 'No venues in $city',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: cs.onSurface.withOpacity(0.4),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different city or clear the search.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurface.withOpacity(0.35),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 52, color: cs.error),
            const SizedBox(height: 12),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: cs.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/skill_level.dart';
import '../../domain/entities/user_sport.dart';
import '../providers/profile_provider.dart';
import '../widgets/skill_level_badge.dart';

/// Screen for adding a new sport or editing an existing one.
///
/// Receives an optional [UserSport] via [GoRouter] `extra`.
/// If non-null, the screen is in edit mode and calls [updateSport]; otherwise
/// it calls [addSport].
class AddSportScreen extends ConsumerStatefulWidget {
  final UserSport? initialSport;

  const AddSportScreen({super.key, this.initialSport});

  @override
  ConsumerState<AddSportScreen> createState() => _AddSportScreenState();
}

class _AddSportScreenState extends ConsumerState<AddSportScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _sportNameController;
  late SkillLevel _selectedLevel;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  bool get _isEditMode => widget.initialSport != null;

  @override
  void initState() {
    super.initState();
    _sportNameController = TextEditingController(
      text: widget.initialSport?.sportName ?? '',
    );
    _selectedLevel = widget.initialSport?.skillLevel ?? SkillLevel.beginner;

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _sportNameController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authUser = ref.read(authStateProvider).valueOrNull;
    if (authUser == null) return;

    final controller = ref.read(profileControllerProvider.notifier);
    bool success;

    if (_isEditMode) {
      final updated = widget.initialSport!.copyWith(
        sportName: _sportNameController.text.trim(),
        skillLevel: _selectedLevel,
      );
      success = await controller.updateSport(sport: updated);
    } else {
      // Temporary placeholder id — server generates the real UUID on insert.
      final newSport = UserSport(
        id: 'temp',
        userId: authUser.id,
        sportName: _sportNameController.text.trim(),
        skillLevel: _selectedLevel,
      );
      success = await controller.addSport(sport: newSport);
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditMode ? 'Sport updated!' : 'Sport added!'),
          backgroundColor: AppTheme.primaryTeal,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      Navigator.of(context).pop();
    } else {
      final error = ref.read(profileControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error?.toString() ?? 'Failed to save sport.'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(profileControllerProvider);
    final isSaving = controllerState.isLoading;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          _isEditMode ? 'Edit Sport' : 'Add Sport',
          style: theme.textTheme.titleLarge,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sport icon header
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            cs.primary,
                            cs.primary.withOpacity(0.6),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.sports_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Sport name
                  Text(
                    'SPORT NAME',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: cs.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    key: const ValueKey('sport_name_field'),
                    controller: _sportNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Sport Name',
                      hintText: 'e.g. Football, Cricket, Tennis',
                      prefixIcon:
                          Icon(Icons.sports_rounded, color: cs.primary, size: 20),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Please enter a sport name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),

                  // Skill level
                  Text(
                    'SKILL LEVEL',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: cs.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Level selector cards
                  ...SkillLevel.values.map(
                    (level) => _SkillLevelTile(
                      level: level,
                      isSelected: _selectedLevel == level,
                      isDark: isDark,
                      cs: cs,
                      theme: theme,
                      onTap: () => setState(() => _selectedLevel = level),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : _submit,
                      child: isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(_isEditMode ? 'Update Sport' : 'Add Sport'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _SkillLevelTile extends StatelessWidget {
  final SkillLevel level;
  final bool isSelected;
  final bool isDark;
  final ColorScheme cs;
  final ThemeData theme;
  final VoidCallback onTap;

  const _SkillLevelTile({
    required this.level,
    required this.isSelected,
    required this.isDark,
    required this.cs,
    required this.theme,
    required this.onTap,
  });

  String _description() {
    switch (level) {
      case SkillLevel.beginner:
        return 'Just getting started';
      case SkillLevel.intermediate:
        return 'Comfortable with the basics';
      case SkillLevel.advanced:
        return 'Competitive level play';
      case SkillLevel.expert:
        return 'Professional or elite level';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? cs.primary.withOpacity(0.1)
              : (isDark ? AppTheme.darkSurface : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? cs.primary
                : (isDark ? AppTheme.borderDark : AppTheme.borderLight),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Radio indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? cs.primary : cs.onSurface.withOpacity(0.3),
                  width: 2,
                ),
                color: isSelected ? cs.primary : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 12)
                  : null,
            ),
            const SizedBox(width: 14),

            // Level info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkillLevelBadge(level: level),
                  const SizedBox(height: 4),
                  Text(
                    _description(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withOpacity(0.55),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

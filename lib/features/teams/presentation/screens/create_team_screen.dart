import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/team_provider.dart';

/// Screen for creating a new team.
///
/// Validates inputs, submits via [TeamController.create], and pops on success.
class CreateTeamScreen extends ConsumerStatefulWidget {
  const CreateTeamScreen({super.key});

  @override
  ConsumerState<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends ConsumerState<CreateTeamScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedSport = 'Football';
  int _maxMembers = 15;
  bool _isOpen = true;

  static const List<String> _sports = [
    'Football',
    'Cricket',
    'Basketball',
    'Tennis',
    'Badminton',
    'Volleyball',
    'Hockey',
    'Rugby',
    'Baseball',
    'Swimming',
    'Running',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isLoading = ref.watch(teamControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Create Team',
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Team Name ───────────────────────────────────────────
            const _SectionLabel(label: 'Team Name'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'e.g. Thunder FC',
                prefixIcon: Icon(Icons.shield_rounded),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Please enter a team name.';
                }
                if (v.trim().length < 2) {
                  return 'Name must be at least 2 characters.';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            // ── Sport ───────────────────────────────────────────────
            const _SectionLabel(label: 'Sport'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedSport,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.sports_rounded),
              ),
              dropdownColor: isDark ? AppTheme.darkSurface : Colors.white,
              items: _sports
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedSport = v);
              },
            ),

            const SizedBox(height: 20),

            // ── Max Members ─────────────────────────────────────────
            _SectionLabel(label: 'Max Members: $_maxMembers'),
            Slider(
              value: _maxMembers.toDouble(),
              min: 2,
              max: 100,
              divisions: 98,
              label: '$_maxMembers',
              activeColor: cs.primary,
              onChanged: (v) => setState(() => _maxMembers = v.round()),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '2',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                  Text(
                    '100',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Membership type ─────────────────────────────────────
            const _SectionLabel(label: 'Membership'),
            const SizedBox(height: 8),
            _MembershipToggle(
              isOpen: _isOpen,
              isDark: isDark,
              cs: cs,
              theme: theme,
              onChanged: (v) => setState(() => _isOpen = v),
            ),

            const SizedBox(height: 20),

            // ── City ────────────────────────────────────────────────
            const _SectionLabel(label: 'City (optional)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(
                hintText: 'e.g. Mumbai',
                prefixIcon: Icon(Icons.location_city_rounded),
              ),
              textCapitalization: TextCapitalization.words,
            ),

            const SizedBox(height: 20),

            // ── Description ─────────────────────────────────────────
            const _SectionLabel(label: 'Description (optional)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                hintText: 'What is your team about?',
                prefixIcon: Icon(Icons.info_outline_rounded),
                alignLabelWithHint: true,
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
            ),

            const SizedBox(height: 32),

            // ── Submit ──────────────────────────────────────────────
            ElevatedButton.icon(
              onPressed: isLoading ? null : _submit,
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(isLoading ? 'Creating...' : 'Create Team'),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Submit ────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = ref.read(authStateProvider).valueOrNull?.id;
    if (userId == null) {
      _showSnack('Not authenticated. Please log in again.', success: false);
      return;
    }

    final team = await ref.read(teamControllerProvider.notifier).create(
          createdBy: userId,
          name: _nameController.text.trim(),
          sport: _selectedSport,
          maxMembers: _maxMembers,
          isOpen: _isOpen,
          city: _cityController.text.trim().isEmpty
              ? null
              : _cityController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
        );

    if (!mounted) return;

    if (team != null) {
      _showSnack('Team created! 🎉', success: true);
      context.pop();
    } else {
      final err = ref.read(teamControllerProvider).error;
      _showSnack(err?.toString() ?? 'Failed to create team.', success: false);
    }
  }

  void _showSnack(String message, {required bool success}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success
            ? AppTheme.primaryTeal
            : Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Text(
      label,
      style: theme.textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: cs.onSurface.withValues(alpha: 0.5),
        letterSpacing: 0.5,
      ),
    );
  }
}

class _MembershipToggle extends StatelessWidget {
  final bool isOpen;
  final bool isDark;
  final ColorScheme cs;
  final ThemeData theme;
  final ValueChanged<bool> onChanged;

  const _MembershipToggle({
    required this.isOpen,
    required this.isDark,
    required this.cs,
    required this.theme,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ToggleOption(
          label: 'Open',
          subtitle: 'Anyone can join',
          icon: Icons.lock_open_rounded,
          selected: isOpen,
          color: const Color(0xFF0D9488),
          isDark: isDark,
          onTap: () => onChanged(true),
        ),
        const SizedBox(width: 12),
        _ToggleOption(
          label: 'Invite Only',
          subtitle: 'Captain approves',
          icon: Icons.lock_rounded,
          selected: !isOpen,
          color: const Color(0xFF6366F1),
          isDark: isDark,
          onTap: () => onChanged(false),
        ),
      ],
    );
  }
}

class _ToggleOption extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _ToggleOption({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? color.withValues(alpha: 0.12)
        : (isDark ? AppTheme.darkSurface : Colors.white);
    final border = selected ? color : (isDark ? AppTheme.borderDark : AppTheme.borderLight);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: border,
              width: selected ? 2.0 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? color : null,
                  fontSize: 13,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: selected
                      ? color.withValues(alpha: 0.7)
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

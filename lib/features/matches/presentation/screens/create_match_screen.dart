import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/match_provider.dart';

/// Screen for creating a new match.
///
/// Validates inputs, submits via [MatchController.create], and pops on success.
class CreateMatchScreen extends ConsumerStatefulWidget {
  const CreateMatchScreen({super.key});

  @override
  ConsumerState<CreateMatchScreen> createState() => _CreateMatchScreenState();
}

class _CreateMatchScreenState extends ConsumerState<CreateMatchScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedSport = 'Football';
  int _maxPlayers = 10;
  DateTime _scheduledDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _scheduledTime = const TimeOfDay(hour: 18, minute: 0);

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
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isLoading = ref.watch(matchControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Create Match',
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
            // ── Title ──────────────────────────────────────────────────
            const _SectionLabel(label: 'Match Title'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'e.g. Saturday Evening Football',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Please enter a title.';
                }
                if (v.trim().length < 3) {
                  return 'Title must be at least 3 characters.';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            // ── Sport ──────────────────────────────────────────────────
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

            // ── Date & Time ────────────────────────────────────────────
            const _SectionLabel(label: 'Scheduled Date & Time'),
            const SizedBox(height: 8),
            Row(
              children: [
                // Date picker
                Expanded(
                  child: _PickerTile(
                    icon: Icons.calendar_today_rounded,
                    label: _formatDate(_scheduledDate),
                    onTap: () => _pickDate(context),
                    isDark: isDark,
                    cs: cs,
                    theme: theme,
                  ),
                ),
                const SizedBox(width: 12),
                // Time picker
                Expanded(
                  child: _PickerTile(
                    icon: Icons.access_time_rounded,
                    label: _scheduledTime.format(context),
                    onTap: () => _pickTime(context),
                    isDark: isDark,
                    cs: cs,
                    theme: theme,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Max Players ────────────────────────────────────────────
            _SectionLabel(label: 'Max Players: $_maxPlayers'),
            Slider(
              value: _maxPlayers.toDouble(),
              min: 2,
              max: 50,
              divisions: 48,
              label: '$_maxPlayers',
              activeColor: cs.primary,
              onChanged: (v) => setState(() => _maxPlayers = v.round()),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('2', style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.4),
                  )),
                  Text('50', style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.4),
                  )),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Location Note ──────────────────────────────────────────
            const _SectionLabel(label: 'Location Note (optional)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                hintText: 'e.g. Ground A, Near main gate',
                prefixIcon: Icon(Icons.location_on_rounded),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 20),

            // ── Description ────────────────────────────────────────────
            const _SectionLabel(label: 'Description (optional)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                hintText: 'Any additional info for players...',
                prefixIcon: Icon(Icons.info_outline_rounded),
                alignLabelWithHint: true,
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
            ),

            const SizedBox(height: 32),

            // ── Submit ─────────────────────────────────────────────────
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
              label: Text(isLoading ? 'Creating...' : 'Create Match'),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Pickers ───────────────────────────────────────────────────────────────

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _scheduledDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _scheduledDate = picked);
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _scheduledTime,
    );
    if (picked != null) setState(() => _scheduledTime = picked);
  }

  // ── Submit ────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = ref.read(authStateProvider).valueOrNull?.id;
    if (userId == null) {
      _showSnack('Not authenticated. Please log in again.', success: false);
      return;
    }

    // Combine date + time
    final scheduledAt = DateTime(
      _scheduledDate.year,
      _scheduledDate.month,
      _scheduledDate.day,
      _scheduledTime.hour,
      _scheduledTime.minute,
    );

    if (scheduledAt.isBefore(DateTime.now())) {
      _showSnack('Scheduled time must be in the future.', success: false);
      return;
    }

    final match = await ref.read(matchControllerProvider.notifier).create(
          createdBy: userId,
          title: _titleController.text.trim(),
          sport: _selectedSport,
          scheduledAt: scheduledAt,
          maxPlayers: _maxPlayers,
          locationNote: _locationController.text.trim().isEmpty
              ? null
              : _locationController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
        );

    if (!mounted) return;

    if (match != null) {
      _showSnack('Match created! 🎉', success: true);
      context.pop();
    } else {
      final err = ref.read(matchControllerProvider).error;
      _showSnack(err?.toString() ?? 'Failed to create match.', success: false);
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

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

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;
  final ColorScheme cs;
  final ThemeData theme;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isDark,
    required this.cs,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkBg : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: cs.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

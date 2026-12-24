import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/match_provider.dart';

/// Screen for creating a new match.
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
  final _scrollController = ScrollController();

  String _selectedSport = 'Football';
  int _maxPlayers = 10;
  DateTime _scheduledDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _scheduledTime = const TimeOfDay(hour: 18, minute: 0);
  bool _isOpen = true; // true = Open, false = Private

  static const _sports = [
    ('⚽', 'Football'),
    ('🏏', 'Cricket'),
    ('🏀', 'Basketball'),
    ('🎾', 'Tennis'),
    ('🏸', 'Badminton'),
    ('🏐', 'Volleyball'),
    ('🏑', 'Hockey'),
    ('🏊', 'Swimming'),
    ('🏃', 'Running'),
    ('🏆', 'Other'),
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      // Scroll to top so user can see the title field error
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields (check Match Title above).'),
          backgroundColor: Color(0xFFE53935),
        ),
      );
      return;
    }
    final userId = ref.read(authStateProvider).valueOrNull?.id;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be logged in to create a match.'),
          backgroundColor: Color(0xFFE53935),
        ),
      );
      return;
    }

    final scheduled = DateTime(
      _scheduledDate.year,
      _scheduledDate.month,
      _scheduledDate.day,
      _scheduledTime.hour,
      _scheduledTime.minute,
    );

    final match = await ref.read(matchControllerProvider.notifier).create(
          createdBy: userId,
          title: _titleController.text.trim(),
          sport: _selectedSport,
          maxPlayers: _maxPlayers,
          scheduledAt: scheduled,
          locationNote: _locationController.text.trim().isEmpty
              ? null
              : _locationController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
        );

    if (match != null && mounted) context.pop();
  }


  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _scheduledDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _scheduledDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _scheduledTime,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _scheduledTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<void>>(
      matchControllerProvider,
      (previous, next) {
        if (next is AsyncError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(next.error.toString()),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
    );

    final isLoading = ref.watch(matchControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create Match',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Build your squad. Chase victories.',
              style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.secondaryLight,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text('🏆', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                // ── Match Title ──────────────────────────────────────────────
                const _FieldLabel(label: 'Match Title'),
                const SizedBox(height: 6),
                _AppTextField(
                  controller: _titleController,
                  hint: 'e.g. Saturday Evening Football',
                  prefixIcon: Icons.emoji_events_rounded,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Please enter a title.';
                    if (v.trim().length < 3) return 'Title must be at least 3 characters.';
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // ── Sport ────────────────────────────────────────────────────
                const _FieldLabel(label: 'Sport'),
                const SizedBox(height: 6),
                _SportDropdown(
                  sports: _sports,
                  selected: _selectedSport,
                  onChanged: (s) => setState(() => _selectedSport = s),
                ),
                const SizedBox(height: 20),

                // ── Date & Time ──────────────────────────────────────────────
                const _FieldLabel(label: 'Date & Time'),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: _PickerTile(
                        icon: Icons.calendar_today_rounded,
                        label: DateFormat('dd MMM yyyy').format(_scheduledDate),
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PickerTile(
                        icon: Icons.access_time_rounded,
                        label: _scheduledTime.format(context),
                        onTap: _pickTime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Max Players ──────────────────────────────────────────────
                Row(
                  children: [
                    const _FieldLabel(label: 'Max Players: '),
                    Text(
                      '$_maxPlayers',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: const Color(0xFFE0E0E0),
                    thumbColor: AppColors.primary,
                    overlayColor: AppColors.primary.withValues(alpha: 0.12),
                    valueIndicatorColor: AppColors.primary,
                  ),
                  child: Slider(
                    value: _maxPlayers.toDouble(),
                    min: 2,
                    max: 20,
                    divisions: 18,
                    label: '$_maxPlayers',
                    onChanged: (v) => setState(() => _maxPlayers = v.round()),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('2',
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.textHint)),
                      Text('20',
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.textHint)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Match Type ───────────────────────────────────────────────
                const _FieldLabel(label: 'Match Type'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _ToggleCard(
                        icon: Icons.public_rounded,
                        title: 'Open',
                        subtitle: 'Anyone can join',
                        selected: _isOpen,
                        color: AppColors.primary,
                        onTap: () => setState(() => _isOpen = true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ToggleCard(
                        icon: Icons.lock_rounded,
                        title: 'Private',
                        subtitle: 'Invite only',
                        selected: !_isOpen,
                        color: const Color(0xFF9C27B0),
                        onTap: () => setState(() => _isOpen = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Location Note ────────────────────────────────────────────
                const _FieldLabel(label: 'Location Note (optional)'),
                const SizedBox(height: 6),
                _AppTextField(
                  controller: _locationController,
                  hint: 'e.g. Ground A, Near main gate',
                  prefixIcon: Icons.location_on_rounded,
                ),
                const SizedBox(height: 20),

                // ── Description ──────────────────────────────────────────────
                const _FieldLabel(label: 'Description (optional)'),
                const SizedBox(height: 6),
                _AppTextField(
                  controller: _descriptionController,
                  hint: 'Any additional info for players...',
                  prefixIcon: Icons.info_outline_rounded,
                  maxLines: 4,
                ),
              ],
            ),
          ),

          // ── Sticky bottom button ────────────────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Color(0x12000000), blurRadius: 12, offset: Offset(0, -4)),
                ],
              ),
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: const Color(0xFFCCCCCC),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white),
                        )
                      : Text(
                          'Create Match ✓',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared form widgets ───────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final int maxLines;
  final String? Function(String?)? validator;

  const _AppTextField({
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(fontSize: 14, color: AppColors.textHint),
        prefixIcon: Icon(prefixIcon, size: 18, color: AppColors.textHint),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }
}

class _SportDropdown extends StatelessWidget {
  final List<(String, String)> sports;
  final String selected;
  final ValueChanged<String> onChanged;

  const _SportDropdown({
    required this.sports,
    required this.selected,
    required this.onChanged,
  });

  String _emojiFor(String name) {
    return sports.firstWhere((s) => s.$2 == name, orElse: () => ('🏆', name)).$1;
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selected,
      style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary),
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textHint),
      dropdownColor: Colors.white,
      decoration: InputDecoration(
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 12, right: 8),
          child: Text(_emojiFor(selected), style: const TextStyle(fontSize: 18)),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      items: sports
          .map((s) => DropdownMenuItem(
                value: s.$2,
                child: Row(
                  children: [
                    Text(s.$1, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text(s.$2,
                        style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary)),
                  ],
                ),
              ))
          .toList(),
      onChanged: (v) { if (v != null) onChanged(v); },
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E5E5)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(fontSize: 13, color: AppColors.textPrimary),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _ToggleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : const Color(0xFFE0E0E0),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: selected ? color : AppColors.textHint),
            const SizedBox(height: 6),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? color : AppColors.textSecondary,
              ),
            ),
            Text(
              subtitle,
              style: GoogleFonts.inter(fontSize: 11, color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}

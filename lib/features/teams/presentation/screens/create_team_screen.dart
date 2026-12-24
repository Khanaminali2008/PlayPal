import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/team_provider.dart';

/// Screen for creating a new team — PlayPal design.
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
    _nameController.dispose();
    _cityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = ref.read(authStateProvider).valueOrNull?.id;
    if (userId == null) return;

    final team = await ref.read(teamControllerProvider.notifier).create(
          createdBy: userId,
          name: _nameController.text.trim(),
          sport: _selectedSport,
          maxMembers: _maxMembers,
          isOpen: _isOpen,
          city: _cityController.text.trim().isEmpty ? null : _cityController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
        );

    if (!mounted) return;
    if (team != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Team created! 🎉'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      context.pop();
    } else {
      final err = ref.read(teamControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(err?.toString() ?? 'Failed to create team.'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(teamControllerProvider).isLoading;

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
              'Create Team',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            RichText(
              text: TextSpan(
                style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                children: [
                  const TextSpan(text: 'Build your squad. Chase '),
                  TextSpan(
                    text: 'victories.',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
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
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                // ── Team Name ────────────────────────────────────────────────
                const _FieldLabel(label: 'Team Name'),
                const SizedBox(height: 6),
                _AppTextField(
                  controller: _nameController,
                  hint: 'e.g. Thunder FC',
                  prefixIcon: Icons.shield_rounded,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Please enter a team name.';
                    if (v.trim().length < 3) return 'Name must be at least 3 characters.';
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

                // ── Max Members ──────────────────────────────────────────────
                Row(
                  children: [
                    const _FieldLabel(label: 'Max Members: '),
                    Text(
                      '$_maxMembers',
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
                    value: _maxMembers.toDouble(),
                    min: 2,
                    max: 20,
                    divisions: 18,
                    label: '$_maxMembers',
                    onChanged: (v) => setState(() => _maxMembers = v.round()),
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

                // ── Membership toggle ────────────────────────────────────────
                const _FieldLabel(label: 'Membership'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _MembershipCard(
                        icon: Icons.person_add_rounded,
                        title: 'Open',
                        subtitle: 'Anyone can join',
                        selected: _isOpen,
                        color: AppColors.primary,
                        onTap: () => setState(() => _isOpen = true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MembershipCard(
                        icon: Icons.lock_rounded,
                        title: 'Invite Only',
                        subtitle: 'Captain approves',
                        selected: !_isOpen,
                        color: const Color(0xFFFFCC00),
                        onTap: () => setState(() => _isOpen = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── City ─────────────────────────────────────────────────────
                const _FieldLabel(label: 'City (optional)'),
                const SizedBox(height: 6),
                _AppTextField(
                  controller: _cityController,
                  hint: 'e.g. Karachi',
                  prefixIcon: Icons.business_rounded,
                ),
                const SizedBox(height: 20),

                // ── Description ──────────────────────────────────────────────
                const _FieldLabel(label: 'Description (optional)'),
                const SizedBox(height: 6),
                _AppTextField(
                  controller: _descriptionController,
                  hint: 'Tell potential members about your team...',
                  prefixIcon: Icons.edit_note_rounded,
                  maxLines: 4,
                ),
              ],
            ),
          ),

          // ── Sticky bottom "Create Team" yellow button ─────────────────────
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
                    backgroundColor: AppColors.secondary,
                    disabledBackgroundColor: const Color(0xFFCCCCCC),
                    foregroundColor: const Color(0xFF1A1A1A),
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
                          '🚩  Create Team',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1A1A1A),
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

  String _emojiFor(String name) =>
      sports.firstWhere((s) => s.$2 == name, orElse: () => ('🏆', name)).$1;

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
                        style: GoogleFonts.inter(
                            fontSize: 14, color: AppColors.textPrimary)),
                  ],
                ),
              ))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

// ── Membership toggle card ────────────────────────────────────────────────────

class _MembershipCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _MembershipCard({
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
            Icon(icon, size: 22, color: selected ? color : AppColors.textHint),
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
              style: GoogleFonts.inter(
                fontSize: 11,
                color: selected ? color.withValues(alpha: 0.7) : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

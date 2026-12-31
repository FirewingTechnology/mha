import 'dart:ui';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/nivara_theme.dart';
import '../../core/widgets/global_animated_background.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import 'universal_login_screen.dart';

class ProfessionalRegisterScreen extends ConsumerStatefulWidget {
  const ProfessionalRegisterScreen({super.key});

  @override
  ConsumerState<ProfessionalRegisterScreen> createState() =>
      _ProfessionalRegisterScreenState();
}

class _ProfessionalRegisterScreenState
    extends ConsumerState<ProfessionalRegisterScreen> {
  int _step = 0; // 0-3 wizard + 4 pending approval
  bool _isLoading = false;

  // Step 0 — Choose expertise
  String? _selectedCategory;
  String? _selectedRole;

  // Step 1 — Account
  final _step1Key = GlobalKey<FormState>();
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  // Step 2 — Professional Info
  final _step2Key = GlobalKey<FormState>();
  final _specCtrl = TextEditingController();
  final _expCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _licCtrl = TextEditingController();

  // Step 3 — KYC (real file/image paths)
  String? _photoPath;
  String? _photoName;
  String? _idPath;
  String? _idName;
  String? _certPath;
  String? _certName;
  final ImagePicker _imagePicker = ImagePicker();

  bool get _photoUploaded => _photoPath != null && _photoPath!.isNotEmpty;
  bool get _idUploaded => _idPath != null && _idPath!.isNotEmpty;
  bool get _certUploaded => _certPath != null && _certPath!.isNotEmpty;

  // ── Expertise categories ──────────────────────────────────────────────────
  static const _categories = [
    _CategoryInfo(
      key: 'mental_health',
      title: 'Mental Health Professional',
      subtitle: 'Psychiatrist, Psychologist or Therapist',
      icon: Icons.local_hospital_rounded,
      color: NivaraTheme.healingOrange,
      roles: [
        _RoleOption('Psychiatrist', 'psychiatrist'),
        _RoleOption('Counselor / Therapist', 'counselor'),
      ],
    ),
    _CategoryInfo(
      key: 'mentor_coach',
      title: 'Mentor / Coach',
      subtitle: 'Life coach, career advisor or wellness coach',
      icon: Icons.emoji_nature_rounded,
      color: NivaraTheme.softTeal,
      roles: [
        _RoleOption('Life Mentor', 'mentor'),
        _RoleOption('Business Coach', 'business_coach'),
      ],
    ),
    _CategoryInfo(
      key: 'peer_support',
      title: 'Peer Support',
      subtitle: 'Support others through shared experience',
      icon: Icons.handshake_rounded,
      color: NivaraTheme.forestGreen,
      roles: [
        _RoleOption('Peer Buddy', 'buddy'),
      ],
    ),
  ];

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _specCtrl.dispose();
    _expCtrl.dispose();
    _bioCtrl.dispose();
    _licCtrl.dispose();
    super.dispose();
  }

  // ── Navigation ────────────────────────────────────────────────────────────
  void _nextStep() {
    if (_step == 0) {
      if (_selectedCategory == null || _selectedRole == null) {
        _showError('Please choose your expertise area');
        return;
      }
      setState(() => _step = 1);
    } else if (_step == 1) {
      if (!_step1Key.currentState!.validate()) return;
      if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
        _showError('Passwords do not match');
        return;
      }
      setState(() => _step = 2);
    } else if (_step == 2) {
      if (!_step2Key.currentState!.validate()) return;
      setState(() => _step = 3);
    } else if (_step == 3) {
      _submitRegistration();
    }
  }

  void _prevStep() {
    if (_step > 0) setState(() => _step--);
  }

  Future<void> _submitRegistration() async {
    setState(() => _isLoading = true);
    final success = await ref.read(authControllerProvider.notifier).register(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      fullName: _fullNameCtrl.text.trim(),
      role: _selectedRole ?? 'counselor',
      phoneNumber: _phoneCtrl.text.trim().isNotEmpty ? _phoneCtrl.text.trim() : null,
      specialization: _specCtrl.text.trim().isNotEmpty ? _specCtrl.text.trim() : null,
      experienceYears: _expCtrl.text.trim().isNotEmpty ? _expCtrl.text.trim() : null,
      licenseNumber: _licCtrl.text.trim().isNotEmpty ? _licCtrl.text.trim() : null,
      shortBio: _bioCtrl.text.trim().isNotEmpty ? _bioCtrl.text.trim() : null,
      profilePhotoPath: _photoPath,
      governmentIdPath: _idPath,
      certificatePath: _certPath,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      setState(() => _step = 4); // Go to pending approval
    } else {
      _showError(ref.read(authControllerProvider).errorMessage ?? 'Registration failed. Please try again.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.outfit(fontSize: 14)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_step == 4) {
      return _buildPendingApproval();
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleAvatar(
            backgroundColor: Colors.white.withOpacity(0.92),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              color: NivaraTheme.textDarkCharcoal,
              onPressed: _step > 0
                  ? _prevStep
                  : () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        Navigator.pushReplacementNamed(context, '/');
                      }
                    },
            ),
          ),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
              ),
            ],
          ),
          child: Text(
            'Join as Expert',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: NivaraTheme.textDarkCharcoal,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const GlobalAnimatedBackground(),
          SafeArea(
            child: Column(
              children: [
                if (_step < 4) _buildProgressIndicator().animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 25,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(28),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.05, 0),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: [
                          _buildStep0(key: const ValueKey('step0')),
                          _buildStep1(key: const ValueKey('step1')),
                          _buildStep2(key: const ValueKey('step2')),
                          _buildStep3(key: const ValueKey('step3')),
                        ][_step],
                      ),
                    ),
                  ),
                ),
                _buildBottomBar().animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    const steps = ['Expertise', 'Account', 'Info', 'Documents'];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: List.generate(steps.length, (i) {
          final done = i <= _step;
          final active = i == _step;
          return Expanded(
            child: Column(
              children: [
                Container(
                  height: 6,
                  margin: EdgeInsets.only(right: i < steps.length - 1 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: done ? NivaraTheme.healingOrange : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: done ? [
                      BoxShadow(
                        color: NivaraTheme.healingOrange.withOpacity(0.4),
                        blurRadius: 8,
                        spreadRadius: 1,
                      )
                    ] : null,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  steps[i],
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    color: active
                        ? NivaraTheme.healingOrange
                        : (done ? NivaraTheme.textDarkCharcoal : NivaraTheme.textSecondary),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ── Step 0: Choose Expertise ──────────────────────────────────────────────
  Widget _buildStep0({Key? key}) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Your\nExpertise',
          style: GoogleFonts.outfit(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: NivaraTheme.textDarkCharcoal,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Select the category that best describes your role',
          style: GoogleFonts.outfit(fontSize: 15, color: NivaraTheme.textSecondary),
        ),
        const SizedBox(height: 28),
        ..._categories.asMap().entries.map((entry) => _buildCategoryCard(entry.value).animate().fadeIn(delay: (100 * entry.key).ms)),
      ],
    );
  }

  Widget _buildCategoryCard(_CategoryInfo cat) {
    final selected = _selectedCategory == cat.key;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedCategory = cat.key;
        _selectedRole = cat.roles.length == 1 ? cat.roles.first.value : null;
      }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected ? cat.color.withOpacity(0.1) : Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? cat.color : Colors.white,
            width: selected ? 2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: cat.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(cat.icon, color: cat.color, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat.title,
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: NivaraTheme.textDarkCharcoal,
                        ),
                      ),
                      Text(
                        cat.subtitle,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: NivaraTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected) Icon(Icons.check_circle_rounded, color: cat.color, size: 24),
              ],
            ),
            if (selected && cat.roles.length > 1) ...[
              const SizedBox(height: 16),
              Divider(color: NivaraTheme.textDarkCharcoal.withOpacity(0.1)),
              const SizedBox(height: 12),
              Text(
                'Select specific role:',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: NivaraTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: cat.roles.map((r) {
                  final roleSelected = _selectedRole == r.value;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedRole = r.value),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: roleSelected ? cat.color : Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: roleSelected ? Colors.transparent : cat.color.withOpacity(0.3)),
                      ),
                      child: Text(
                        r.label,
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: roleSelected ? Colors.white : cat.color,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Step 1: Account ───────────────────────────────────────────────────────
  Widget _buildStep1({Key? key}) {
    return Form(
      key: _step1Key,
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account Creation',
            style: GoogleFonts.outfit(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: NivaraTheme.textDarkCharcoal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Set up your professional account',
            style: GoogleFonts.outfit(fontSize: 15, color: NivaraTheme.textSecondary),
          ),
          const SizedBox(height: 28),
          _field(_fullNameCtrl, 'Full Name', Icons.person_outline_rounded, TextCapitalization.words, null, (v) {
            return (v == null || v.isEmpty) ? 'Full name is required' : null;
          }).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 16),
          _field(_emailCtrl, 'Professional Email', Icons.email_outlined, TextCapitalization.none, TextInputType.emailAddress, (v) {
            if (v == null || v.isEmpty) return 'Email is required';
            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) return 'Enter a valid email';
            return null;
          }).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 16),
          _field(_phoneCtrl, 'Phone Number', Icons.phone_outlined, TextCapitalization.none, TextInputType.phone, (v) {
            return (v == null || v.isEmpty) ? 'Phone is required' : null;
          }).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            style: GoogleFonts.outfit(color: NivaraTheme.textDarkCharcoal),
            decoration: InputDecoration(
              labelText: 'Password',
              labelStyle: GoogleFonts.outfit(color: NivaraTheme.textDarkCharcoal),
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 22, color: NivaraTheme.textDarkCharcoal),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 22, color: NivaraTheme.textDarkCharcoal,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password is required';
              if (v.length < 8) return 'Password must be at least 8 characters';
              return null;
            },
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmPasswordCtrl,
            obscureText: _obscureConfirm,
            style: GoogleFonts.outfit(color: NivaraTheme.textDarkCharcoal),
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              labelStyle: GoogleFonts.outfit(color: NivaraTheme.textDarkCharcoal),
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 22, color: NivaraTheme.textDarkCharcoal),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 22, color: NivaraTheme.textDarkCharcoal,
                ),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            validator: (v) => (v == null || v.isEmpty) ? 'Please confirm your password' : null,
          ).animate().fadeIn(delay: 500.ms),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Already registered? ', style: GoogleFonts.outfit(fontSize: 14, color: NivaraTheme.textSecondary)),
              GestureDetector(
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const UniversalLoginScreen()),
                ),
                child: Text('Sign In', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: NivaraTheme.healingOrange)),
              ),
            ],
          ).animate().fadeIn(delay: 600.ms),
        ],
      ),
    );
  }

  // ── Step 2: Professional Info ─────────────────────────────────────────────
  Widget _buildStep2({Key? key}) {
    return Form(
      key: _step2Key,
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Professional\nInformation',
            style: GoogleFonts.outfit(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: NivaraTheme.textDarkCharcoal,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tell clients about your expertise',
            style: GoogleFonts.outfit(fontSize: 15, color: NivaraTheme.textSecondary),
          ),
          const SizedBox(height: 28),
          _field(_specCtrl, 'Specialization', Icons.workspace_premium_outlined, TextCapitalization.words, null, (v) {
            return (v == null || v.isEmpty) ? 'Specialization is required' : null;
          }).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 16),
          _field(_expCtrl, 'Years of Experience', Icons.timer_outlined, TextCapitalization.none, TextInputType.number, (v) {
            if (v == null || v.isEmpty) return 'Years of experience is required';
            if (int.tryParse(v) == null || int.parse(v) < 0) return 'Enter a valid number';
            return null;
          }).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 16),
          _field(_licCtrl, 'License / Registration Number', Icons.badge_outlined, TextCapitalization.characters, null, null).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bioCtrl,
            maxLines: 4,
            style: GoogleFonts.outfit(color: NivaraTheme.textDarkCharcoal),
            decoration: InputDecoration(
              labelText: 'Short Bio',
              labelStyle: GoogleFonts.outfit(color: NivaraTheme.textDarkCharcoal),
              hintText: 'Tell clients about your background and approach...',
              prefixIcon: const Padding(
                padding: EdgeInsets.only(bottom: 60),
                child: Icon(Icons.notes_rounded, size: 22, color: NivaraTheme.textDarkCharcoal),
              ),
              alignLabelWithHint: true,
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Bio is required';
              if (v.length < 50) return 'Bio must be at least 50 characters';
              return null;
            },
          ).animate().fadeIn(delay: 400.ms),
        ],
      ),
    );
  }

  Future<void> _pickProfilePhoto() async {
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (!mounted) return;
      if (picked == null || picked.path.isEmpty) {
        return; // User cancelled; do not mark uploaded
      }
      setState(() {
        _photoPath = picked.path;
        _photoName = picked.name;
      });
    } catch (e) {
      if (!mounted) return;
      _showError('Could not pick photo: $e');
    }
  }

  Future<void> _pickDocument(String type) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (!mounted) return;
      if (result == null || result.files.isEmpty || result.files.single.path == null || result.files.single.path!.isEmpty) {
        return; // User cancelled; do not mark uploaded
      }
      final file = result.files.single;
      setState(() {
        if (type == 'id') {
          _idPath = file.path;
          _idName = file.name;
        } else {
          _certPath = file.path;
          _certName = file.name;
        }
      });
    } catch (e) {
      if (!mounted) return;
      _showError('Could not pick document: $e');
    }
  }

  // ── Step 3: KYC Upload ────────────────────────────────────────────────────
  Widget _buildStep3({Key? key}) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Document\nVerification',
          style: GoogleFonts.outfit(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: NivaraTheme.textDarkCharcoal,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Uploaded documents are reviewed within 24–48 hours',
          style: GoogleFonts.outfit(fontSize: 15, color: NivaraTheme.textSecondary),
        ),
        const SizedBox(height: 28),
        _kycUploadTile(
          icon: Icons.person_rounded,
          title: 'Profile Photo',
          subtitle: _photoUploaded ? (_photoName ?? 'Photo selected') : 'Clear face photo (JPG/PNG)',
          uploaded: _photoUploaded,
          onTap: _pickProfilePhoto,
        ).animate().fadeIn(delay: 100.ms),
        _kycUploadTile(
          icon: Icons.credit_card_rounded,
          title: 'Government ID',
          subtitle: _idUploaded ? (_idName ?? 'Document selected') : 'Aadhaar / PAN / Passport (PDF/JPG)',
          uploaded: _idUploaded,
          onTap: () => _pickDocument('id'),
        ).animate().fadeIn(delay: 200.ms),
        _kycUploadTile(
          icon: Icons.verified_outlined,
          title: 'Professional Certificate',
          subtitle: _certUploaded ? (_certName ?? 'Certificate selected') : 'Degree or License (PDF/JPG)',
          uploaded: _certUploaded,
          onTap: () => _pickDocument('cert'),
        ).animate().fadeIn(delay: 300.ms),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F2F1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: NivaraTheme.softTeal, width: 1.2),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: NivaraTheme.forestGreen, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'You can skip documents now and upload from your profile settings.',
                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: NivaraTheme.textDarkCharcoal),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 400.ms),
      ],
    );
  }

  Widget _kycUploadTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool uploaded,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: uploaded ? const Color(0xFFE8F5E9) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: uploaded ? Colors.green : Colors.grey.shade300, width: 1.5),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: uploaded ? Colors.green.withOpacity(0.2) : NivaraTheme.textSecondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                uploaded ? Icons.check_rounded : icon,
                color: uploaded ? Colors.green.shade700 : NivaraTheme.textSecondary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: NivaraTheme.textDarkCharcoal)),
                  Text(subtitle, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w500, color: NivaraTheme.textSecondary)),
                ],
              ),
            ),
            Icon(
              uploaded ? Icons.check_circle_rounded : Icons.upload_rounded,
              color: uploaded ? Colors.green.shade700 : NivaraTheme.textSecondary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  // ── Pending Approval ──────────────────────────────────────────────────────
  Widget _buildPendingApproval() {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const GlobalAnimatedBackground(),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(color: Colors.black.withOpacity(0.30)),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.94),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: NivaraTheme.healingOrange.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: NivaraTheme.healingOrange.withOpacity(0.5), width: 2),
                        ),
                        child: const Icon(Icons.hourglass_top_rounded, size: 50, color: NivaraTheme.healingOrange),
                      ).animate().scaleXY(begin: 0.8, end: 1.0).fadeIn(),
                      const SizedBox(height: 24),
                      Text(
                        'Application Submitted!',
                        style: GoogleFonts.outfit(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: NivaraTheme.textDarkCharcoal,
                        ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 200.ms).slideY(),
                      const SizedBox(height: 12),
                      Text(
                        'Your application is under review.\nOur team will verify your credentials within 24–48 hours. You\'ll receive an email once approved.',
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: NivaraTheme.textDarkCharcoal,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 300.ms).slideY(),
                      const SizedBox(height: 32),
                      _StepItem(icon: Icons.email_outlined, text: 'Check your email for updates').animate().fadeIn(delay: 400.ms),
                      const SizedBox(height: 14),
                      _StepItem(icon: Icons.notifications_outlined, text: 'You\'ll be notified when approved').animate().fadeIn(delay: 500.ms),
                      const SizedBox(height: 14),
                      _StepItem(icon: Icons.support_agent_rounded, text: 'Contact support if you have questions').animate().fadeIn(delay: 600.ms),
                      const SizedBox(height: 36),
                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const UniversalLoginScreen()),
                            (r) => false,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: NivaraTheme.healingOrange,
                            elevation: 4,
                            shadowColor: NivaraTheme.healingOrange.withOpacity(0.4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text('Back to Sign In', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ).animate().fadeIn(delay: 800.ms).scaleXY(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom bar ────────────────────────────────────────────────────────────
  Widget _buildBottomBar() {
    String buttonLabel;
    if (_step == 3) {
      buttonLabel = 'Submit Application';
    } else {
      buttonLabel = 'Continue';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_step > 0) ...[
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 58,
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : _prevStep,
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  label: Text(
                    'Back',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: NivaraTheme.textDarkCharcoal,
                    side: const BorderSide(color: NivaraTheme.textDarkCharcoal, width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 58,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: NivaraTheme.healingOrange,
                  foregroundColor: Colors.white,
                  elevation: 5,
                  shadowColor: NivaraTheme.healingOrange.withOpacity(0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        buttonLabel,
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextFormField _field(
    TextEditingController ctrl,
    String label,
    IconData icon,
    TextCapitalization cap,
    TextInputType? kbType,
    String? Function(String?)? validator,
  ) {
    return TextFormField(
      controller: ctrl,
      keyboardType: kbType,
      textCapitalization: cap,
      style: GoogleFonts.outfit(color: NivaraTheme.textDarkCharcoal),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.outfit(color: NivaraTheme.textDarkCharcoal),
        prefixIcon: Icon(icon, size: 22, color: NivaraTheme.textDarkCharcoal),
      ),
      validator: validator,
    );
  }
}

class _StepItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const _StepItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: NivaraTheme.healingOrange.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: NivaraTheme.healingOrange),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: NivaraTheme.textDarkCharcoal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryInfo {
  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<_RoleOption> roles;
  const _CategoryInfo({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.roles,
  });
}

class _RoleOption {
  final String label;
  final String value;
  const _RoleOption(this.label, this.value);
}

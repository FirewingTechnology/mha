import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import 'universal_login_screen.dart';

class ProfessionalRegisterScreen extends StatefulWidget {
  const ProfessionalRegisterScreen({super.key});

  @override
  State<ProfessionalRegisterScreen> createState() =>
      _ProfessionalRegisterScreenState();
}

class _ProfessionalRegisterScreenState
    extends State<ProfessionalRegisterScreen> {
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

  // Step 3 — KYC (simulated)
  bool _photoUploaded = false;
  bool _idUploaded = false;
  bool _certUploaded = false;

  // ── Expertise categories ──────────────────────────────────────────────────
  static const _categories = [
    _CategoryInfo(
      key: 'mental_health',
      title: 'Mental Health Professional',
      subtitle: 'Psychiatrist, Psychologist or Therapist',
      icon: Icons.local_hospital_rounded,
      color: Color(0xFFFF6B35),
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
      color: Color(0xFF7B68EE),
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
      color: Color(0xFF4ECB71),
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
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.register(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      fullName: _fullNameCtrl.text.trim(),
      role: _selectedRole ?? 'counselor',
      phoneNumber: _phoneCtrl.text.trim().isNotEmpty
          ? _phoneCtrl.text.trim()
          : null,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      setState(() => _step = 4); // Go to pending approval
    } else {
      _showError(auth.errorMessage ?? 'Registration failed. Please try again.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: ThemeConfig.errorColor,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // Pending approval is full-screen, special case
    if (_step == 4) {
      return _buildPendingApproval();
    }

    return Scaffold(
      backgroundColor: ThemeConfig.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                color: ThemeConfig.textPrimary,
                onPressed: _prevStep,
              )
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                color: ThemeConfig.textPrimary,
                onPressed: () => Navigator.pop(context),
              ),
        title: Text(
          'Join as Expert',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: ThemeConfig.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          if (_step < 4) _buildProgressIndicator(),
          Expanded(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: child,
                ),
                child: [
                  _buildStep0(),
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                ][_step],
              ),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    const steps = ['Expertise', 'Account', 'Info', 'Documents'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: List.generate(steps.length, (i) {
          final done = i <= _step;
          final active = i == _step;
          return Expanded(
            child: Column(
              children: [
                Container(
                  height: 4,
                  margin: EdgeInsets.only(right: i < steps.length - 1 ? 4 : 0),
                  decoration: BoxDecoration(
                    color: done
                        ? ThemeConfig.primaryColor
                        : ThemeConfig.borderColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  steps[i],
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight:
                        active ? FontWeight.w700 : FontWeight.w400,
                    color: done
                        ? ThemeConfig.primaryColor
                        : ThemeConfig.textSecondary,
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
  Widget _buildStep0() {
    return Column(
      key: const ValueKey('s0'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Your\nExpertise',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: ThemeConfig.textPrimary,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Select the category that best describes your role',
          style:
              GoogleFonts.poppins(fontSize: 13, color: ThemeConfig.textSecondary),
        ),
        const SizedBox(height: 28),
        ..._categories.map((cat) => _buildCategoryCard(cat)),
      ],
    );
  }

  Widget _buildCategoryCard(_CategoryInfo cat) {
    final selected = _selectedCategory == cat.key;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedCategory = cat.key;
        _selectedRole =
            cat.roles.length == 1 ? cat.roles.first.value : null;
      }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected
              ? cat.color.withValues(alpha: 0.07)
              : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? cat.color : ThemeConfig.borderColor,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected ? [] : ThemeConfig.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: cat.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(cat.icon, color: cat.color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat.title,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ThemeConfig.textPrimary,
                        ),
                      ),
                      Text(
                        cat.subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: ThemeConfig.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded,
                      color: cat.color, size: 22),
              ],
            ),
            // Show role sub-options if category selected and multiple roles
            if (selected && cat.roles.length > 1) ...[
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 10),
              Text(
                'Select specific role:',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: ThemeConfig.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: cat.roles.map((r) {
                  final roleSelected = _selectedRole == r.value;
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedRole = r.value),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: roleSelected
                            ? cat.color
                            : cat.color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        r.label,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: roleSelected
                              ? Colors.white
                              : cat.color,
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
  Widget _buildStep1() {
    return Form(
      key: _step1Key,
      child: Column(
        key: const ValueKey('s1'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account Creation',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: ThemeConfig.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Set up your professional account',
            style: GoogleFonts.poppins(
                fontSize: 13, color: ThemeConfig.textSecondary),
          ),
          const SizedBox(height: 28),
          _field(_fullNameCtrl, 'Full Name', Icons.person_outline_rounded,
              TextCapitalization.words, null, (v) {
            return (v == null || v.isEmpty) ? 'Full name is required' : null;
          }),
          const SizedBox(height: 16),
          _field(_emailCtrl, 'Professional Email', Icons.email_outlined,
              TextCapitalization.none, TextInputType.emailAddress, (v) {
            if (v == null || v.isEmpty) return 'Email is required';
            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) {
              return 'Enter a valid email';
            }
            return null;
          }),
          const SizedBox(height: 16),
          _field(_phoneCtrl, 'Phone Number', Icons.phone_outlined,
              TextCapitalization.none, TextInputType.phone, (v) {
            return (v == null || v.isEmpty) ? 'Phone is required' : null;
          }),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon:
                  const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password is required';
              if (v.length < 8) {
                return 'Password must be at least 8 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmPasswordCtrl,
            obscureText: _obscureConfirm,
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              prefixIcon:
                  const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            validator: (v) => (v == null || v.isEmpty)
                ? 'Please confirm your password'
                : null,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Already registered? ',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: ThemeConfig.textSecondary)),
              GestureDetector(
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                      builder: (_) => const UniversalLoginScreen()),
                ),
                child: Text('Sign In',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ThemeConfig.primaryColor,
                    )),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Step 2: Professional Info ─────────────────────────────────────────────
  Widget _buildStep2() {
    return Form(
      key: _step2Key,
      child: Column(
        key: const ValueKey('s2'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Professional\nInformation',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: ThemeConfig.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tell clients about your expertise',
            style: GoogleFonts.poppins(
                fontSize: 13, color: ThemeConfig.textSecondary),
          ),
          const SizedBox(height: 28),
          _field(
              _specCtrl,
              'Specialization',
              Icons.workspace_premium_outlined,
              TextCapitalization.words,
              null, (v) {
            return (v == null || v.isEmpty)
                ? 'Specialization is required'
                : null;
          }),
          const SizedBox(height: 16),
          _field(
              _expCtrl,
              'Years of Experience',
              Icons.timer_outlined,
              TextCapitalization.none,
              TextInputType.number, (v) {
            if (v == null || v.isEmpty) {
              return 'Years of experience is required';
            }
            if (int.tryParse(v) == null || int.parse(v) < 0) {
              return 'Enter a valid number';
            }
            return null;
          }),
          const SizedBox(height: 16),
          _field(
              _licCtrl,
              'License / Registration Number',
              Icons.badge_outlined,
              TextCapitalization.characters,
              null,
              null),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bioCtrl,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Short Bio',
              hintText:
                  'Tell clients about your background and approach...',
              prefixIcon: const Padding(
                padding: EdgeInsets.only(bottom: 60),
                child: Icon(Icons.notes_rounded, size: 20),
              ),
              alignLabelWithHint: true,
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Bio is required';
              if (v.length < 50) {
                return 'Bio must be at least 50 characters';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  // ── Step 3: KYC Upload ────────────────────────────────────────────────────
  Widget _buildStep3() {
    return Column(
      key: const ValueKey('s3'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Document\nVerification',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: ThemeConfig.textPrimary,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Uploaded documents are reviewed within 24–48 hours',
          style: GoogleFonts.poppins(
              fontSize: 13, color: ThemeConfig.textSecondary),
        ),
        const SizedBox(height: 28),
        _kycUploadTile(
          icon: Icons.person_rounded,
          title: 'Profile Photo',
          subtitle: 'Clear face photo (JPG/PNG)',
          uploaded: _photoUploaded,
          onTap: () => setState(() => _photoUploaded = true),
        ),
        _kycUploadTile(
          icon: Icons.credit_card_rounded,
          title: 'Government ID',
          subtitle: 'Aadhaar / PAN / Passport',
          uploaded: _idUploaded,
          onTap: () => setState(() => _idUploaded = true),
        ),
        _kycUploadTile(
          icon: Icons.verified_outlined,
          title: 'Professional Certificate',
          subtitle: 'Degree or License (PDF/JPG)',
          uploaded: _certUploaded,
          onTap: () => setState(() => _certUploaded = true),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ThemeConfig.infoColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded,
                  color: ThemeConfig.infoColor, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'You can skip documents now and upload from your profile settings.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: ThemeConfig.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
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
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: uploaded
              ? ThemeConfig.successColor.withValues(alpha: 0.06)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: uploaded
                ? ThemeConfig.successColor
                : ThemeConfig.borderColor,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (uploaded
                        ? ThemeConfig.successColor
                        : ThemeConfig.textSecondary)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                uploaded ? Icons.check_rounded : icon,
                color: uploaded
                    ? ThemeConfig.successColor
                    : ThemeConfig.textSecondary,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: ThemeConfig.textPrimary,
                      )),
                  Text(subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: ThemeConfig.textSecondary,
                      )),
                ],
              ),
            ),
            Icon(
              uploaded
                  ? Icons.check_circle_rounded
                  : Icons.upload_rounded,
              color: uploaded
                  ? ThemeConfig.successColor
                  : ThemeConfig.textSecondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // ── Pending Approval ──────────────────────────────────────────────────────
  Widget _buildPendingApproval() {
    return Scaffold(
      backgroundColor: ThemeConfig.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color:
                      ThemeConfig.warningColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.hourglass_top_rounded,
                    size: 52, color: ThemeConfig.warningColor),
              ),
              const SizedBox(height: 32),
              Text(
                'Application Submitted!',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: ThemeConfig.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Your application is under review.\nOur team will verify your credentials within 24–48 hours. You\'ll receive an email once approved.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: ThemeConfig.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              _StepItem(
                  icon: Icons.email_outlined,
                  text: 'Check your email for updates'),
              const SizedBox(height: 16),
              _StepItem(
                  icon: Icons.notifications_outlined,
                  text: 'You\'ll be notified when approved'),
              const SizedBox(height: 16),
              _StepItem(
                  icon: Icons.support_agent_rounded,
                  text: 'Contact support if you have questions'),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                        builder: (_) => const UniversalLoginScreen()),
                    (r) => false,
                  ),
                  child: Text(
                    'Back to Sign In',
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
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
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        height: 54,
        child: ElevatedButton(
          onPressed: _isLoading ? null : _nextStep,
          style: ElevatedButton.styleFrom(
            backgroundColor: ThemeConfig.primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  buttonLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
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
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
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
    return Row(
      children: [
        Icon(icon, size: 20, color: ThemeConfig.primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: ThemeConfig.textSecondary,
            ),
          ),
        ),
      ],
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

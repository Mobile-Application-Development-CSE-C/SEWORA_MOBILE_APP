import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../../../shared/widgets/sewora_logo.dart';
import '../../../shared/widgets/sewora_snackbar.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/secure_storage_service.dart';

/// Fully functional Registration screen with role cards and strength feedback.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _emailFocusNode = FocusNode();

  final _authService = AuthService();
  final _storageService = SecureStorageService();

  UserRole? _selectedRole;
  bool _acceptedTerms = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _isEmailTaken = false;
  PasswordStrength _passwordStrength = PasswordStrength.empty;

  @override
  void initState() {
    super.initState();
    _emailFocusNode.addListener(_onEmailFocusChange);
  }

  @override
  void dispose() {
    _emailFocusNode.removeListener(_onEmailFocusChange);
    _emailFocusNode.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onEmailFocusChange() async {
    if (_emailFocusNode.hasFocus) return;
    final email = _emailController.text.trim();
    if (SeworaValidators.validateEmail(email) != null) return;

    final available = await _authService.isEmailAvailable(email);
    if (mounted) {
      setState(() => _isEmailTaken = !available);
    }
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();

    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) return;

    if (_isEmailTaken) {
      SeworaSnackBar.showError(
        context,
        'This email is already registered. Please log in instead.',
      );
      return;
    }

    if (_selectedRole == null) {
      SeworaSnackBar.showError(
        context,
        'Please select an account type (Customer or Tailor).',
      );
      return;
    }

    if (!_acceptedTerms) {
      SeworaSnackBar.showError(
        context,
        'Please accept the Terms and Conditions to continue.',
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _authService.register(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
        confirmPassword: _confirmPasswordController.text,
        role: _selectedRole!,
        acceptedTerms: _acceptedTerms,
      );

      await _storageService.saveSession(
        token: response.token,
        user: response.user,
      );

      if (!mounted) return;
      SeworaSnackBar.showSuccess(context, response.message);

      final targetRoute = response.user.role == UserRole.tailor
          ? AppRoutes.tailorDashboard
          : AppRoutes.customerDashboard;

      Navigator.of(context).pushNamedAndRemoveUntil(
        targetRoute,
        (route) => false,
        arguments: response.user,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      SeworaSnackBar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      SeworaSnackBar.showError(
        context,
        'Unable to create account right now. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: SeworaColors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: SeworaColors.borderSoft),
                  boxShadow: [
                    BoxShadow(
                      color: SeworaColors.textDeepPurple.withValues(alpha: 0.06),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: SeworaLogo(iconSize: 40, fontSize: 21)),
                      const SizedBox(height: 18),
                      const Text(
                        'Create Your SEWORA Account',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: SeworaColors.textDeepPurple,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Join SEWORA and experience smarter tailoring.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: SeworaColors.textMutedPurple,
                        ),
                      ),
                      const SizedBox(height: 22),
                      TextFormField(
                        controller: _fullNameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        validator: SeworaValidators.validateFullName,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          hintText: 'Ananya Sharma',
                          prefixIcon: Icon(LucideIcons.user, size: 19),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _emailController,
                        focusNode: _emailFocusNode,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          final basic = SeworaValidators.validateEmail(value);
                          if (basic != null) return basic;
                          if (_isEmailTaken) {
                            return 'This email is already registered.';
                          }
                          return null;
                        },
                        onChanged: (_) {
                          if (_isEmailTaken) {
                            setState(() => _isEmailTaken = false);
                          }
                        },
                        decoration: InputDecoration(
                          labelText: 'Email Address',
                          hintText: 'you@example.com',
                          prefixIcon: const Icon(LucideIcons.mail, size: 19),
                          errorText: _isEmailTaken
                              ? 'This email is already registered.'
                              : null,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: SeworaValidators.validateIndianPhone,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          hintText: '9876543210',
                          counterText: '',
                          prefixIcon: Icon(LucideIcons.phone, size: 19),
                          prefixText: '+91 ',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        validator: SeworaValidators.validateStrongPassword,
                        onChanged: (value) {
                          setState(() {
                            _passwordStrength =
                                SeworaValidators.evaluatePasswordStrength(value);
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'Password',
                          hintText: 'Min 8 chars, upper, lower, digit, symbol',
                          prefixIcon: const Icon(LucideIcons.lock, size: 19),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? LucideIcons.eye
                                  : LucideIcons.eyeOff,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                      if (_passwordStrength != PasswordStrength.empty) ...[
                        const SizedBox(height: 8),
                        _PasswordStrengthBar(strength: _passwordStrength),
                      ],
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        textInputAction: TextInputAction.done,
                        validator: (value) =>
                            SeworaValidators.validateConfirmPassword(
                          value,
                          _passwordController.text,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          hintText: 'Re-enter your password',
                          prefixIcon:
                              const Icon(LucideIcons.shieldCheck, size: 19),
                          suffixIcon: IconButton(
                            tooltip: _obscureConfirmPassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () => setState(
                              () => _obscureConfirmPassword =
                                  !_obscureConfirmPassword,
                            ),
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? LucideIcons.eye
                                  : LucideIcons.eyeOff,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Select Account Type',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: SeworaColors.textDeepPurple,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _RoleCard(
                              title: 'CUSTOMER',
                              icon: LucideIcons.shoppingBag,
                              bullets: const [
                                'Book stitching services.',
                                'Find tailors.',
                                'Track orders.',
                              ],
                              isSelected: _selectedRole == UserRole.customer,
                              accentColor: SeworaColors.primaryCoralPink,
                              onTap: () => setState(
                                () => _selectedRole = UserRole.customer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _RoleCard(
                              title: 'TAILOR',
                              icon: LucideIcons.scissors,
                              bullets: const [
                                'Manage customer bookings.',
                                'Manage workload.',
                                'Update order progress.',
                              ],
                              isSelected: _selectedRole == UserRole.tailor,
                              accentColor: SeworaColors.secondaryLavender,
                              onTap: () => setState(
                                () => _selectedRole = UserRole.tailor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: _acceptedTerms,
                            onChanged: (value) =>
                                setState(() => _acceptedTerms = value ?? false),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(
                                () => _acceptedTerms = !_acceptedTerms,
                              ),
                              child: const Text(
                                'I agree to the SEWORA Terms and Conditions & Privacy Policy.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: SeworaColors.textMutedPurple,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SeworaGradientButton(
                        label: _isLoading
                            ? 'Creating Account...'
                            : 'Create Account',
                        isLoading: _isLoading,
                        onPressed: _handleRegister,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Already have an account? ',
                            style: TextStyle(
                              fontSize: 13,
                              color: SeworaColors.textMutedPurple,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.login,
                            ),
                            child: const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: SeworaColors.primaryCoralPink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.icon,
    required this.bullets,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final List<String> bullets;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: isSelected
            ? accentColor.withValues(alpha: 0.08)
            : SeworaColors.backgroundCream.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? accentColor : SeworaColors.borderSoft,
          width: isSelected ? 1.8 : 1.1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 17, color: accentColor),
                  ),
                  const Spacer(),
                  Icon(
                    isSelected
                        ? LucideIcons.circleCheck
                        : LucideIcons.circle,
                    size: 18,
                    color: isSelected ? accentColor : SeworaColors.borderSoft,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: SeworaColors.textDeepPurple,
                ),
              ),
              const SizedBox(height: 6),
              ...bullets.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '• ',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.3,
                            color: SeworaColors.textMutedPurple,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasswordStrengthBar extends StatelessWidget {
  const _PasswordStrengthBar({required this.strength});

  final PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    final (progress, color, label) = switch (strength) {
      PasswordStrength.weak => (0.25, SeworaColors.errorRed, 'Weak'),
      PasswordStrength.fair => (0.50, SeworaColors.warningAmber, 'Fair'),
      PasswordStrength.good => (0.75, SeworaColors.secondaryLavender, 'Good'),
      PasswordStrength.strong => (1.0, SeworaColors.successGreen, 'Strong'),
      PasswordStrength.empty => (0.0, SeworaColors.borderSoft, ''),
    };

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: SeworaColors.borderSoft,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/sewora_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/sewora_button.dart';
import '../../../shared/widgets/sewora_logo.dart';
import '../../../shared/widgets/sewora_snackbar.dart';
import '../services/auth_service.dart';

/// Forgot Password page with email reset link request and token-based reset flow.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();

  bool _isSending = false;
  bool _linkSent = false;
  bool _showTokenReset = false;
  bool _isResetting = false;
  bool _obscureNewPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSendResetLink() async {
    FocusScope.of(context).unfocus();
    if (!(_emailFormKey.currentState?.validate() ?? false)) return;

    setState(() => _isSending = true);
    try {
      final message = await _authService.forgotPassword(
        email: _emailController.text.trim(),
      );
      if (!mounted) return;
      setState(() => _linkSent = true);
      SeworaSnackBar.showSuccess(context, message);
    } on AuthException catch (e) {
      if (!mounted) return;
      SeworaSnackBar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      SeworaSnackBar.showError(
        context,
        'Unable to process request. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  Future<void> _handleResetWithToken() async {
    FocusScope.of(context).unfocus();
    if (!(_resetFormKey.currentState?.validate() ?? false)) return;

    setState(() => _isResetting = true);
    try {
      final message = await _authService.resetPassword(
        token: _tokenController.text.trim(),
        newPassword: _newPasswordController.text,
        confirmPassword: _confirmPasswordController.text,
      );
      if (!mounted) return;
      SeworaSnackBar.showSuccess(context, message);
      Navigator.of(context).pushReplacementNamed(AppRoutes.login);
    } on AuthException catch (e) {
      if (!mounted) return;
      SeworaSnackBar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      SeworaSnackBar.showError(
        context,
        'Unable to reset password. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _isResetting = false);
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
        title: const Text('Reset Password'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: SeworaLogo(iconSize: 40, fontSize: 21)),
                    const SizedBox(height: 20),
                    const Text(
                      'Forgot Password?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: SeworaColors.textDeepPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Enter your registered email address to reset your password.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: SeworaColors.textMutedPurple,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Form(
                      key: _emailFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: SeworaValidators.validateEmail,
                            decoration: const InputDecoration(
                              labelText: 'Email Address',
                              hintText: 'you@example.com',
                              prefixIcon: Icon(LucideIcons.mail, size: 19),
                            ),
                          ),
                          const SizedBox(height: 18),
                          SeworaGradientButton(
                            label: _isSending
                                ? 'Sending Reset Link...'
                                : 'Send Reset Link',
                            isLoading: _isSending,
                            onPressed: _handleSendResetLink,
                          ),
                        ],
                      ),
                    ),
                    if (_linkSent) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: SeworaColors.successGreen.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: SeworaColors.successGreen
                                .withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              LucideIcons.circleCheck,
                              size: 18,
                              color: SeworaColors.successGreen,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Reset instructions have been generated. The secure reset token expires in 15 minutes.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: SeworaColors.textDeepPurple,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: () =>
                          setState(() => _showTokenReset = !_showTokenReset),
                      child: Text(
                        _showTokenReset
                            ? 'Hide Token Reset Form'
                            : 'Already have a reset token?',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: SeworaColors.secondaryLavender,
                        ),
                      ),
                    ),
                    if (_showTokenReset) ...[
                      const Divider(height: 24),
                      Form(
                        key: _resetFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _tokenController,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Reset token is required.'
                                  : null,
                              decoration: const InputDecoration(
                                labelText: 'Reset Token',
                                hintText: 'Paste your expiring reset token',
                                prefixIcon:
                                    Icon(LucideIcons.keyRound, size: 19),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _newPasswordController,
                              obscureText: _obscureNewPassword,
                              validator: SeworaValidators.validateStrongPassword,
                              decoration: InputDecoration(
                                labelText: 'New Password',
                                prefixIcon:
                                    const Icon(LucideIcons.lock, size: 19),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscureNewPassword =
                                        !_obscureNewPassword,
                                  ),
                                  icon: Icon(
                                    _obscureNewPassword
                                        ? LucideIcons.eye
                                        : LucideIcons.eyeOff,
                                    size: 19,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: _obscureNewPassword,
                              validator: (value) =>
                                  SeworaValidators.validateConfirmPassword(
                                value,
                                _newPasswordController.text,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Confirm New Password',
                                prefixIcon: Icon(
                                  LucideIcons.shieldCheck,
                                  size: 19,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton(
                              onPressed:
                                  _isResetting ? null : _handleResetWithToken,
                              child: Text(
                                _isResetting
                                    ? 'Updating Password...'
                                    : 'Update Password',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => Navigator.pushReplacementNamed(
                          context,
                          AppRoutes.login,
                        ),
                        icon: const Icon(LucideIcons.arrowLeft, size: 16),
                        label: const Text(
                          'Back to Login',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

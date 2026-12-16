import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';
import 'gender_age_screen.dart';

/// Frame 02 — Sign In / Sign Up screen.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _nameController = TextEditingController(text: 'Amit Gangai');
  final _emailController = TextEditingController(text: 'amit@example.com');
  final _passwordController = TextEditingController(text: 'joggie123');
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isSignUpMode = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final profile = JoggieStateScope.of(context);
    profile.updateAuth(
      email: _emailController.text,
      name: _isSignUpMode ? _nameController.text.split(' ').first : null,
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const GenderAgeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JoggieColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar with circular back button and centered title
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: JoggieColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: JoggieColors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        _isSignUpMode ? 'CREATE ACCOUNT' : 'SIGN IN',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: JoggieColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 38),
                ],
              ),
              const SizedBox(height: 26),
              Text(
                _isSignUpMode ? 'JOIN JOGGIE' : 'WELCOME BACK',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                _isSignUpMode
                    ? 'Create an account to build your personalised workout & nutrition plan.'
                    : 'Sign in to continue your fitness journey.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              if (_isSignUpMode) ...[
                Text(
                  'FULL NAME',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 8),
                _InputField(
                  controller: _nameController,
                  hintText: 'Amit Gangai',
                  icon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 16),
              ],
              Text(
                'EMAIL',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(height: 8),
              _InputField(
                controller: _emailController,
                hintText: 'amit@example.com',
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              Text(
                'PASSWORD',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(height: 8),
              _InputField(
                controller: _passwordController,
                hintText: '••••••••',
                icon: Icons.lock_outline_rounded,
                obscureText: _obscurePassword,
                suffix: IconButton(
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 19,
                    color: JoggieColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _rememberMe = !_rememberMe),
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: _rememberMe
                                ? JoggieColors.lime
                                : JoggieColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _rememberMe
                                  ? JoggieColors.lime
                                  : JoggieColors.border,
                            ),
                          ),
                          child: _rememberMe
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 13,
                                  color: JoggieColors.textPrimary,
                                )
                              : null,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Remember me',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: JoggieColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Password reset link will be sent via Joggie API.',
                          ),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Forgot password?',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF5FB81B),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              PrimaryLimeButton(
                label: _isSignUpMode ? 'CREATE ACCOUNT' : 'SIGN IN',
                onPressed: _submit,
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  const Expanded(child: Divider(color: JoggieColors.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'OR CONTINUE WITH',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: 10.5,
                            color: JoggieColors.textMuted,
                          ),
                    ),
                  ),
                  const Expanded(child: Divider(color: JoggieColors.border)),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _SocialButton(
                      label: 'G',
                      onTap: _submit,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SocialButton(
                      label: 'f',
                      onTap: _submit,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SocialButton(
                      icon: Icons.apple_rounded,
                      onTap: _submit,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Center(
                child: GestureDetector(
                  onTap: () => setState(() => _isSignUpMode = !_isSignUpMode),
                  child: RichText(
                    text: TextSpan(
                      text: _isSignUpMode
                          ? 'Already have an account? '
                          : "Don't have an account? ",
                      style: const TextStyle(
                        fontSize: 13,
                        color: JoggieColors.textSecondary,
                      ),
                      children: [
                        TextSpan(
                          text: _isSignUpMode ? 'Sign in' : 'Sign up',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF5FB81B),
                          ),
                        ),
                      ],
                    ),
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

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.hintText,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.suffix,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: JoggieColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: JoggieColors.border),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: JoggieColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: JoggieColors.textMuted),
          prefixIcon: Icon(icon, size: 19, color: JoggieColors.textSecondary),
          suffixIcon: suffix,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    this.label,
    this.icon,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: JoggieColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: JoggieColors.border),
        ),
        child: Center(
          child: icon != null
              ? Icon(icon, size: 22, color: JoggieColors.textPrimary)
              : Text(
                  label ?? '',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: JoggieColors.textPrimary,
                  ),
                ),
        ),
      ),
    );
  }
}

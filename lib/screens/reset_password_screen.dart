import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/header.dart';
import 'sign_in_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _returnToSignIn({String? message}) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => SignInScreen(
          authService: widget.authService,
          message: message,
        ),
      ),
      (_) => false,
    );
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await widget.authService.resetPassword(
        email: _emailController.text,
        phone: _phoneController.text,
        newPassword: _passwordController.text,
      );
      if (!mounted) return;
      _returnToSignIn(
        message: 'Password reset successfully. You can now sign in.',
      );
    } on AuthServiceException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Reset your password',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Use the email and phone number on your account.',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppTextField(
                            label: 'Email address',
                            hint: 'name@example.com',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Email address is required.';
                              }
                              if (!AuthService.emailPattern
                                  .hasMatch(value.trim())) {
                                return 'Enter a valid email address.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          AppTextField(
                            label: 'Registered phone number',
                            hint: '+977 98•• •••• ••',
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            validator: (value) => value == null ||
                                    value.trim().isEmpty
                                ? 'Registered phone number is required.'
                                : null,
                          ),
                          const SizedBox(height: 18),
                          AppTextField(
                            label: 'New password',
                            hint: 'Enter new password',
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onVisibilityToggle: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'New password is required.';
                              }
                              if (value.length < 8) {
                                return 'New password must be at least 8 characters.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          if (_error != null) ...[
                            FeedbackBanner(message: _error!, isError: true),
                            const SizedBox(height: 16),
                          ],
                          PrimaryButton(
                            label: 'Reset Password',
                            onPressed: _resetPassword,
                            isLoading: _isLoading,
                          ),
                          const SizedBox(height: 12),
                          SecondaryButton(
                            label: 'Return to Sign In',
                            onPressed: () => _returnToSignIn(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

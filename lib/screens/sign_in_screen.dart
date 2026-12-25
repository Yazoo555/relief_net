import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/header.dart';
import 'approval_pending_screen.dart';
import 'citizen_shell.dart';
import 'create_account_screen.dart';
import 'reset_password_screen.dart';
import 'volunteer_home_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    required this.authService,
    this.message,
  });

  final AuthService authService;
  final String? message;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleResult(AuthResult result) async {
    switch (result.outcome) {
      case AuthOutcome.signedIn:
        if (!mounted) return;
        final home = result.user.role == UserRole.citizen
            ? CitizenShell(
                authService: widget.authService,
                user: result.user,
              )
            : VolunteerHomeScreen(
                authService: widget.authService,
                user: result.user,
              );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => home),
        );
      case AuthOutcome.approvalPending:
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ApprovalPendingScreen(
              authService: widget.authService,
              user: result.user,
            ),
          ),
        );
      case AuthOutcome.accountCreated:
        break;
    }
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await widget.authService.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
      await _handleResult(result);
    } on AuthServiceException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _volunteerDemo() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await widget.authService.volunteerDemo();
      await _handleResult(result);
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
                      'Welcome back',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Sign in to your Relief Net account.',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (widget.message != null) ...[
                      FeedbackBanner(message: widget.message!),
                      const SizedBox(height: 16),
                    ],
                    if (_error != null) ...[
                      FeedbackBanner(message: _error!, isError: true),
                      const SizedBox(height: 16),
                    ],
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
                            label: 'Password',
                            hint: 'Enter your password',
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onVisibilityToggle: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Password is required.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          PrimaryButton(
                            label: 'Sign In',
                            onPressed: _signIn,
                            isLoading: _isLoading,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Forgot password?',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ResetPasswordScreen(
                              authService: widget.authService,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Create account',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CreateAccountScreen(
                              authService: widget.authService,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Volunteer demo',
                      onPressed: _volunteerDemo,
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

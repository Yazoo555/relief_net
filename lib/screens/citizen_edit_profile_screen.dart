import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/header.dart';

class CitizenEditProfileScreen extends StatefulWidget {
  const CitizenEditProfileScreen({
    super.key,
    required this.authService,
    required this.user,
  });

  final AuthService authService;
  final AppUser user;

  @override
  State<CitizenEditProfileScreen> createState() =>
      _CitizenEditProfileScreenState();
}

class _CitizenEditProfileScreenState extends State<CitizenEditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController =
      TextEditingController(text: widget.user.fullName);
  late final TextEditingController _emailController =
      TextEditingController(text: widget.user.email);
  late final TextEditingController _phoneController =
      TextEditingController(text: widget.user.phone);

  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming soon')),
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      final updated = await widget.authService.updateProfile(
        currentEmail: widget.user.email,
        fullName: _fullNameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on AuthServiceException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              showBack: true,
              showSos: true,
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Edit profile',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Update your public profile.',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Material(
                      color: AppColors.white,
                      surfaceTintColor: AppColors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: _showComingSoon,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.border,
                              width: 1,
                            ),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Profile photo',
                                style: TextStyle(
                                  color: AppColors.text,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Upload a new image',
                                style: TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppTextField(
                            label: 'Full name',
                            hint: 'Full name',
                            controller: _fullNameController,
                            textColor: AppColors.mutedText,
                            textInputAction: TextInputAction.next,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Full name is required.'
                                    : null,
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: 'Email address',
                            hint: 'name@example.com',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textColor: AppColors.mutedText,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Email address is required.';
                              }
                              if (value.contains('..') ||
                                  !AuthService.emailPattern
                                      .hasMatch(value.trim())) {
                                return 'Enter a valid email address.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: 'Phone number',
                            hint: '9841234567',
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            textColor: AppColors.mutedText,
                            textInputAction: TextInputAction.done,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Phone number is required.';
                              }
                              if (!AuthService.phonePattern.hasMatch(
                                AuthService.normalizePhone(value),
                              )) {
                                return 'Phone number must be 10 digits and start with 9.';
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
                            label: 'Save changes',
                            onPressed: _saveChanges,
                            isLoading: _isSaving,
                          ),
                          const SizedBox(height: 12),
                          SecondaryButton(
                            label: 'Cancel',
                            onPressed: () => Navigator.of(context).pop(),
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

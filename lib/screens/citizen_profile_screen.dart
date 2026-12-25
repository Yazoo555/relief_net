import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/header.dart';
import 'citizen_edit_profile_screen.dart';
import 'sign_in_screen.dart';

class CitizenProfileScreen extends StatelessWidget {
  const CitizenProfileScreen({
    super.key,
    required this.authService,
    required this.user,
    required this.onUserUpdated,
  });

  final AuthService authService;
  final AppUser user;
  final ValueChanged<AppUser> onUserUpdated;

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming soon')),
    );
  }

  Future<void> _openEditProfile(BuildContext context) async {
    final updated = await Navigator.of(context).push<AppUser>(
      MaterialPageRoute<AppUser>(
        builder: (_) => CitizenEditProfileScreen(
          authService: authService,
          user: user,
        ),
      ),
    );
    if (updated != null && context.mounted) {
      onUserUpdated(updated);
    }
  }

  Future<void> _signOut(BuildContext context) async {
    await authService.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => SignInScreen(authService: authService),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(showSos: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your profile',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${user.fullName} · @${user.username}',
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _ProfileOptionCard(
                      title: 'Edit profile',
                      description: 'Update your name, username or photo',
                      onTap: () => _openEditProfile(context),
                    ),
                    const SizedBox(height: 12),
                    _ProfileOptionCard(
                      title: 'Emergency contacts',
                      description: '1 of 2 contacts added',
                      onTap: () => _showComingSoon(context),
                    ),
                    const SizedBox(height: 12),
                    _ProfileOptionCard(
                      title: 'Notification preferences',
                      description: 'Disaster and community updates',
                      onTap: () => _showComingSoon(context),
                    ),
                    const SizedBox(height: 12),
                    _ProfileOptionCard(
                      title: 'Account settings',
                      description: 'Contact and sign-in information',
                      onTap: () => _showComingSoon(context),
                    ),
                    const SizedBox(height: 20),
                    SecondaryButton(
                      label: 'Sign out',
                      onPressed: () => _signOut(context),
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

class _ProfileOptionCard extends StatelessWidget {
  const _ProfileOptionCard({
    required this.title,
    required this.description,
    required this.onTap,
  });

  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      surfaceTintColor: AppColors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.mutedText),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/feature_card.dart';
import '../widgets/header.dart';
import 'sign_in_screen.dart';

class VolunteerHomeScreen extends StatelessWidget {
  const VolunteerHomeScreen({
    super.key,
    required this.authService,
    required this.user,
  });

  final AuthService authService;
  final AppUser user;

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
                    const SizedBox(height: 8),
                    Text(
                      'Hello, ${user.username}!',
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightBlueButton,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Volunteer',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.successBackground,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            user.approvalStatus.label,
                            style: const TextStyle(
                              color: AppColors.success,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const FeatureCard(
                      title: 'SOS Requests',
                      subtitle: 'Review and accept nearby SOS alerts.',
                      icon: Icons.sos,
                    ),
                    const SizedBox(height: 12),
                    const FeatureCard(
                      title: 'Relief Events',
                      subtitle: 'Join upcoming relief activities.',
                      icon: Icons.event_available_outlined,
                    ),
                    const SizedBox(height: 12),
                    const FeatureCard(
                      title: 'My Profile',
                      subtitle: 'View your volunteer details.',
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 32),
                    SecondaryButton(
                      label: 'Sign Out',
                      onPressed: () async {
                        await authService.signOut();
                        if (!context.mounted) return;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute<void>(
                            builder: (_) => SignInScreen(
                              authService: authService,
                            ),
                          ),
                          (_) => false,
                        );
                      },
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

import 'package:flutter/material.dart';

import '../models/user.dart';
import '../theme/app_theme.dart';
import '../widgets/feature_card.dart';
import '../widgets/header.dart';

class CitizenHomeScreen extends StatelessWidget {
  const CitizenHomeScreen({
    super.key,
    required this.user,
  });

  final AppUser user;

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
                    const SizedBox(height: 8),
                    Text(
                      'Hello, ${user.fullName}!',
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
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
                        'Citizen',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const FeatureCard(
                      title: 'Alerts',
                      subtitle: 'Stay informed about nearby disasters.',
                      icon: Icons.notifications_active_outlined,
                    ),
                    const SizedBox(height: 12),
                    const FeatureCard(
                      title: 'Request Help',
                      subtitle: 'Send an SOS when you need assistance.',
                      icon: Icons.sos,
                    ),
                    const SizedBox(height: 12),
                    const FeatureCard(
                      title: 'Community Updates',
                      subtitle: 'Share and read local updates.',
                      icon: Icons.forum_outlined,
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

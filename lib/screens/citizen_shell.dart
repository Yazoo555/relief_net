import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'citizen_blank_screen.dart';
import 'citizen_home_screen.dart';
import 'citizen_profile_screen.dart';

class CitizenShell extends StatefulWidget {
  const CitizenShell({
    super.key,
    required this.authService,
    required this.user,
  });

  final AuthService authService;
  final AppUser user;

  @override
  State<CitizenShell> createState() => _CitizenShellState();
}

class _CitizenShellState extends State<CitizenShell> {
  int _selectedIndex = 0;
  late AppUser _user = widget.user;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      CitizenHomeScreen(user: _user),
      const CitizenBlankScreen(title: 'Alerts'),
      const CitizenBlankScreen(title: 'Community'),
      CitizenProfileScreen(
        authService: widget.authService,
        user: _user,
        onUserUpdated: (updated) => setState(() => _user = updated),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: pages,
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) {
                  setState(() => _selectedIndex = index);
                },
                backgroundColor: AppColors.white,
                surfaceTintColor: AppColors.transparent,
                indicatorColor: AppColors.transparent,
                elevation: 0,
                height: 64,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.notifications_none),
                    label: 'Alerts',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.groups_outlined),
                    label: 'Community',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

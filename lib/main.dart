import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(MyApp(authService: MockAuthService()));
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.authService,
  });

  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Relief Net',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: SplashScreen(authService: authService),
    );
  }
}

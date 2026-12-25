import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:relief_net/main.dart';
import 'package:relief_net/services/auth_service.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tab(WidgetTester tester, String label) async {
  await _tap(
    tester,
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    ),
  );
}

void main() {
  testWidgets('Splash opens Sign In and demo accounts can sign in',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(authService: MockAuthService()));

    expect(find.text('Relief Net'), findsOneWidget);
    expect(find.text('Disaster response, together.'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    await _tap(tester, find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'name@example.com'),
      'anika@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'citizen123',
    );
    await _tap(tester, find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Anika Sharma!'), findsOneWidget);
    expect(find.text('Citizen'), findsOneWidget);
    expect(find.text('Request Help'), findsOneWidget);
    expect(find.text('Sign Out'), findsNothing);

    await _tab(tester, 'Profile');
    expect(find.text('Your profile'), findsOneWidget);
    expect(find.text('Anika Sharma · @anikasharma'), findsOneWidget);

    await _tap(tester, find.text('Sign out'));
    expect(find.text('Welcome back'), findsOneWidget);

    await _tap(tester, find.text('Volunteer demo'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Rohan!'), findsOneWidget);
    expect(find.text('SOS Requests'), findsOneWidget);
  });

  testWidgets('Wrong password shows a clear error',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(authService: MockAuthService()));
    await _tap(tester, find.text('Get started'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'name@example.com'),
      'anika@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'wrongpass',
    );
    await _tap(tester, find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect email or password.'), findsOneWidget);
  });

  testWidgets('Volunteer signup, admin approval and sign in',
      (WidgetTester tester) async {
    final service = MockAuthService();
    await tester.pumpWidget(MyApp(authService: service));
    await _tap(tester, find.text('Get started'));
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Create account'));
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Volunteer'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Choose a username'),
      'Maya',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'name@example.com'),
      'maya@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '9841234567'),
      '9841112222',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Create a password'),
      'volunteer456',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Re-enter password'),
      'volunteer456',
    );
    await _tap(tester, find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Approval pending'), findsOneWidget);

    await _tap(tester, find.text('Preview administrator review'));
    await tester.pumpAndSettle();
    expect(find.text('Administrator review'), findsOneWidget);

    await _tap(tester, find.text('Approve'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(
      find.text('Volunteer approved. You can now sign in.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'name@example.com'),
      'maya@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'volunteer456',
    );
    await _tap(tester, find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Maya!'), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);
  });

  testWidgets('Reset password requires matching email and phone',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(authService: MockAuthService()));
    await _tap(tester, find.text('Get started'));
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Forgot password?'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'name@example.com'),
      'anika@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '+977 98•• •••• ••'),
      '+977 9999999999',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter new password'),
      'newcitizen123',
    );
    await _tap(tester, find.text('Reset Password'));
    await tester.pumpAndSettle();

    expect(
      find.text('No account matches that email address and phone number.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, '+977 98•• •••• ••'),
      '+977 9841000000',
    );
    await _tap(tester, find.text('Reset Password'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(
      find.text('Password reset successfully. You can now sign in.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'name@example.com'),
      'anika@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'newcitizen123',
    );
    await _tap(tester, find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Anika Sharma!'), findsOneWidget);
  });

  testWidgets('Citizen profile, edit profile and navigation tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(authService: MockAuthService()));
    await _tap(tester, find.text('Get started'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'name@example.com'),
      'anika@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'citizen123',
    );
    await _tap(tester, find.text('Sign In'));

    await _tab(tester, 'Alerts');
    expect(find.text('SOS'), findsOneWidget);
    expect(find.text('Hello, Anika Sharma!'), findsNothing);

    await _tab(tester, 'Community');
    expect(find.text('SOS'), findsOneWidget);

    await _tab(tester, 'Profile');
    expect(find.text('Your profile'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Emergency contacts'), findsOneWidget);
    expect(find.text('1 of 2 contacts added'), findsOneWidget);
    expect(find.text('Notification preferences'), findsOneWidget);
    expect(find.text('Disaster and community updates'), findsOneWidget);
    expect(find.text('Account settings'), findsOneWidget);
    expect(find.text('Contact and sign-in information'), findsOneWidget);

    await _tap(tester, find.text('Emergency contacts'));
    expect(find.text('Coming soon'), findsOneWidget);

    await _tap(tester, find.text('Edit profile'));
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Update your public profile.'), findsOneWidget);
    expect(find.text('Profile photo'), findsOneWidget);
    expect(find.text('Upload a new image'), findsOneWidget);

    expect(find.byType(TextFormField), findsNWidgets(3));
    final fullNameField = find.byType(TextFormField).at(0);
    final emailField = find.byType(TextFormField).at(1);
    final phoneField = find.byType(TextFormField).at(2);
    expect(
      tester.widget<TextFormField>(fullNameField).controller!.text,
      'Anika Sharma',
    );
    expect(
      tester.widget<TextFormField>(emailField).controller!.text,
      'anika@example.com',
    );
    expect(
      tester.widget<TextFormField>(phoneField).controller!.text,
      '+977 9841000000',
    );

    await tester.enterText(emailField, 'anika@');
    await _tap(tester, find.text('Save changes'));
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(emailField, 'volunteer@example.com');
    await _tap(tester, find.text('Save changes'));
    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );

    await tester.enterText(emailField, 'anika.s@example.com');
    await tester.enterText(phoneField, '8123456789');
    await _tap(tester, find.text('Save changes'));
    expect(
      find.text('Phone number must be 10 digits and start with 9.'),
      findsOneWidget,
    );

    await tester.enterText(fullNameField, 'Anika S. Sharma');
    await tester.enterText(phoneField, '9851234567');
    await _tap(tester, find.text('Save changes'));
    expect(find.text('Your profile'), findsOneWidget);
    expect(find.text('Anika S. Sharma · @anikasharma'), findsOneWidget);

    await _tab(tester, 'Home');
    expect(find.text('Hello, Anika S. Sharma!'), findsOneWidget);

    await _tab(tester, 'Profile');
    await _tap(tester, find.text('Edit profile'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Discarded Name');
    await _tap(tester, find.text('Cancel'));
    expect(find.text('Anika S. Sharma · @anikasharma'), findsOneWidget);

    await _tap(tester, find.text('Edit profile'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Discarded Name');
    await _tap(tester, find.byIcon(Icons.arrow_back_ios_new));
    expect(find.text('Anika S. Sharma · @anikasharma'), findsOneWidget);

    await _tap(tester, find.text('Sign out'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'name@example.com'),
      'anika.s@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'citizen123',
    );
    await _tap(tester, find.text('Sign In'));
    expect(find.text('Hello, Anika S. Sharma!'), findsOneWidget);
  });

  testWidgets('Signup validates duplicate email and short passwords',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(authService: MockAuthService()));
    await _tap(tester, find.text('Get started'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Create account'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Choose a username'),
      'AnikaTwo',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'name@example.com'),
      'anika@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '9841234567'),
      '9841000000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Create a password'),
      'short',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Re-enter password'),
      'short',
    );
    await _tap(tester, find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Create a password'),
      'longpassword',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Re-enter password'),
      'different123',
    );
    await _tap(tester, find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Re-enter password'),
      'longpassword',
    );
    await _tap(tester, find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );
  });

  testWidgets('Create Account enforces input rules',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(authService: MockAuthService()));
    await _tap(tester, find.text('Get started'));
    await _tap(tester, find.text('Create account'));

    final username = find.byType(TextFormField).at(0);
    final email = find.byType(TextFormField).at(1);
    final phone = find.byType(TextFormField).at(2);
    final password = find.byType(TextFormField).at(3);
    final confirm = find.byType(TextFormField).at(4);

    await tester.enterText(username, 'Anika Sharma123!@#');
    expect(
      tester.widget<TextFormField>(username).controller!.text,
      'Anika Sharma',
    );

    await tester.enterText(email, 'anika@example');
    await tester.enterText(phone, '9841234567');
    await tester.enterText(password, 'pass word123');
    await tester.enterText(confirm, 'pass word123');

    expect(
      tester.widget<TextFormField>(password).controller!.text,
      'pass word123',
    );
    expect(
      tester.widget<TextFormField>(confirm).controller!.text,
      'pass word123',
    );

    await _tap(tester, find.text('Create Account'));
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(email, 'anika.sharma@example.com');
    await tester.enterText(phone, '8123456789');
    await _tap(tester, find.text('Create Account'));
    expect(
      find.text('Phone number must be 10 digits and start with 9.'),
      findsOneWidget,
    );

    await tester.enterText(phone, '984123456');
    await _tap(tester, find.text('Create Account'));
    expect(
      find.text('Phone number must be 10 digits and start with 9.'),
      findsOneWidget,
    );

    await tester.enterText(phone, '984123456789');
    expect(
      tester.widget<TextFormField>(phone).controller!.text,
      '9841234567',
    );

    await _tap(tester, find.text('Create Account'));
    expect(find.text('Account created. You can now sign in.'), findsOneWidget);
  });
}

import '../models/user.dart';

enum AuthOutcome {
  signedIn,
  approvalPending,
  accountCreated,
}

class AuthResult {
  const AuthResult({
    required this.outcome,
    required this.user,
    this.message,
  });

  final AuthOutcome outcome;
  final AppUser user;
  final String? message;
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class AuthService {
  static final RegExp emailPattern = RegExp(
    r'^[A-Za-z0-9](?:[A-Za-z0-9._%+-]*[A-Za-z0-9])?@'
    r'[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?'
    r'(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?)*'
    r'\.[A-Za-z]{2,}$',
  );
  static final RegExp usernamePattern = RegExp(r'^[A-Za-z ]+$');
  static final RegExp phonePattern = RegExp(r'^9\d{9}$');

  static String normalizeEmail(String value) => value.trim().toLowerCase();

  static String normalizePhone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 13 && digits.startsWith('977')) {
      return digits.substring(3);
    }
    return digits;
  }

  AppUser? get currentUser;

  Future<AuthResult> signIn({
    required String email,
    required String password,
  });

  Future<AuthResult> signUp({
    required String username,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required UserRole role,
  });

  Future<void> resetPassword({
    required String email,
    required String phone,
    required String newPassword,
  });

  Future<AuthResult> volunteerDemo();

  Future<AppUser> approveVolunteer(String email);

  Future<AppUser> updateProfile({
    required String currentEmail,
    required String fullName,
    required String email,
    required String phone,
  });

  Future<void> signOut();
}

class MockAuthService implements AuthService {
  MockAuthService() {
    _users = [
      AppUser(
        id: 'citizen-demo',
        fullName: 'Anika Sharma',
        username: 'anikasharma',
        email: 'anika@example.com',
        phone: '+977 9841000000',
        password: 'citizen123',
        role: UserRole.citizen,
        approvalStatus: ApprovalStatus.approved,
      ),
      AppUser(
        id: 'volunteer-demo',
        fullName: 'Rohan Thapa',
        username: 'Rohan',
        email: 'volunteer@example.com',
        phone: '+977 9851000000',
        password: 'volunteer123',
        role: UserRole.volunteer,
        approvalStatus: ApprovalStatus.approved,
      ),
    ];
  }

  late final List<AppUser> _users;
  AppUser? _currentUser;
  int _nextId = 1;

  @override
  AppUser? get currentUser => _currentUser;

  void _requireFilled(String value, String fieldName) {
    if (value.trim().isEmpty) {
      throw AuthServiceException('$fieldName is required.');
    }
  }

  void _validateEmail(String email) {
    _requireFilled(email, 'Email address');
    if (email.contains('..') ||
        !AuthService.emailPattern.hasMatch(AuthService.normalizeEmail(email))) {
      throw AuthServiceException('Enter a valid email address.');
    }
  }

  void _validateUsername(String username) {
    _requireFilled(username, 'Username');
    if (!AuthService.usernamePattern.hasMatch(username.trim())) {
      throw AuthServiceException(
        'Username must contain only letters and spaces.',
      );
    }
  }

  void _validatePhone(String phone) {
    _requireFilled(phone, 'Phone number');
    if (!AuthService.phonePattern.hasMatch(AuthService.normalizePhone(phone))) {
      throw const AuthServiceException(
        'Phone number must be 10 digits and start with 9.',
      );
    }
  }

  void _validatePassword(String password, {String label = 'Password'}) {
    _requireFilled(password, label);
    if (password.length < 8) {
      throw AuthServiceException('$label must be at least 8 characters.');
    }
  }

  AppUser _findByEmail(String email) {
    final normalized = AuthService.normalizeEmail(email);
    return _users.firstWhere(
      (user) => AuthService.normalizeEmail(user.email) == normalized,
      orElse: () => throw const AuthServiceException(
        'Incorrect email or password.',
      ),
    );
  }

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    _validateEmail(email);
    _requireFilled(password, 'Password');

    final user = _findByEmail(email);
    if (user.password != password) {
      throw const AuthServiceException('Incorrect email or password.');
    }

    if (!user.canSignIn) {
      return AuthResult(
        outcome: AuthOutcome.approvalPending,
        user: user,
        message: 'Your volunteer application is still under review.',
      );
    }

    _currentUser = user;
    return AuthResult(outcome: AuthOutcome.signedIn, user: user);
  }

  @override
  Future<AuthResult> signUp({
    required String username,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required UserRole role,
  }) async {
    _validateUsername(username);
    _validateEmail(email);
    _validatePhone(phone);
    _validatePassword(password);
    _validatePassword(confirmPassword, label: 'Confirm password');
    if (password != confirmPassword) {
      throw const AuthServiceException('Passwords do not match.');
    }

    final normalized = AuthService.normalizeEmail(email);
    if (_users.any((user) => AuthService.normalizeEmail(user.email) == normalized)) {
      throw const AuthServiceException(
        'An account with this email already exists.',
      );
    }

    final user = AppUser(
      id: 'user-$_nextId',
      fullName: username.trim(),
      username: username.trim(),
      email: email.trim(),
      phone: phone.trim(),
      password: password,
      role: role,
      approvalStatus: role == UserRole.volunteer
          ? ApprovalStatus.pending
          : ApprovalStatus.approved,
    );
    _nextId++;
    _users.add(user);

    if (role == UserRole.volunteer) {
      return AuthResult(
        outcome: AuthOutcome.approvalPending,
        user: user,
        message: 'We received your volunteer application.',
      );
    }

    return AuthResult(
      outcome: AuthOutcome.accountCreated,
      user: user,
      message: 'Account created. You can now sign in.',
    );
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String phone,
    required String newPassword,
  }) async {
    _validateEmail(email);
    _requireFilled(phone, 'Registered phone number');
    _validatePassword(newPassword, label: 'New password');

    final normalizedEmail = AuthService.normalizeEmail(email);
    final normalizedPhone = AuthService.normalizePhone(phone);
    final index = _users.indexWhere(
      (user) =>
          AuthService.normalizeEmail(user.email) == normalizedEmail &&
          AuthService.normalizePhone(user.phone) == normalizedPhone,
    );
    if (index == -1) {
      throw const AuthServiceException(
        'No account matches that email address and phone number.',
      );
    }

    _users[index] = _users[index].copyWith(password: newPassword);
  }

  @override
  Future<AuthResult> volunteerDemo() {
    return signIn(
      email: 'volunteer@example.com',
      password: 'volunteer123',
    );
  }

  @override
  Future<AppUser> approveVolunteer(String email) async {
    final index = _users.indexWhere(
      (user) => AuthService.normalizeEmail(user.email) == AuthService.normalizeEmail(email),
    );
    if (index == -1) {
      throw const AuthServiceException('Volunteer application not found.');
    }
    if (_users[index].role != UserRole.volunteer) {
      throw const AuthServiceException('That account is not a volunteer.');
    }

    final approved = _users[index].copyWith(
      approvalStatus: ApprovalStatus.approved,
    );
    _users[index] = approved;
    if (_currentUser?.id == approved.id) {
      _currentUser = approved;
    }
    return approved;
  }

  @override
  Future<AppUser> updateProfile({
    required String currentEmail,
    required String fullName,
    required String email,
    required String phone,
  }) async {
    _requireFilled(fullName, 'Full name');
    _validateEmail(email);
    _validatePhone(phone);

    final index = _users.indexWhere(
      (user) => AuthService.normalizeEmail(user.email) == AuthService.normalizeEmail(currentEmail),
    );
    if (index == -1) {
      throw const AuthServiceException('Account not found.');
    }

    final normalizedEmail = AuthService.normalizeEmail(email);
    final taken = _users.any(
      (user) =>
          user.id != _users[index].id &&
          AuthService.normalizeEmail(user.email) == normalizedEmail,
    );
    if (taken) {
      throw const AuthServiceException(
        'An account with this email already exists.',
      );
    }

    final updated = _users[index].copyWith(
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
    );
    _users[index] = updated;
    if (_currentUser?.id == updated.id) {
      _currentUser = updated;
    }
    return updated;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}

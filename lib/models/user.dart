enum UserRole {
  citizen,
  volunteer;

  String get label {
    switch (this) {
      case UserRole.citizen:
        return 'Citizen';
      case UserRole.volunteer:
        return 'Volunteer';
    }
  }
}

enum ApprovalStatus {
  approved,
  pending;

  String get label {
    switch (this) {
      case ApprovalStatus.approved:
        return 'Approved';
      case ApprovalStatus.pending:
        return 'Pending';
    }
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    required this.approvalStatus,
  });

  final String id;
  final String fullName;
  final String username;
  final String email;
  final String phone;
  final String password;
  final UserRole role;
  final ApprovalStatus approvalStatus;

  bool get isVolunteer => role == UserRole.volunteer;

  bool get canSignIn =>
      !isVolunteer || approvalStatus == ApprovalStatus.approved;

  AppUser copyWith({
    String? id,
    String? fullName,
    String? username,
    String? email,
    String? phone,
    String? password,
    UserRole? role,
    ApprovalStatus? approvalStatus,
  }) {
    return AppUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      role: role ?? this.role,
      approvalStatus: approvalStatus ?? this.approvalStatus,
    );
  }
}

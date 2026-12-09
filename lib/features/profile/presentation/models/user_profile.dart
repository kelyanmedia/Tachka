class UserProfile {
  const UserProfile({
    this.fullName = '',
    this.birthDate,
    this.phone = '',
    this.email = '',
    this.avatarPath,
  });

  final String fullName;
  final DateTime? birthDate;
  final String phone;
  final String email;
  final String? avatarPath;

  UserProfile copyWith({
    String? fullName,
    DateTime? birthDate,
    bool clearBirthDate = false,
    String? phone,
    String? email,
    String? avatarPath,
    bool clearAvatarPath = false,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatarPath: clearAvatarPath ? null : (avatarPath ?? this.avatarPath),
    );
  }
}

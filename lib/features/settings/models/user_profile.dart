class UserProfile {
  final String displayName;
  final String email;

  const UserProfile({
    required this.displayName,
    required this.email,
  });

  UserProfile copyWith({
    String? displayName,
    String? email,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
    );
  }
}

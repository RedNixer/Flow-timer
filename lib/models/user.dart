class User {
  final int id;
  final String username;
  final String? firstName;
  final String? lastName;
  final String email;
  final bool isPremium;
  final String subscriptionPlan;
  final DateTime? premiumUntil;
  final DateTime createdAt;
  final int? teamId;
  final String? teamName;

  User({
    required this.id,
    required this.username,
    this.firstName,
    this.lastName,
    required this.email,
    required this.isPremium,
    required this.subscriptionPlan,
    this.premiumUntil,
    required this.createdAt,
    this.teamId,
    this.teamName,
  });

  /// Full name from firstName + lastName
  String get fullName {
    final parts = [firstName, lastName].where((s) => s != null && s.isNotEmpty);
    return parts.join(' ');
  }

  /// Display name: full name if available, otherwise username
  String get displayName => fullName.isNotEmpty ? fullName : username;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      email: json['email'] as String,
      isPremium: json['is_premium'] == true || json['is_premium'] == 1,
      subscriptionPlan: json['subscription_plan'] as String? ?? 'none',
      premiumUntil: json['premium_until'] != null
          ? DateTime.parse(json['premium_until'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      teamId: json['team_id'] as int?,
      teamName: json['team_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'is_premium': isPremium,
      'subscription_plan': subscriptionPlan,
      'premium_until': premiumUntil?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'team_id': teamId,
      'team_name': teamName,
    };
  }

  User copyWith({
    int? id,
    String? username,
    String? firstName,
    String? lastName,
    String? email,
    bool? isPremium,
    String? subscriptionPlan,
    DateTime? premiumUntil,
    DateTime? createdAt,
    int? teamId,
    String? teamName,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      isPremium: isPremium ?? this.isPremium,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      premiumUntil: premiumUntil ?? this.premiumUntil,
      createdAt: createdAt ?? this.createdAt,
      teamId: teamId ?? this.teamId,
      teamName: teamName ?? this.teamName,
    );
  }

  bool get hasTeam => teamId != null && teamId! > 0;
}

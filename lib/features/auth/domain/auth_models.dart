class MobileUserProfile {
  const new({required this.id, required this.email, required this.phone, required this.fullName});

  factory fromJson(Map<String, dynamic> json) {
    return MobileUserProfile(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
    );
  }

  final String id;
  final String email;
  final String phone;
  final String fullName;

  Map<String, dynamic> toJson() => {'id': id, 'email': email, 'phone': phone, 'fullName': fullName};
}

class MobileMembership {
  const new({
    required this.membershipId,
    required this.groupId,
    required this.groupName,
    required this.currency,
    required this.role,
    required this.inviteCode,
    this.isAssistant = false,
    this.enableLoans = true,
  });

  factory fromJson(Map<String, dynamic> json) {
    return MobileMembership(
      membershipId: json['membershipId'] as String? ?? '',
      groupId: json['groupId'] as String? ?? '',
      groupName: json['groupName'] as String? ?? '',
      currency: json['currency'] as String? ?? 'KES',
      role: json['role'] as String? ?? 'MEMBER',
      inviteCode: json['inviteCode'] as String? ?? '',
      isAssistant: json['isAssistant'] as bool? ?? false,
      enableLoans: json['enableLoans'] as bool? ?? true,
    );
  }

  final String membershipId;
  final String groupId;
  final String groupName;
  final String currency;
  final String role;
  final String inviteCode;
  final bool isAssistant;
  final bool enableLoans;

  String get displayRole => isAssistant ? 'Assistant $role' : role;

  // Strict segregated role helpers
  bool get isChair => role == 'CHAIR';
  bool get isTreasurer => role == 'TREASURER';
  bool get isSecretary => role == 'SECRETARY';
  bool get canInviteMembers => role == 'CHAIR' || role == 'SECRETARY';

  Map<String, dynamic> toJson() => {
    'membershipId': membershipId,
    'groupId': groupId,
    'groupName': groupName,
    'currency': currency,
    'role': role,
    'inviteCode': inviteCode,
    'isAssistant': isAssistant,
    'enableLoans': enableLoans,
  };
}

class AuthSessionState {
  const new({
    this.user,
    this.memberships = const [],
    this.activeGroupId,
    this.isBusy = false,
    this.errorMessage,
  });

  static const unauthenticated = AuthSessionState();

  final MobileUserProfile? user;
  final List<MobileMembership> memberships;
  final String? activeGroupId;
  final bool isBusy;
  final String? errorMessage;

  bool get isAuthenticated => user != null;

  MobileMembership? get activeMembership {
    if (memberships.isEmpty) return null;
    for (final m in memberships) {
      if (m.groupId == activeGroupId) return m;
    }
    return memberships.first;
  }

  AuthSessionState copyWith({
    MobileUserProfile? user,
    List<MobileMembership>? memberships,
    String? activeGroupId,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthSessionState(
      user: user ?? this.user,
      memberships: memberships ?? this.memberships,
      activeGroupId: activeGroupId ?? this.activeGroupId,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

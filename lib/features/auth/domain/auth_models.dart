class MobileUserProfile {
  const new({
    required this.id,
    required this.email,
    required this.phone,
    required this.fullName,
    this.preferredChannel = 'WHATSAPP',
  });

  factory fromJson(Map<String, dynamic> json) {
    return MobileUserProfile(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      preferredChannel: json['preferredChannel'] as String? ?? 'WHATSAPP',
    );
  }

  final String id;
  final String email;
  final String phone;
  final String fullName;
  final String preferredChannel;

  MobileUserProfile copyWith({String? preferredChannel}) {
    return MobileUserProfile(
      id: id,
      email: email,
      phone: phone,
      fullName: fullName,
      preferredChannel: preferredChannel ?? this.preferredChannel,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'phone': phone,
    'fullName': fullName,
    'preferredChannel': preferredChannel,
  };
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
    this.extraRoles = const [],
    this.customRoleId,
    this.customRoleName,
    this.customPermissions = const [],
    this.collectionChannelType = 'SEND_MONEY',
    this.collectionChannelNumber,
    this.collectionAccountRef,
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
      extraRoles: (json['extraRoles'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      customRoleId: json['customRoleId'] as String?,
      customRoleName: json['customRoleName'] as String?,
      customPermissions: (json['customPermissions'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      collectionChannelType: json['collectionChannelType'] as String? ?? 'SEND_MONEY',
      collectionChannelNumber: json['collectionChannelNumber'] as String?,
      collectionAccountRef: json['collectionAccountRef'] as String?,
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
  final List<String> extraRoles;
  final String? customRoleId;
  final String? customRoleName;
  final List<String> customPermissions;
  final String collectionChannelType;
  final String? collectionChannelNumber;
  final String? collectionAccountRef;

  String get displayRole {
    final parts = <String>[];
    if (customRoleName != null && customRoleName!.trim().isNotEmpty) {
      parts.add(customRoleName!.trim());
    } else {
      parts.add(isAssistant ? 'Assistant $role' : role);
    }
    for (final extra in extraRoles) {
      if (extra != role && !parts.contains(extra)) {
        parts.add(extra);
      }
    }
    return parts.join(' + ');
  }

  String get collectionChannelLabel {
    return switch (collectionChannelType) {
      'POCHI' => 'Pochi la Biashara',
      'TILL' => 'Buy Goods Till',
      'PAYBILL' => 'M-Pesa Paybill',
      _ => 'M-Pesa Send Money',
    };
  }

  // Multi-role & custom-role-aware segregated role helpers
  bool get isChair =>
      role == 'CHAIR' ||
      extraRoles.contains('CHAIR') ||
      customPermissions.contains('MANAGE_CHAMA') ||
      customPermissions.contains('MANAGE_MEMBERS');

  bool get isTreasurer =>
      role == 'TREASURER' ||
      extraRoles.contains('TREASURER') ||
      customPermissions.contains('MANAGE_FINANCES');

  bool get isSecretary =>
      role == 'SECRETARY' ||
      extraRoles.contains('SECRETARY') ||
      customPermissions.contains('RECORD_MEETINGS');

  bool get canInviteMembers => isChair || isSecretary;

  Map<String, dynamic> toJson() => {
    'membershipId': membershipId,
    'groupId': groupId,
    'groupName': groupName,
    'currency': currency,
    'role': role,
    'inviteCode': inviteCode,
    'isAssistant': isAssistant,
    'enableLoans': enableLoans,
    'extraRoles': extraRoles,
    'customRoleId': customRoleId,
    'customRoleName': customRoleName,
    'customPermissions': customPermissions,
    'collectionChannelType': collectionChannelType,
    'collectionChannelNumber': collectionChannelNumber,
    'collectionAccountRef': collectionAccountRef,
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

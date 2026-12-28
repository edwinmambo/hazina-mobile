class SyncOpItem {
  const new({
    required this.id,
    required this.idempotencyKey,
    required this.groupId,
    required this.entityType,
    required this.httpMethod,
    required this.status,
    this.lastError,
  });

  final int id;
  final String idempotencyKey;
  final String groupId;
  final String entityType;
  final String httpMethod;
  final String status;
  final String? lastError;
}

class MemberSummaryItem {
  const new({
    required this.groupId,
    required this.membershipId,
    required this.currency,
    required this.savingsBalance,
    required this.welfareBalance,
    required this.totalEquity,
    required this.activeLoanPrincipal,
    required this.unpaidFines,
    required this.monthlyContributionTarget,
    required this.currentMonthPaid,
    required this.contributionStreakMonths,
    required this.nextDueDate,
    required this.sparklineJson,
  });

  final String groupId;
  final String membershipId;
  final String currency;
  final String savingsBalance;
  final String welfareBalance;
  final String totalEquity;
  final String activeLoanPrincipal;
  final String unpaidFines;
  final String monthlyContributionTarget;
  final bool currentMonthPaid;
  final int contributionStreakMonths;
  final String nextDueDate;
  final String sparklineJson;
}

class MemberItem {
  const new({
    required this.id,
    required this.groupId,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.savings,
    required this.loanPrincipal,
  });

  final String id;
  final String groupId;
  final String fullName;
  final String phone;
  final String role;
  final String savings;
  final String loanPrincipal;
}

class ContributionItem {
  const new({
    required this.id,
    required this.groupId,
    required this.memberName,
    required this.category,
    required this.amount,
    required this.periodMonth,
    required this.paymentMethod,
    required this.paidAt,
    required this.syncStatus,
    required this.idempotencyKey,
    this.externalRef,
  });

  final String id;
  final String groupId;
  final String memberName;
  final String category;
  final String amount;
  final String periodMonth;
  final String paymentMethod;
  final String? externalRef;
  final DateTime paidAt;
  final String syncStatus;
  final String idempotencyKey;
}

class MeetingItem {
  const new({
    required this.id,
    required this.groupId,
    required this.title,
    required this.scheduledAt,
    required this.attendancesJson,
    required this.syncStatus,
    required this.idempotencyKey,
    this.location,
    this.minutes,
  });

  final String id;
  final String groupId;
  final String title;
  final DateTime scheduledAt;
  final String? location;
  final String? minutes;
  final String attendancesJson;
  final String syncStatus;
  final String idempotencyKey;
}

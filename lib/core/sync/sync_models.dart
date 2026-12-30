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

class GroupOverviewItem {
  const new({
    required this.id,
    required this.name,
    required this.currency,
    required this.poolBalance,
    required this.totalSavings,
    required this.activeLoansPrincipal,
    required this.operatingExpenses,
    required this.memberCount,
  });

  final String id;
  final String name;
  final String currency;
  final String poolBalance;
  final String totalSavings;
  final String activeLoansPrincipal;
  final String operatingExpenses;
  final int memberCount;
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

class RulePotItem {
  const new({
    required this.id,
    required this.groupId,
    required this.name,
    required this.amount,
    required this.frequency,
    required this.isMandatory,
    required this.isMerryGoRound,
    required this.isOptInLocked,
    required this.isParticipating,
    required this.myPeriodContributed,
    required this.myTotalContributed,
    required this.myStatus,
    required this.participantCount,
    required this.expectedPerRound,
    required this.currentPeriodCollected,
    required this.memberContributionsJson,
    required this.slotsJson,
    this.description,
    this.totalHands = 0,
    this.dueDayOfMonth,
    this.gracePeriodDays = 0,
    this.lateFineAmount = '0.00',
    this.whatsappSummary = '',
  });

  final String id;
  final String groupId;
  final String name;
  final String? description;
  final String amount;
  final String frequency;
  final bool isMandatory;
  final bool isMerryGoRound;
  final bool isOptInLocked;
  final bool isParticipating;
  final String myPeriodContributed;
  final String myTotalContributed;
  final String myStatus;
  final int participantCount;
  final String expectedPerRound;
  final String currentPeriodCollected;
  final String memberContributionsJson;
  final String slotsJson;
  final int totalHands;
  final int? dueDayOfMonth;
  final int gracePeriodDays;
  final String lateFineAmount;
  final String whatsappSummary;

  int get effectiveHands => totalHands > 0 ? totalHands : participantCount;

  bool get hasFineOrDueRule => dueDayOfMonth != null || (double.tryParse(lateFineAmount) ?? 0) > 0;

  String get displayFrequency {
    return switch (frequency.toUpperCase()) {
      'DAILY' => 'Daily',
      'WEEKLY' => 'Weekly',
      'BIWEEKLY' => 'Bi-Weekly',
      'THRICE_MONTHLY' => 'Thrice a Month',
      'MONTHLY' => 'Monthly',
      'QUARTERLY' => 'Quarterly',
      'SEMI_ANNUAL' => 'Half-Yearly',
      'YEARLY' => 'Yearly',
      'AD_HOC' => 'Ad-Hoc',
      'ONE_OFF' => 'One-Off',
      _ => frequency,
    };
  }
}

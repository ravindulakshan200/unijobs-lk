class DashboardStats {
  final int savedCount;
  final int appliedCount;
  final int interviewCount;
  final int offerCount;
  final int rejectedCount;
  final int upcomingDeadlineCount;
  final int overdueCount;
  final int totalCount;

  DashboardStats({
    required this.savedCount,
    required this.appliedCount,
    required this.interviewCount,
    required this.offerCount,
    required this.rejectedCount,
    required this.upcomingDeadlineCount,
    required this.overdueCount,
    required this.totalCount,
  });

  factory DashboardStats.empty() {
    return DashboardStats(
      savedCount: 0,
      appliedCount: 0,
      interviewCount: 0,
      offerCount: 0,
      rejectedCount: 0,
      upcomingDeadlineCount: 0,
      overdueCount: 0,
      totalCount: 0,
    );
  }

  DashboardStats copyWith({
    int? savedCount,
    int? appliedCount,
    int? interviewCount,
    int? offerCount,
    int? rejectedCount,
    int? upcomingDeadlineCount,
    int? overdueCount,
    int? totalCount,
  }) {
    return DashboardStats(
      savedCount: savedCount ?? this.savedCount,
      appliedCount: appliedCount ?? this.appliedCount,
      interviewCount: interviewCount ?? this.interviewCount,
      offerCount: offerCount ?? this.offerCount,
      rejectedCount: rejectedCount ?? this.rejectedCount,
      upcomingDeadlineCount:
          upcomingDeadlineCount ?? this.upcomingDeadlineCount,
      overdueCount: overdueCount ?? this.overdueCount,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

enum JobSortOption {
  recentlyAdded,
  oldestAdded,
  deadlineClosest,
  deadlineFarthest,
  companyAZ,
  companyZA,
  jobTitleAZ,
  highestSkillMatch,
  lowestSkillMatch,
}

class JobFilter {
  final Set<String> statuses;
  final Set<String> categories;
  final Set<String> locations;
  final Set<String> skills;
  final bool upcomingDeadlinesOnly;
  final bool upcoming30DaysOnly;
  final bool overdueOnly;
  final bool noDeadlineOnly;
  final bool remindersEnabledOnly;
  final bool remindersDisabledOnly;
  final String? company;
  final JobSortOption sortOption;

  JobFilter({
    this.statuses = const {},
    this.categories = const {},
    this.locations = const {},
    this.skills = const {},
    this.upcomingDeadlinesOnly = false,
    this.upcoming30DaysOnly = false,
    this.overdueOnly = false,
    this.noDeadlineOnly = false,
    this.remindersEnabledOnly = false,
    this.remindersDisabledOnly = false,
    this.company,
    this.sortOption = JobSortOption.recentlyAdded,
  });

  int get activeFilterCount {
    int count = 0;
    if (statuses.isNotEmpty) count++;
    if (categories.isNotEmpty) count++;
    if (locations.isNotEmpty) count++;
    if (skills.isNotEmpty) count++;
    if (upcomingDeadlinesOnly) count++;
    if (upcoming30DaysOnly) count++;
    if (overdueOnly) count++;
    if (noDeadlineOnly) count++;
    if (remindersEnabledOnly) count++;
    if (remindersDisabledOnly) count++;
    if (company != null && company!.isNotEmpty) count++;
    return count;
  }

  bool get hasActiveFilters => activeFilterCount > 0;

  JobFilter copyWith({
    Set<String>? statuses,
    Set<String>? categories,
    Set<String>? locations,
    Set<String>? skills,
    bool? upcomingDeadlinesOnly,
    bool? upcoming30DaysOnly,
    bool? overdueOnly,
    bool? noDeadlineOnly,
    bool? remindersEnabledOnly,
    bool? remindersDisabledOnly,
    String? company,
    JobSortOption? sortOption,
  }) {
    return JobFilter(
      statuses: statuses ?? this.statuses,
      categories: categories ?? this.categories,
      locations: locations ?? this.locations,
      skills: skills ?? this.skills,
      upcomingDeadlinesOnly:
          upcomingDeadlinesOnly ?? this.upcomingDeadlinesOnly,
      upcoming30DaysOnly: upcoming30DaysOnly ?? this.upcoming30DaysOnly,
      overdueOnly: overdueOnly ?? this.overdueOnly,
      noDeadlineOnly: noDeadlineOnly ?? this.noDeadlineOnly,
      remindersEnabledOnly: remindersEnabledOnly ?? this.remindersEnabledOnly,
      remindersDisabledOnly:
          remindersDisabledOnly ?? this.remindersDisabledOnly,
      company: company ?? this.company,
      sortOption: sortOption ?? this.sortOption,
    );
  }

  factory JobFilter.empty() => JobFilter();
}

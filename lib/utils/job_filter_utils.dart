import '../models/job.dart';
import '../models/job_filter.dart';
import '../services/profile_session.dart';

class JobFilterUtils {
  static DateTime? parseDeadline(String deadline) {
    String d = deadline.trim();
    if (d.isEmpty) return null;

    DateTime? parsed = DateTime.tryParse(d);
    if (parsed != null) return parsed;

    // Try dd/MM/yyyy or dd-MM-yyyy
    final regExp = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$');
    final match = regExp.firstMatch(d);
    if (match != null) {
      int day = int.parse(match.group(1)!);
      int month = int.parse(match.group(2)!);
      int year = int.parse(match.group(3)!);
      return DateTime(year, month, day);
    }

    return null;
  }

  static double calculateSkillMatch(String jobSkills) {
    if (jobSkills.isEmpty || ProfileSession.instance.studentSkills.isEmpty) {
      return 0.0;
    }
    final studentSet = ProfileSession.instance.studentSkills
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toSet();
    final jobList = jobSkills
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();
    if (jobList.isEmpty) return 0.0;
    int matches = 0;
    for (var skill in jobList) {
      if (studentSet.contains(skill)) matches++;
    }
    return (matches / jobList.length) * 100;
  }

  static List<Job> filterAndSort(
    List<Job> jobs,
    JobFilter filter,
    String searchQuery,
  ) {
    final query = searchQuery.trim().toLowerCase();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final next7Days = today.add(const Duration(days: 7));
    final next30Days = today.add(const Duration(days: 30));

    List<Job> filtered = jobs.where((job) {
      // Search Query
      if (query.isNotEmpty) {
        final title = job.jobTitle.toLowerCase();
        final company = job.companyName.toLowerCase();
        final category = job.jobCategory.toLowerCase();
        final location = job.location.toLowerCase();
        final skills = job.requiredSkills.toLowerCase();
        final notes = job.notes.toLowerCase();

        bool matches =
            title.contains(query) ||
            company.contains(query) ||
            category.contains(query) ||
            location.contains(query) ||
            skills.contains(query) ||
            notes.contains(query);

        if (!matches) return false;
      }

      // Status
      if (filter.statuses.isNotEmpty) {
        if (!filter.statuses.contains(job.status)) return false;
      }

      // Category
      if (filter.categories.isNotEmpty) {
        if (!filter.categories.contains(job.jobCategory.trim())) return false;
      }

      // Location
      if (filter.locations.isNotEmpty) {
        if (!filter.locations.contains(job.location.trim())) return false;
      }

      // Skills
      if (filter.skills.isNotEmpty) {
        final jobSkillSet = job.requiredSkills
            .split(',')
            .map((e) => e.trim().toLowerCase())
            .where((e) => e.isNotEmpty)
            .toSet();
        bool hasSkill = false;
        for (var skill in filter.skills) {
          if (jobSkillSet.contains(skill.toLowerCase())) {
            hasSkill = true;
            break;
          }
        }
        if (!hasSkill) return false;
      }

      // Deadline
      DateTime? deadlineDt = parseDeadline(job.deadline);
      if (filter.upcomingDeadlinesOnly) {
        if (deadlineDt == null) return false;
        final deadlineDate = DateTime(
          deadlineDt.year,
          deadlineDt.month,
          deadlineDt.day,
        );
        if (deadlineDate.isBefore(today) || deadlineDate.isAfter(next7Days)) {
          return false;
        }
      }

      if (filter.upcoming30DaysOnly) {
        if (deadlineDt == null) return false;
        final deadlineDate = DateTime(
          deadlineDt.year,
          deadlineDt.month,
          deadlineDt.day,
        );
        if (deadlineDate.isBefore(today) || deadlineDate.isAfter(next30Days)) {
          return false;
        }
      }

      if (filter.overdueOnly) {
        if (deadlineDt == null) return false;
        final deadlineDate = DateTime(
          deadlineDt.year,
          deadlineDt.month,
          deadlineDt.day,
        );
        if (!deadlineDate.isBefore(today)) return false;
      }

      if (filter.noDeadlineOnly) {
        if (job.deadline.trim().isNotEmpty) return false;
      }

      // Reminders
      if (filter.remindersEnabledOnly && !job.reminderEnabled) return false;
      if (filter.remindersDisabledOnly && job.reminderEnabled) return false;

      // Company
      if (filter.company != null && filter.company!.isNotEmpty) {
        if (job.companyName.trim() != filter.company) return false;
      }

      return true;
    }).toList();

    // Sorting
    switch (filter.sortOption) {
      case JobSortOption.recentlyAdded:
        filtered.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
        break;
      case JobSortOption.oldestAdded:
        filtered.sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
        break;
      case JobSortOption.deadlineClosest:
        filtered.sort((a, b) {
          final dtA = parseDeadline(a.deadline);
          final dtB = parseDeadline(b.deadline);
          if (dtA == null && dtB == null) return 0;
          if (dtA == null) return 1;
          if (dtB == null) return -1;

          final deadlineA = DateTime(dtA.year, dtA.month, dtA.day);
          final deadlineB = DateTime(dtB.year, dtB.month, dtB.day);

          bool overdueA = deadlineA.isBefore(today);
          bool overdueB = deadlineB.isBefore(today);

          if (overdueA && !overdueB) return 1;
          if (!overdueA && overdueB) return -1;

          return deadlineA.compareTo(deadlineB);
        });
        break;
      case JobSortOption.deadlineFarthest:
        filtered.sort((a, b) {
          final dtA = parseDeadline(a.deadline);
          final dtB = parseDeadline(b.deadline);
          if (dtA == null && dtB == null) return 0;
          if (dtA == null) return 1;
          if (dtB == null) return -1;

          final deadlineA = DateTime(dtA.year, dtA.month, dtA.day);
          final deadlineB = DateTime(dtB.year, dtB.month, dtB.day);

          return deadlineB.compareTo(deadlineA);
        });
        break;
      case JobSortOption.companyAZ:
        filtered.sort(
          (a, b) => a.companyName.toLowerCase().compareTo(
            b.companyName.toLowerCase(),
          ),
        );
        break;
      case JobSortOption.companyZA:
        filtered.sort(
          (a, b) => b.companyName.toLowerCase().compareTo(
            a.companyName.toLowerCase(),
          ),
        );
        break;
      case JobSortOption.jobTitleAZ:
        filtered.sort(
          (a, b) =>
              a.jobTitle.toLowerCase().compareTo(b.jobTitle.toLowerCase()),
        );
        break;
      case JobSortOption.highestSkillMatch:
        filtered.sort(
          (a, b) => calculateSkillMatch(
            b.requiredSkills,
          ).compareTo(calculateSkillMatch(a.requiredSkills)),
        );
        break;
      case JobSortOption.lowestSkillMatch:
        filtered.sort(
          (a, b) => calculateSkillMatch(
            a.requiredSkills,
          ).compareTo(calculateSkillMatch(b.requiredSkills)),
        );
        break;
    }

    return filtered;
  }
}

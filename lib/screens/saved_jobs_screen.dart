import 'package:flutter/material.dart';
import '../models/job.dart';
import '../models/job_filter.dart';
import '../database/job_database.dart';
import '../utils/job_status.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_shadows.dart';
import '../utils/job_filter_utils.dart';
import 'quick_save_job_screen.dart';
import 'job_details_screen.dart';
import '../localization/app_localizations.dart';
import '../widgets/job_card.dart';
import '../widgets/gradient_fab.dart';
import '../widgets/status_filter_row.dart';
import '../widgets/gradient_primary_button.dart';
import '../main.dart';

class SavedJobsScreen extends StatefulWidget {
  final String selectedLanguage;
  final String? initialStatus;
  final bool filterUpcomingDeadlines;

  const SavedJobsScreen({
    super.key,
    required this.selectedLanguage,
    this.initialStatus,
    this.filterUpcomingDeadlines = false,
  });

  @override
  State<SavedJobsScreen> createState() => _SavedJobsScreenState();
}

class _SavedJobsScreenState extends State<SavedJobsScreen> {
  List<Job> _jobs = [];
  List<Job> _filteredJobs = [];
  final TextEditingController _searchController = TextEditingController();
  late JobFilter _filter;

  @override
  void initState() {
    super.initState();
    _filter = JobFilter(
      statuses: widget.initialStatus != null && widget.initialStatus != 'All'
          ? {widget.initialStatus!}
          : {},
      upcomingDeadlinesOnly: widget.filterUpcomingDeadlines,
    );
    _loadJobs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadJobs() async {
    final jobs = await JobDatabase.instance.getJobs();
    if (!mounted) return;
    setState(() {
      _jobs = jobs;
      _applyFilters();
    });
  }

  void _applyFilters() {
    setState(() {
      _filteredJobs = JobFilterUtils.filterAndSort(
        _jobs,
        _filter,
        _searchController.text,
      );
    });
  }

  void _showDeleteDialog(Job job) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.getText('delete_title'),
          style: AppTextStyles.h3,
        ),
        content: Text(
          AppLocalizations.getText('delete_message'),
          style: AppTextStyles.bodyM,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.getText('cancel'),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.secondaryText,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);

              await NotificationService.instance.cancelJobReminders(job.id!);
              await JobDatabase.instance.deleteJob(job.id!);
              navigator.pop();
              await _loadJobs();

              messenger.showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.getText('delete_success')),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Text(
              AppLocalizations.getText('delete'),
              style: AppTextStyles.button.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x08121A2F),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Text(
                  AppLocalizations.getText('saved_jobs'),
                  style: AppTextStyles.h3,
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.sort_rounded,
                  color: AppColors.primaryPurple,
                ),
                onPressed: _openSortSheet,
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
      floatingActionButton: GradientFloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  QuickSaveJobScreen(selectedLanguage: widget.selectedLanguage),
            ),
          );
          if (result == true) _loadJobs();
        },
      ),
      body: RefreshIndicator(
        onRefresh: _loadJobs,
        color: AppColors.primaryPurple,
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildSearchAndFilter(),
            StatusFilterRow(
              selectedStatuses: _filter.statuses,
              onStatusSelected: (status, selected) {
                setState(() {
                  if (status == 'All') {
                    _filter = _filter.copyWith(statuses: {});
                  } else {
                    final newStatuses = Set<String>.from(_filter.statuses);
                    if (selected) {
                      newStatuses.add(status);
                    } else {
                      newStatuses.remove(status);
                    }
                    _filter = _filter.copyWith(statuses: newStatuses);
                  }
                });
                _applyFilters();
              },
            ),
            if (_filter.hasActiveFilters) _buildActiveFilterChips(),
            Expanded(
              child: _jobs.isEmpty
                  ? _buildEmptyState()
                  : _filteredJobs.isEmpty
                  ? _buildNoResultsState()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
                      itemCount: _filteredJobs.length,
                      itemBuilder: (context, index) {
                        final job = _filteredJobs[index];
                        return JobCard(
                          job: job,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => JobDetailsScreen(
                                  job: job,
                                  selectedLanguage: widget.selectedLanguage,
                                ),
                              ),
                            );
                            await _loadJobs();
                          },
                          onDelete: () => _showDeleteDialog(job),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppShadows.soft,
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.5),
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => _applyFilters(),
                style: AppTextStyles.bodyM.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: AppLocalizations.getText('search_hint'),
                  hintStyle: AppTextStyles.bodyM.copyWith(
                    color: AppColors.secondaryText.withValues(alpha: 0.6),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.primaryPurple,
                    size: 22,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _applyFilters();
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _openFilterSheet,
            child: Stack(
              children: [
                Container(
                  height: 54,
                  width: 54,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppShadows.soft,
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.5),
                    ),
                  ),
                  child: const Icon(
                    Icons.filter_list_rounded,
                    color: AppColors.primaryPurple,
                    size: 26,
                  ),
                ),
                if (_filter.activeFilterCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        '${_filter.activeFilterCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFilterChips() {
    final chips = <Widget>[];

    for (var cat in _filter.categories) {
      chips.add(
        _buildChip(cat, () {
          setState(() {
            final newCats = Set<String>.from(_filter.categories)..remove(cat);
            _filter = _filter.copyWith(categories: newCats);
          });
          _applyFilters();
        }),
      );
    }

    for (var loc in _filter.locations) {
      chips.add(
        _buildChip(loc, () {
          setState(() {
            final newLocs = Set<String>.from(_filter.locations)..remove(loc);
            _filter = _filter.copyWith(locations: newLocs);
          });
          _applyFilters();
        }),
      );
    }

    for (var skill in _filter.skills) {
      chips.add(
        _buildChip(skill, () {
          setState(() {
            final newSkills = Set<String>.from(_filter.skills)..remove(skill);
            _filter = _filter.copyWith(skills: newSkills);
          });
          _applyFilters();
        }),
      );
    }

    if (_filter.upcomingDeadlinesOnly) {
      chips.add(
        _buildChip(AppLocalizations.getText('upcoming_7_days'), () {
          setState(
            () => _filter = _filter.copyWith(upcomingDeadlinesOnly: false),
          );
          _applyFilters();
        }),
      );
    }
    if (_filter.upcoming30DaysOnly) {
      chips.add(
        _buildChip(AppLocalizations.getText('upcoming_30_days'), () {
          setState(() => _filter = _filter.copyWith(upcoming30DaysOnly: false));
          _applyFilters();
        }),
      );
    }
    if (_filter.overdueOnly) {
      chips.add(
        _buildChip(AppLocalizations.getText('overdue'), () {
          setState(() => _filter = _filter.copyWith(overdueOnly: false));
          _applyFilters();
        }),
      );
    }
    if (_filter.noDeadlineOnly) {
      chips.add(
        _buildChip(AppLocalizations.getText('no_deadline'), () {
          setState(() => _filter = _filter.copyWith(noDeadlineOnly: false));
          _applyFilters();
        }),
      );
    }

    if (_filter.remindersEnabledOnly) {
      chips.add(
        _buildChip(AppLocalizations.getText('reminders_enabled'), () {
          setState(
            () => _filter = _filter.copyWith(remindersEnabledOnly: false),
          );
          _applyFilters();
        }),
      );
    }
    if (_filter.remindersDisabledOnly) {
      chips.add(
        _buildChip(AppLocalizations.getText('reminders_disabled'), () {
          setState(
            () => _filter = _filter.copyWith(remindersDisabledOnly: false),
          );
          _applyFilters();
        }),
      );
    }

    if (_filter.company != null && _filter.company!.isNotEmpty) {
      chips.add(
        _buildChip(_filter.company!, () {
          setState(() => _filter = _filter.copyWith(company: null));
          _applyFilters();
        }),
      );
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      width: double.infinity,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ...chips,
          GestureDetector(
            onTap: () {
              setState(() => _filter = JobFilter.empty());
              _applyFilters();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                AppLocalizations.getText('clear_all'),
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.error,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.softLavender,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryPurple,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close_rounded,
              size: 14,
              color: AppColors.primaryPurple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildEmptyIcon(Icons.work_outline_rounded),
            const SizedBox(height: 32),
            Text(
              AppLocalizations.getText('empty_jobs'),
              textAlign: TextAlign.center,
              style: AppTextStyles.h2,
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.getText('empty_jobs_subtitle'),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyM.copyWith(
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 40),
            GradientPrimaryButton(
              text: AppLocalizations.getText('quick_save'),
              width: 200,
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuickSaveJobScreen(
                      selectedLanguage: widget.selectedLanguage,
                    ),
                  ),
                );
                if (result == true) _loadJobs();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildEmptyIcon(Icons.search_off_rounded),
            const SizedBox(height: 32),
            Text(
              AppLocalizations.getText('no_match'),
              textAlign: TextAlign.center,
              style: AppTextStyles.h2,
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.getText('no_results_subtitle'),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyM.copyWith(
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 40),
            OutlinedButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() => _filter = JobFilter.empty());
                _applyFilters();
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                side: const BorderSide(color: AppColors.primaryPurple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(
                Icons.refresh_rounded,
                size: 20,
                color: AppColors.primaryPurple,
              ),
              label: Text(
                AppLocalizations.getText('clear_filters'),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primaryPurple,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: AppShadows.soft,
      ),
      child: Icon(
        icon,
        size: 56,
        color: AppColors.primaryPurple.withValues(alpha: 0.5),
      ),
    );
  }

  void _openFilterSheet() {
    final categories =
        _jobs
            .map((j) => j.jobCategory.trim())
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final locations =
        _jobs
            .map((j) => j.location.trim())
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final companies =
        _jobs
            .map((j) => j.companyName.trim())
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final allSkills =
        _jobs
            .expand((j) => j.requiredSkills.split(',').map((s) => s.trim()))
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AdvancedFilterSheet(
        initialFilter: _filter,
        categories: categories,
        locations: locations,
        companies: companies,
        allSkills: allSkills,
        selectedLanguage: widget.selectedLanguage,
        onApply: (newFilter) {
          setState(() => _filter = newFilter);
          _applyFilters();
        },
      ),
    );
  }

  void _openSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _SortSheet(
        currentOption: _filter.sortOption,
        selectedLanguage: widget.selectedLanguage,
        onSelect: (option) {
          setState(() => _filter = _filter.copyWith(sortOption: option));
          _applyFilters();
        },
      ),
    );
  }
}

class _AdvancedFilterSheet extends StatefulWidget {
  final JobFilter initialFilter;
  final List<String> categories;
  final List<String> locations;
  final List<String> companies;
  final List<String> allSkills;
  final String selectedLanguage;
  final Function(JobFilter) onApply;

  const _AdvancedFilterSheet({
    required this.initialFilter,
    required this.categories,
    required this.locations,
    required this.companies,
    required this.allSkills,
    required this.selectedLanguage,
    required this.onApply,
  });

  @override
  State<_AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

class _AdvancedFilterSheetState extends State<_AdvancedFilterSheet> {
  late JobFilter _tempFilter;

  @override
  void initState() {
    super.initState();
    _tempFilter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.getText('advanced_filters'),
                  style: AppTextStyles.h2,
                ),
                GestureDetector(
                  onTap: () => setState(() => _tempFilter = JobFilter.empty()),
                  child: Text(
                    AppLocalizations.getText('clear_all'),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(AppLocalizations.getText('status')),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: JobStatus.all.map((s) {
                      final isSelected = _tempFilter.statuses.contains(s);
                      return _buildFilterChip(
                        AppLocalizations.getText(s.toLowerCase()),
                        isSelected,
                        (val) {
                          setState(() {
                            final set = Set<String>.from(_tempFilter.statuses);
                            if (val) {
                              set.add(s);
                            } else {
                              set.remove(s);
                            }
                            _tempFilter = _tempFilter.copyWith(statuses: set);
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle(AppLocalizations.getText('deadline')),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildFilterChip(
                        AppLocalizations.getText('upcoming_7_days'),
                        _tempFilter.upcomingDeadlinesOnly,
                        (v) {
                          setState(
                            () => _tempFilter = _tempFilter.copyWith(
                              upcomingDeadlinesOnly: v,
                              upcoming30DaysOnly: false,
                              overdueOnly: false,
                              noDeadlineOnly: false,
                            ),
                          );
                        },
                      ),
                      _buildFilterChip(
                        AppLocalizations.getText('upcoming_30_days'),
                        _tempFilter.upcoming30DaysOnly,
                        (v) {
                          setState(
                            () => _tempFilter = _tempFilter.copyWith(
                              upcomingDeadlinesOnly: false,
                              upcoming30DaysOnly: v,
                              overdueOnly: false,
                              noDeadlineOnly: false,
                            ),
                          );
                        },
                      ),
                      _buildFilterChip(
                        AppLocalizations.getText('overdue'),
                        _tempFilter.overdueOnly,
                        (v) {
                          setState(
                            () => _tempFilter = _tempFilter.copyWith(
                              upcomingDeadlinesOnly: false,
                              upcoming30DaysOnly: false,
                              overdueOnly: v,
                              noDeadlineOnly: false,
                            ),
                          );
                        },
                      ),
                      _buildFilterChip(
                        AppLocalizations.getText('no_deadline'),
                        _tempFilter.noDeadlineOnly,
                        (v) {
                          setState(
                            () => _tempFilter = _tempFilter.copyWith(
                              upcomingDeadlinesOnly: false,
                              upcoming30DaysOnly: false,
                              overdueOnly: false,
                              noDeadlineOnly: v,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (widget.categories.isNotEmpty) ...[
                    _buildSectionTitle(AppLocalizations.getText('category')),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.categories
                          .map(
                            (c) => _buildFilterChip(
                              c,
                              _tempFilter.categories.contains(c),
                              (v) {
                                setState(() {
                                  final set = Set<String>.from(
                                    _tempFilter.categories,
                                  );
                                  if (v) {
                                    set.add(c);
                                  } else {
                                    set.remove(c);
                                  }
                                  _tempFilter = _tempFilter.copyWith(
                                    categories: set,
                                  );
                                });
                              },
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: GradientPrimaryButton(
              text: AppLocalizations.getText('apply_filters'),
              onPressed: () {
                widget.onApply(_tempFilter);
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: AppTextStyles.bodyL.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    bool isSelected,
    Function(bool) onSelected,
  ) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      selectedColor: AppColors.primaryPurple.withValues(alpha: 0.15),
      checkmarkColor: AppColors.primaryPurple,
      labelStyle: AppTextStyles.caption.copyWith(
        color: isSelected ? AppColors.primaryPurple : AppColors.secondaryText,
        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
      ),
      backgroundColor: Colors.white,
      side: isSelected
          ? const BorderSide(color: AppColors.primaryPurple)
          : const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

class _SortSheet extends StatelessWidget {
  final JobSortOption currentOption;
  final String selectedLanguage;
  final Function(JobSortOption) onSelect;

  const _SortSheet({
    required this.currentOption,
    required this.selectedLanguage,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              AppLocalizations.getText('sort_by'),
              style: AppTextStyles.h2,
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                _buildSortItem(
                  JobSortOption.recentlyAdded,
                  AppLocalizations.getText('recently_added'),
                ),
                _buildSortItem(
                  JobSortOption.oldestAdded,
                  AppLocalizations.getText('oldest_added'),
                ),
                _buildSortItem(
                  JobSortOption.deadlineClosest,
                  AppLocalizations.getText('deadline_closest'),
                ),
                _buildSortItem(
                  JobSortOption.deadlineFarthest,
                  AppLocalizations.getText('deadline_farthest'),
                ),
                _buildSortItem(
                  JobSortOption.companyAZ,
                  AppLocalizations.getText('company_az'),
                ),
                _buildSortItem(
                  JobSortOption.companyZA,
                  AppLocalizations.getText('company_za'),
                ),
                _buildSortItem(
                  JobSortOption.jobTitleAZ,
                  AppLocalizations.getText('job_title_az'),
                ),
                _buildSortItem(
                  JobSortOption.highestSkillMatch,
                  AppLocalizations.getText('highest_skill_match'),
                ),
                _buildSortItem(
                  JobSortOption.lowestSkillMatch,
                  AppLocalizations.getText('lowest_skill_match'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortItem(JobSortOption option, String label) {
    final isSelected = currentOption == option;
    return ListTile(
      onTap: () {
        onSelect(option);
        Navigator.pop(UniJobsApp.navigatorKey.currentContext!);
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      title: Text(
        label,
        style: AppTextStyles.bodyM.copyWith(
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          color: isSelected ? AppColors.primaryPurple : AppColors.darkNavy,
        ),
      ),
      trailing: isSelected
          ? const Icon(
              Icons.check_circle_rounded,
              color: AppColors.primaryPurple,
            )
          : null,
    );
  }
}

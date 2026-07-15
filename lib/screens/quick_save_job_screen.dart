import 'package:flutter/material.dart';
import '../models/job.dart';
import '../database/job_database.dart';
import '../utils/url_utils.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_gradients.dart';
import '../theme/app_shadows.dart';
import '../localization/app_localizations.dart';
import '../widgets/premium_text_field.dart';
import '../widgets/premium_card.dart';
import '../widgets/skill_chip.dart';
import '../widgets/gradient_primary_button.dart';
import '../utils/job_filter_utils.dart';

class QuickSaveJobScreen extends StatefulWidget {
  final String selectedLanguage;
  final Job? existingJob;
  const QuickSaveJobScreen({
    super.key,
    required this.selectedLanguage,
    this.existingJob,
  });

  @override
  State<QuickSaveJobScreen> createState() => _QuickSaveJobScreenState();
}

class _QuickSaveJobScreenState extends State<QuickSaveJobScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  int _selectedMode = 0; // 0 for Link, 1 for Manual

  late TextEditingController _linkController;
  late TextEditingController _titleController;
  late TextEditingController _companyController;
  late TextEditingController _categoryController;
  late TextEditingController _locationController;
  late TextEditingController _modeController;
  late TextEditingController _skillsController;
  late TextEditingController _deadlineController;
  late TextEditingController _notesController;

  bool _remindersEnabled = false;
  late TimeOfDay _reminderTime;
  List<int> _selectedOffsets = [7, 3, 1, 0];

  final FocusNode _linkFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final job = widget.existingJob;
    _linkController = TextEditingController(text: job?.jobLink ?? '');
    _titleController = TextEditingController(text: job?.jobTitle ?? '');
    _companyController = TextEditingController(text: job?.companyName ?? '');
    _categoryController = TextEditingController(text: job?.jobCategory ?? '');
    _locationController = TextEditingController(text: job?.location ?? '');
    _modeController = TextEditingController(text: job?.workMode ?? '');
    _skillsController = TextEditingController(text: job?.requiredSkills ?? '');
    _deadlineController = TextEditingController(text: job?.deadline ?? '');
    _notesController = TextEditingController(text: job?.notes ?? '');

    _remindersEnabled = job?.reminderEnabled ?? false;
    _reminderTime = TimeOfDay(
      hour: job?.reminderHour ?? 9,
      minute: job?.reminderMinute ?? 0,
    );
    if (job != null) {
      _selectedOffsets = job.reminderDays
          .split(',')
          .map((e) => int.tryParse(e.trim()) ?? -1)
          .where((e) => e >= 0)
          .toList();
      _selectedMode = 1; // Default to manual in Edit mode
    }
  }

  @override
  void dispose() {
    _linkController.dispose();
    _titleController.dispose();
    _companyController.dispose();
    _categoryController.dispose();
    _locationController.dispose();
    _modeController.dispose();
    _skillsController.dispose();
    _deadlineController.dispose();
    _notesController.dispose();
    _linkFocusNode.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime initialDate = today;
    if (_deadlineController.text.isNotEmpty) {
      final parsed = JobFilterUtils.parseDeadline(_deadlineController.text);
      if (parsed != null) initialDate = parsed;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 1825)),
      locale: Locale(widget.selectedLanguage),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryPurple,
              onPrimary: Colors.white,
              onSurface: AppColors.darkNavy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _deadlineController.text = picked.toString().split(' ')[0];
      });
    }
  }

  List<String> get _parsedSkills => _skillsController.text
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  void _removeSkill(String skill) {
    final skills = _parsedSkills;
    skills.remove(skill);
    setState(() {
      _skillsController.text = skills.join(', ');
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingJob != null;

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
                  AppLocalizations.getText(
                    isEdit ? 'edit_profile' : 'quick_save',
                  ),
                  style: AppTextStyles.h3,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 48), // Balancing for back button
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              if (!isEdit) ...[
                _buildModeSelector(),
                const SizedBox(height: 24),
              ],
              if (_selectedMode == 0 && !isEdit) ...[
                _buildUrlSection(),
                const SizedBox(height: 24),
              ],
              _buildManualForm(),
              const SizedBox(height: 24),
              _buildReminderSection(),
              const SizedBox(height: 32),
              GradientPrimaryButton(
                text: AppLocalizations.getText(
                  _isSaving ? 'saving' : (isEdit ? 'update_job' : 'save_job'),
                ),
                onPressed: _isSaving ? () {} : _handleSave,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    return Container(
      height: 54,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              label: AppLocalizations.getText('paste_link'),
              isSelected: _selectedMode == 0,
              onTap: () {
                setState(() => _selectedMode = 0);
                _linkFocusNode.requestFocus();
              },
            ),
          ),
          Expanded(
            child: _ModeButton(
              label: AppLocalizations.getText('manual_entry'),
              isSelected: _selectedMode == 1,
              onTap: () {
                setState(() => _selectedMode = 1);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrlSection() {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.getText('paste_link_here'),
            style: AppTextStyles.bodyM.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          PremiumTextField(
            label: AppLocalizations.getText('job_link'),
            hintText: 'https://...',
            icon: Icons.link_rounded,
            controller: _linkController,
            focusNode: _linkFocusNode,
            validator: (v) {
              if (_selectedMode == 0 && (v == null || v.trim().isEmpty)) {
                return AppLocalizations.getText('req_url');
              }
              if (v != null && v.trim().isNotEmpty && !UrlUtils.isValid(v)) {
                return AppLocalizations.getText('invalid_url');
              }
              return null;
            },
            suffixIcon: _linkController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    onPressed: () => setState(() => _linkController.clear()),
                  )
                : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: AppColors.secondaryText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Links without https:// are also accepted',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManualForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(AppLocalizations.getText('basic_info')),
        const SizedBox(height: 12),
        PremiumCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              PremiumTextField(
                label: AppLocalizations.getText('job_title'),
                hintText: 'e.g. Software Engineer',
                icon: Icons.work_outline_rounded,
                controller: _titleController,
                validator: (v) => v == null || v.trim().isEmpty
                    ? AppLocalizations.getText('req_title')
                    : null,
              ),
              const SizedBox(height: 20),
              PremiumTextField(
                label: AppLocalizations.getText('company_name'),
                hintText: 'e.g. Google',
                icon: Icons.business_rounded,
                controller: _companyController,
                validator: (v) => v == null || v.trim().isEmpty
                    ? AppLocalizations.getText('req_company')
                    : null,
              ),
              const SizedBox(height: 20),
              PremiumTextField(
                label: AppLocalizations.getText('location'),
                hintText: 'e.g. Colombo, SL',
                icon: Icons.location_on_outlined,
                controller: _locationController,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(AppLocalizations.getText('job_details')),
        const SizedBox(height: 12),
        PremiumCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PremiumTextField(
                label: AppLocalizations.getText('job_type'),
                hintText: 'e.g. Full-time',
                icon: Icons.category_outlined,
                controller: _categoryController,
              ),
              const SizedBox(height: 20),
              _buildDeadlineField(),
              const SizedBox(height: 20),
              PremiumTextField(
                label: AppLocalizations.getText('skills'),
                hintText: 'e.g. Flutter, Dart',
                icon: Icons.psychology_outlined,
                controller: _skillsController,
                onChanged: (_) => setState(() {}),
              ),
              if (_parsedSkills.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _parsedSkills
                      .map(
                        (s) => SkillChip(
                          label: s,
                          onDeleted: () => _removeSkill(s),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(AppLocalizations.getText('additional_info')),
        const SizedBox(height: 12),
        PremiumCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              PremiumTextField(
                label: AppLocalizations.getText('notes'),
                hintText: 'Add some notes...',
                icon: Icons.notes_rounded,
                controller: _notesController,
                maxLines: 3,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDeadlineField() {
    String urgencyText = '';
    Color urgencyColor = AppColors.secondaryText;

    if (_deadlineController.text.isNotEmpty) {
      final dt = JobFilterUtils.parseDeadline(_deadlineController.text);
      if (dt != null) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final diff = dt.difference(today).inDays;
        if (diff < 0) {
          urgencyText = AppLocalizations.getText('overdue');
          urgencyColor = AppColors.error;
        } else if (diff == 0) {
          urgencyText = AppLocalizations.getText('deadline_today');
          urgencyColor = AppColors.warning;
        } else if (diff <= 7) {
          urgencyText = '$diff ${AppLocalizations.getText('days_left')}';
          urgencyColor = AppColors.warning;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(
          label: AppLocalizations.getText('deadline'),
          hintText: 'YYYY-MM-DD',
          icon: Icons.calendar_today_rounded,
          controller: _deadlineController,
          readOnly: true,
          onTap: _selectDate,
          suffixIcon: const Icon(
            Icons.arrow_drop_down_rounded,
            color: AppColors.secondaryText,
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return AppLocalizations.getText('req_deadline');
            }
            final parsed = JobFilterUtils.parseDeadline(v);
            if (parsed != null) {
              final today = DateTime.now();
              if (parsed.isBefore(
                DateTime(today.year, today.month, today.day),
              )) {
                return AppLocalizations.getText('past_deadline');
              }
            }
            return null;
          },
        ),
        if (urgencyText.isNotEmpty) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              urgencyText,
              style: AppTextStyles.caption.copyWith(
                color: urgencyColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: AppTextStyles.bodyM.copyWith(
          fontWeight: FontWeight.w800,
          color: AppColors.primaryPurple,
        ),
      ),
    );
  }

  Widget _buildReminderSection() {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryPurple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.notifications_active_outlined,
                  color: AppColors.primaryPurple,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                AppLocalizations.getText('reminder_settings'),
                style: AppTextStyles.bodyM.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Switch(
                value: _remindersEnabled,
                onChanged: (val) async {
                  if (val) {
                    bool granted = await NotificationService.instance
                        .areNotificationsEnabled();
                    if (!granted) {
                      granted = await NotificationService.instance
                          .requestNotificationPermission();
                    }
                    if (!granted) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.getText('permission_warning'),
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                  }
                  setState(() => _remindersEnabled = val);
                },
                activeThumbColor: AppColors.primaryPurple,
              ),
            ],
          ),
          if (_remindersEnabled) ...[
            const SizedBox(height: 24),
            _buildSectionHeaderSmall(AppLocalizations.getText('reminder_days')),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [7, 3, 1, 0].map((offset) {
                final isSelected = _selectedOffsets.contains(offset);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (!isSelected) {
                        _selectedOffsets.add(offset);
                      } else if (_selectedOffsets.length > 1) {
                        _selectedOffsets.remove(offset);
                      }
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryPurple
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      AppLocalizations.getText('offset_$offset'),
                      style: AppTextStyles.caption.copyWith(
                        color: isSelected
                            ? Colors.white
                            : AppColors.secondaryText,
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeaderSmall(
                      AppLocalizations.getText('reminder_time'),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _reminderTime.format(context),
                      style: AppTextStyles.bodyL.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _reminderTime,
                    );
                    if (picked != null) setState(() => _reminderTime = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softLavender,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 18,
                          color: AppColors.primaryPurple,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.getText('edit'),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primaryPurple,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeaderSmall(String title) {
    return Text(
      title,
      style: AppTextStyles.caption.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.secondaryText,
      ),
    );
  }

  Future<void> _handleSave() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);

      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      final isEdit = widget.existingJob != null;

      try {
        String? normalizedUrl;
        if (_linkController.text.isNotEmpty) {
          normalizedUrl = UrlUtils.normalize(_linkController.text);
        }

        if (normalizedUrl != null) {
          final exists = await JobDatabase.instance.jobUrlExists(
            normalizedUrl,
            excludeJobId: widget.existingJob?.id,
          );
          if (exists) {
            if (!mounted) return;
            setState(() => _isSaving = false);
            messenger.showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.getText('already_saved')),
                behavior: SnackBarBehavior.floating,
              ),
            );
            return;
          }
        }

        final job = Job(
          id: widget.existingJob?.id,
          jobLink: normalizedUrl ?? '',
          jobTitle: _titleController.text.trim(),
          companyName: _companyController.text.trim(),
          jobCategory: _categoryController.text.trim(),
          location: _locationController.text.trim(),
          workMode: _modeController.text.trim(),
          requiredSkills: _skillsController.text.trim(),
          deadline: _deadlineController.text.trim(),
          notes: _notesController.text.trim(),
          status: widget.existingJob?.status ?? 'Saved',
          reminderEnabled: _remindersEnabled,
          reminderDays: _selectedOffsets.join(','),
          reminderHour: _reminderTime.hour,
          reminderMinute: _reminderTime.minute,
        );

        int jobId;
        if (!isEdit) {
          jobId = await JobDatabase.instance.insertJob(job);
        } else {
          jobId = job.id!;
          await JobDatabase.instance.updateJob(job);
        }

        if (jobId > 0) {
          final completeJob = job.copyWith(id: jobId);
          if (_remindersEnabled) {
            await NotificationService.instance.scheduleJobReminders(
              completeJob,
              widget.selectedLanguage,
            );
          } else {
            await NotificationService.instance.cancelJobReminders(jobId);
          }
        }

        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.getText(
                isEdit ? 'snack_job_update_success' : 'snack_job_save_success',
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        navigator.pop(true);
      } catch (e) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.getText(isEdit ? 'update_error' : 'save_error'),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: isSelected ? AppGradients.primary : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: isSelected ? Colors.white : AppColors.secondaryText,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

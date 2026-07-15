class Job {
  final int? id;
  final String jobLink;
  final String jobTitle;
  final String companyName;
  final String jobCategory;
  final String location;
  final String workMode;
  final String requiredSkills;
  final String deadline;
  final String notes;
  final String status;

  // Reminder fields
  final bool reminderEnabled;
  final String reminderDays;
  final int reminderHour;
  final int reminderMinute;

  Job({
    this.id,
    required this.jobLink,
    required this.jobTitle,
    required this.companyName,
    required this.jobCategory,
    required this.location,
    required this.workMode,
    required this.requiredSkills,
    required this.deadline,
    required this.notes,
    required this.status,
    this.reminderEnabled = false,
    this.reminderDays = '7,3,1,0',
    this.reminderHour = 9,
    this.reminderMinute = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'jobLink': jobLink,
      'jobTitle': jobTitle,
      'companyName': companyName,
      'jobCategory': jobCategory,
      'location': location,
      'workMode': workMode,
      'requiredSkills': requiredSkills,
      'deadline': deadline,
      'notes': notes,
      'status': status,
      'reminderEnabled': reminderEnabled ? 1 : 0,
      'reminderDays': reminderDays,
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
    };
  }

  factory Job.fromMap(Map<String, dynamic> map) {
    return Job(
      id: map['id'],
      jobLink: map['jobLink'] ?? '',
      jobTitle: map['jobTitle'] ?? '',
      companyName: map['companyName'] ?? '',
      jobCategory: map['jobCategory'] ?? '',
      location: map['location'] ?? '',
      workMode: map['workMode'] ?? '',
      requiredSkills: map['requiredSkills'] ?? '',
      deadline: map['deadline'] ?? '',
      notes: map['notes'] ?? '',
      status: map['status'] ?? '',
      reminderEnabled: (map['reminderEnabled'] ?? 0) == 1,
      reminderDays: map['reminderDays'] ?? '7,3,1,0',
      reminderHour: map['reminderHour'] ?? 9,
      reminderMinute: map['reminderMinute'] ?? 0,
    );
  }

  Job copyWith({
    int? id,
    String? jobLink,
    String? jobTitle,
    String? companyName,
    String? jobCategory,
    String? location,
    String? workMode,
    String? requiredSkills,
    String? deadline,
    String? notes,
    String? status,
    bool? reminderEnabled,
    String? reminderDays,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return Job(
      id: id ?? this.id,
      jobLink: jobLink ?? this.jobLink,
      jobTitle: jobTitle ?? this.jobTitle,
      companyName: companyName ?? this.companyName,
      jobCategory: jobCategory ?? this.jobCategory,
      location: location ?? this.location,
      workMode: workMode ?? this.workMode,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      deadline: deadline ?? this.deadline,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderDays: reminderDays ?? this.reminderDays,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }
}

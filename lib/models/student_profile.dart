class StudentProfile {
  final int? id;
  final String fullName;
  final String institute;
  final String course;
  final String academicYear;
  final String skills;
  final String location;
  final String linkedin;
  final String github;
  final String portfolio;
  final String selectedLanguage;

  StudentProfile({
    this.id,
    required this.fullName,
    required this.institute,
    required this.course,
    required this.academicYear,
    required this.skills,
    required this.location,
    required this.linkedin,
    required this.github,
    required this.portfolio,
    required this.selectedLanguage,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'institute': institute,
      'course': course,
      'academicYear': academicYear,
      'skills': skills,
      'location': location,
      'linkedin': linkedin,
      'github': github,
      'portfolio': portfolio,
      'selectedLanguage': selectedLanguage,
    };
  }

  factory StudentProfile.fromMap(Map<String, dynamic> map) {
    return StudentProfile(
      id: map['id'],
      fullName: map['fullName'] ?? '',
      institute: map['institute'] ?? '',
      course: map['course'] ?? '',
      academicYear: map['academicYear'] ?? '',
      skills: map['skills'] ?? '',
      location: map['location'] ?? '',
      linkedin: map['linkedin'] ?? '',
      github: map['github'] ?? '',
      portfolio: map['portfolio'] ?? '',
      selectedLanguage: map['selectedLanguage'] ?? 'en',
    );
  }

  StudentProfile copyWith({
    int? id,
    String? fullName,
    String? institute,
    String? course,
    String? academicYear,
    String? skills,
    String? location,
    String? linkedin,
    String? github,
    String? portfolio,
    String? selectedLanguage,
  }) {
    return StudentProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      institute: institute ?? this.institute,
      course: course ?? this.course,
      academicYear: academicYear ?? this.academicYear,
      skills: skills ?? this.skills,
      location: location ?? this.location,
      linkedin: linkedin ?? this.linkedin,
      github: github ?? this.github,
      portfolio: portfolio ?? this.portfolio,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
    );
  }
}

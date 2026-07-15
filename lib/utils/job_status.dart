class JobStatus {
  static const String saved = 'Saved';
  static const String applied = 'Applied';
  static const String interview = 'Interview';
  static const String offer = 'Offer';
  static const String rejected = 'Rejected';

  static const List<String> all = [saved, applied, interview, offer, rejected];

  static String normalize(String? status) {
    if (status == null || status.trim().isEmpty) return saved;
    final trimmed = status.trim().toLowerCase();

    for (final s in all) {
      if (s.toLowerCase() == trimmed) return s;
    }

    return saved;
  }
}

import 'package:flutter/material.dart';
import '../models/student_profile.dart';

class ProfileSession extends ChangeNotifier {
  static final ProfileSession instance = ProfileSession._init();

  StudentProfile? _profile;

  ProfileSession._init();

  void updateProfile(StudentProfile profile) {
    _profile = profile;
    notifyListeners();
  }

  StudentProfile? get profile => _profile;

  String get studentSkills => _profile?.skills ?? '';

  String get selectedLanguage => _profile?.selectedLanguage ?? 'en';

  bool get hasProfile => _profile != null;
}

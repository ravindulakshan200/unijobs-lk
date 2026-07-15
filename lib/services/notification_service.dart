import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import '../models/job.dart';
import '../database/job_database.dart';
import '../main.dart';
import '../services/profile_session.dart';
import '../screens/job_details_screen.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  NotificationService._internal();

  Future<void> initialize() async {
    if (kIsWeb) return;

    tz.initializeTimeZones();
    try {
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      final String currentTimeZone = timezoneInfo.identifier.trim();
      if (currentTimeZone.isEmpty) {
        throw Exception('Empty timezone identifier');
      }
      tz.setLocalLocation(tz.getLocation(currentTimeZone));
    } catch (e) {
      // Fallback for Sri Lanka
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Colombo'));
      } catch (_) {}
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null && response.payload!.startsWith('job:')) {
          final id = int.tryParse(response.payload!.split(':')[1]);
          if (id != null) {
            _handleNotificationTap(id);
          }
        }
      },
    );
  }

  Future<void> _handleNotificationTap(int jobId) async {
    final job = await JobDatabase.instance.getJobById(jobId);
    final context = UniJobsApp.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    if (job != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => JobDetailsScreen(
            job: job,
            selectedLanguage: ProfileSession.instance.selectedLanguage,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Job no longer exists.')));
    }
  }

  Future<bool> requestNotificationPermission() async {
    if (kIsWeb || !Platform.isAndroid) return false;

    final androidImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation == null) return false;

    final bool? granted = await androidImplementation
        .requestNotificationsPermission();
    return granted ?? false;
  }

  Future<bool> areNotificationsEnabled() async {
    if (kIsWeb) return false;
    if (!Platform.isAndroid) return false;

    final androidImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation == null) return false;

    return (await androidImplementation.areNotificationsEnabled()) ?? false;
  }

  Future<void> showTestNotification(String language) async {
    if (kIsWeb) return;

    final translations = {
      'en': {'title': 'Test Notification', 'body': 'Reminders are working!'},
      'si': {'title': 'පරීක්ෂණ දැනුම්දීම', 'body': 'මතක් කිරීම් ක්‍රියා කරයි!'},
      'ta': {
        'title': 'சோதனை அறிவிப்பு',
        'body': 'நினைவூட்டல்கள் வேலை செய்கின்றன!',
      },
    };

    final t = translations[language] ?? translations['en']!;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'unijobs_test_channel',
          'Test Notifications',
          channelDescription: 'Testing notification setup',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.show(0, t['title'], t['body'], details);
  }

  Future<void> scheduleJobReminders(Job job, String language) async {
    if (kIsWeb || job.id == null || !job.reminderEnabled) return;

    // First cancel existing to avoid duplicates
    await cancelJobReminders(job.id!);

    final deadline = _parseDeadline(job.deadline);
    if (deadline == null) return;

    final offsets = job.reminderDays
        .split(',')
        .map((e) => int.tryParse(e.trim()) ?? -1)
        .where((e) => e >= 0)
        .toList();

    for (var offset in offsets) {
      final scheduledDate = deadline.subtract(Duration(days: offset));
      final scheduledDateTime = DateTime(
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
        job.reminderHour,
        job.reminderMinute,
      );

      final tzDateTime = tz.TZDateTime.from(scheduledDateTime, tz.local);

      if (tzDateTime.isBefore(tz.TZDateTime.now(tz.local))) continue;

      final notificationId = (job.id! * 10) + offset;

      final content = _getLocalizedContent(
        language,
        offset,
        job.jobTitle,
        job.companyName,
        job.deadline,
      );

      await _notificationsPlugin.zonedSchedule(
        notificationId,
        content['title'],
        content['body'],
        tzDateTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'unijobs_deadline_reminders',
            'Job Deadline Reminders',
            channelDescription:
                'Notifications about upcoming job application deadlines',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'job:${job.id}',
      );
    }
  }

  Future<void> cancelJobReminders(int jobId) async {
    if (kIsWeb) return;
    // We used (jobId * 10) + offset. Offsets are 7, 3, 1, 0.
    for (var offset in [7, 3, 1, 0]) {
      await _notificationsPlugin.cancel((jobId * 10) + offset);
    }
  }

  Future<void> rescheduleAllEnabledReminders(
    List<Job> jobs,
    String language,
  ) async {
    if (kIsWeb) return;
    for (var job in jobs) {
      if (job.reminderEnabled) {
        await scheduleJobReminders(job, language);
      }
    }
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (kIsWeb) return [];
    return await _notificationsPlugin.pendingNotificationRequests();
  }

  DateTime? _parseDeadline(String deadline) {
    String d = deadline.trim();
    if (d.isEmpty) return null;
    DateTime? parsed = DateTime.tryParse(d);
    if (parsed != null) return parsed;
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

  Map<String, String> _getLocalizedContent(
    String lang,
    int offset,
    String title,
    String company,
    String deadline,
  ) {
    final t = title.isEmpty ? 'Untitled Job' : title;
    final c = company.isEmpty ? 'Unknown Company' : company;

    final translations = {
      'en': {
        '0': {
          'title': 'Job deadline today',
          'body': 'Complete your application for $t at $c',
        },
        '1': {
          'title': 'Job deadline tomorrow',
          'body': '$t at $c closes on $deadline',
        },
        'default': {
          'title': 'Job deadline in $offset days',
          'body': '$t at $c closes on $deadline',
        },
      },
      'si': {
        '0': {
          'title': 'අයදුම්පත් අවසාන දිනය අදයි',
          'body': '$c හි $t සඳහා ඔබගේ අයදුම්පත සම්පූර්ණ කරන්න',
        },
        '1': {
          'title': 'අයදුම්පත් අවසාන දිනය හෙටයි',
          'body': '$c හි $t අයදුම්පත් භාරගැනීම $deadline දින අවසන් වේ',
        },
        'default': {
          'title': 'අයදුම්පත් අවසාන දිනට තව දින $offset යි',
          'body': '$c හි $t අයදුම්පත් භාරගැනීම $deadline දින අවසන් වේ',
        },
      },
      'ta': {
        '0': {
          'title': 'இன்று விண்ணப்ப காலக்கெடு',
          'body': '$c இல் $t க்கான உங்கள் விண்ணப்பத்தை பூர்த்தி செய்யவும்',
        },
        '1': {
          'title': 'நாளை விண்ணப்ப காலக்கெடு',
          'body': '$c இல் $t $deadline அன்று முடிவடைகிறது',
        },
        'default': {
          'title': 'விண்ணப்ப காலக்கெடு இன்னும் $offset நாட்களில்',
          'body': '$c இல் $t $deadline அன்று முடிவடைகிறது',
        },
      },
    };

    final l = translations[lang] ?? translations['en']!;
    return l[offset.toString()] ?? l['default']!;
  }
}

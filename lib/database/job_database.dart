import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/job.dart';
import '../models/student_profile.dart';
import '../models/dashboard_stats.dart';

class JobDatabase {
  static final JobDatabase instance = JobDatabase._init();

  static Database? _database;

  JobDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('unijobs_lk.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
CREATE TABLE jobs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  jobLink TEXT,
  jobTitle TEXT,
  companyName TEXT,
  jobCategory TEXT,
  location TEXT,
  workMode TEXT,
  requiredSkills TEXT,
  deadline TEXT,
  notes TEXT,
  status TEXT,
  reminderEnabled INTEGER NOT NULL DEFAULT 0,
  reminderDays TEXT NOT NULL DEFAULT '7,3,1,0',
  reminderHour INTEGER NOT NULL DEFAULT 9,
  reminderMinute INTEGER NOT NULL DEFAULT 0
)
''');

    await _createProfileTable(db);
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createProfileTable(db);
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE jobs ADD COLUMN reminderEnabled INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        "ALTER TABLE jobs ADD COLUMN reminderDays TEXT NOT NULL DEFAULT '7,3,1,0'",
      );
      await db.execute(
        'ALTER TABLE jobs ADD COLUMN reminderHour INTEGER NOT NULL DEFAULT 9',
      );
      await db.execute(
        'ALTER TABLE jobs ADD COLUMN reminderMinute INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  Future _createProfileTable(Database db) async {
    await db.execute('''
CREATE TABLE student_profile (
  id INTEGER PRIMARY KEY,
  fullName TEXT NOT NULL,
  institute TEXT NOT NULL,
  course TEXT NOT NULL,
  academicYear TEXT NOT NULL,
  skills TEXT NOT NULL,
  location TEXT NOT NULL,
  linkedin TEXT NOT NULL,
  github TEXT NOT NULL,
  portfolio TEXT NOT NULL,
  selectedLanguage TEXT NOT NULL
)
''');
  }

  Future<int> insertJob(Job job) async {
    final db = await instance.database;
    return await db.insert('jobs', job.toMap());
  }

  Future<List<Job>> getJobs() async {
    final db = await instance.database;

    final result = await db.query('jobs');

    return result.map((json) => Job.fromMap(json)).toList();
  }

  Future<int> updateJob(Job job) async {
    final db = await instance.database;

    return db.update('jobs', job.toMap(), where: 'id = ?', whereArgs: [job.id]);
  }

  Future<int> deleteJob(int id) async {
    final db = await instance.database;

    return await db.delete('jobs', where: 'id = ?', whereArgs: [id]);
  }

  // --- Profile Methods ---

  Future<void> saveProfile(StudentProfile profile) async {
    final db = await instance.database;
    final profileMap = profile.toMap();
    // Force ID to 1 for single user profile
    profileMap['id'] = 1;

    await db.insert(
      'student_profile',
      profileMap,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<StudentProfile?> getProfile() async {
    final db = await instance.database;

    final result = await db.query(
      'student_profile',
      where: 'id = ?',
      whereArgs: [1],
    );

    if (result.isNotEmpty) {
      return StudentProfile.fromMap(result.first);
    }
    return null;
  }

  Future<bool> hasProfile() async {
    final db = await instance.database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM student_profile');
    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }

  Future<bool> jobUrlExists(String url, {int? excludeJobId}) async {
    final db = await instance.database;
    final result = await db.query(
      'jobs',
      where: excludeJobId != null ? 'jobLink = ? AND id != ?' : 'jobLink = ?',
      whereArgs: excludeJobId != null ? [url, excludeJobId] : [url],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<Job?> getJobById(int id) async {
    final db = await instance.database;
    final result = await db.query('jobs', where: 'id = ?', whereArgs: [id]);

    if (result.isNotEmpty) {
      return Job.fromMap(result.first);
    }
    return null;
  }

  Future<Job?> findJobByUrl(String url) async {
    final db = await instance.database;
    final result = await db.query(
      'jobs',
      where: 'jobLink = ?',
      whereArgs: [url],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return Job.fromMap(result.first);
    }
    return null;
  }

  // --- Statistics Methods ---

  Future<DashboardStats> getDashboardStats() async {
    final jobs = await getJobs();

    int saved = 0;
    int applied = 0;
    int interview = 0;
    int offer = 0;
    int rejected = 0;
    int upcoming = 0;
    int overdue = 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextWeek = today.add(const Duration(days: 7));

    for (var job in jobs) {
      final status = job.status.trim().toLowerCase();

      if (status == 'applied') {
        applied++;
      } else if (status == 'interview') {
        interview++;
      } else if (status == 'offer') {
        offer++;
      } else if (status == 'rejected') {
        rejected++;
      } else {
        // Default to saved for empty or unexpected statuses
        saved++;
      }

      if (job.deadline.isNotEmpty) {
        final dt = _parseDeadline(job.deadline);
        if (dt != null) {
          final deadlineDate = DateTime(dt.year, dt.month, dt.day);
          if (deadlineDate.isBefore(today)) {
            overdue++;
          } else if (deadlineDate.isBefore(
            nextWeek.add(const Duration(days: 1)),
          )) {
            // inclusive of today through next 7 days
            upcoming++;
          }
        }
      }
    }

    return DashboardStats(
      savedCount: saved,
      appliedCount: applied,
      interviewCount: interview,
      offerCount: offer,
      rejectedCount: rejected,
      upcomingDeadlineCount: upcoming,
      overdueCount: overdue,
      totalCount: jobs.length,
    );
  }

  Future<List<Job>> getUpcomingDeadlines({int limit = 3}) async {
    final jobs = await getJobs();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    List<Job> upcoming = jobs.where((job) {
      if (job.deadline.isEmpty) return false;
      final dt = _parseDeadline(job.deadline);
      if (dt == null) return false;
      final deadlineDate = DateTime(dt.year, dt.month, dt.day);
      return !deadlineDate.isBefore(today);
    }).toList();

    upcoming.sort((a, b) {
      final dtA = _parseDeadline(a.deadline)!;
      final dtB = _parseDeadline(b.deadline)!;
      return dtA.compareTo(dtB);
    });

    return upcoming.take(limit).toList();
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

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}

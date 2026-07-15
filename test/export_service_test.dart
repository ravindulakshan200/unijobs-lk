import 'package:flutter_test/flutter_test.dart';
import 'package:unijobs_lk/models/job.dart';
import 'package:unijobs_lk/models/dashboard_stats.dart';
import 'package:unijobs_lk/services/export_service.dart';

void main() {
  group('ExportService Tests', () {
    final exportService = ExportService.instance;

    test('CSV Sanitization - Formula Injection Protection', () {
      expect(exportService.sanitizeCsvField('=1+2'), "'=1+2");
      expect(exportService.sanitizeCsvField('+Section'), "'+Section");
      expect(exportService.sanitizeCsvField('-500'), "'-500");
      expect(exportService.sanitizeCsvField('@username'), "'@username");
      expect(exportService.sanitizeCsvField('Normal Text'), "Normal Text");
      expect(exportService.sanitizeCsvField(''), "");
    });

    test('Safe Filename Generation', () {
      final fileName = exportService.generateSafeFileName('test_prefix', 'csv');
      expect(fileName, startsWith('test_prefix_'));
      expect(fileName, endsWith('.csv'));
      expect(fileName.contains(':'), isFalse);
      expect(fileName.contains(' '), isFalse);
    });

    test('Text Summary Generation', () {
      final stats = DashboardStats(
        savedCount: 4,
        appliedCount: 5,
        interviewCount: 2,
        offerCount: 1,
        rejectedCount: 0,
        upcomingDeadlineCount: 3,
        overdueCount: 1,
        totalCount: 12,
      );

      final summary = exportService.buildTextSummary(
        stats: stats,
        title: 'Title',
        totalLabel: 'Total',
        statusLabels: {
          'Saved': 'Saved',
          'Applied': 'Applied',
          'Interview': 'Interview',
          'Offer': 'Offer',
          'Rejected': 'Rejected',
        },
        upcomingLabel: 'Upcoming',
        generatedLabel: 'Date',
      );

      expect(summary, contains('Title'));
      expect(summary, contains('Total: 12'));
      expect(summary, contains('Saved: 4'));
      expect(summary, contains('Applied: 5'));
      expect(summary, contains('Interview: 2'));
      expect(summary, contains('Offer: 1'));
      expect(summary, contains('Rejected: 0'));
      expect(summary, contains('Upcoming: 3'));
      expect(summary, contains('Date:'));
    });

    test('CSV Row Generation', () {
      final job = Job(
        id: 1,
        jobLink: 'https://example.com',
        jobTitle: 'Software Engineer',
        companyName: 'Tech Corp',
        jobCategory: 'IT',
        location: 'Colombo',
        workMode: 'Remote',
        requiredSkills: 'Flutter, Dart',
        deadline: '2026-07-20',
        notes: '=Notes',
        status: 'Applied',
      );

      final row = exportService.buildCsvRow(
        job: job,
        includeJobUrls: true,
        includeNotes: true,
        includeReminders: true,
      );

      expect(row[0], 1);
      expect(row[1], 'Software Engineer');
      expect(row[2], 'Tech Corp');
      expect(row[3], 'Applied');
      expect(row[8], 'https://example.com');
      expect(row[9], "'=Notes"); // Sanitized
    });
  });
}

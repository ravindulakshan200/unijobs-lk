import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:flutter/foundation.dart';
import '../models/job.dart';
import '../models/student_profile.dart';
import '../models/export_result.dart';
import '../utils/job_filter_utils.dart';
import '../models/dashboard_stats.dart';

class ExportService {
  static final ExportService instance = ExportService._internal();
  ExportService._internal();

  /// Generates a CSV file from the given list of jobs.
  Future<ExportResult> generateCsv({
    required List<Job> jobs,
    required bool includeJobUrls,
    required bool includeNotes,
    required bool includeReminders,
  }) async {
    List<List<dynamic>> rows = [];

    // Header
    rows.add([
      'Job ID',
      'Job Title',
      'Company',
      'Application Status',
      'Location',
      'Category',
      'Skills',
      'Deadline',
      'Job URL',
      'Notes',
      'Skill Match %',
      'Reminders Enabled',
      'Reminder Days',
      'Reminder Time',
    ]);

    for (var job in jobs) {
      rows.add(
        buildCsvRow(
          job: job,
          includeJobUrls: includeJobUrls,
          includeNotes: includeNotes,
          includeReminders: includeReminders,
        ),
      );
    }

    String csvData = const ListToCsvConverter().convert(rows);

    final directory = await getTemporaryDirectory();
    final fileName = generateSafeFileName('unijobs_lk_applications', 'csv');
    final filePath = '${directory.path}/$fileName';

    final file = File(filePath);
    await file.writeAsString(csvData);

    return ExportResult(
      filePath: filePath,
      fileName: fileName,
      mimeType: 'text/csv',
      recordCount: jobs.length,
    );
  }

  /// Builds a single CSV row for a job.
  @visibleForTesting
  List<dynamic> buildCsvRow({
    required Job job,
    required bool includeJobUrls,
    required bool includeNotes,
    required bool includeReminders,
  }) {
    return [
      job.id ?? '',
      sanitizeCsvField(job.jobTitle),
      sanitizeCsvField(job.companyName),
      job.status,
      sanitizeCsvField(job.location),
      sanitizeCsvField(job.jobCategory),
      sanitizeCsvField(job.requiredSkills),
      job.deadline,
      includeJobUrls ? job.jobLink : '',
      includeNotes ? sanitizeCsvField(job.notes) : '',
      JobFilterUtils.calculateSkillMatch(job.requiredSkills).toStringAsFixed(1),
      includeReminders ? (job.reminderEnabled ? 'Yes' : 'No') : '',
      includeReminders ? job.reminderDays : '',
      includeReminders
          ? '${job.reminderHour.toString().padLeft(2, '0')}:${job.reminderMinute.toString().padLeft(2, '0')}'
          : '',
    ];
  }

  /// Generates a PDF progress report.
  Future<ExportResult> generatePdf({
    required List<Job> jobs,
    required StudentProfile profile,
    required DashboardStats stats,
    required String scopeLabel,
    required bool includeProfileDetails,
    required bool includeJobUrls,
    required bool includeNotes,
    required bool includeReminders,
  }) async {
    final pdf = pw.Document();

    // Load fonts for Unicode support
    final sinhalaFontData = await rootBundle.load(
      'assets/fonts/NotoSansSinhala-Regular.ttf',
    );
    final tamilFontData = await rootBundle.load(
      'assets/fonts/NotoSansTamil-Regular.ttf',
    );

    final sinhalaFont = pw.Font.ttf(sinhalaFontData);
    final tamilFont = pw.Font.ttf(tamilFontData);

    pw.TextStyle textStyle({
      double size = 10,
      pw.FontWeight weight = pw.FontWeight.normal,
    }) {
      return pw.TextStyle(
        fontSize: size,
        fontWeight: weight,
        fontFallback: [sinhalaFont, tamilFont],
      );
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'UniJobs LK',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'Progress Report',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue700,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Generated: ${DateTime.now().toString().split('.')[0]}',
                  style: textStyle(size: 8),
                ),
                pw.Text(
                  'Scope: $scopeLabel',
                  style: textStyle(size: 8, weight: pw.FontWeight.bold),
                ),
              ],
            ),
            pw.Divider(),

            if (includeProfileDetails) ...[
              pw.SizedBox(height: 10),
              pw.Text(
                'Student Profile',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(5),
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _pdfInfoRow('Name', profile.fullName, textStyle),
                    _pdfInfoRow('Institute', profile.institute, textStyle),
                    _pdfInfoRow('Course', profile.course, textStyle),
                    _pdfInfoRow('Year', profile.academicYear, textStyle),
                    _pdfInfoRow('Location', profile.location, textStyle),
                    _pdfInfoRow('Skills', profile.skills, textStyle),
                  ],
                ),
              ),
            ],

            pw.SizedBox(height: 20),
            pw.Text(
              'Application Statistics',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            pw.Row(
              children: [
                _pdfStatBox('Total', '${stats.totalCount}', PdfColors.blue700),
                _pdfStatBox(
                  'Applied',
                  '${stats.appliedCount}',
                  PdfColors.green700,
                ),
                _pdfStatBox(
                  'Interview',
                  '${stats.interviewCount}',
                  PdfColors.orange700,
                ),
                _pdfStatBox(
                  'Offer',
                  '${stats.offerCount}',
                  PdfColors.purple700,
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Row(
              children: [
                _pdfStatBox('Saved', '${stats.savedCount}', PdfColors.grey700),
                _pdfStatBox(
                  'Rejected',
                  '${stats.rejectedCount}',
                  PdfColors.red700,
                ),
                _pdfStatBox(
                  'Upcoming',
                  '${stats.upcomingDeadlineCount}',
                  PdfColors.teal700,
                ),
                _pdfStatBox(
                  'Overdue',
                  '${stats.overdueCount}',
                  PdfColors.red900,
                ),
              ],
            ),

            pw.SizedBox(height: 20),
            pw.Text(
              'Job Applications (${jobs.length})',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            ...jobs.map(
              (job) => _buildJobItem(
                job,
                textStyle,
                includeJobUrls,
                includeNotes,
                includeReminders,
              ),
            ),
          ];
        },
      ),
    );

    final directory = await getTemporaryDirectory();
    final fileName = generateSafeFileName('unijobs_lk_progress_report', 'pdf');
    final filePath = '${directory.path}/$fileName';

    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    return ExportResult(
      filePath: filePath,
      fileName: fileName,
      mimeType: 'application/pdf',
      recordCount: jobs.length,
    );
  }

  pw.Widget _buildJobItem(
    Job job,
    pw.TextStyle Function({double size, pw.FontWeight weight}) style,
    bool includeUrl,
    bool includeNotes,
    bool includeReminders,
  ) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey200),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text(
                  job.jobTitle,
                  style: style(size: 11, weight: pw.FontWeight.bold),
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: pw.BoxDecoration(
                  color: _getStatusColor(job.status),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(4),
                  ),
                ),
                child: pw.Text(
                  job.status,
                  style: pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            job.companyName,
            style: style(
              size: 10,
              weight: pw.FontWeight.bold,
            ).copyWith(color: PdfColors.blue700),
          ),
          pw.SizedBox(height: 4),
          pw.Row(
            children: [
              _pdfMiniDetail('Location', job.location, style),
              _pdfMiniDetail(
                'Deadline',
                job.deadline.isEmpty ? 'N/A' : job.deadline,
                style,
              ),
              _pdfMiniDetail(
                'Match',
                '${JobFilterUtils.calculateSkillMatch(job.requiredSkills).toInt()}%',
                style,
              ),
            ],
          ),
          if (includeUrl && job.jobLink.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              'Link: ${job.jobLink}',
              style: style(size: 8).copyWith(color: PdfColors.blue800),
              maxLines: 1,
            ),
          ],
          if (includeNotes && job.notes.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              'Notes: ${job.notes}',
              style: style(size: 8, weight: pw.FontWeight.normal),
            ),
          ],
        ],
      ),
    );
  }

  pw.Widget _pdfInfoRow(
    String label,
    String value,
    pw.TextStyle Function({double size, pw.FontWeight weight}) style,
  ) {
    if (value.isEmpty) return pw.SizedBox.shrink();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 70,
            child: pw.Text(
              '$label:',
              style: style(size: 9, weight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(child: pw.Text(value, style: style(size: 9))),
        ],
      ),
    );
  }

  pw.Widget _pdfStatBox(String label, String value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        margin: const pw.EdgeInsets.symmetric(horizontal: 4),
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          color: color.shade(0.05),
          border: pw.Border.all(color: color.shade(0.2)),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        ),
        child: pw.Column(
          children: [
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: color,
              ),
            ),
            pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 8,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _pdfMiniDetail(
    String label,
    String value,
    pw.TextStyle Function({double size, pw.FontWeight weight}) style,
  ) {
    return pw.Expanded(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: style(
              size: 7,
              weight: pw.FontWeight.bold,
            ).copyWith(color: PdfColors.grey600),
          ),
          pw.Text(value, style: style(size: 8)),
        ],
      ),
    );
  }

  PdfColor _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'applied':
        return PdfColors.green700;
      case 'interview':
        return PdfColors.orange700;
      case 'offer':
        return PdfColors.purple700;
      case 'rejected':
        return PdfColors.red700;
      default:
        return PdfColors.blue700;
    }
  }

  String buildTextSummary({
    required DashboardStats stats,
    required String title,
    required String totalLabel,
    required Map<String, String> statusLabels,
    required String upcomingLabel,
    required String generatedLabel,
  }) {
    return '$title\n\n'
        '$totalLabel: ${stats.totalCount}\n'
        '${statusLabels['Saved'] ?? 'Saved'}: ${stats.savedCount}\n'
        '${statusLabels['Applied'] ?? 'Applied'}: ${stats.appliedCount}\n'
        '${statusLabels['Interview'] ?? 'Interview'}: ${stats.interviewCount}\n'
        '${statusLabels['Offer'] ?? 'Offer'}: ${stats.offerCount}\n'
        '${statusLabels['Rejected'] ?? 'Rejected'}: ${stats.rejectedCount}\n'
        '$upcomingLabel: ${stats.upcomingDeadlineCount}\n\n'
        '$generatedLabel: ${DateTime.now().toString().split(' ')[0]}';
  }

  Future<void> shareFile(ExportResult result) async {
    final xFile = XFile(result.filePath, mimeType: result.mimeType);
    await Share.shareXFiles([
      xFile,
    ], text: 'UniJobs LK progress report: ${result.fileName}');
  }

  Future<void> shareTextSummary(String summary) async {
    await Share.share(summary);
  }

  @visibleForTesting
  String sanitizeCsvField(String text) {
    if (text.isEmpty) return '';
    final firstChar = text[0];
    if (['=', '+', '-', '@'].contains(firstChar)) {
      return "'$text";
    }
    return text;
  }

  @visibleForTesting
  String generateSafeFileName(String prefix, String extension) {
    final timestamp = DateTime.now()
        .toString()
        .replaceAll(RegExp(r'[:.-]'), '_')
        .replaceAll(' ', '_');
    return '${prefix}_$timestamp.$extension';
  }

  Future<void> cleanupOldExports() async {
    try {
      final directory = await getTemporaryDirectory();
      final files = directory.listSync();
      final now = DateTime.now();

      for (var file in files) {
        if (file is File &&
            (file.path.endsWith('.csv') || file.path.endsWith('.pdf'))) {
          if (file.path.contains('unijobs_lk_')) {
            final stat = file.statSync();
            if (now.difference(stat.modified).inDays >= 1) {
              await file.delete();
            }
          }
        }
      }
    } catch (e) {
      // Ignore cleanup errors
    }
  }
}

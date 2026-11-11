import 'firebase_report_repository.dart';
import 'report_repository.dart';

/// Instance laporan yang dipakai semua layar.
/// Tahap 2 (backend): pakai FirebaseReportRepository.
/// FakeReportRepository dipertahankan dan masih dipakai oleh tes.
ReportRepository reportRepository = FirebaseReportRepository();

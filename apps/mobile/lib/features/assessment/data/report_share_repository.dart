import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/app_config.dart';
import '../domain/assessment.dart';
import 'report_pdf_builder.dart';

final reportShareRepositoryProvider = Provider<ReportShareRepository>(
  (ref) => ReportShareRepository(SharePlus.instance),
);

/// Exports a report as a PDF and hands it to the platform share sheet
/// (WhatsApp, email, Drive, Files and so on).
class ReportShareRepository {
  ReportShareRepository(this._share);
  final SharePlus _share;

  /// Builds the PDF off the UI isolate, then opens the share sheet.
  ///
  /// [origin] anchors the sheet on iPad; phones ignore it.
  Future<ShareResultStatus> share(
    Assessment report, {
    Uint8List? photo,
    Rect? origin,
  }) async {
    final now = DateTime.now();
    final bytes = await compute(
      ReportPdfBuilder.build,
      ReportPdfRequest(
        report: report,
        appName: AppConfig.appName,
        generatedAt: now,
        photo: photo,
      ),
    );
    final name = fileName(report, now);
    final result = await _share.share(
      ShareParams(
        title: '${AppConfig.appName} report',
        subject: '${AppConfig.appName} report: ${report.produce}',
        text:
            '${report.produce} · ${report.freshness} '
            '(${report.status.label})',
        files: [XFile.fromData(bytes, mimeType: 'application/pdf', name: name)],
        fileNameOverrides: [name],
        sharePositionOrigin: origin,
      ),
    );
    return result.status;
  }

  /// A readable, filesystem-safe name such as `freshlife-banana-20261210-1930.pdf`.
  static String fileName(Assessment report, DateTime now) {
    final created = (report.createdAt ?? now).toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    final stamp =
        '${created.year}${two(created.month)}${two(created.day)}-'
        '${two(created.hour)}${two(created.minute)}';
    final slug = [
      AppConfig.appName,
      report.produce,
      'report',
    ].map(_slug).where((part) => part.isNotEmpty).join('-');
    return '$slug-$stamp.pdf';
  }

  static String _slug(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

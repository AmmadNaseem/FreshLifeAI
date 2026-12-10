import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/assessment.dart';

/// What [ReportPdfBuilder.build] needs; plain data so it can cross isolates.
class ReportPdfRequest {
  const ReportPdfRequest({
    required this.report,
    required this.appName,
    required this.generatedAt,
    this.photo,
  });

  final Assessment report;
  final String appName;
  final DateTime generatedAt;

  /// The uploaded photo; reports reopened from history have none.
  final Uint8List? photo;
}

/// Lays out an [Assessment] as a shareable A4 PDF, mirroring the in-app
/// report: result, confidence, photo and spoilage map, verification checks,
/// estimate, measurements, storage advice with sources and the agent trace.
abstract final class ReportPdfBuilder {
  static const _ink = PdfColor.fromInt(0xff1d2a1f);
  static const _muted = PdfColor.fromInt(0xff5f6b62);
  static const _accent = PdfColor.fromInt(0xff3f7d20);
  static const _estimate = PdfColor.fromInt(0xff5b55c9);
  static const _warning = PdfColor.fromInt(0xffb26a00);
  static const _rule = PdfColor.fromInt(0xffd9e0d6);
  static const _panel = PdfColor.fromInt(0xfff3f6f1);

  /// Top-level entry for `compute`.
  static Future<Uint8List> build(ReportPdfRequest request) async {
    final report = request.report;
    final accent = report.verified
        ? _accent
        : report.estimated
        ? _estimate
        : _warning;
    final document = pw.Document(
      title: _clean('${request.appName} report: ${report.produce}'),
      author: _clean(request.appName),
      creator: _clean(request.appName),
    );
    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 40),
          theme:
              pw.ThemeData.withFont(
                base: pw.Font.helvetica(),
                bold: pw.Font.helveticaBold(),
                italic: pw.Font.helveticaOblique(),
                boldItalic: pw.Font.helveticaBoldOblique(),
              ).copyWith(
                defaultTextStyle: const pw.TextStyle(
                  fontSize: 10,
                  color: _ink,
                  lineSpacing: 2,
                ),
              ),
        ),
        header: (context) => _header(request, context),
        footer: _footer,
        build: (context) => [
          ..._summary(report, accent),
          ..._images(report, request.photo),
          ..._checks(report),
          ..._estimateSection(report),
          ..._alternatives(report),
          ..._measurements(report),
          ..._storage(report),
          ..._agentTrace(report),
          ..._limitations(report),
        ],
      ),
    );
    return document.save();
  }

  // ---------------------------------------------------------------- layout

  static pw.Widget _header(ReportPdfRequest request, pw.Context context) {
    final report = request.report;
    final created = report.createdAt ?? request.generatedAt;
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      padding: const pw.EdgeInsets.only(bottom: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _rule)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            _clean('${request.appName} · Produce quality report'),
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: _accent,
              fontSize: 11,
            ),
          ),
          pw.Text(
            _clean('Assessed ${_date(created)}'),
            style: const pw.TextStyle(color: _muted, fontSize: 9),
          ),
        ],
      ),
    );
  }

  static pw.Widget _footer(pw.Context context) => pw.Container(
    margin: const pw.EdgeInsets.only(top: 10),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Expanded(
          child: pw.Text(
            'Confidence measures model certainty, not freshness or food '
            'safety. Inspect produce before eating it.',
            style: const pw.TextStyle(color: _muted, fontSize: 8),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Text(
          'Page ${context.pageNumber} of ${context.pagesCount}',
          style: const pw.TextStyle(color: _muted, fontSize: 8),
        ),
      ],
    ),
  );

  static List<pw.Widget> _summary(Assessment report, PdfColor accent) => [
    pw.Text(
      report.verified
          ? 'Quality report'
          : report.estimated
          ? 'Estimated report'
          : 'Another look will help',
      style: pw.TextStyle(color: accent, fontWeight: pw.FontWeight.bold),
    ),
    pw.SizedBox(height: 4),
    pw.Text(
      _clean(report.produce),
      style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
    ),
    pw.SizedBox(height: 8),
    pw.Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _chip(report.freshness, _ink),
        _chip('Status: ${report.status.label}', accent),
        if (report.estimate case final estimate?)
          _chip(estimate.label, _estimate),
      ],
    ),
    if (report.prediction != null) ...[
      pw.SizedBox(height: 12),
      pw.Text(
        '${(report.confidence * 100).toStringAsFixed(1)}% model confidence',
        style: pw.TextStyle(color: accent, fontWeight: pw.FontWeight.bold),
      ),
      pw.SizedBox(height: 4),
      _bar(report.confidence.clamp(0, 1).toDouble(), accent),
    ],
    if (report.explanationSummary case final String summary) ...[
      pw.SizedBox(height: 12),
      pw.Text(_clean(summary)),
    ],
    if (report.nextStep case final String step) ...[
      pw.SizedBox(height: 6),
      pw.Text(_clean('Next step: $step')),
    ],
  ];

  static List<pw.Widget> _images(Assessment report, Uint8List? photo) {
    final map = report.spoilageMap;
    final photoImage = _image(photo);
    final overlayImage = _image(map?.overlayBytes);
    if (photoImage == null && overlayImage == null && map == null) return [];
    final colourOnly = map?.colourOnly ?? false;
    final pictures = [
      if (photoImage != null) _figure(photoImage, 'Original photo'),
      if (overlayImage != null)
        _figure(
          overlayImage,
          colourOnly ? 'Discoloured areas' : 'Spoilage map',
        ),
    ];
    return [
      _heading(
        map == null
            ? 'Photo'
            : colourOnly
            ? 'Discoloured areas'
            : 'Where we see spoilage',
      ),
      if (pictures.isNotEmpty)
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (final (index, picture) in pictures.indexed) ...[
              if (index > 0) pw.SizedBox(width: 12),
              pw.Expanded(child: picture),
            ],
          ],
        ),
      if (map != null) ...[
        if (map.legend.isNotEmpty) ...[
          pw.SizedBox(height: 8),
          pw.Text(_clean(map.legend), style: const pw.TextStyle(color: _muted)),
        ],
        _row('Damaged-looking area', switch (map.affectedAreaPercent) {
          final area? => _percent(area / 100),
          null => 'Not estimated',
        }),
        if (!colourOnly) ...[
          _row('Spoilage score', _percent(map.baselineScore, 0)),
          _row('Strongest glow', _percent(map.peakEvidence, 0)),
        ],
        for (final (index, region) in map.regions.indexed)
          _row(
            'Spot ${index + 1} · ${_percent(region.areaPercent / 100)} of the item',
            colourOnly ? '' : 'glow ${_percent(region.modelEvidence, 0)}',
          ),
        if (!colourOnly)
          _note(
            'The map hides one part of the photo at a time and classifies it '
            'again. Spots that make the item look less spoiled when hidden '
            'glow; the brighter the glow, the more they counted.',
          ),
        ...map.notes.map(_note),
      ],
    ];
  }

  static List<pw.Widget> _checks(Assessment report) {
    if (report.verificationChecks.isEmpty) return [];
    return [
      _heading(
        report.verified
            ? 'Why this result was verified'
            : report.estimated
            ? 'Why this is an estimate'
            : 'Why this result needs review',
      ),
      for (final check in report.verificationChecks)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 6),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                _clean(
                  '${check.title} · ${check.passed ? 'Passed' : 'Needs review'}',
                ),
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: check.passed ? _accent : _warning,
                ),
              ),
              if (check.detail.isNotEmpty)
                pw.Text(
                  _clean(check.detail),
                  style: const pw.TextStyle(color: _muted),
                ),
            ],
          ),
        ),
    ];
  }

  static List<pw.Widget> _estimateSection(Assessment report) {
    final estimate = report.estimate;
    if (estimate == null) return [];
    return [
      _heading('Outside the trained model'),
      if (estimate.reason.isNotEmpty) pw.Text(_clean(estimate.reason)),
      _note(
        [
          estimate.agreement.label,
          if (estimate.confidence case final confidence?)
            'vision model ${(confidence * 100).toStringAsFixed(0)}% sure',
          ?estimate.visionModel,
        ].join(' · '),
      ),
      if (estimate.trainedClass case final trained?)
        _note(
          'This looks like $trained, which the model was trained on, but the '
          'photo differs from the training photos, so the trained classifier '
          'was not used.',
        ),
      if (estimate.evidence.isNotEmpty) ...[
        _subheading('What is visible'),
        ...estimate.evidence.map((item) => _bullet(item)),
      ],
      if (estimate.candidates.isNotEmpty) ...[
        _subheading('Candidates'),
        for (final candidate in estimate.candidates)
          _row(
            '${candidate.sourceLabel} · ${candidate.name}'
            '${candidate.freshness == null ? '' : ' · ${candidate.freshness}'}',
            _percent(candidate.probability),
          ),
        _note(
          'CLIP values are probabilities over the produce vocabulary; the '
          'vision model value is its own stated confidence.',
        ),
      ],
      if (report.openSet case final check? when check.reasons.isNotEmpty) ...[
        _subheading('Why the trained model was not used'),
        ...check.reasons.map(_bullet),
      ],
    ];
  }

  static List<pw.Widget> _alternatives(Assessment report) {
    if (report.prediction == null) return [];
    return [
      _heading('Classification alternatives'),
      for (final entry in report.rankedAlternatives)
        _row(entry.key.replaceAll('|', ' · '), _percent(entry.value)),
      if (report.modelBasis case final String basis) ...[
        _subheading('What the model uses'),
        pw.Text(_clean(basis)),
      ],
    ];
  }

  static List<pw.Widget> _measurements(Assessment report) {
    final quality = report.quality;
    return [
      _heading('Visible analysis'),
      _row(
        'Image quality',
        quality?.acceptable == true ? 'Acceptable' : 'Review capture',
      ),
      if (quality?.blurScore case final value?)
        _row('Sharpness score', value.toStringAsFixed(1)),
      if (quality?.blurEffect case final value?)
        _row('Blur effect (0 sharp, 1 blurred)', value.toStringAsFixed(2)),
      if (quality?.corrections case final corrections?
          when corrections.isNotEmpty)
        _row('Corrected by the agent', corrections.join(' ')),
      if (quality?.brightness case final value?)
        _row('Brightness / 255', value.toStringAsFixed(1)),
      if (report.brownPixelFraction case final value?)
        _row('Brown pixels · full frame', _percent(value)),
      if (report.plan case final plan?) ...[
        _row('Planner', report.planner.replaceAll('_', ' ')),
        if (plan.reason.isNotEmpty) _note(plan.reason),
      ],
    ];
  }

  static List<pw.Widget> _storage(Assessment report) {
    final storage = report.storage;
    if (storage == null) {
      return [
        _heading('Store smarter'),
        pw.Text('Storage advice is available after a reliable assessment.'),
      ];
    }
    return [
      _heading('Store smarter'),
      if (storage.action case final action?) ...[
        _chip(action.label, switch (action) {
          AdviceAction.store => _accent,
          AdviceAction.useSoon => _warning,
          AdviceAction.discard => const PdfColor.fromInt(0xffc0392b),
        }),
        pw.SizedBox(height: 6),
      ],
      pw.Text(_clean(storage.advice)),
      if (storage.grounded) ...[
        pw.SizedBox(height: 4),
        if (storage.location case final location?) _row('Where', location),
        for (final item in storage.shelfLife)
          _row(_capitalize(item.place), item.duration),
        if (storage.idealTemperature case final temperature?)
          _row('Ideal storage', temperature),
        if (storage.ethylene case final ethylene?) _row('Ethylene', ethylene),
        if (storage.keepApart case final keepApart?)
          _row('Keep apart', keepApart),
        for (final (index, item) in storage.safety.indexed)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 4),
            child: pw.Text(_clean('${index + 1}. $item')),
          ),
        _subheading('Sources'),
        for (final citation in storage.citations)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(_clean(citation.title)),
                if (citation.url.isNotEmpty)
                  pw.UrlLink(
                    destination: citation.url,
                    child: pw.Text(
                      _clean(citation.url),
                      style: const pw.TextStyle(
                        color: PdfColors.blue700,
                        fontSize: 9,
                        decoration: pw.TextDecoration.underline,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (storage.grounding != AdviceGrounding.direct)
          _note(storage.grounding.label),
        ...storage.matched.map((title) => _note('Matched: $title')),
        _note(
          'Knowledge base ${storage.knowledgeVersion ?? ''} · wording: '
          '${storage.phrasedBy == 'template' ? 'template' : '${storage.phrasedBy} (LLM)'}',
        ),
      ] else
        _note(
          'General handling guidance · consult USDA FoodKeeper for '
          'item-specific advice.',
        ),
    ];
  }

  static List<pw.Widget> _agentTrace(Assessment report) {
    if (report.agentTrace.isEmpty) return [];
    return [
      _heading('What the agent tried'),
      _note(
        'When a blurred or badly exposed photo gives an uncertain result, the '
        'agent re-plans with different preprocessing and classifies again. '
        'Items outside the trained model go to the estimate branch instead of '
        'the classifier.',
      ),
      for (final step in report.agentTrace)
        pw.Container(
          margin: const pw.EdgeInsets.only(top: 6),
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            color: step.selected ? _panel : null,
            border: pw.Border.all(color: step.selected ? _accent : _rule),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                _clean(
                  'Attempt ${step.attempt} · ${step.planLabel} · '
                  '${step.outcome.label}${step.selected ? ' · reported' : ''}',
                ),
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              if (step.prediction case final prediction?)
                pw.Text(
                  _clean(
                    '${prediction.produce} · ${prediction.freshness} · '
                    '${(prediction.confidence * 100).toStringAsFixed(1)}% confidence',
                  ),
                ),
              if (step.qualityAfter?.blurEffect case final value?)
                pw.Text(
                  'After preprocessing: blur effect ${value.toStringAsFixed(2)}',
                  style: const pw.TextStyle(color: _muted),
                ),
              if (step.failedChecks.isNotEmpty)
                pw.Text(
                  _clean(
                    'Needs review: ${step.failedChecks.map((id) => id.replaceAll('_', ' ')).join(', ')}',
                  ),
                  style: const pw.TextStyle(color: _muted),
                ),
            ],
          ),
        ),
    ];
  }

  static List<pw.Widget> _limitations(Assessment report) {
    if (report.stages.isEmpty && report.notes.isEmpty) return [];
    return [
      _heading('Analysis steps & limitations'),
      for (final (index, stage) in report.stages.indexed)
        pw.Text(_clean('${index + 1}. $stage')),
      if (report.notes.isNotEmpty) pw.SizedBox(height: 6),
      ...report.notes.map(_note),
    ];
  }

  // -------------------------------------------------------------- pieces

  static pw.Widget _heading(String text) => pw.Container(
    margin: const pw.EdgeInsets.only(top: 16, bottom: 6),
    padding: const pw.EdgeInsets.only(bottom: 3),
    decoration: const pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: _rule)),
    ),
    child: pw.Text(
      _clean(text),
      style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
    ),
  );

  static pw.Widget _subheading(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 8, bottom: 2),
    child: pw.Text(
      _clean(text),
      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
    ),
  );

  static pw.Widget _row(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Text(
            _clean(label),
            style: const pw.TextStyle(color: _muted),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Flexible(
          child: pw.Text(_clean(value), textAlign: pw.TextAlign.right),
        ),
      ],
    ),
  );

  static pw.Widget _note(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 4),
    child: pw.Text(
      _clean(text),
      style: const pw.TextStyle(color: _muted, fontSize: 9),
    ),
  );

  static pw.Widget _bullet(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 2),
    child: pw.Text(_clean('· $text')),
  );

  static pw.Widget _chip(String text, PdfColor color) => pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: color),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
    ),
    child: pw.Text(
      _clean(text),
      style: pw.TextStyle(color: color, fontSize: 9),
    ),
  );

  static pw.Widget _bar(double value, PdfColor color) => pw.Container(
    height: 6,
    decoration: const pw.BoxDecoration(
      color: _rule,
      borderRadius: pw.BorderRadius.all(pw.Radius.circular(3)),
    ),
    child: pw.Row(
      children: [
        if (value > 0)
          pw.Expanded(
            flex: (value * 1000).round(),
            child: pw.Container(
              decoration: pw.BoxDecoration(
                color: color,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
              ),
            ),
          ),
        if (value < 1)
          pw.Expanded(flex: ((1 - value) * 1000).round(), child: pw.SizedBox()),
      ],
    ),
  );

  static pw.Widget _figure(pw.ImageProvider image, String caption) => pw.Column(
    children: [
      pw.Container(
        height: 200,
        alignment: pw.Alignment.center,
        child: pw.Image(image, fit: pw.BoxFit.contain),
      ),
      pw.SizedBox(height: 4),
      pw.Text(caption, style: const pw.TextStyle(color: _muted, fontSize: 9)),
    ],
  );

  /// A decodable image, or null; a bad photo must not stop the report.
  static pw.ImageProvider? _image(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) return null;
    try {
      return pw.MemoryImage(bytes);
    } on Exception {
      return null;
    }
  }

  // --------------------------------------------------------------- text

  static String _percent(double value, [int digits = 1]) =>
      '${(value * 100).toStringAsFixed(digits)}%';

  static String _capitalize(String value) =>
      value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String _date(DateTime value) {
    final local = value.toLocal();
    return '${local.year}-${_two(local.month)}-${_two(local.day)} '
        '${_two(local.hour)}:${_two(local.minute)}';
  }

  static const _replacements = {
    0x2010: '-',
    0x2011: '-',
    0x2012: '-',
    0x2013: '-',
    0x2014: '-',
    0x2015: '-',
    0x2212: '-',
    0x2018: "'",
    0x2019: "'",
    0x201A: "'",
    0x201B: "'",
    0x201C: '"',
    0x201D: '"',
    0x201E: '"',
    0x2022: '·',
    0x2026: '...',
    0x2192: '->',
    0x2190: '<-',
    0x2264: '<=',
    0x2265: '>=',
    0x2248: '~',
    0x2713: '+',
    0x2714: '+',
    0x2717: 'x',
    0x00A0: ' ',
    0x2009: ' ',
    0x202F: ' ',
    0x2032: "'",
    0x2033: '"',
    0x2122: '(TM)',
  };

  /// The built-in PDF fonts cover Latin-1 only; map common typography to
  /// it and drop what cannot be shown, so model-written text never breaks
  /// the export.
  static String _clean(String text) {
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      if (rune <= 0xff) {
        buffer.writeCharCode(rune);
      } else if (_replacements[rune] case final replacement?) {
        buffer.write(replacement);
      } else if (rune >= 0xFE00 && rune <= 0xFE0F) {
        continue; // variation selectors
      } else {
        buffer.write('?');
      }
    }
    return buffer.toString();
  }
}

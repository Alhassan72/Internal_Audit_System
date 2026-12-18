import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../features/Audit_Report/domain/entities/audit_report_entity.dart';
import '../../features/List_of_questions/domain/entities/audit_entity.dart';
import '../../features/List_of_questions/domain/entities/question_item_entity.dart';
import '../strings/app_strings.dart';

class ArabicPdfService {
  ArabicPdfService._();

  static Future<String?> savePdfWithDialog({
    required String suggestedName,
    required Future<Uint8List> Function() buildBytes,
  }) async {
    final location = await getSaveLocation(
      suggestedName: suggestedName,
      acceptedTypeGroups: const [
        XTypeGroup(label: 'PDF', extensions: ['pdf']),
      ],
    );
    if (location == null) return null;

    var path = location.path;
    if (!path.toLowerCase().endsWith('.pdf')) {
      path = '$path.pdf';
    }
    final bytes = await buildBytes();
    await File(path).writeAsBytes(bytes, flush: true);
    return path;
  }

  static final PdfColor _maroon = PdfColor.fromHex('#6E0D17');
  static final PdfColor _green = PdfColor.fromHex('#137333');
  static final PdfColor _red = PdfColor.fromHex('#C5221F');

  static Future<pw.ThemeData> _loadArabicTheme() async {
    final regularFontData = await rootBundle.load('assets/fonts/tahoma.ttf');
    final boldFontData = await rootBundle.load('assets/fonts/tahomabd.ttf');

    return pw.ThemeData.withFont(
      base: pw.Font.ttf(regularFontData),
      bold: pw.Font.ttf(boldFontData),
    );
  }

  static Future<Uint8List> generateChecklistPdf({
    required AuditEntity audit,
    required List<QuestionItemEntity> items,
  }) async {
    final doc = pw.Document(theme: await _loadArabicTheme());

    const minRowsPerPage = 16;
    final paddedItems = <QuestionItemEntity?>[
      ...items,
      if (items.length < minRowsPerPage)
        ...List<QuestionItemEntity?>.filled(minRowsPerPage - items.length, null),
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        textDirection: pw.TextDirection.rtl,
        header: (context) => _buildChecklistHeader(audit),
        footer: (context) => _buildChecklistFooter(audit, context),
        build: (context) => [
          _buildQuestionsDataTable(paddedItems),
        ],
      ),
    );

    return doc.save();
  }

  static Future<Uint8List> generateAuditReportPdf({
    required AuditEntity audit,
    required AuditReportEntity report,
  }) async {
    final doc = pw.Document(theme: await _loadArabicTheme());

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          _buildOfficialFormHeader(
            formCode: 'QSE:04 / F: 10',
            dated: AppStrings.formDated,
            retention: '2 Years',
          ),
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  'تقرير مراجعة جودة',
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                    decoration: pw.TextDecoration.underline,
                    color: _maroon,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Audit Report',
                  textDirection: pw.TextDirection.ltr,
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.black,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          ..._buildAuditReportBodySections(audit, report),
          _buildAuditReportSignatureTable(),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildOfficialFormHeader({
    required String formCode,
    required String dated,
    required String retention,
  }) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.black, width: 1),
      columnWidths: const {
        0: pw.FlexColumnWidth(2),
        1: pw.FlexColumnWidth(3),
        2: pw.FlexColumnWidth(4),
      },
      children: [
        pw.TableRow(
          children: [
            // Column 0 (LEFT): GIZA Logo box (Colored)
            pw.Container(
              height: 56,
              padding: const pw.EdgeInsets.all(6),
              alignment: pw.Alignment.center,
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Container(
                    width: 38,
                    height: 22,
                    alignment: pw.Alignment.center,
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: _maroon, width: 1.5),
                    ),
                    child: pw.Text(
                      'GIZA',
                      style: pw.TextStyle(
                        fontSize: 10.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _maroon,
                      ),
                      textDirection: pw.TextDirection.ltr,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'SPINNING & WEAVING',
                    style: const pw.TextStyle(
                      fontSize: 5.5,
                      color: PdfColors.black,
                    ),
                    textDirection: pw.TextDirection.ltr,
                  ),
                ],
              ),
            ),
            // Column 1 (CENTER): Form code + Dated | Retention with guaranteed divider
            pw.Container(
              height: 56,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  pw.Container(
                    height: 28,
                    alignment: pw.Alignment.center,
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(
                          color: PdfColors.black,
                          width: 1,
                        ),
                      ),
                    ),
                    child: pw.Text(
                      formCode,
                      style: pw.TextStyle(
                        fontSize: 10.5,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.black,
                      ),
                      textDirection: pw.TextDirection.ltr,
                    ),
                  ),
                  pw.Table(
                    border: const pw.TableBorder(
                      verticalInside: pw.BorderSide(
                        color: PdfColors.black,
                        width: 1,
                      ),
                    ),
                    columnWidths: const {
                      0: pw.FlexColumnWidth(2),
                      1: pw.FlexColumnWidth(1),
                    },
                    children: [
                      pw.TableRow(
                        children: [
                          pw.Container(
                            height: 27,
                            alignment: pw.Alignment.center,
                            padding: const pw.EdgeInsets.symmetric(horizontal: 4),
                            child: pw.Text(
                              dated,
                              style: const pw.TextStyle(
                                fontSize: 8.5,
                                color: PdfColors.black,
                              ),
                              textDirection: pw.TextDirection.ltr,
                            ),
                          ),
                          pw.Container(
                            height: 27,
                            alignment: pw.Alignment.center,
                            padding: const pw.EdgeInsets.symmetric(horizontal: 4),
                            child: pw.Text(
                              retention,
                              style: const pw.TextStyle(
                                fontSize: 8.5,
                                color: PdfColors.black,
                              ),
                              textDirection: pw.TextDirection.ltr,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Column 2 (RIGHT): Company & System
            pw.Container(
              height: 56,
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              alignment: pw.Alignment.center,
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text(
                    AppStrings.companyBranch,
                    style: pw.TextStyle(
                      fontSize: 10.5,
                      fontWeight: pw.FontWeight.bold,
                      color: _maroon,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    AppStrings.integratedSystems,
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.black,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildChecklistHeader(AuditEntity audit) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _buildOfficialFormHeader(
          formCode: AppStrings.formCode,
          dated: AppStrings.formDated,
          retention: AppStrings.formRetention,
        ),
        pw.SizedBox(height: 8),
        pw.Center(
          child: pw.Text(
            'قائمة الأسئلة',
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              decoration: pw.TextDecoration.underline,
              color: _maroon,
            ),
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Expanded(
              child: pw.Text(
                'رقم المراجعة : ${audit.auditNumber}',
                style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.black),
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                'التاريخ المخطط : ${audit.plannedDate}',
                style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.black),
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                'إسم المراجع : ${audit.auditorName}',
                style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.black),
                textAlign: pw.TextAlign.left,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 5),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.black, width: 0.9),
          ),
          child: pw.Row(
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Text(
                  'إسم العملية : ${audit.processName}',
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.black,
                  ),
                ),
              ),
              pw.Expanded(
                flex: 2,
                child: pw.Text(
                  'الكود : ${audit.processCode}',
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(
                'إسم المراجع عليه : ${audit.auditeeName.isEmpty ? '........................' : audit.auditeeName}',
                style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.black),
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                'الجهة المراجع عليها : ${audit.departmentName}',
                style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.black),
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        _buildQuestionsHeaderTable(),
      ],
    );
  }

  static pw.Widget _buildQuestionsHeaderTable() {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.black, width: 0.9),
      columnWidths: const {
        0: pw.FlexColumnWidth(3.3), // الدليل المادي
        1: pw.FlexColumnWidth(1.3), // المطابقة (0.65 + 0.65)
        2: pw.FlexColumnWidth(3.5), // المتطلبات
        3: pw.FlexColumnWidth(0.9), // رقم البند
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _headerCell('الدليل المادي'),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Container(
                  height: 18,
                  alignment: pw.Alignment.center,
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(
                        color: PdfColors.black,
                        width: 0.9,
                      ),
                    ),
                  ),
                  child: pw.Text(
                    'المطابقة',
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.black,
                    ),
                  ),
                ),
                pw.Table(
                  border: const pw.TableBorder(
                    verticalInside: pw.BorderSide(
                      color: PdfColors.black,
                      width: 0.9,
                    ),
                  ),
                  columnWidths: const {
                    0: pw.FlexColumnWidth(1),
                    1: pw.FlexColumnWidth(1),
                  },
                  children: [
                    pw.TableRow(
                      children: [
                        pw.Container(
                          height: 18,
                          alignment: pw.Alignment.center,
                          child: _crossMarkPainter(color: _red),
                        ),
                        pw.Container(
                          height: 18,
                          alignment: pw.Alignment.center,
                          child: _checkMarkPainter(color: _green),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            _headerCell('المتطلبات'),
            _headerCell('رقم البند'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildQuestionsDataTable(List<QuestionItemEntity?> rows) {
    return pw.Table(
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      border: const pw.TableBorder(
        left: pw.BorderSide(color: PdfColors.black, width: 0.9),
        right: pw.BorderSide(color: PdfColors.black, width: 0.9),
        bottom: pw.BorderSide(color: PdfColors.black, width: 0.9),
        horizontalInside: pw.BorderSide(color: PdfColors.black, width: 0.9),
        verticalInside: pw.BorderSide(color: PdfColors.black, width: 0.9),
      ),
      columnWidths: const {
        0: pw.FlexColumnWidth(3.3), // الدليل المادي
        1: pw.FlexColumnWidth(0.65), // ✗
        2: pw.FlexColumnWidth(0.65), // ✓
        3: pw.FlexColumnWidth(3.5), // المتطلبات
        4: pw.FlexColumnWidth(0.9), // رقم البند
      },
      children: [
        for (final item in rows)
          pw.TableRow(
            children: [
              _dataCell(item?.physicalEvidence ?? ''),
              pw.Container(
                constraints: const pw.BoxConstraints(minHeight: 24),
                alignment: pw.Alignment.center,
                child: item?.isCompliant == false
                    ? _crossMarkPainter(color: _red)
                    : pw.SizedBox(),
              ),
              pw.Container(
                constraints: const pw.BoxConstraints(minHeight: 24),
                alignment: pw.Alignment.center,
                child: item?.isCompliant == true
                    ? _checkMarkPainter(color: _green)
                    : pw.SizedBox(),
              ),
              _dataCell(item?.requirement ?? ''),
              _dataCell(
                item == null ? '' : '${item.itemNumber}',
                align: pw.TextAlign.center,
              ),
            ],
          ),
      ],
    );
  }

  static List<pw.Widget> _buildAuditReportBodySections(
    AuditEntity audit,
    AuditReportEntity report,
  ) {
    return [
      // Top split row: Left (تاريخ المراجعة / رقم المراجعة with divider) | Right (اسم العمليات المراجع عليها)
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.black, width: 0.9),
        columnWidths: const {
          0: pw.FlexColumnWidth(2),
          1: pw.FlexColumnWidth(3),
        },
        children: [
          pw.TableRow(
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(
                          color: PdfColors.black,
                          width: 0.7,
                        ),
                      ),
                    ),
                    child: pw.Text(
                      'تاريخ المراجعة : ${audit.actualDate.isEmpty ? audit.plannedDate : audit.actualDate}',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    child: pw.Text(
                      'رقم المراجعة : ${audit.auditNumber}',
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  ),
                ],
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'اسم العمليات المراجع عليها : ${report.processName}',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      _reportBoxRow('الإدارة / القسم : ${report.departmentName}'),
      _reportBoxRow('فريق المراجعة : ${report.auditTeam}'),
      _reportBoxRow(
        'الحاضرين للجلسة الافتتاحية : ${report.openingAttendees}',
      ),
      pw.Table(
        border: const pw.TableBorder(
          left: pw.BorderSide(color: PdfColors.black, width: 0.9),
          right: pw.BorderSide(color: PdfColors.black, width: 0.9),
          bottom: pw.BorderSide(color: PdfColors.black, width: 0.9),
          verticalInside: pw.BorderSide(color: PdfColors.black, width: 0.9),
        ),
        columnWidths: const {
          0: pw.FlexColumnWidth(2),
          1: pw.FlexColumnWidth(3),
        },
        children: [
          pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                child: pw.Text(
                  'الوظيفة : ${report.processOwnerTitle}',
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                child: pw.Text(
                  'مسؤول العملية : ${report.processOwner}',
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
              ),
            ],
          ),
        ],
      ),
      _reportBoxRow(
        'عدد طلبات الإجراءات التصحيحية : (  ${report.nonConformitiesCount}  )',
        valueColor: report.nonConformitiesCount > 0 ? _red : PdfColors.black,
      ),
      _reportSectionBox(
        title: 'ملخص المراجعة :',
        content: report.summary,
        minHeight: 110,
      ),
      if (report.positiveNotes.trim().isNotEmpty)
        _reportSectionBox(
          title: 'الملاحظات الإيجابية :',
          content: report.positiveNotes,
          minHeight: 48,
        ),
      _buildClosingAttendeesBox(report.closingAttendees),
      _reportSectionBox(
        title: 'نقاط القوة :',
        content: report.strengths,
        minHeight: 60,
      ),
      _reportSectionBox(
        title: 'فرص التحسين الممكنة / ملاحظات عامة :',
        content: report.improvementOpportunities,
        minHeight: 65,
      ),
    ];
  }

  static pw.Widget _reportBoxRow(String text, {PdfColor? valueColor}) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          left: pw.BorderSide(color: PdfColors.black, width: 0.9),
          right: pw.BorderSide(color: PdfColors.black, width: 0.9),
          bottom: pw.BorderSide(color: PdfColors.black, width: 0.9),
        ),
      ),
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9.5,
          color: valueColor ?? PdfColors.black,
          fontWeight:
              valueColor != null ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _reportSectionBox({
    required String title,
    required String content,
    required double minHeight,
  }) {
    return pw.Container(
      constraints: pw.BoxConstraints(minHeight: minHeight),
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          left: pw.BorderSide(color: PdfColors.black, width: 0.9),
          right: pw.BorderSide(color: PdfColors.black, width: 0.9),
          bottom: pw.BorderSide(color: PdfColors.black, width: 0.9),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
              color: _maroon,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            content.isEmpty ? '—' : content,
            style: const pw.TextStyle(
              fontSize: 9.5,
              lineSpacing: 3,
              color: PdfColors.black,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildClosingAttendeesBox(String raw) {
    final lines = raw
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final formattedLines = lines.isEmpty
        ? const ['1-', '2-']
        : [for (var i = 0; i < lines.length; i++) '${i + 1}- ${lines[i]}'];

    return pw.Container(
      constraints: const pw.BoxConstraints(minHeight: 52),
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          left: pw.BorderSide(color: PdfColors.black, width: 0.9),
          right: pw.BorderSide(color: PdfColors.black, width: 0.9),
          bottom: pw.BorderSide(color: PdfColors.black, width: 0.9),
        ),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'الحاضرين للجلسة الختامية :  ',
            style: pw.TextStyle(
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
              color: _maroon,
            ),
          ),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final line in formattedLines)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 3),
                    child: pw.Text(
                      line,
                      style: const pw.TextStyle(
                        fontSize: 9.5,
                        color: PdfColors.black,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildAuditReportSignatureTable() {
    return pw.Table(
      border: const pw.TableBorder(
        left: pw.BorderSide(color: PdfColors.black, width: 0.9),
        right: pw.BorderSide(color: PdfColors.black, width: 0.9),
        bottom: pw.BorderSide(color: PdfColors.black, width: 0.9),
        verticalInside: pw.BorderSide(color: PdfColors.black, width: 0.9),
      ),
      columnWidths: const {
        0: pw.FlexColumnWidth(1.5),
        1: pw.FlexColumnWidth(2.5),
        2: pw.FlexColumnWidth(1.5),
        3: pw.FlexColumnWidth(2.5),
      },
      children: [
        pw.TableRow(
          children: [
            _signatureCell('التاريخ    /    /'),
            _signatureCell('(                    )\nمراجعة : مدير النظم المتكاملة'),
            _signatureCell('التاريخ    /    /'),
            _signatureCell('(                    )\nإعداد : فريق المراجعة'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _signatureCell(String text) {
    return pw.Container(
      height: 44,
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      alignment: pw.Alignment.center,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 8.5,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.black,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _checkMarkPainter({PdfColor color = PdfColors.black}) {
    return pw.CustomPaint(
      size: const PdfPoint(9, 9),
      painter: (canvas, size) {
        canvas
          ..setStrokeColor(color)
          ..setLineWidth(1.5)
          ..moveTo(1.5, size.y * 0.45)
          ..lineTo(size.x * 0.42, 1.5)
          ..lineTo(size.x - 1, size.y - 1.5)
          ..strokePath();
      },
    );
  }

  static pw.Widget _crossMarkPainter({PdfColor color = PdfColors.black}) {
    return pw.CustomPaint(
      size: const PdfPoint(8, 8),
      painter: (canvas, size) {
        canvas
          ..setStrokeColor(color)
          ..setLineWidth(1.5)
          ..moveTo(1.5, 1.5)
          ..lineTo(size.x - 1.5, size.y - 1.5)
          ..moveTo(size.x - 1.5, 1.5)
          ..lineTo(1.5, size.y - 1.5)
          ..strokePath();
      },
    );
  }

  static pw.Widget _headerCell(String text) {
    return pw.Container(
      height: 36,
      padding: const pw.EdgeInsets.symmetric(horizontal: 6),
      alignment: pw.Alignment.center,
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9.5,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.black,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _dataCell(
    String text, {
    pw.TextAlign align = pw.TextAlign.right,
  }) {
    return pw.Container(
      constraints: const pw.BoxConstraints(minHeight: 24),
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      alignment: align == pw.TextAlign.center
          ? pw.Alignment.center
          : pw.Alignment.centerRight,
      child: pw.Text(
        text,
        style: const pw.TextStyle(
          fontSize: 9,
          color: PdfColors.black,
        ),
        textAlign: align,
      ),
    );
  }

  static pw.Widget _buildChecklistFooter(AuditEntity audit, pw.Context context) {
    final actualDateText =
        audit.actualDate.isEmpty ? '..... / ..... / .....' : audit.actualDate;

    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 10),
      child: pw.Column(
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'التاريخ الفعلي للمراجعة : $actualDateText',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.black),
              ),
              pw.Text(
                'توقيع المراجع : ....................',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.black),
              ),
              pw.Text(
                'توقيع رئيس الفريق للمراجعة : ....................',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.black),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.Text(
              'صفحة ${context.pageNumber} من ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.black),
            ),
          ),
        ],
      ),
    );
  }
}

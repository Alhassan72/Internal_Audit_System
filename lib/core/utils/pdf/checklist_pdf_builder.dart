import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../features/List_of_questions/domain/entities/audit_entity.dart';
import '../../../features/List_of_questions/domain/entities/question_item_entity.dart';
import '../../strings/app_strings.dart';
import 'pdf_shared_widgets.dart';

class ChecklistPdfBuilder {
  ChecklistPdfBuilder._();

  static Future<Uint8List> build({
    required pw.ThemeData theme,
    required AuditEntity audit,
    required List<QuestionItemEntity> items,
    Uint8List? logoBytes,
  }) async {
    final doc = pw.Document(theme: theme);
    const minRows = 16;
    final paddedItems = <QuestionItemEntity?>[
      ...items,
      if (items.length < minRows)
        ...List<QuestionItemEntity?>.filled(minRows - items.length, null),
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        textDirection: pw.TextDirection.rtl,
        header: (_) => _buildHeader(audit, logoBytes),
        footer: (ctx) => _buildFooter(audit, ctx),
        build: (_) => [_buildDataTable(paddedItems)],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildHeader(AuditEntity audit, Uint8List? logoBytes) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        PdfSharedWidgets.buildOfficialFormHeader(
          formCode: AppStrings.formCode,
          dated: AppStrings.formDated,
          retention: AppStrings.formRetention,
          logoBytes: logoBytes,
        ),
        pw.SizedBox(height: 8),
        pw.Center(
          child: pw.Text(
            'قائمة الأسئلة',
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              decoration: pw.TextDecoration.underline,
              color: PdfSharedWidgets.maroon,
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
        _buildTableHeader(),
      ],
    );
  }

  static pw.Widget _buildTableHeader() {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.black, width: 0.9),
      columnWidths: const {
        0: pw.FlexColumnWidth(3.3),
        1: pw.FlexColumnWidth(1.3),
        2: pw.FlexColumnWidth(3.5),
        3: pw.FlexColumnWidth(0.9),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _headerCell('الدليل المادي'),
            _complianceHeaderCell(),
            _headerCell('المتطلبات'),
            _headerCell('رقم البند'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _complianceHeaderCell() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Container(
          height: 18,
          alignment: pw.Alignment.center,
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(color: PdfColors.black, width: 0.9),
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
            verticalInside: pw.BorderSide(color: PdfColors.black, width: 0.9),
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
                  child: PdfSharedWidgets.crossMarkPainter(),
                ),
                pw.Container(
                  height: 18,
                  alignment: pw.Alignment.center,
                  child: PdfSharedWidgets.checkMarkPainter(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildDataTable(List<QuestionItemEntity?> rows) {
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
        0: pw.FlexColumnWidth(3.3),
        1: pw.FlexColumnWidth(0.65),
        2: pw.FlexColumnWidth(0.65),
        3: pw.FlexColumnWidth(3.5),
        4: pw.FlexColumnWidth(0.9),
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
                    ? PdfSharedWidgets.crossMarkPainter()
                    : pw.SizedBox(),
              ),
              pw.Container(
                constraints: const pw.BoxConstraints(minHeight: 24),
                alignment: pw.Alignment.center,
                child: item?.isCompliant == true
                    ? PdfSharedWidgets.checkMarkPainter()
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
        style: const pw.TextStyle(fontSize: 9, color: PdfColors.black),
        textAlign: align,
      ),
    );
  }

  static pw.Widget _buildFooter(AuditEntity audit, pw.Context context) {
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

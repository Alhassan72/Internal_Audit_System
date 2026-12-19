import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../features/Corrective_Action/domain/entities/corrective_action_entity.dart';
import '../../strings/app_strings.dart';
import 'pdf_shared_widgets.dart';

class CorrectiveActionsLogPdfBuilder {
  CorrectiveActionsLogPdfBuilder._();

  static Future<Uint8List> build({
    required pw.ThemeData theme,
    required List<CorrectiveActionEntity> requests,
    Uint8List? logoBytes,
  }) async {
    final doc = pw.Document(theme: theme);

    const minRows = 12;
    final padded = <CorrectiveActionEntity?>[
      ...requests,
      if (requests.length < minRows)
        ...List<CorrectiveActionEntity?>.filled(
          minRows - requests.length,
          null,
        ),
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        textDirection: pw.TextDirection.rtl,
        header: (_) => _buildHeader(logoBytes),
        build: (_) => [_buildDataTable(padded)],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildHeader(Uint8List? logoBytes) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        PdfSharedWidgets.buildOfficialFormHeader(
          formCode: 'QSE:03 / F:02',
          dated: AppStrings.formDated,
          retention: 'Updated',
          logoBytes: logoBytes,
        ),
        pw.SizedBox(height: 8),
        pw.Center(
          child: pw.Text(
            'سجل متابعة طلبات الأعمال التصحيحية',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              decoration: pw.TextDecoration.underline,
              color: PdfSharedWidgets.maroon,
            ),
          ),
        ),
        pw.SizedBox(height: 8),
        _buildTableHeader(),
      ],
    );
  }

  static pw.Widget _buildTableHeader() {
    // Left -> Right order for RTL visual layout (رقم الطلب on far RIGHT):
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.black, width: 0.9),
      columnWidths: const {
        0: pw.FlexColumnWidth(1.4), // ملاحظات
        1: pw.FlexColumnWidth(1.1), // تاريخ غلق الطلب
        2: pw.FlexColumnWidth(2.0), // تاريخ المتابعة (الثانية | الأولى)
        3: pw.FlexColumnWidth(1.2), // التاريخ المخطط للتنفيذ
        4: pw.FlexColumnWidth(1.4), // مسئول الحل
        5: pw.FlexColumnWidth(2.8), // ملخص الموضوع
        6: pw.FlexColumnWidth(1.1), // تاريخ الطلب
        7: pw.FlexColumnWidth(0.9), // رقم الطلب
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _hCell('ملاحظات'),
            _hCell('تاريخ غلق\nالطلب'),
            _followupHeaderCell(),
            _hCell('التاريخ المخطط\nللتنفيذ'),
            _hCell('مسئول الحل'),
            _hCell('ملخص الموضوع'),
            _hCell('تاريخ الطلب'),
            _hCell('رقم\nالطلب'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _followupHeaderCell() {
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
            'تاريخ المتابعة',
            style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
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
                  child: pw.Text(
                    'الثانية',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Container(
                  height: 18,
                  alignment: pw.Alignment.center,
                  child: pw.Text(
                    'الأولى',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildDataTable(List<CorrectiveActionEntity?> rows) {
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
        0: pw.FlexColumnWidth(1.4), // ملاحظات
        1: pw.FlexColumnWidth(1.1), // تاريخ غلق الطلب
        2: pw.FlexColumnWidth(1.0), // الثانية
        3: pw.FlexColumnWidth(1.0), // الأولى
        4: pw.FlexColumnWidth(1.2), // التاريخ المخطط للتنفيذ
        5: pw.FlexColumnWidth(1.4), // مسئول الحل
        6: pw.FlexColumnWidth(2.8), // ملخص الموضوع
        7: pw.FlexColumnWidth(1.1), // تاريخ الطلب
        8: pw.FlexColumnWidth(0.9), // رقم الطلب
      },
      children: [
        for (final r in rows)
          pw.TableRow(
            children: [
              _dCell(
                r == null
                    ? ''
                    : (r.notes.isNotEmpty
                        ? r.notes
                        : (r.isClosed ? 'مغلق' : 'مفتوح')),
                align: pw.TextAlign.center,
              ),
              _dCell(r?.closingDate ?? '', align: pw.TextAlign.center),
              _dCell(r?.followupDate2 ?? '', align: pw.TextAlign.center),
              _dCell(r?.followupDate1 ?? '', align: pw.TextAlign.center),
              _dCell(r?.expectedDate ?? '', align: pw.TextAlign.center),
              _dCell(r?.responsiblePerson ?? ''),
              _dCell(r?.nonConformityDescription ?? ''),
              _dCell(r?.requestDate ?? '', align: pw.TextAlign.center),
              _dCell(r?.requestNumber ?? '', align: pw.TextAlign.center),
            ],
          ),
      ],
    );
  }

  static pw.Widget _hCell(String text) {
    return pw.Container(
      height: 36,
      padding: const pw.EdgeInsets.symmetric(horizontal: 4),
      alignment: pw.Alignment.center,
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _dCell(
    String text, {
    pw.TextAlign align = pw.TextAlign.right,
  }) {
    return pw.Container(
      constraints: const pw.BoxConstraints(minHeight: 24),
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      alignment: align == pw.TextAlign.center
          ? pw.Alignment.center
          : pw.Alignment.centerRight,
      child: pw.Text(
        text,
        style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.black),
        textAlign: align,
      ),
    );
  }
}

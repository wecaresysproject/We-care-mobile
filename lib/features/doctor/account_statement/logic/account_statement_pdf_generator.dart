import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:we_care/core/global/Helpers/functions.dart';
import 'package:we_care/features/doctor/account_statement/data/models/account_statement_model.dart';
import 'package:we_care/features/online_doctor/data/models/booking_model.dart';

/// The "تحميل" button of "كشوف الحساب": one A4 PDF with the month's totals
/// and every booking row, so the doctor can keep or send it.
class AccountStatementPdfGenerator {
  const AccountStatementPdfGenerator();

  static const _navy = PdfColor.fromInt(0xFF1B2B4B);
  static const _teal = PdfColor.fromInt(0xFF1F7A68);
  static const _amber = PdfColor.fromInt(0xFF8A5A12);
  static const _headerBackground = PdfColor.fromInt(0xFFEEF2F6);
  static const _border = PdfColors.grey300;

  static final _amount = NumberFormat('#,##0.##', 'en');

  Future<Uint8List> build(
    AccountStatementModel statement, {
    required int month,
    required int year,
  }) async {
    final regular =
        pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-Regular.ttf'));
    final bold =
        pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-Bold.ttf'));
    final currency = currencyLabel(statement.currency);
    final period = "${arabicMonthName(month)} $year";

    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        maxPages: 50,
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(28),
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: regular, bold: bold),
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerLeft,
          child: pw.Text(
            "${context.pageNumber} / ${context.pagesCount}",
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ),
        build: (context) => [
          pw.Text(
            "كشف الحساب",
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          if (statement.displayDoctorName.isNotEmpty)
            pw.Text(
              sanitizeTextForPdf(statement.displayDoctorName),
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
            ),
          pw.Text(
            period,
            style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 16),
          pw.Row(
            children: [
              _summary("عدد الحجوزات", "${statement.bookingsCount}", "حجز"),
              _summary("قيمة الحجوزات",
                  _amount.format(statement.bookingsValue), currency),
              _summary("المحول على الحساب",
                  _amount.format(statement.transferredAmount), currency,
                  color: _teal),
              _summary(
                  "المستحق", _amount.format(statement.dueAmount), currency,
                  color: _amber),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            "تفاصيل الحجوزات",
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 8),
          if (statement.bookings.isEmpty)
            pw.Text("لا توجد حجوزات فى هذا الشهر")
          else
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: _border, width: 0.6),
              headerDecoration: const pw.BoxDecoration(color: _headerBackground),
              headerStyle: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
              cellStyle: const pw.TextStyle(fontSize: 10),
              cellAlignment: pw.Alignment.center,
              headerAlignment: pw.Alignment.center,
              cellPadding:
                  const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 5),
              headers: const [
                "التاريخ",
                "اسم المريض",
                "قيمة الكشف",
                "المحول على الحساب",
                "المستحق",
                "وسيلة السداد",
              ],
              data: [
                for (final booking in statement.bookings)
                  [
                    booking.shortDateLabel,
                    sanitizeTextForPdf(booking.patientName),
                    _amount.format(booking.consultationFee),
                    _amount.format(booking.transferredAmount),
                    _amount.format(booking.dueAmount),
                    booking.paymentMethod.label,
                  ],
              ],
            ),
        ],
      ),
    );
    return document.save();
  }

  pw.Widget _summary(
    String title,
    String value,
    String unit, {
    PdfColor color = _navy,
  }) =>
      pw.Expanded(
        child: pw.Container(
          margin: const pw.EdgeInsets.symmetric(horizontal: 4),
          padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: _border),
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Column(
            children: [
              pw.Text(
                title,
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                value,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: color,
                ),
              ),
              pw.Text(
                unit,
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
            ],
          ),
        ),
      );
}

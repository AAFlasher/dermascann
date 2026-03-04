import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/lesion.dart';
import '../models/risk_level.dart';

class ExportService {
  static Future<void> exportLesionsToPdf(List<Lesion> lesions) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (context) => pw.Column(
          children: [
            pw.Text('DermaScann AI - Medical Report',
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
            pw.Divider(thickness: 2, color: PdfColors.blue900),
            pw.SizedBox(height: 20),
          ],
        ),
        build: (context) {
          return [
            pw.Text('Patient: Ahmed Al-Rashid', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.Text('Report Date: ${DateTime.now().toString().split(' ')[0]}', style: const pw.TextStyle(fontSize: 12)),
            pw.SizedBox(height: 30),
            pw.Text('Tracked Lesions Summary', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            ...lesions.map((l) => _buildLesionEntry(l)),
          ];
        },
        footer: (context) => pw.Column(
          children: [
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('DermaScann AI Report', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
                pw.Text('Page ${context.pageNumber} of ${context.pagesCount}',
                    style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
              ],
            ),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'DermaScann_Report_${DateTime.now().millisecondsSinceEpoch}.pdf');
  }

  static pw.Widget _buildLesionEntry(Lesion lesion) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(lesion.name, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.Text('Risk: ${lesion.latestRisk.name.toUpperCase()}',
                  style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: _getRiskColor(lesion.latestRisk))),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Text('Location: ${lesion.bodyLocation}', style: const pw.TextStyle(fontSize: 12)),
          pw.Text('Last Scan: ${lesion.lastScan.toString().split(' ')[0]}',
              style: const pw.TextStyle(fontSize: 12)),
          pw.SizedBox(height: 8),
          pw.Text('Notes: ${lesion.notes.isNotEmpty ? lesion.notes : 'No notes provided.'}',
              style: pw.TextStyle(fontSize: 11, fontStyle: pw.FontStyle.italic)),
        ],
      ),
    );
  }

  static PdfColor _getRiskColor(RiskLevel risk) {
    switch (risk) {
      case RiskLevel.low:
        return PdfColors.green700;
      case RiskLevel.medium:
        return PdfColors.orange700;
      case RiskLevel.high:
        return PdfColors.red700;
    }
  }
}

import 'dart:convert';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../../features/data/finance_provider.dart';
import '../../features/domain/entities.dart';

class ExportService {
  static Future<void> exportToPdf(FinanceState state) async {
    final doc = pw.Document();
    final formatter = state.currencyFormatter;
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('UFinance - Reporte Financiero', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                pw.Text(DateFormat('dd/MM/yyyy').format(DateTime.now()), style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                _pdfStat('Ingresos', formatter.format(state.totalIncome), PdfColors.green700),
                _pdfStat('Gastos', formatter.format(state.totalExpenses), PdfColors.red700),
                _pdfStat('Disponible', formatter.format(state.currentBalance), PdfColors.blue700),
                _pdfStat('Presupuesto', formatter.format(state.monthlyBudget), PdfColors.purple700),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Text('Movimientos (${state.transactions.length})', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          if (state.transactions.isEmpty)
            pw.Text('No hay movimientos registrados.', style: const pw.TextStyle(color: PdfColors.grey600))
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo700),
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              headers: ['Fecha', 'Título', 'Categoría', 'Tipo', 'Monto'],
              data: state.transactions.map((t) {
                final isInc = t.type == TransactionType.income;
                return [
                  dateFmt.format(t.date),
                  t.title,
                  t.categoryName,
                  isInc ? 'Ingreso' : 'Gasto',
                  '${isInc ? '+' : '-'}${formatter.format(t.amount)}',
                ];
              }).toList(),
            ),
        ],
      ),
    );

    final bytes = await doc.save();
    await Printing.sharePdf(bytes: bytes, filename: 'UFinance_Reporte.pdf');
  }

  static pw.Widget _pdfStat(String label, String value, PdfColor color) {
    return pw.Column(
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        pw.SizedBox(height: 4),
        pw.Text(value, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: color)),
      ],
    );
  }

  static Future<void> exportToExcelCsv(FinanceState state) async {
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm');
    final buffer = StringBuffer();
    // BOM UTF-8 para que Excel abra acentos y símbolos correctamente
    buffer.write('\uFEFF');
    buffer.writeln('Fecha;Titulo;Categoria;Tipo;Monto;Moneda');

    for (final t in state.transactions) {
      final isInc = t.type == TransactionType.income;
      final safeTitle = t.title.replaceAll(';', ',').replaceAll('\n', ' ');
      final safeCat = t.categoryName.replaceAll(';', ',');
      buffer.writeln(
        '${dateFmt.format(t.date)};$safeTitle;$safeCat;${isInc ? 'Ingreso' : 'Gasto'};${t.amount.toStringAsFixed(state.selectedCurrency.decimalDigits)};${state.selectedCurrency.code}',
      );
    }

    final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
    final file = XFile.fromData(
      bytes,
      name: 'UFinance_Movimientos.csv',
      mimeType: 'text/csv',
    );
    await Share.shareXFiles([file], text: 'Reporte de movimientos UFinance');
  }
}

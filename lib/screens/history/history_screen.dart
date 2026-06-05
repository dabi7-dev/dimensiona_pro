import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_data_provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l       = AppLocalizations.of(context)!;
    final data    = context.watch<AppDataProvider>();
    final budgets = data.budgets;

    return Scaffold(
      appBar: AppBar(title: Text(l.history)),
      body: budgets.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 64, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(l.noCalculations, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: budgets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) => _BudgetCard(budget: budgets[i]),
            ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final BudgetModel budget;
  const _BudgetCard({required this.budget});

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.receipt_long, color: AppTheme.primaryColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(budget.projectName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text('${budget.calculationType}  •  ${_formatDate(budget.createdAt)}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ]),
              ),
              Text('\$${budget.totalCost.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor, fontSize: 16)),
            ]),

            if (budget.notes != null && budget.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('${l.notes}: ${budget.notes}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],

            const SizedBox(height: 12),
            ...budget.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    const Icon(Icons.circle, size: 6, color: Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(child: Text('${item.materialName}  ${item.quantity.toStringAsFixed(2)} ${item.unit}',
                        style: const TextStyle(fontSize: 12))),
                    Text('\$${item.total.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ]),
                )),

            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                  label: Text(l.delete, style: const TextStyle(color: Colors.red)),
                  onPressed: () => _confirmDelete(context),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  icon: const Icon(Icons.picture_as_pdf, size: 18),
                  label: Text(l.exportPdf),
                  onPressed: () => _exportPdf(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.delete),
        content: const Text('¿Estás seguro de que deseas eliminarlo?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: Text(l.delete, style: const TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      context.read<AppDataProvider>().deleteBudget(budget.id);
    }
  }

  Future<void> _exportPdf(BuildContext context) async {
    try {
      final pdfBytes = await PdfService.generateBudgetPdf(budget);
      if (context.mounted) {
        await Navigator.push(context, MaterialPageRoute(
          builder: (_) => PdfPreviewScreen(
            pdfBytes: pdfBytes,
            fileName: '${budget.projectName.replaceAll(' ', '_')}.pdf',
          ),
        ));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al generar PDF: $e'), backgroundColor: AppTheme.errorColor),
        );
      }
    }
  }
}

class PdfService {
  static Future<Uint8List> generateBudgetPdf(BudgetModel budget) async {
    final pdf          = pw.Document();
    final primaryColor = PdfColor.fromHex('#E65100');
    final greyColor    = PdfColor.fromHex('#757575');
    final lightGrey    = PdfColor.fromHex('#F5F5F5');

    String formatDate(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: primaryColor,
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                  pw.Text('DimensionaPro',
                      style: pw.TextStyle(color: PdfColors.white, fontSize: 22, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Calculadora de Materiales',
                      style: pw.TextStyle(color: PdfColor.fromHex('#B3FFFFFF'), fontSize: 11)),
                ]),
                pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                  pw.Text('PRESUPUESTO',
                      style: pw.TextStyle(color: PdfColors.white, fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.Text(formatDate(budget.createdAt),
                      style: pw.TextStyle(color: PdfColor.fromHex('#B3FFFFFF'), fontSize: 11)),
                ]),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(color: lightGrey, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6))),
            child: pw.Row(children: [
              pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text('Proyecto', style: pw.TextStyle(color: greyColor, fontSize: 10)),
                pw.Text(budget.projectName, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              ])),
              pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                pw.Text('Tipo de cálculo', style: pw.TextStyle(color: greyColor, fontSize: 10)),
                pw.Text(budget.calculationType, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
              ]),
            ]),
          ),
          pw.SizedBox(height: 20),
          pw.Text('Desglose de Materiales', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColor.fromHex('#E0E0E0'), width: 0.5),
            columnWidths: {
              0: const pw.FlexColumnWidth(3),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: primaryColor),
                children: [
                  _tableHeader('Material'), _tableHeader('Cantidad'),
                  _tableHeader('P. Unitario'), _tableHeader('Subtotal'),
                ],
              ),
              ...budget.items.asMap().entries.map((e) {
                final even = e.key % 2 == 0;
                final item = e.value;
                return pw.TableRow(
                  decoration: pw.BoxDecoration(color: even ? PdfColors.white : lightGrey),
                  children: [
                    _tableCell(item.materialName),
                    _tableCell('${item.quantity.toStringAsFixed(2)} ${item.unit}'),
                    _tableCell('\$${item.unitPrice.toStringAsFixed(2)}'),
                    _tableCell('\$${item.total.toStringAsFixed(2)}', bold: true),
                  ],
                );
              }),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: pw.BoxDecoration(color: primaryColor, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6))),
              child: pw.Row(children: [
                pw.Text('TOTAL ESTIMADO:  ',
                    style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 13)),
                pw.Text('\$${budget.totalCost.toStringAsFixed(2)}',
                    style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 16)),
              ]),
            ),
          ),
          if (budget.notes != null && budget.notes!.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColor.fromHex('#E0E0E0'), width: 0.5),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6))),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text('Notas:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                pw.SizedBox(height: 4),
                pw.Text(budget.notes!, style: pw.TextStyle(fontSize: 11)),
              ]),
            ),
          ],
          pw.SizedBox(height: 24),
          pw.Divider(color: PdfColor.fromHex('#E0E0E0')),
          pw.SizedBox(height: 8),
          pw.Text('Generado con DimensionaPro  •  Los precios son estimados y pueden variar.',
              style: pw.TextStyle(color: greyColor, fontSize: 9)),
        ],
      ),
    );
    return Uint8List.fromList(await pdf.save());
  }

  static pw.Widget _tableHeader(String text) => pw.Padding(
        padding: const pw.EdgeInsets.all(8),
        child: pw.Text(text, style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10)),
      );

  static pw.Widget _tableCell(String text, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.all(8),
        child: pw.Text(text, style: pw.TextStyle(fontSize: 10, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      );
}

class PdfPreviewScreen extends StatelessWidget {
  final Uint8List pdfBytes;
  final String fileName;
  const PdfPreviewScreen({super.key, required this.pdfBytes, required this.fileName});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vista previa PDF'),
        actions: [
          IconButton(icon: const Icon(Icons.share), tooltip: l.exportPdf, onPressed: () => _share()),
        ],
      ),
      body: PdfPreview(
        build: (format) async => pdfBytes,
        allowPrinting: true,
        allowSharing: true,
        canChangeOrientation: false,
        canChangePageFormat: false,
        pdfFileName: fileName,
      ),
    );
  }

  Future<void> _share() async {
    final dir  = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(pdfBytes);
    await Share.shareXFiles([XFile(file.path)], text: 'Presupuesto de materiales');
  }
}

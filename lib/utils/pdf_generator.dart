import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../modelos/telefono_modelo.dart';

class PdfGenerator {
  static Future<void> verRecibo(Telefono t) async {
    final doc = await _generarDocumento(t);
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => doc.save());
  }

  static Future<void> enviarRecibo(Telefono t) async {
    final doc = await _generarDocumento(t);
    await Printing.sharePdf(bytes: await doc.save(), filename: 'recibo_${t.modelo}.pdf');
  }

  static Future<pw.Document> _generarDocumento(Telefono t) async {
    final doc = pw.Document();
    final moneda = NumberFormat.simpleCurrency();
    final fecha = DateFormat('dd/MM/yyyy').format(DateTime.now());

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(level: 0, child: pw.Text("COMPROBANTE DE VENTA", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold))),
              pw.SizedBox(height: 20),
              pw.Text("Fecha: $fecha"),
              pw.Divider(),
              pw.SizedBox(height: 20),
              pw.Text("Detalles del Equipo:", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              _filaPDF("Modelo", t.modelo),
              _filaPDF("Capacidad", t.almacenamiento),
              _filaPDF("Batería", "${t.porcentajeBateria}%"),
              _filaPDF("ID", t.id.substring(0, 8).toUpperCase()),
              pw.SizedBox(height: 40),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("TOTAL PAGADO", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                  pw.Text(moneda.format(t.precioVentaFinal ?? 0), style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                ]
              ),
              pw.SizedBox(height: 50),
              pw.Center(child: pw.Text("Gracias por su compra!", style: pw.TextStyle(color: PdfColors.grey)))
            ],
          );
        },
      ),
    );
    return doc;
  }

  static pw.Widget _filaPDF(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(color: PdfColors.grey700)),
          pw.Text(value, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }
}
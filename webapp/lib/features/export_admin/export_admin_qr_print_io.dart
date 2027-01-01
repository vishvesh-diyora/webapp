import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Native Android / iOS / desktop print dialog for the admin QR code.
Future<void> printExportAdminQrCode({
  required Uint8List pngBytes,
  required String caption,
}) async {
  final image = pw.MemoryImage(pngBytes);
  await Printing.layoutPdf(
    name: 'QR code',
    onLayout: (PdfPageFormat format) async {
      final doc = pw.Document();
      doc.addPage(
        pw.Page(
          pageFormat: format,
          build: (context) {
            return pw.Center(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Image(image, width: 240, height: 240),
                  if (caption.trim().isNotEmpty) ...[
                    pw.SizedBox(height: 18),
                    pw.SizedBox(
                      width: 360,
                      child: pw.Text(
                        caption,
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      );
      return doc.save();
    },
  );
}

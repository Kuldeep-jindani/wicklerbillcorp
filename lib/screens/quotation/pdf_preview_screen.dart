import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

class PdfPreviewScreen extends StatelessWidget {
  final String quotationNumber;
  final Future<Uint8List> Function() buildPdf; // Function to generate PDF

  const PdfPreviewScreen({
    super.key,
    required this.quotationNumber,
    required this.buildPdf,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Preview $quotationNumber'),
      ),
      body: PdfPreview(
        build: (format) => buildPdf(),
        canChangeOrientation: false,
        canDebug: false,
        allowSharing: true,
        allowPrinting: true,
        pdfFileName: 'Quotation_$quotationNumber.pdf',
      ),
    );
  }
}

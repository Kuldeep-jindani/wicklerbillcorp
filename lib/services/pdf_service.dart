import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/quotation.dart';
import '../models/seller_profile.dart';

class PdfService {
  Future<Uint8List> generateQuotationPdf(Quotation quotation, SellerProfile sellerProfile) async {
    final pdf = pw.Document();

    // Use standard fonts for offline capability
  /*  final font = pw.Font.helvetica();
    final fontBold = pw.Font.helveticaBold();*/

    final font = pw.Font.ttf(
      await rootBundle.load("assets/fonts/roboto_regular.ttf"),
    );
    final fontBold = pw.Font.ttf(
      await rootBundle.load("assets/fonts/roboto_bold.ttf"),
    );


    // ... inside class
    pw.MemoryImage? logoImage;
    if (sellerProfile.logoPath != null && sellerProfile.logoPath!.isNotEmpty) {
      try {
        final imageFile = File(sellerProfile.logoPath!);
        if (await imageFile.exists()) {
          final imageBytes = await imageFile.readAsBytes();
          logoImage = pw.MemoryImage(imageBytes);
        }
      } catch (e) {
        print('Error loading logo for PDF: \$e');
      }
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(
          base: font,
          bold: fontBold,
        ),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(quotation, sellerProfile, logoImage),
              pw.SizedBox(height: 20),
              _buildCustomerInfo(quotation),
              pw.SizedBox(height: 20),
              _buildItemsTable(quotation),
              pw.SizedBox(height: 20),
              _buildTotals(quotation, sellerProfile.currencySymbol),
              pw.Spacer(),
              _buildFooter(quotation, sellerProfile),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildHeader(Quotation quotation, SellerProfile seller, pw.MemoryImage? logoImage) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            if (logoImage != null)
              pw.Container(
                width: 60,
                height: 60,
                margin: const pw.EdgeInsets.only(right: 10),
                child: pw.Image(logoImage),
              ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(seller.businessName, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                pw.Text(seller.address),
                pw.Text(seller.mobileNumber),
                if (seller.email != null) pw.Text(seller.email!),
              ],
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('QUOTATION', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
            pw.Text('No: ${quotation.quotationNumber}'),
            pw.Text('Date: ${quotation.date.toString().split(' ')[0]}'), // Simple date format
          ],
        ),
      ],
    );
  }

  pw.Widget _buildCustomerInfo(Quotation quotation) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      padding: const pw.EdgeInsets.all(10),
      width: double.infinity,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('To:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(quotation.customerShopName, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.Text(quotation.customerName),
          // Address would be here if available in flattened model or fetched
        ],
      ),
    );
  }

  pw.Widget _buildItemsTable(Quotation quotation) {
    return pw.TableHelper.fromTextArray(
      headers: ['Item', 'Qty', 'Unit Price', 'Total'],
      data: quotation.items.map((item) {
        return [
          item.productName,
          item.quantity.toString(),
          item.unitPrice.toStringAsFixed(2),
          item.lineTotal.toStringAsFixed(2),
        ];
      }).toList(),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
      rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
      cellAlignment: pw.Alignment.centerLeft,
      cellAlignments: {
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
      },
    );
  }

  pw.Widget _buildTotals(Quotation quotation, String currency) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 200,
          child: pw.Column(
            children: [
              _buildTotalRow('Subtotal', quotation.subTotal, currency),
              if (quotation.discountAmount > 0)
                _buildTotalRow('Discount', -quotation.discountAmount, currency),
              pw.Divider(),
              _buildTotalRow('Total', quotation.finalTotal, currency, isBold: true),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _buildTotalRow(String label, double value, String currency, {bool isBold = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: isBold ? pw.TextStyle(fontWeight: pw.FontWeight.bold) : null),
        pw.Text('$currency ${value.toStringAsFixed(2)}', style: isBold ? pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14) : null),
      ],
    );
  }

  pw.Widget _buildFooter(Quotation quotation, SellerProfile seller) {
    return pw.Column(
      children: [
        if (quotation.notes != null && quotation.notes!.isNotEmpty)
          pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.Text('Notes: ${quotation.notes}', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
          ),
        pw.SizedBox(height: 10),
        pw.Divider(),
        pw.Center(
          child: pw.Text('Thank you for your business!', style: const pw.TextStyle(fontSize: 12, color: PdfColors.blue700)),
        ),
      ],
    );
  }
}

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/quotation.dart';
import '../models/seller_profile.dart';
import '../models/customer.dart';

class PdfService {
  Future<Uint8List> generateQuotationPdf(Quotation quotation, SellerProfile sellerProfile, {Customer? customer, bool includeGst = true}) async {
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
              _buildCustomerInfo(quotation, customer),
              pw.SizedBox(height: 20),
              _buildItemsTable(quotation, includeGst: includeGst),
              pw.SizedBox(height: 20),
              _buildTotals(quotation, sellerProfile.currencySymbol, includeGst: includeGst),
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
                if (seller.tagline != null && seller.tagline!.isNotEmpty)
                  pw.Text(seller.tagline!, style: pw.TextStyle(fontSize: 12, fontStyle: pw.FontStyle.italic, color: PdfColors.grey700)),
                pw.Text(seller.address),
                pw.Text(seller.mobileNumber),
                if (seller.email != null && seller.email!.isNotEmpty) pw.Text(seller.email!),
                if (seller.gstin != null && seller.gstin!.isNotEmpty) pw.Text('GSTIN: ${seller.gstin!}'),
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

  pw.Widget _buildCustomerInfo(Quotation quotation, Customer? customer) {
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
          pw.Text('Contact: ${quotation.customerName}'),
          if (customer != null) ...[
            pw.SizedBox(height: 4),
            if (customer.address.isNotEmpty) pw.Text(customer.address),
            if (customer.city != null && customer.city!.isNotEmpty) pw.Text('${customer.city!}${customer.state != null ? ', ${customer.state!}' : ''}'),
            if (customer.country != null && customer.country!.isNotEmpty) pw.Text(customer.country!),
            pw.SizedBox(height: 4),
            if (customer.mobileNumber.isNotEmpty) pw.Text('Phone: ${customer.mobileNumber}'),
            if (customer.email != null && customer.email!.isNotEmpty) pw.Text('Email: ${customer.email!}'),
            if (customer.gstin != null && customer.gstin!.isNotEmpty) pw.Text('GSTIN: ${customer.gstin!}'),
          ],
        ],
      ),
    );
  }

  pw.Widget _buildItemsTable(Quotation quotation, {required bool includeGst}) {
    // Dynamically build headers and data based on includeGst
    final headers = ['Item', 'HSN/SAC', 'Qty', 'Unit Price'];
    if (includeGst) {
      headers.addAll(['GST %', 'GST Amt']);
    }
    headers.add('Total');

    final data = quotation.items.map((item) {
      // Build complex Item column with optional description
      final itemBlock = pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(item.productName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          if (item.description != null && item.description!.isNotEmpty)
            pw.Text(item.description!, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
        ]
      );

      final qtyBlock = '${item.quantity}${item.unit != null && item.unit!.isNotEmpty ? ' ${item.unit}' : ''}';
      
      final row = [
        itemBlock,
        item.hsnSac ?? '-',
        qtyBlock,
        item.unitPrice.toStringAsFixed(2),
      ];

      if (includeGst) {
        row.addAll([
          '${item.gstPercentage.toStringAsFixed(1)}%',
          item.gstAmount.toStringAsFixed(2),
        ]);
      }
      
      final dynamic lineTotal = includeGst ? item.lineTotal : (item.unitPrice * item.quantity);
      row.add(lineTotal.toStringAsFixed(2));

      return row;
    }).toList();

    // Define alignments dynamically
    final cellAlignments = <int, pw.Alignment>{
      0: pw.Alignment.centerLeft,
      1: pw.Alignment.centerLeft,
      2: pw.Alignment.centerRight,
      3: pw.Alignment.centerRight,
    };
    
    int indexCounter = 4;
    if (includeGst) {
      cellAlignments[indexCounter++] = pw.Alignment.centerRight;
      cellAlignments[indexCounter++] = pw.Alignment.centerRight;
    }
    cellAlignments[indexCounter] = pw.Alignment.centerRight;

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
      rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
      cellAlignment: pw.Alignment.centerLeft,
      cellAlignments: cellAlignments,
    );
  }

  pw.Widget _buildTotals(Quotation quotation, String currency, {required bool includeGst}) {
    final subTotal = includeGst ? quotation.subTotal : quotation.items.fold(0.0, (sum, item) => sum + (item.unitPrice * item.quantity));
    final finalTotal = includeGst ? quotation.finalTotal : (subTotal - quotation.discountAmount);

    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 200,
          child: pw.Column(
            children: [
              _buildTotalRow('Subtotal', subTotal, currency),
              if (includeGst && quotation.totalGstAmount > 0)
                _buildTotalRow('Total GST', quotation.totalGstAmount, currency),
              if (quotation.discountAmount > 0)
                _buildTotalRow('Discount', -quotation.discountAmount, currency),
              pw.Divider(),
              _buildTotalRow('Total', finalTotal, currency, isBold: true),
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

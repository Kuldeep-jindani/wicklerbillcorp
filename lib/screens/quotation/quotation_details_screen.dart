import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/quotation.dart';
import '../../services/storage_service.dart';
import '../../services/pdf_service.dart';
import 'pdf_preview_screen.dart';
import 'create_quotation_screen.dart';

class QuotationDetailsScreen extends StatelessWidget {
  final Quotation quotation;

  const QuotationDetailsScreen({super.key, required this.quotation});

  void _openPdf(BuildContext context) async {
    final storageService = Provider.of<StorageService>(context, listen: false);
    final sellerProfile = storageService.getSellerProfile();

    if (sellerProfile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seller profile missing. Cannot generate PDF.')),
      );
      return;
    }

    // Try to find the matching customer for more details on the PDF
    final customers = storageService.customerBox.values.where((c) => c.shopName == quotation.customerName || c.shopName == quotation.customerShopName).toList();
    final customer = customers.isNotEmpty ? customers.first : null;

    final pdfService = PdfService();
    // We pass a function to generate the PDF so PdfPreview can call it
    // Note: PdfPreview expects Future<Uint8List> Function(PdfPageFormat)
    // But our service generates independently of format for now (A4 hardcoded)
    
    // Show Bottom Sheet to ask if GST should be included
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('PDF Options', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: const Icon(Icons.receipt),
                title: const Text('Generate with GST'),
                subtitle: const Text('Show GST columns and totals'),
                onTap: () {
                  Navigator.pop(sheetContext); // Close sheet
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PdfPreviewScreen(
                        quotationNumber: quotation.quotationNumber,
                        buildPdf: () => pdfService.generateQuotationPdf(quotation, sellerProfile, customer: customer, includeGst: true),
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.receipt_long),
                title: const Text('Generate without GST'),
                subtitle: const Text('Hide GST columns and totals'),
                onTap: () {
                  Navigator.pop(sheetContext); // Close sheet
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PdfPreviewScreen(
                        quotationNumber: quotation.quotationNumber,
                        buildPdf: () => pdfService.generateQuotationPdf(quotation, sellerProfile, customer: customer, includeGst: false),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      }
    );
  }

  void _duplicateQuotation(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateQuotationScreen(initialQuotation: quotation),
      ),
    );
  }

  void _deleteQuotation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Quotation?'),
        content: const Text('Are you sure you want to delete this quotation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
             child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final storageService = Provider.of<StorageService>(context, listen: false);
              await storageService.deleteQuotation(quotation.id);
              if (ctx.mounted) {
                Navigator.pop(ctx); // Close dialog
                Navigator.pop(ctx); // Go back to home
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Quotation ${quotation.quotationNumber}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: 'Duplicate',
            onPressed: () => _duplicateQuotation(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete',
            onPressed: () => _deleteQuotation(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('To: ${quotation.customerShopName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(DateFormat('MMM dd, yyyy').format(quotation.date)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Contact: ${quotation.customerName}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            
            // Items List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: quotation.items.length,
              separatorBuilder: (ctx, index) => const Divider(),
              itemBuilder: (context, index) {
                final item = quotation.items[index];
                return ListTile(
                  title: Text(item.productName),
                  subtitle: Text('${item.quantity} x ₹${item.unitPrice.toStringAsFixed(2)}'),
                  trailing: Text('₹${item.lineTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              },
            ),
             const Divider(thickness: 2),
            
            // Totals
            _buildSummaryRow('Subtotal', quotation.subTotal),
            if (quotation.discountAmount > 0)
              _buildSummaryRow('Discount', -quotation.discountAmount),
            const SizedBox(height: 8),
            _buildSummaryRow('Total', quotation.finalTotal, isBold: true),
            
            const SizedBox(height: 24),
            if (quotation.notes != null && quotation.notes!.isNotEmpty)
               Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Notes:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(quotation.notes!),
                  const SizedBox(height: 24),
                ],
              ),

          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton.icon(
          onPressed: () => _openPdf(context),
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text('Generate PDF'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 18 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          '₹${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isBold ? 18 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? Colors.blue : Colors.black,
          ),
        ),
      ],
    );
  }
}

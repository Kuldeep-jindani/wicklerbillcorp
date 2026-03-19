import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/customer.dart';
import '../../models/quotation.dart';
import '../../services/storage_service.dart';
import '../../services/pdf_service.dart';
import '../quotation/quotation_details_screen.dart';
import '../quotation/create_quotation_screen.dart';
import 'add_edit_customer_screen.dart';

class CustomerDetailsScreen extends StatefulWidget {
  final Customer customer;

  const CustomerDetailsScreen({super.key, required this.customer});

  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  late Customer _currentCustomer;

  @override
  void initState() {
    super.initState();
    _currentCustomer = widget.customer;
  }

  void _callCustomer() async {
    final Uri url = Uri(scheme: 'tel', path: _currentCustomer.mobileNumber);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch dialer')),
        );
      }
    }
  }

  void _shareQuotation(Quotation quotation) async {
    try {
      final storageService = Provider.of<StorageService>(context, listen: false);
      final sellerProfile = storageService.getSellerProfile();
      
      if (sellerProfile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please complete seller setup first')),
        );
        return;
      }

      final pdfService = PdfService();
      final pdfBytes = await pdfService.generateQuotationPdf(quotation, sellerProfile, customer: _currentCustomer);

      final output = await getTemporaryDirectory();
      final file = File('${output.path}/Quotation_${quotation.quotationNumber}.pdf');
      await file.writeAsBytes(pdfBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Here is your quotation: ${quotation.quotationNumber}',
      );
    } catch (e) {
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sharing quotation: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final storageService = Provider.of<StorageService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Customer',
            onPressed: () async {
              final updatedCustomer = await Navigator.push<Customer>(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditCustomerScreen(customer: _currentCustomer),
                ),
              );
              if (updatedCustomer != null) {
                setState(() {
                  _currentCustomer = updatedCustomer;
                });
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCustomerProfileRow(),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Past Quotations',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: storageService.quotationBox.listenable(),
              builder: (context, Box<Quotation> box, _) {
                final quotations = box.values
                    .where((q) => q.customerName == _currentCustomer.shopName)
                    .toList();

                quotations.sort((a, b) => b.date.compareTo(a.date));

                if (quotations.isEmpty) {
                  return const Center(child: Text('No quotations found for this customer.'));
                }

                return ListView.builder(
                  itemCount: quotations.length,
                  itemBuilder: (context, index) {
                    final quotation = quotations[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                          child: const Icon(Icons.receipt),
                        ),
                        title: Text('#${quotation.quotationNumber}'),
                        subtitle: Text(DateFormat('MMM dd, yyyy').format(quotation.date)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '₹${quotation.finalTotal.toStringAsFixed(2)}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy, color: Colors.blue, size: 20),
                              tooltip: 'Duplicate',
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CreateQuotationScreen(initialQuotation: quotation),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.share, color: Colors.green, size: 20),
                              tooltip: 'Share via WhatsApp',
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                              onPressed: () => _shareQuotation(quotation),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QuotationDetailsScreen(quotation: quotation),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerProfileRow() {
    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 30,
                child: Text(_currentCustomer.shopName[0].toUpperCase(), style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_currentCustomer.shopName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(_currentCustomer.contactPerson, style: const TextStyle(fontSize: 16)),
                  ],
                ),
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.green.withOpacity(0.1),
                  foregroundColor: Colors.green,
                ),
                icon: const Icon(Icons.call),
                onPressed: _callCustomer,
                tooltip: 'Call Customer',
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.phone, _currentCustomer.mobileNumber),
          if (_currentCustomer.email != null && _currentCustomer.email!.isNotEmpty)
            _buildInfoRow(Icons.email, _currentCustomer.email!),
          _buildInfoRow(Icons.location_on, _formatAddress()),
          if (_currentCustomer.gstin != null && _currentCustomer.gstin!.isNotEmpty)
            _buildInfoRow(Icons.receipt_long, 'GSTIN: ${_currentCustomer.gstin!}'),
          if (_currentCustomer.notes != null && _currentCustomer.notes!.isNotEmpty)
            _buildInfoRow(Icons.note, _currentCustomer.notes!),
        ],
      ),
    );
  }
  
  String _formatAddress() {
    List<String> parts = [];
    if (_currentCustomer.address.isNotEmpty) parts.add(_currentCustomer.address);
    if (_currentCustomer.city != null && _currentCustomer.city!.isNotEmpty) parts.add(_currentCustomer.city!);
    if (_currentCustomer.state != null && _currentCustomer.state!.isNotEmpty) parts.add(_currentCustomer.state!);
    if (_currentCustomer.country != null && _currentCustomer.country!.isNotEmpty) parts.add(_currentCustomer.country!);
    return parts.join(', ');
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

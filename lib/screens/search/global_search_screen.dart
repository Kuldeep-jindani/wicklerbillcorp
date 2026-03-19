import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/customer.dart';
import '../../models/product.dart';
import '../../models/quotation.dart';
import '../../services/storage_service.dart';
import '../customer/customer_details_screen.dart';
import '../product/add_edit_product_screen.dart';
import '../quotation/quotation_details_screen.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storageService = Provider.of<StorageService>(context);

    List<Customer> customers = [];
    List<Product> products = [];
    List<Quotation> quotations = [];

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      customers = storageService.customerBox.values.where((c) {
        return c.shopName.toLowerCase().contains(query) ||
            c.contactPerson.toLowerCase().contains(query) ||
            c.mobileNumber.contains(query);
      }).toList();

      products = storageService.productBox.values.where((p) {
        return p.name.toLowerCase().contains(query) ||
            (p.hsnSac != null && p.hsnSac!.toLowerCase().contains(query));
      }).toList();

      quotations = storageService.quotationBox.values.where((q) {
        return q.quotationNumber.toLowerCase().contains(query) ||
            q.customerName.toLowerCase().contains(query);
      }).toList();
    } else {
      customers = storageService.customerBox.values.toList().reversed.take(3).toList();
      products = storageService.productBox.values.toList().reversed.take(3).toList();
      
      final sortedQuotations = storageService.quotationBox.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      quotations = sortedQuotations.take(3).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search Customer, Product, Quotation Number anything...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.black.withValues(alpha: 0.7), fontSize: 13),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.black),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
          ),
          style: const TextStyle(color: Colors.black),
          cursorColor: Colors.black,
          onChanged: (val) => setState(() => _searchQuery = val),
        ),
      ),
      body: (customers.isEmpty && products.isEmpty && quotations.isEmpty)
          ? Center(
              child: Text(
                _searchQuery.isEmpty
                    ? 'No recent items to show. Type to search.'
                    : 'No results found.',
                style: const TextStyle(color: Colors.grey),
              ),
            )
          : ListView(
              children: [
                if (quotations.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(_searchQuery.isEmpty ? 'Recent Quotations' : 'Quotations', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                  ...quotations.map((quotation) => ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.receipt)),
                        title: Text('${quotation.quotationNumber} • ${quotation.customerName}'),
                        subtitle: Text(DateFormat('MMM dd, yyyy').format(quotation.date)),
                        trailing: Text(
                          '₹${quotation.finalTotal.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QuotationDetailsScreen(quotation: quotation),
                            ),
                          );
                        },
                      )),
                ],
                if (customers.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(_searchQuery.isEmpty ? 'Recent Customers' : 'Customers', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                      ...customers.map((customer) => ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.person)),
                            title: Text(customer.shopName),
                            subtitle: Text('${customer.contactPerson} • ${customer.mobileNumber}'),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CustomerDetailsScreen(customer: customer),
                                ),
                              );
                            },
                          )),
                    ],
                if (products.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(_searchQuery.isEmpty ? 'Recent Products' : 'Products', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                      ...products.map((product) => ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.inventory_2)),
                            title: Text(product.name),
                            subtitle: Text('₹${product.defaultUnitPrice.toStringAsFixed(2)}${product.hsnSac != null && product.hsnSac!.isNotEmpty ? ' • HSN: ${product.hsnSac}' : ''}'),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddEditProductScreen(product: product),
                                ),
                              );
                            },
                          )),
                    ],
              ],
            ),
    );
  }
}

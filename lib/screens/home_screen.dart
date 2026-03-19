import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import '../widgets/dashboard_stats_card.dart';
import '../widgets/recent_quotations_list.dart';
import '../models/quotation.dart';
import 'customer/customer_list_screen.dart';
import 'product/product_list_screen.dart';
import 'quotation/create_quotation_screen.dart';
import 'quotation/quotation_details_screen.dart';
import 'quotation/all_quotations_screen.dart';
import 'search/global_search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Quotation> _recentQuotations = [];
  double _totalSales = 0;
  int _totalQuotations = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final storageService = Provider.of<StorageService>(context, listen: false);
    // Listen to changes would be better, but for now reload on init/build
    final quotations = storageService.getQuotations();
    
    // Sort by date descending
    quotations.sort((a, b) => b.date.compareTo(a.date));

    // Refresh state if mounted
    if (mounted) {
      setState(() {
        _recentQuotations = quotations;
        _totalQuotations = quotations.length;
        _totalSales = quotations.fold(0, (sum, item) => sum + item.finalTotal);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Reload data every time build is called to reflect changes from other screens
    // A better approach is using ValueListenableBuilder or Provider listener.
    // For simplicity, we'll wrap the body in ValueListenableBuilder for the box.
    final storageService = Provider.of<StorageService>(context, listen: false);
    String? logoPath = storageService.getSellerProfile()?.logoPath;
    return Scaffold(
      appBar: AppBar(
        title: const Text('WicklerBillCorp'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
             DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [

                   // storageService.getSellerProfile()?.logoPath != null
                   logoPath != null
                       ? CircleAvatar(
                           radius: 32,
                           backgroundColor: Colors.white,
                           backgroundImage: FileImage(File(storageService.getSellerProfile()!.logoPath!)),
                         )
                       : const Icon(Icons.account_circle, size: 64, color: Colors.white),
                   const SizedBox(height: 8),
                   Text(
                    storageService.getSellerProfile()?.businessName ?? 'WicklerBillCorp',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Customers'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CustomerListScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text('Products'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProductListScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GlobalSearchScreen()),
                  ).then((_) => _loadData());
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: Colors.grey[600]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Search Customer, Product, Quotation Number anything...',
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: DashboardStatsCard(
                      title: 'Total Quotations',
                      value: _totalQuotations.toString(),
                      icon: Icons.receipt,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DashboardStatsCard(
                      title: 'Total Value',
                      value: '₹${_totalSales.toStringAsFixed(0)}',
                      icon: Icons.currency_rupee,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            RecentQuotationsList(
              quotations: _recentQuotations,
              onViewAll: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AllQuotationsScreen()),
                ).then((_) => _loadData());
              },
              onTap: (quotation) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuotationDetailsScreen(quotation: quotation),
                  ),
                ).then((_) => _loadData());
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateQuotationScreen()),
          ).then((_) => _loadData());
        },
        label: const Text('New Quotation'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

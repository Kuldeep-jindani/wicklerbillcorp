import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../../models/seller_profile.dart';
import '../../models/customer.dart';
import '../../models/product.dart';
import '../../services/storage_service.dart';
import 'seller_setup_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          _buildSectionHeader(context, 'Business Profile'),
          ListTile(
            leading: const Icon(Icons.store),
            title: const Text('Edit Business Details'),
            subtitle: const Text('Change name, address, contact info'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SellerSetupScreen()),
              );
            },
          ),
          const Divider(),
          _buildSectionHeader(context, 'Data Management'),
          ListTile(
            leading: const Icon(Icons.cloud_download),
            title: const Text('Backup Data'),
            subtitle: const Text('Export all data to a local file'),
            onTap: () => _backupData(context),
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Restore Data'),
            subtitle: const Text('Import data from backup file (Not implemented)'),
            onTap: () {
               ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Restore functionality requires file picker dependency.')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Reset App Data', style: TextStyle(color: Colors.red)),
             onTap: () => _resetApp(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _backupData(BuildContext context) async {
    final storage = Provider.of<StorageService>(context, listen: false);
    
    // Gather all data
    final backupData = {
       'version': 1,
       'timestamp': DateTime.now().toIso8601String(),
       'seller': storage.getSellerProfile() != null ? _sellerToJson(storage.getSellerProfile()!) : null,
       'customers': storage.getCustomers().map((c) => _customerToJson(c)).toList(),
       'products': storage.getProducts().map((p) => _productToJson(p)).toList(),
    };

    try {
      final jsonString = jsonEncode(backupData);
      // Accessing external storage on Android creates permission issues in modern Android without manage_external_storage
      // ApplicationDocumentsDirectory is safe but hidden from user gallery
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'backup_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json';
      final file = File('${directory.path}/\$fileName');
      
      await file.writeAsString(jsonString);

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Backup Saved'),
            content: Text('Backup saved to internal app storage:\n${file.path}\n\nNote: To share this file, implementing Share Plus package is recommended.'),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Backup failed: $e')));
      }
    }
  }

  void _resetApp(BuildContext context) {
     showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset App?'),
        content: const Text('This will delete ALL data including customers, products, and quotations. This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
               Navigator.pop(ctx);
               final storage = Provider.of<StorageService>(context, listen: false);
               // Clear boxes
               await storage.sellerBox.clear();
               await storage.customerBox.clear();
               await storage.productBox.clear();
               await storage.quotationBox.clear();
               
               if (context.mounted) {
                 // Restart app flow by pushing to root
                  Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil('/', (route) => false);
               }
            }, 
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Simplified manual JSON serialization
  Map<String, dynamic> _sellerToJson(SellerProfile s) => {
    'businessName': s.businessName,
    'address': s.address,
    'mobileNumber': s.mobileNumber,
    'email': s.email,
    'currencySymbol': s.currencySymbol,
  };
   Map<String, dynamic> _customerToJson(Customer c) => {
    'id': c.id,
    'shopName': c.shopName,
    'contactPerson': c.contactPerson, 
    'mobileNumber': c.mobileNumber,
    'address': c.address,
  };
   Map<String, dynamic> _productToJson(Product p) => {
    'id': p.id,
    'name': p.name,
    'defaultUnitPrice': p.defaultUnitPrice,
  };
}

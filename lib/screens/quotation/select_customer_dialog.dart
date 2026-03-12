import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/customer.dart';
import '../../services/storage_service.dart';
import '../customer/add_edit_customer_screen.dart';

class SelectCustomerDialog extends StatefulWidget {
  const SelectCustomerDialog({super.key});

  @override
  State<SelectCustomerDialog> createState() => _SelectCustomerDialogState();
}

class _SelectCustomerDialogState extends State<SelectCustomerDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final storageService = Provider.of<StorageService>(context, listen: false);

    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(maxHeight: 500),
        child: Column(children: [
          const Text(
            'Select Customer',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (val) =>
                setState(() => _searchQuery = val.toLowerCase()),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: storageService.customerBox.listenable(),
              builder: (context, Box<Customer> box, _) {
                final customers = box.values.where((c) {
                  return c.shopName.toLowerCase().contains(_searchQuery) ||
                      c.contactPerson.toLowerCase().contains(_searchQuery);
                }).toList();

                if (customers.isEmpty) {
                  return const Center(child: Text('No customers found'));
                }

                return ListView.builder(
                  itemCount: customers.length,
                  itemBuilder: (context, index) {
                    final customer = customers[index];
                    return ListTile(
                      title: Text(customer.shopName),
                      subtitle: Text(customer.address),
                      onTap: () => Navigator.pop(context, customer),
                    );
                  },
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  final newCustomer = await Navigator.push<Customer?>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AddEditCustomerScreen()),
                  );
                  if (newCustomer != null && context.mounted) {
                    Navigator.pop(context, newCustomer);
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('New Customer'),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/product.dart';
import '../../models/quotation_item.dart';
import '../../services/storage_service.dart';
import '../product/add_edit_product_screen.dart';

class AddProductDialog extends StatefulWidget {
  const AddProductDialog({super.key});

  @override
  State<AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<AddProductDialog> {
  Product? _selectedProduct;
  final TextEditingController _quantityController =
      TextEditingController(text: '1');
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _gstController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    _gstController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onProductSelected(Product product) {
    setState(() {
      _selectedProduct = product;
      _priceController.text = product.defaultUnitPrice.toString();
      
      final storageService = Provider.of<StorageService>(context, listen: false);
      final sellerProfile = storageService.getSellerProfile();
      final gst = product.gstPercentage ?? sellerProfile?.defaultGstPercentage ?? 0.0;
      _gstController.text = gst.toString();
    });
  }

  void _confirm() {
    if (_selectedProduct != null) {
      final quantity = int.tryParse(_quantityController.text) ?? 1;
      final price = double.tryParse(_priceController.text) ?? 0.0;
      final gst = double.tryParse(_gstController.text) ?? 0.0;

      final item = QuotationItem(
        productId: _selectedProduct!.id,
        productName: _selectedProduct!.name,
        unitPrice: price,
        quantity: quantity,
        gstPercentage: gst,
        hsnSac: _selectedProduct!.hsnSac,
        description: _selectedProduct!.description,
        unit: _selectedProduct!.unit,
      );
      Navigator.pop(context, item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final storageService = Provider.of<StorageService>(context, listen: false);

    if (_selectedProduct != null) {
      return AlertDialog(
        title: Text(_selectedProduct!.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Unit Price'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _gstController,
              decoration: const InputDecoration(labelText: 'GST %'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _selectedProduct = null),
            child: const Text('Back'),
          ),
          ElevatedButton(
            onPressed: _confirm,
            child: const Text('Add'),
          ),
        ],
      );
    }

    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(maxHeight: 500),
        child: Column(children: [
          const Text(
            'Select Product',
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
              valueListenable: storageService.productBox.listenable(),
              builder: (context, Box<Product> box, _) {
                final products = box.values.where((p) {
                  return p.name.toLowerCase().contains(_searchQuery);
                }).toList();

                if (products.isEmpty)
                  return const Center(child: Text('No products found'));

                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ListTile(
                      title: Text(product.name),
                      subtitle: Text('₹${product.defaultUnitPrice}'),
                      onTap: () => _onProductSelected(product),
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
                  final newProduct = await Navigator.push<Product?>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AddEditProductScreen()),
                  );
                  if (newProduct != null && context.mounted) {
                    _onProductSelected(newProduct);
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('New Product'),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../models/quotation.dart';
import '../../models/quotation_item.dart';
import '../../models/customer.dart';
import '../../models/product.dart';
import '../../services/storage_service.dart';
import 'select_customer_dialog.dart';
import 'add_product_dialog.dart';

class CreateQuotationScreen extends StatefulWidget {
  final Quotation? initialQuotation;

  const CreateQuotationScreen({super.key, this.initialQuotation});

  @override
  State<CreateQuotationScreen> createState() => _CreateQuotationScreenState();
}

class _CreateQuotationScreenState extends State<CreateQuotationScreen> {
  Customer? _selectedCustomer;
  late List<QuotationItem> _items;
  late DateTime _quotationDate;
  final TextEditingController _notesController = TextEditingController();
  late int _validityDays;
  late double _discountAmount;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuotation != null) {
      _items = List.from(widget.initialQuotation!.items);
      _quotationDate = DateTime.now(); // Usually duplication means a new date
      _notesController.text = widget.initialQuotation!.notes ?? '';
      _validityDays = widget.initialQuotation!.validityDays;
      _discountAmount = widget.initialQuotation!.discountAmount;
      
      // Fetch the actual customer from the box using the name
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final storage = Provider.of<StorageService>(context, listen: false);
        final customers = storage.customerBox.values.where(
          (c) => c.shopName == widget.initialQuotation!.customerName || 
                 c.shopName == widget.initialQuotation!.customerShopName
        ).toList();
        if (customers.isNotEmpty) {
          setState(() {
             _selectedCustomer = customers.first;
          });
        }
      });
    } else {
      _items = [];
      _quotationDate = DateTime.now();
      _validityDays = 7;
      _discountAmount = 0;
    }
  }

  void _selectCustomer() async {
    final customer = await showDialog<Customer>(
      context: context,
      builder: (context) => const SelectCustomerDialog(),
    );

    if (customer != null) {
      setState(() {
        _selectedCustomer = customer;
      });
    }
  }

  void _addProduct() async {
    final result = await showDialog<QuotationItem>(
      context: context,
      builder: (context) => const AddProductDialog(),
    );

    if (result != null) {
      setState(() {
        _items.add(result);
      });
    }
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
  }

  double get _subTotal => _items.fold(0, (sum, item) => sum + (item.unitPrice * item.quantity));
  double get _totalGst => _items.fold(0, (sum, item) => sum + item.gstAmount);

  double get _finalTotal {
    return _subTotal + _totalGst - _discountAmount; 
  }

  void _saveQuotation() async {
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a customer')),
      );
      return;
    }

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one product')),
      );
      return;
    }

    final storageService = Provider.of<StorageService>(context, listen: false);
    final quotationsCount = storageService.getQuotations().length;
    final quotationNumber = 'Q-${(quotationsCount + 1).toString().padLeft(4, '0')}';

    final quotation = Quotation(
      id: const Uuid().v4(),
      quotationNumber: quotationNumber,
      customerName: _selectedCustomer!.shopName,
      customerShopName: _selectedCustomer!.shopName, // Using shop name for both for now
      date: _quotationDate,
      items: _items,
      subTotal: _subTotal,
      discountAmount: _discountAmount,
      totalGstAmount: _totalGst,
      finalTotal: _finalTotal,
      notes: _notesController.text.trim(),
      validityDays: _validityDays,
    );

    await storageService.saveQuotation(quotation);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Quotation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveQuotation,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Customer Section
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: Text(_selectedCustomer?.shopName ?? 'Select Customer'),
                subtitle: _selectedCustomer != null 
                    ? Text('${_selectedCustomer!.contactPerson}\n${_selectedCustomer!.address}') 
                    : const Text('Tap to select'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _selectCustomer,
              ),
            ),
            const SizedBox(height: 16),

            // Date Section
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _quotationDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (date != null) {
                        setState(() => _quotationDate = date);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(DateFormat('MMM dd, yyyy').format(_quotationDate)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    initialValue: _validityDays.toString(),
                    decoration: const InputDecoration(
                      labelText: 'Validity (Days)',
                      prefixIcon: Icon(Icons.timer),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => setState(() => _validityDays = int.tryParse(val) ?? 7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Items Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Items',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton.icon(
                  onPressed: _addProduct,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Item'),
                ),
              ],
            ),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _items.length,
              onReorder: _onReorder,
              itemBuilder: (context, index) {
                final item = _items[index];
                return Card(
                  key: ValueKey('${item.productId}_$index'),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.drag_handle),
                    title: Text(item.productName),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.description != null && item.description!.isNotEmpty) ...[
                          Text(item.description!, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                          const SizedBox(height: 2),
                        ],
                        Text('${item.quantity}${item.unit != null ? ' ${item.unit}' : ''} x ₹${item.unitPrice.toStringAsFixed(2)}' + (item.gstPercentage > 0 ? ' (+ ₹${item.gstAmount.toStringAsFixed(2)} GST)' : '')),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '₹${item.lineTotal.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () => _removeItem(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const Divider(height: 32),

            // Summary Section
            _buildSummaryRow('Subtotal', _subTotal),
            if (_totalGst > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: _buildSummaryRow('Total GST', _totalGst),
              ),
            const SizedBox(height: 8),
             // Discount could be a dialog or generic input, simplified here
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Discount'),
                SizedBox(
                  width: 100,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      prefixText: '₹ ',
                      isDense: true,
                    ),
                    onChanged: (val) => setState(() => _discountAmount = double.tryParse(val) ?? 0),
                  ),
                ),
              ],
            ),
            const Divider(),
            _buildSummaryRow('Total', _finalTotal, isBold: true),
            
            const SizedBox(height: 24),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
          ],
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
            color: isBold ? Theme.of(context).primaryColor : Colors.black,
          ),
        ),
      ],
    );
  }
}

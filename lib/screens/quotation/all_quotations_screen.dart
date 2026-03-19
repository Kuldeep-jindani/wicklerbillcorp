import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../models/quotation.dart';
import '../../services/storage_service.dart';
import 'quotation_details_screen.dart';
import 'create_quotation_screen.dart';

class AllQuotationsScreen extends StatefulWidget {
  const AllQuotationsScreen({super.key});

  @override
  State<AllQuotationsScreen> createState() => _AllQuotationsScreenState();
}

class _AllQuotationsScreenState extends State<AllQuotationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  DateTimeRange? _selectedDateRange;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _pickDateRange() async {
    final pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _selectedDateRange,
    );
    if (pickedRange != null) {
      setState(() {
        _selectedDateRange = pickedRange;
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedDateRange = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final storageService = Provider.of<StorageService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Quotations'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by Customer or Number...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    Icons.filter_alt,
                    color: _selectedDateRange != null ? Theme.of(context).primaryColor : Colors.grey,
                  ),
                  onPressed: _pickDateRange,
                  tooltip: 'Filter by Date',
                ),
              ],
            ),
          ),
          if (_selectedDateRange != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Text(
                    'Date: ${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.start)} - ${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.end)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text('Clear Filter'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: storageService.quotationBox.listenable(),
              builder: (context, Box<Quotation> box, _) {
                var quotations = box.values.toList();

                // Sort descending by date
                quotations.sort((a, b) => b.date.compareTo(a.date));

                // Apply Search Filter
                if (_searchQuery.isNotEmpty) {
                  quotations = quotations.where((q) {
                    return q.customerName.toLowerCase().contains(_searchQuery) ||
                        q.quotationNumber.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                // Apply Date Filter
                if (_selectedDateRange != null) {
                  quotations = quotations.where((q) {
                    // Normalize dates to ignore time component
                    final qDate = DateTime(q.date.year, q.date.month, q.date.day);
                    final startDate = DateTime(_selectedDateRange!.start.year, _selectedDateRange!.start.month, _selectedDateRange!.start.day);
                    final endDate = DateTime(_selectedDateRange!.end.year, _selectedDateRange!.end.month, _selectedDateRange!.end.day);
                    
                    return qDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
                           qDate.isBefore(endDate.add(const Duration(days: 1)));
                  }).toList();
                }

                if (quotations.isEmpty) {
                  return const Center(child: Text('No quotations found'));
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
                          child: Text(
                            quotation.customerName[0].toUpperCase(),
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(quotation.customerName),
                        subtitle: Text(
                          '#${quotation.quotationNumber} • ${DateFormat('MMM dd, yyyy').format(quotation.date)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '₹${quotation.finalTotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy, color: Colors.blue),
                              tooltip: 'Duplicate',
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.only(left: 8),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CreateQuotationScreen(initialQuotation: quotation),
                                  ),
                                );
                              },
                            ),
                          ]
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
}

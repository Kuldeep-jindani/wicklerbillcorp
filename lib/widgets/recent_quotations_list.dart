import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/quotation.dart';

class RecentQuotationsList extends StatelessWidget {
  final List<Quotation> quotations;
  final VoidCallback onViewAll;
  final Function(Quotation) onTap;

  const RecentQuotationsList({
    super.key,
    required this.quotations,
    required this.onViewAll,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Quotations',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              TextButton(
                onPressed: onViewAll,
                child: const Text('View All'),
              ),
            ],
          ),
        ),
        if (quotations.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(
              child: Text(
                'No quotations yet.\ncreate your first one!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: quotations.length > 5 ? 5 : quotations.length,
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
                  trailing: Text(
                    '₹${quotation.finalTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  onTap: () => onTap(quotation),
                ),
              );
            },
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/customer.dart';
import '../../services/storage_service.dart';
import 'package:country_state_city_picker/country_state_city_picker.dart';

class AddEditCustomerScreen extends StatefulWidget {
  final Customer? customer;

  const AddEditCustomerScreen({super.key, this.customer});

  @override
  State<AddEditCustomerScreen> createState() => _AddEditCustomerScreenState();
}

class _AddEditCustomerScreenState extends State<AddEditCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();
  final _gstinController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();
  final _cityController = TextEditingController();

  String? _countryValue;
  String? _stateValue;

  @override
  void initState() {
    super.initState();
    if (widget.customer != null) {
      _shopNameController.text = widget.customer!.shopName;
      _contactPersonController.text = widget.customer!.contactPerson;
      _mobileController.text = widget.customer!.mobileNumber;
      _addressController.text = widget.customer!.address;
      _gstinController.text = widget.customer!.gstin ?? '';
      _emailController.text = widget.customer!.email ?? '';
      _notesController.text = widget.customer!.notes ?? '';
      _cityController.text = widget.customer!.city ?? '';
      _countryValue = widget.customer!.country;
      _stateValue = widget.customer!.state;
    }
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _contactPersonController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _gstinController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _saveCustomer() async {
    if (_formKey.currentState!.validate()) {
      final storageService = Provider.of<StorageService>(context, listen: false);
      
      final customer = Customer(
        id: widget.customer?.id ?? const Uuid().v4(),
        shopName: _shopNameController.text.trim(),
        contactPerson: _contactPersonController.text.trim(),
        mobileNumber: _mobileController.text.trim(),
        address: _addressController.text.trim(),
        gstin: _gstinController.text.trim(),
        email: _emailController.text.trim(),
        notes: _notesController.text.trim(),
        city: _cityController.text.trim(),
        country: _countryValue,
        state: _stateValue,
      );

      await storageService.saveCustomer(customer);

      if (mounted) {
        Navigator.pop(context, customer);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.customer != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Customer' : 'Add Customer'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _shopNameController,
                decoration: const InputDecoration(
                  labelText: 'Shop Name',
                  prefixIcon: Icon(Icons.store),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter shop name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contactPersonController,
                decoration: const InputDecoration(
                  labelText: 'Contact Person',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter contact person name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _mobileController,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly, // only digits allowed
                  LengthLimitingTextInputFormatter(10),   // limit to 10 digits
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter mobile number';
                  }else  if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                    return 'Enter valid 10 digit mobile number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SelectState(
                onCountryChanged: (value) {
                  setState(() {
                    // Extracting only Country name. format 'US  United States' -> 'United States'
                    _countryValue = value.substring(value.indexOf(" ") + 1).trim(); 
                  });
                },
                onStateChanged: (value) {
                  setState(() {
                    _stateValue = value.substring(value.indexOf(" ") + 1).trim();
                  });
                },
                onCityChanged: (value) {
                  // The library requires this callback but we are using a custom text field for city as requested.
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'City',
                  prefixIcon: Icon(Icons.location_city),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter city';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _gstinController,
                decoration: const InputDecoration(
                  labelText: 'GSTIN (Optional)',
                  prefixIcon: Icon(Icons.receipt_long),
                ),
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email (Optional)',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Internal Notes (Optional)',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveCustomer,
                  child: Text(isEditing ? 'Update Customer' : 'Save Customer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

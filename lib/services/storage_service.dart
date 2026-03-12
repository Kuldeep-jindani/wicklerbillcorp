import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../models/seller_profile.dart';
import '../models/customer.dart';
import '../models/product.dart';
import '../models/quotation.dart';
import '../models/quotation_item.dart';

class StorageService {
  static const String sellerBoxName = 'sellerBox';
  static const String customerBoxName = 'customerBox';
  static const String productBoxName = 'productBox';
  static const String quotationBoxName = 'quotationBox';

  Future<void> init() async {
    await Hive.initFlutter();
    
    // Register Adapters
    Hive.registerAdapter(SellerProfileAdapter());
    Hive.registerAdapter(CustomerAdapter());
    Hive.registerAdapter(ProductAdapter());
    Hive.registerAdapter(QuotationAdapter());
    Hive.registerAdapter(QuotationItemAdapter());

    // Open Boxes
    await Hive.openBox<SellerProfile>(sellerBoxName);
    await Hive.openBox<Customer>(customerBoxName);
    await Hive.openBox<Product>(productBoxName);
    await Hive.openBox<Quotation>(quotationBoxName);
  }

  // Seller Profile
  Box<SellerProfile> get sellerBox => Hive.box<SellerProfile>(sellerBoxName);
  
  SellerProfile? getSellerProfile() {
    if (sellerBox.isEmpty) return null;
    return sellerBox.getAt(0);
  }

  Future<void> saveSellerProfile(SellerProfile profile) async {
    await sellerBox.put(0, profile);
  }

  // Customers
  Box<Customer> get customerBox => Hive.box<Customer>(customerBoxName);
  
  List<Customer> getCustomers() => customerBox.values.toList();
  
  Future<void> saveCustomer(Customer customer) async {
    await customerBox.put(customer.id, customer);
  }
  
  Future<void> deleteCustomer(String id) async {
    await customerBox.delete(id);
  }

  // Products
  Box<Product> get productBox => Hive.box<Product>(productBoxName);
  
  List<Product> getProducts() => productBox.values.toList();
  
  Future<void> saveProduct(Product product) async {
    await productBox.put(product.id, product);
  }
  
  Future<void> deleteProduct(String id) async {
    await productBox.delete(id);
  }

  // Quotations
  Box<Quotation> get quotationBox => Hive.box<Quotation>(quotationBoxName);
  
  List<Quotation> getQuotations() => quotationBox.values.toList();
  
  Future<void> saveQuotation(Quotation quotation) async {
    await quotationBox.put(quotation.id, quotation);
  }
  
  Future<void> deleteQuotation(String id) async {
    await quotationBox.delete(id);
  }
}

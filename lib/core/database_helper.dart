import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customer.dart';
import '../models/product.dart';
import '../models/ledger_entry.dart';
import '../models/ledger_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  SharedPreferences? _prefs;

  DatabaseHelper._init();

  Future<SharedPreferences> get prefs async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }

  // --- Customers ---
  Future<Customer> createCustomer(Customer customer) async {
    final p = await prefs;
    final customers = await getAllCustomers();
    
    final newId = customers.isEmpty ? 1 : customers.map((c) => c.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    final newCustomer = customer.copyWith(id: newId);
    
    customers.add(newCustomer);
    await p.setString('customers', jsonEncode(customers.map((c) => c.toMap()).toList()));
    return newCustomer;
  }

  Future<List<Customer>> getAllCustomers() async {
    final p = await prefs;
    final data = p.getString('customers');
    if (data == null) return [];
    
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((json) => Customer.fromMap(json)).toList();
  }

  Future<int> updateCustomer(Customer customer) async {
    final p = await prefs;
    final customers = await getAllCustomers();
    
    final index = customers.indexWhere((c) => c.id == customer.id);
    if (index == -1) return 0;
    
    customers[index] = customer;
    await p.setString('customers', jsonEncode(customers.map((c) => c.toMap()).toList()));
    return 1;
  }

  Future<void> deleteCustomer(int id) async {
    final p = await prefs;
    
    // Delete the customer
    final customers = await getAllCustomers();
    customers.removeWhere((c) => c.id == id);
    await p.setString('customers', jsonEncode(customers.map((c) => c.toMap()).toList()));
    
    // Delete related entries and items
    final entries = await getAllLedgerEntries();
    final entriesToRemove = entries.where((e) => e.customerId == id).map((e) => e.id).toSet();
    entries.removeWhere((e) => e.customerId == id);
    await p.setString('ledger_entries', jsonEncode(entries.map((e) => e.toMap()).toList()));
    
    if (entriesToRemove.isNotEmpty) {
      final items = await getAllLedgerItems();
      items.removeWhere((i) => entriesToRemove.contains(i.entryId));
      await p.setString('ledger_items', jsonEncode(items.map((i) => i.toMap()).toList()));
    }
  }

  // --- Products ---
  Future<Product> createProduct(Product product) async {
    final p = await prefs;
    final products = await getAllProducts();
    
    final newId = products.isEmpty ? 1 : products.map((c) => c.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    final newProduct = product.copyWith(id: newId);
    
    products.add(newProduct);
    await p.setString('products', jsonEncode(products.map((c) => c.toMap()).toList()));
    return newProduct;
  }

  Future<List<Product>> getAllProducts() async {
    final p = await prefs;
    final data = p.getString('products');
    if (data == null) return [];
    
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((json) => Product.fromMap(json)).toList();
  }

  Future<int> updateProduct(Product product) async {
    final p = await prefs;
    final products = await getAllProducts();
    
    final index = products.indexWhere((c) => c.id == product.id);
    if (index == -1) return 0;
    
    products[index] = product;
    await p.setString('products', jsonEncode(products.map((c) => c.toMap()).toList()));
    return 1;
  }
  
  Future<void> deleteProduct(int id) async {
    final p = await prefs;
    final products = await getAllProducts();
    products.removeWhere((c) => c.id == id);
    await p.setString('products', jsonEncode(products.map((c) => c.toMap()).toList()));
  }

  // --- Ledger ---
  Future<List<LedgerEntry>> getAllLedgerEntries() async {
    final p = await prefs;
    final data = p.getString('ledger_entries');
    if (data == null) return [];
    
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((json) => LedgerEntry.fromMap(json)).toList();
  }
  
  Future<List<LedgerItem>> getAllLedgerItems() async {
    final p = await prefs;
    final data = p.getString('ledger_items');
    if (data == null) return [];
    
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((json) => LedgerItem.fromMap(json)).toList();
  }

  Future<LedgerEntry> createLedgerEntry(LedgerEntry entry, List<LedgerItem> items) async {
    final p = await prefs;
    
    // Create Entry
    final entries = await getAllLedgerEntries();
    final newEntryId = entries.isEmpty ? 1 : entries.map((c) => c.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    final newEntry = entry.copyWith(id: newEntryId);
    entries.add(newEntry);
    await p.setString('ledger_entries', jsonEncode(entries.map((c) => c.toMap()).toList()));
    
    // Create Items
    final allItems = await getAllLedgerItems();
    int newItemId = allItems.isEmpty ? 1 : allItems.map((c) => c.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    for (var item in items) {
      allItems.add(item.copyWith(id: newItemId++, entryId: newEntryId));
    }
    await p.setString('ledger_items', jsonEncode(allItems.map((c) => c.toMap()).toList()));
    
    // Update Customer Due
    final customers = await getAllCustomers();
    final cIdx = customers.indexWhere((c) => c.id == entry.customerId);
    if (cIdx != -1) {
      final c = customers[cIdx];
      if (entry.paymentType.toLowerCase() == 'credit') {
        customers[cIdx] = c.copyWith(totalDue: c.totalDue + entry.totalAmount);
      } else if (entry.paymentType.toLowerCase() == 'paid') {
        customers[cIdx] = c.copyWith(totalDue: c.totalDue - entry.totalAmount);
      }
      await p.setString('customers', jsonEncode(customers.map((c) => c.toMap()).toList()));
    }
    
    return newEntry;
  }

  Future<List<LedgerEntry>> getCustomerEntries(int customerId) async {
    final entries = await getAllLedgerEntries();
    final customerEntries = entries.where((e) => e.customerId == customerId).toList();
    customerEntries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return customerEntries;
  }
  
  Future<List<LedgerItem>> getEntryItems(int entryId) async {
    final items = await getAllLedgerItems();
    return items.where((i) => i.entryId == entryId).toList();
  }

  Future<Map<String, dynamic>> getReportSummary() async {
    final entries = await getAllLedgerEntries();
    final items = await getAllLedgerItems();
    
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    
    final todayEntries = entries.where((e) {
      final d = e.createdAt;
      return d.isAfter(startOfDay) || d.isAtSameMomentAs(startOfDay);
    }).toList();
    
    double todaySales = 0;
    double creditGiven = 0;
    double amountRecovered = 0;
    
    for (var e in todayEntries) {
      todaySales += e.totalAmount;
      if (e.paymentType.toLowerCase() == 'credit') creditGiven += e.totalAmount;
      if (e.paymentType.toLowerCase() == 'paid') amountRecovered += e.totalAmount;
    }
    
    // Most sold item (all time)
    Map<String, int> productCounts = {};
    for (var i in items) {
      productCounts[i.productName] = (productCounts[i.productName] ?? 0) + i.quantity;
    }
    
    String mostSoldItem = 'None';
    int maxCount = 0;
    productCounts.forEach((key, value) {
      if (value > maxCount) {
        maxCount = value;
        mostSoldItem = key;
      }
    });

    // Weekly credit for last 7 days
    final weeklyCredit = List.filled(7, 0.0);
    final weeklyLabels = List.filled(7, '');
    for (var i = 0; i < 7; i++) {
      final d = startOfDay.subtract(Duration(days: 6 - i));
      // Just take the first 3 letters of the weekday (e.g. "Mon")
      final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      weeklyLabels[i] = weekdays[d.weekday - 1];
      
      final dayCredit = entries.where((e) {
        return e.paymentType.toLowerCase() == 'credit' &&
            e.createdAt.year == d.year &&
            e.createdAt.month == d.month &&
            e.createdAt.day == d.day;
      }).fold(0.0, (sum, e) => sum + e.totalAmount);
      weeklyCredit[i] = dayCredit;
    }

    return {
      'today_sales': todaySales,
      'credit_given': creditGiven,
      'amount_recovered': amountRecovered,
      'most_sold_item': mostSoldItem,
      'weekly_credit': weeklyCredit,
      'weekly_labels': weeklyLabels,
    };
  }

  Future close() async {
    // No-op for SharedPreferences
  }
}

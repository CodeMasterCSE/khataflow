import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customer.dart';
import '../models/ledger_entry.dart';
import '../models/ledger_item.dart';
import '../models/product.dart';
import '../models/shop_profile.dart';
import '../core/database_helper.dart';

final databaseProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

final customersProvider = FutureProvider<List<Customer>>((ref) async {
  final db = ref.watch(databaseProvider);
  return db.getAllCustomers();
});

final reportSummaryProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final db = ref.watch(databaseProvider);
  return db.getReportSummary();
});

final customerEntriesProvider = FutureProvider.family<List<LedgerEntry>, int>((ref, customerId) async {
  final db = ref.watch(databaseProvider);
  return db.getCustomerEntries(customerId);
});

final entryItemsProvider = FutureProvider.family<List<LedgerItem>, int>((ref, entryId) async {
  final db = ref.watch(databaseProvider);
  return db.getEntryItems(entryId);
});

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final db = ref.watch(databaseProvider);
  return db.getAllProducts();
});

class LanguageNotifier extends Notifier<String> {
  @override
  String build() {
    _loadLang();
    return 'en';
  }

  Future<void> _loadLang() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString('language') ?? 'en';
  }

  Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    state = lang;
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, String>(() {
  return LanguageNotifier();
});

class ApiKeyNotifier extends Notifier<String?> {
  @override
  String? build() {
    _loadKey();
    return null; // Initial state while loading
  }

  Future<void> _loadKey() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString('gemini_api_key');
  }

  Future<void> setKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gemini_api_key', key);
    state = key;
  }
}

final apiKeyProvider = NotifierProvider<ApiKeyNotifier, String?>(() {
  return ApiKeyNotifier();
});

class ShopProfileNotifier extends Notifier<ShopProfile> {
  @override
  ShopProfile build() {
    _loadProfile();
    return ShopProfile(shopkeeperName: 'Shopkeeper Name', storeName: 'Store Name');
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    state = ShopProfile(
      shopkeeperName: prefs.getString('shopkeeperName') ?? 'Shopkeeper Name',
      storeName: prefs.getString('storeName') ?? 'Store Name',
      profileImagePath: prefs.getString('profileImagePath'),
      contactNumber: prefs.getString('contactNumber'),
    );
  }

  Future<void> updateProfile({String? name, String? store, String? imagePath, String? contactNumber}) async {
    final prefs = await SharedPreferences.getInstance();
    
    if (name != null) await prefs.setString('shopkeeperName', name);
    if (store != null) await prefs.setString('storeName', store);
    if (imagePath != null) await prefs.setString('profileImagePath', imagePath);
    if (contactNumber != null) await prefs.setString('contactNumber', contactNumber);
    
    state = state.copyWith(
      shopkeeperName: name,
      storeName: store,
      profileImagePath: imagePath,
      contactNumber: contactNumber,
    );
  }
}

final shopProfileProvider = NotifierProvider<ShopProfileNotifier, ShopProfile>(() {
  return ShopProfileNotifier();
});

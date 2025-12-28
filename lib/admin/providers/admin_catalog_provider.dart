import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/db_tables.dart';
import '../../data/safe_cast.dart';

class AdminCatalogProvider extends ChangeNotifier {
  final SupabaseClient sb;
  AdminCatalogProvider(this.sb);

  bool _booted = false;

  List<Map<String,dynamic>> categories = [];
  List<Map<String,dynamic>> services   = [];
  // Add-ons cache per service to avoid flicker
  final Map<int, List<Map<String,dynamic>>> addonsByService = {}; // per service
  final Map<int, Future<void>> _addonsLoading = {};

  Future<void> bootstrap() async {
    if (_booted) return;
    await loadCategories();
    await loadServices();
    _booted = true;
    notifyListeners();
  }

  // Categories
  Future<void> loadCategories({String q = ''}) async {
    final res = await sb
        .from(DbTables.categories)
        .select('id,name,icon_path,is_active,sort_order')
        .ilike('name','%$q%')
        .order('sort_order', ascending: true);
    categories = safeList(res);
    notifyListeners();
  }

  Future<int> upsertCategory(Map<String, dynamic> data) async {
    final r = await sb
        .from(DbTables.categories)
        .upsert(data, onConflict: 'id')
        .select('id')
        .single();
    await loadCategories();
    return r['id'] as int;
  }

  Future<void> deleteCategory(int id) async {
    await sb.from(DbTables.categories).delete().eq('id', id);
    await loadCategories();
  }

  // Services
  Future<void> loadServices({int? categoryId, String q = ''}) async {
    var qy = sb.from(DbTables.services).select(
      'id,category_id,name,description,base_price,price_unit,icon_path,'
      'is_active,is_focus,requires_options,included_area,per_unit_rate,unit_size,options_schema'
    );
    if (categoryId != null) qy = qy.eq('category_id', categoryId);
    if (q.isNotEmpty) qy = qy.ilike('name','%$q%');
    final res = await qy.order('name');
    services = safeList(res);
    notifyListeners();
  }

  Future<int> upsertService(Map<String,dynamic> data) async {
    final os = data['options_schema'];
    if (os is String) {
      try { data['options_schema'] = jsonDecode(os); } catch (_) {}
    }
    final r = await sb
        .from(DbTables.services)
        .upsert(data, onConflict: 'id')
        .select('id')
        .single();
    await loadServices(categoryId: data['category_id'] as int?);
    return r['id'] as int;
  }

  Future<void> deleteService(int id) async {
    await sb.from(DbTables.services).delete().eq('id', id);
    await loadServices();
  }

  // Per-service Add-ons (memoized)
  Future<void> loadServiceAddons(int serviceId) {
    final existing = _addonsLoading[serviceId];
    if (existing != null) return existing;
    if (addonsByService.containsKey(serviceId)) {
      // We already have cached data; avoid reloading to prevent flicker.
      return Future.value();
    }
    final fut = _loadServiceAddonsInternal(serviceId);
    _addonsLoading[serviceId] = fut;
    return fut.whenComplete(() => _addonsLoading.remove(serviceId));
  }

  Future<void> _loadServiceAddonsInternal(int serviceId) async {
    final res = await sb
        .from(DbTables.addons)
        .select('id,service_id,name,price,is_active')
        .eq('service_id', serviceId)
        .order('name');
    addonsByService[serviceId] = safeList(res);
    notifyListeners();
  }

  Future<int> upsertServiceAddon(Map<String, dynamic> data) async {
    final payload = <String, dynamic>{
      if (data['id'] != null) 'id': data['id'],
      'service_id': data['service_id'],
      'name': (data['name'] ?? '').toString().trim(),
      'price': (data['price'] is num) ? data['price'] : num.tryParse('${data['price']}') ?? 0,
      'is_active': data['is_active'] ?? true,
    };
    final r = await sb
        .from(DbTables.addons)
        .upsert(payload, onConflict: 'id')
        .select('id,service_id')
        .single();
    await loadServiceAddons(r['service_id'] as int);
    return r['id'] as int;
  }

  Future<void> deleteServiceAddon(int id, int serviceId) async {
    await sb.from(DbTables.addons).delete().eq('id', id);
    await loadServiceAddons(serviceId);
  }

  Future<void> upsertServiceAddonsBulk(int serviceId, List<Map<String, dynamic>> rows) async {
    if (rows.isEmpty) return;
    final payload = [
      for (final r in rows)
        {
          'service_id': serviceId,
          'name': (r['name'] ?? '').toString().trim(),
          'price': (r['price'] is num) ? r['price'] : num.tryParse('${r['price']}') ?? 0,
          'is_active': r['is_active'] ?? true,
        }
    ];
    await sb.from(DbTables.addons).insert(payload);
    await loadServiceAddons(serviceId);
  }
}

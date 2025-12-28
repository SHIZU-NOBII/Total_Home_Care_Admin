import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/db_tables.dart';
import '../../data/safe_cast.dart';

class AdminOrdersProvider extends ChangeNotifier {
  final SupabaseClient sb;
  AdminOrdersProvider(this.sb);

  bool _booted = false;
  String? lastError;
  List<Map<String, dynamic>> rows = [];

  Future<void> bootstrap() async {
    if (_booted) return;
    await load();
    _booted = true;
  }

  Future<void> load() async {
    try {
      final res = await sb
          .from(DbTables.orders)
          .select('''
            id, created_at, status, payment_method, subtotal, discount, total, notes,
            user:user_id ( full_name, phone ),
            address:address_id ( id, label, line1, city ),
            items:order_items (
              id, service_id, qty, unit_price, line_total, options,
              service:services ( name ),
              addons:order_item_addons (
                id, price,
                addon:service_addons ( name )
              )
            )
          ''')
          .order('created_at', ascending: false);
      rows = safeList(res);
      lastError = null;
    } catch (e) {
      lastError = '$e';
      rethrow;
    } finally {
      notifyListeners();
    }
  }

  Future<void> updateStatus(int orderId, String newStatus) async {
    try {
      await sb.from(DbTables.orders).update({'status': newStatus}).eq('id', orderId);
      await load();
    } catch (e) {
      lastError = '$e';
      notifyListeners();
      rethrow;
    }
  }
}

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminAuthProvider extends ChangeNotifier {
  final SupabaseClient sb;
  AdminAuthProvider(this.sb) {
    sb.auth.onAuthStateChange.listen((_) => refresh());
    refresh();
  }

  bool _ready = false;
  bool get ready => _ready;

  User? _user;
  User? get user => _user;

  String? _role;
  bool get isAdmin => (_role ?? '').toLowerCase() == 'admin';

  /// Force fetch user + role now
  Future<void> refresh() async {
    _ready = false;
    notifyListeners();

    _user = sb.auth.currentUser;
    _role = null;

    if (_user != null) {
      try {
        final r = await sb
            .from('profiles')
            .select('role')
            .eq('user_id', _user!.id)
            .maybeSingle();
        _role = (r?['role'] as String?)?.toLowerCase();
      } catch (_) {
        _role = null;
      }
    }
    _ready = true;
    notifyListeners();
  }

  Future<void> signOut() async {
    await sb.auth.signOut();
    await refresh();
  }
}

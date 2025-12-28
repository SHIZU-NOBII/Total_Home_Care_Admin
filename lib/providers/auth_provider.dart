import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/db_tables.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseClient sb;
  AuthProvider(this.sb);

  User? _user;
  Map<String, dynamic>? _profile;
  bool _booted = false;

  User? get user => _user;
  String? get role => _profile?['role'] as String?;
  bool get isAdmin => (role ?? '').toLowerCase() == 'admin';
  bool get booted => _booted;

  Future<void> bootstrap() async {
    _user = sb.auth.currentUser;
    if (_user != null) {
      await fetchProfile();
    }
    sb.auth.onAuthStateChange.listen((event) async {
      _user = sb.auth.currentUser;
      if (_user != null) {
        await fetchProfile();
      } else {
        _profile = null;
      }
      notifyListeners();
    });
    _booted = true;
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    if (_user == null) return;
    final res = await sb.from(DbTables.profiles)
        .select('user_id, full_name, phone, role')
        .eq('user_id', _user!.id)
        .maybeSingle();
    _profile = (res ?? {});
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    await sb.auth.signInWithPassword(email: email, password: password);
    _user = sb.auth.currentUser;
    await fetchProfile();
  }

  Future<void> signOut() async {
    await sb.auth.signOut();
    _user = null;
    _profile = null;
    notifyListeners();
  }
}

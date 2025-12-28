// import 'package:flutter/material.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import '../../data/db_tables.dart';
// import '../widgets/admin_scaffold.dart';

// class AdminUsersScreen extends StatefulWidget {
//   const AdminUsersScreen({super.key});
//   @override
//   State<AdminUsersScreen> createState() => _AdminUsersScreenState();
// }

// class _AdminUsersScreenState extends State<AdminUsersScreen> {
//   final sb = Supabase.instance.client;
//   List<Map<String,dynamic>> rows = [];
//   bool loading = true;
//   String? error;

//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }

//   Future<void> _load() async {
//     setState(() { loading = true; error = null; });
//     try {
//       final res = await sb.from(DbTables.profiles).select('user_id,full_name,phone,role');
//       rows = (res as List).map((e) => Map<String,dynamic>.from(e as Map)).toList();
//     } catch (e) {
//       error = '$e';
//     } finally {
//       setState(() { loading = false; });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AdminScaffold(
//       body: Padding(
//         padding: const EdgeInsets.all(12),
//         child: loading
//             ? const Center(child: CircularProgressIndicator())
//             : error != null
//                 ? Center(child: Text('Error: $error', style: const TextStyle(color: Colors.red)))
//                 : ListView.separated(
//                     itemCount: rows.length,
//                     separatorBuilder: (_, __) => const Divider(height: 1),
//                     itemBuilder: (_, i) {
//                       final r = rows[i];
//                       return ListTile(
//                         title: Text(r['full_name'] ?? '(no name)'),
//                         subtitle: Text('Role: ${r['role']} • Phone: ${r['phone']}'),
//                         trailing: Text(r['user_id'] ?? ''),
//                       );
//                     },
//                   ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // <-- required for Clipboard
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/db_tables.dart';
import '../widgets/admin_scaffold.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final sb = Supabase.instance.client;
  List<Map<String, dynamic>> _rows = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _loading = true;
  String? _error;

  final _q = TextEditingController();
  String? _roleFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res =
          await sb.from(DbTables.profiles).select('user_id,full_name,phone,role');
      _rows = (res as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      _applyFilters();
    } catch (e) {
      _error = '$e';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    final q = _q.text.trim().toLowerCase();
    final role = _roleFilter;
    _filtered = _rows.where((r) {
      final name = (r['full_name'] ?? '').toString().toLowerCase();
      final phone = (r['phone'] ?? '').toString().toLowerCase();
      final id = (r['user_id'] ?? '').toString().toLowerCase();
      final roleVal = (r['role'] ?? '').toString();
      final matchesQ =
          q.isEmpty || name.contains(q) || phone.contains(q) || id.contains(q);
      final matchesRole = role == null || role.isEmpty || roleVal == role;
      return matchesQ && matchesRole;
    }).toList();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final green = Colors.green.shade600;
    return AdminScaffold(
      body: Container(
        color: Colors.grey.shade50,
        padding: const EdgeInsets.all(16),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Error: $_error',
                          style: const TextStyle(color: Colors.red)),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Users',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${_filtered.length} / ${_rows.length}',
                              style: TextStyle(
                                  color: green, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Refresh',
                            onPressed: _load,
                            icon: const Icon(Icons.refresh),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: 340,
                            child: TextField(
                              controller: _q,
                              onChanged: (_) => _applyFilters(),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.search),
                                hintText:
                                    'Search by name, phone, or user ID',
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade300),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 220,
                            child: DropdownButtonFormField<String>(
                              value: _roleFilter,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Role',
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade300),
                                ),
                              ),
                              items: const [
                                DropdownMenuItem(
                                    value: null, child: Text('All')),
                                DropdownMenuItem(
                                    value: 'user', child: Text('user')),
                                DropdownMenuItem(
                                    value: 'admin', child: Text('admin')),
                              ],
                              onChanged: (v) {
                                _roleFilter = v;
                                _applyFilters();
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _load,
                          child: _filtered.isEmpty
                              ? ListView(
                                  children: const [
                                    SizedBox(height: 60),
                                    Center(child: Text('No users found')),
                                  ],
                                )
                              : ListView.separated(
                                  itemCount: _filtered.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (_, i) {
                                    final r = _filtered[i];
                                    final name =
                                        (r['full_name'] ?? '(no name)')
                                            .toString();
                                    final phone =
                                        (r['phone'] ?? '').toString();
                                    final role =
                                        (r['role'] ?? '').toString();
                                    final id =
                                        (r['user_id'] ?? '').toString();

                                    return Card(
                                      clipBehavior: Clip.antiAlias,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14)),
                                      child: Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                CircleAvatar(
                                                  radius: 18,
                                                  backgroundColor:
                                                      Colors.green.shade50,
                                                  child: Icon(Icons.person,
                                                      color: green),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(name,
                                                          style: const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700),
                                                          overflow: TextOverflow
                                                              .ellipsis),
                                                      const SizedBox(height: 2),
                                                      Row(
                                                        children: [
                                                          Icon(
                                                              Icons
                                                                  .badge_outlined,
                                                              size: 16,
                                                              color: Colors
                                                                  .grey.shade700),
                                                          const SizedBox(
                                                              width: 4),
                                                          _RoleChip(role: role),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                TextButton.icon(
                                                  onPressed: id.isEmpty
                                                      ? null
                                                      : () async {
                                                          try {
                                                            await Clipboard.setData(
                                                                ClipboardData(
                                                                    text: id));
                                                            if (mounted) {
                                                              ScaffoldMessenger
                                                                      .of(context)
                                                                  .showSnackBar(
                                                                const SnackBar(
                                                                    content: Text(
                                                                        'User ID copied')),
                                                              );
                                                            }
                                                          } catch (e) {
                                                            if (mounted) {
                                                              ScaffoldMessenger
                                                                      .of(context)
                                                                  .showSnackBar(
                                                                SnackBar(
                                                                    content: Text(
                                                                        'Copy failed: $e')),
                                                              );
                                                            }
                                                          }
                                                        },
                                                  icon: const Icon(Icons.copy,
                                                      size: 16),
                                                  label: const Text('Copy ID'),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            const Divider(height: 1),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 10),
                                              child: Wrap(
                                                spacing: 12,
                                                runSpacing: 8,
                                                children: [
                                                  _MetaChip(
                                                      icon: Icons.phone_iphone,
                                                      label: 'Phone',
                                                      value: phone.isEmpty
                                                          ? '-'
                                                          : phone),
                                                  _MetaChip(
                                                      icon: Icons.perm_identity,
                                                      label: 'User ID',
                                                      value: id.isEmpty
                                                          ? '-'
                                                          : id),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _MetaChip(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final muted = Colors.grey.shade700;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: muted),
          const SizedBox(width: 6),
          Text('$label: ',
              style:
                  TextStyle(color: muted, fontWeight: FontWeight.w600)),
          Flexible(child: Text(value, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String role;
  const _RoleChip({required this.role});

  @override
  Widget build(BuildContext context) {
    Color color;
    Color text;
    switch (role) {
      case 'admin':
        color = Colors.green.shade50;
        text = Colors.green.shade800;
        break;
      default:
        color = Colors.blueGrey.shade50;
        text = Colors.blueGrey.shade800;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Text(role.isEmpty ? '-' : role,
          style: TextStyle(
              color: text, fontWeight: FontWeight.w700, fontSize: 12.5)),
    );
  }
}

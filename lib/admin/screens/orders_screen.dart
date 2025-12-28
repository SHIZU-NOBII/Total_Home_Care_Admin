// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../widgets/admin_scaffold.dart';
// import '../widgets/admin_required.dart';
// import '../widgets/admin_async_gate.dart';
// import '../providers/admin_orders_provider.dart';

// class AdminOrdersScreen extends StatelessWidget {
//   const AdminOrdersScreen({super.key});
//   @override
//   Widget build(BuildContext context) {
//     return AdminRequired(
//       child: Consumer<AdminOrdersProvider>(
//         builder: (context, p, _) => AdminAsyncGate(
//           title: 'Orders',
//           load: () => p.bootstrap(),
//           child: AdminScaffold(
//             body: _OrdersBody(),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _OrdersBody extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final p = context.watch<AdminOrdersProvider>();
//     if (p.lastError != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Text('Error: ${p.lastError}', style: const TextStyle(color: Colors.red)),
//         ),
//       );
//     }
//     final items = p.rows;
//     if (items.isEmpty) {
//       return const Center(child: Text('No orders yet'));
//     }
//     return ListView.separated(
//       padding: const EdgeInsets.all(16),
//       separatorBuilder: (_, __) => const Divider(),
//       itemCount: items.length,
//       itemBuilder: (_, i) {
//         final o = items[i];
//         final id = o['id'];
//         final status = (o['status'] ?? '').toString();
//         final total = (o['total'] ?? 0).toString();
//         final user = o['user'] as Map<String, dynamic>?;
//         final addr = o['address'] as Map<String, dynamic>?;

//         return Card(
//           child: Padding(
//             padding: const EdgeInsets.all(12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text('Order #$id • $status • Total $total', style: const TextStyle(fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 6),
//                 Text('Customer: ${user?['full_name'] ?? '-'}  •  ${user?['phone'] ?? ''}'),
//                 Text('Address: ${addr?['label'] ?? ''}  •  ${addr?['line1'] ?? ''}, ${addr?['city'] ?? ''}'),
//                 const SizedBox(height: 8),
//                 const Text('Items:', style: TextStyle(decoration: TextDecoration.underline)),
//                 ...(((o['items'] as List?) ?? []).map((it) {
//                   final m = Map<String, dynamic>.from(it as Map);
//                   final svc = Map<String, dynamic>.from((m['service'] ?? {}) as Map);
//                   final addons = ((m['addons'] as List?) ?? []).cast<Map>();
//                   return Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 4),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text('${svc['name'] ?? 'Service'} x${m['qty']} • ${m['line_total']}'),
//                         if (addons.isNotEmpty)
//                           Padding(
//                             padding: const EdgeInsets.only(left: 8, top: 2),
//                             child: Text(
//                               'Add-ons: ' +
//                                   addons.map((a) {
//                                     final aa = Map<String, dynamic>.from(a as Map);
//                                     final ad = Map<String, dynamic>.from((aa['addon'] ?? {}) as Map);
//                                     return '${ad['name']} (${aa['price']})';
//                                   }).join(', '),
//                             ),
//                           ),
//                       ],
//                     ),
//                   );
//                 })).cast<Widget>().toList(),
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     const Text('Update status:'),
//                     const SizedBox(width: 8),
//                     DropdownButton<String>(
//                       value: status,
//                       items: const [
//                         DropdownMenuItem(value: 'NEW', child: Text('NEW')),
//                         DropdownMenuItem(value: 'ACCEPTED', child: Text('ACCEPTED')),
//                         DropdownMenuItem(value: 'ASSIGNED', child: Text('ASSIGNED')),
//                         DropdownMenuItem(value: 'IN_PROGRESS', child: Text('IN_PROGRESS')),
//                         DropdownMenuItem(value: 'COMPLETED', child: Text('COMPLETED')),
//                         DropdownMenuItem(value: 'CANCELED', child: Text('CANCELED')),
//                       ],
//                       onChanged: (v) async {
//                         if (v == null) return;
//                         await context.read<AdminOrdersProvider>().updateStatus(id as int, v);
//                         if (context.mounted) {
//                           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status updated')));
//                         }
//                       },
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart'; // Clipboard
// import 'package:supabase_flutter/supabase_flutter.dart';

// import '../widgets/admin_scaffold.dart';

// class AdminUsersScreen extends StatefulWidget {
//   const AdminUsersScreen({super.key});

//   @override
//   State<AdminUsersScreen> createState() => _AdminUsersScreenState();
// }

// class _AdminUsersScreenState extends State<AdminUsersScreen> {
//   final sb = Supabase.instance.client;

//   final TextEditingController _searchCtrl = TextEditingController();
//   String? _roleFilter; // null = All
//   Timer? _debounce;

//   List<Map<String, dynamic>> _rows = [];
//   List<Map<String, dynamic>> _filtered = [];

//   bool _loading = true;
//   String? _error;

//   @override
//   void initState() {
//     super.initState();
//     _load();

//     // Small debounce for search typing
//     _searchCtrl.addListener(() {
//       _debounce?.cancel();
//       _debounce = Timer(const Duration(milliseconds: 250), _applyFilters);
//     });
//   }

//   @override
//   void dispose() {
//     _debounce?.cancel();
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _load() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     try {
//       final res = await sb
//           .from('profiles')
//           .select('user_id,full_name,phone,role')
//           .order('full_name', ascending: true);

//       _rows = (res as List)
//           .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map))
//           .toList();

//       _applyFilters();
//     } catch (e) {
//       _error = '$e';
//     } finally {
//       if (!mounted) return;
//       setState(() {
//         _loading = false;
//       });
//     }
//   }

//   void _applyFilters() {
//     final q = _searchCtrl.text.trim().toLowerCase();
//     final role = _roleFilter;

//     List<Map<String, dynamic>> list = List.of(_rows);

//     if (role != null && role.isNotEmpty) {
//       list = list.where((r) => (r['role'] ?? '').toString() == role).toList();
//     }

//     if (q.isNotEmpty) {
//       list = list.where((r) {
//         final name = (r['full_name'] ?? '').toString().toLowerCase();
//         final phone = (r['phone'] ?? '').toString().toLowerCase();
//         final email = (r['email'] ?? '').toString().toLowerCase();
//         final id = (r['user_id'] ?? '').toString().toLowerCase();
//         return name.contains(q) ||
//             phone.contains(q) ||
//             email.contains(q) ||
//             id.contains(q);
//       }).toList();
//     }

//     if (!mounted) return;
//     setState(() {
//       _filtered = list;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final green = Colors.green.shade600;

//     return AdminScaffold(
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: _loading
//             ? const Center(child: CircularProgressIndicator())
//             : _error != null
//                 ? Center(
//                     child: Text(
//                       'Error: $_error',
//                       style: const TextStyle(color: Colors.red),
//                     ),
//                   )
//                 : Column(
//                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                     children: [
//                       // Header / Filters
//                       Wrap(
//                         spacing: 12,
//                         runSpacing: 12,
//                         crossAxisAlignment: WrapCrossAlignment.center,
//                         children: [
//                           Text(
//                             'Users',
//                             style: Theme.of(context)
//                                 .textTheme
//                                 .titleLarge
//                                 ?.copyWith(fontWeight: FontWeight.w700),
//                           ),
//                           const SizedBox(width: 12),
//                           ConstrainedBox(
//                             constraints: const BoxConstraints(maxWidth: 360),
//                             child: TextField(
//                               controller: _searchCtrl,
//                               decoration: InputDecoration(
//                                 prefixIcon: const Icon(Icons.search),
//                                 hintText: 'Search by name, phone, email, or ID',
//                                 isDense: true,
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                   borderSide: BorderSide(
//                                     color: Colors.grey.shade300,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                           SizedBox(
//                             width: 220,
//                             child: DropdownButtonFormField<String?>(
//                               value: _roleFilter, // nullable value allowed
//                               isExpanded: true,
//                               decoration: InputDecoration(
//                                 labelText: 'Role',
//                                 isDense: true,
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                   borderSide: BorderSide(
//                                     color: Colors.grey.shade300,
//                                   ),
//                                 ),
//                               ),
//                               items: const <DropdownMenuItem<String?>>[
//                                 DropdownMenuItem<String?>(
//                                     value: null, child: Text('All')),
//                                 DropdownMenuItem<String?>(
//                                     value: 'user', child: Text('user')),
//                                 DropdownMenuItem<String?>(
//                                     value: 'admin', child: Text('admin')),
//                               ],
//                               onChanged: (String? v) {
//                                 _roleFilter = v;
//                                 _applyFilters();
//                               },
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           ElevatedButton.icon(
//                             onPressed: _load,
//                             icon: const Icon(Icons.refresh),
//                             label: const Text('Refresh'),
//                           ),
//                           const Spacer(),
//                           Text(
//                             '${_filtered.length} of ${_rows.length}',
//                             style: Theme.of(context).textTheme.bodySmall,
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),

//                       // List
//                       Expanded(
//                         child: _filtered.isEmpty
//                             ? const Center(child: Text('No users found'))
//                             : ListView.separated(
//                                 itemCount: _filtered.length,
//                                 separatorBuilder: (_, __) =>
//                                     const SizedBox(height: 10),
//                                 itemBuilder: (_, i) {
//                                   final r = _filtered[i];
//                                   final name =
//                                       (r['full_name'] ?? '(no name)').toString();
//                                   final role =
//                                       (r['role'] ?? 'user').toString();
//                                   final phone =
//                                       (r['phone'] ?? '—').toString();
//                                   final id = (r['user_id'] ?? '').toString();

//                                   return Card(
//                                     elevation: 1,
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     child: Padding(
//                                       padding: const EdgeInsets.all(14),
//                                       child: Row(
//                                         children: [
//                                           // Avatar-like bullet
//                                           CircleAvatar(
//                                             radius: 18,
//                                             backgroundColor:
//                                                 Colors.green.shade50,
//                                             child: Icon(
//                                               Icons.person_outline,
//                                               color: green,
//                                             ),
//                                           ),
//                                           const SizedBox(width: 12),
//                                           // Info
//                                           Expanded(
//                                             child: Column(
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.start,
//                                               children: [
//                                                 Row(
//                                                   children: [
//                                                     Flexible(
//                                                       child: Text(
//                                                         name,
//                                                         style: const TextStyle(
//                                                           fontWeight:
//                                                               FontWeight.w700,
//                                                         ),
//                                                         overflow: TextOverflow
//                                                             .ellipsis,
//                                                       ),
//                                                     ),
//                                                     const SizedBox(width: 8),
//                                                     Container(
//                                                       padding:
//                                                           const EdgeInsets
//                                                               .symmetric(
//                                                               horizontal: 8,
//                                                               vertical: 2),
//                                                       decoration: BoxDecoration(
//                                                         color:
//                                                             role == 'admin'
//                                                                 ? Colors.orange
//                                                                     .shade50
//                                                                 : Colors.green
//                                                                     .shade50,
//                                                         borderRadius:
//                                                             BorderRadius
//                                                                 .circular(20),
//                                                       ),
//                                                       child: Text(
//                                                         role,
//                                                         style: TextStyle(
//                                                           color: role ==
//                                                                   'admin'
//                                                               ? Colors.orange
//                                                                   .shade700
//                                                               : green,
//                                                           fontSize: 12,
//                                                           fontWeight:
//                                                               FontWeight.w600,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                                 const SizedBox(height: 4),
//                                                 Text(
//                                                   'Phone: $phone',
//                                                   style: Theme.of(context)
//                                                       .textTheme
//                                                       .bodySmall,
//                                                 ),
//                                                 const SizedBox(height: 2),
//                                                 Text(
//                                                   'ID: $id',
//                                                   style: Theme.of(context)
//                                                       .textTheme
//                                                       .bodySmall
//                                                       ?.copyWith(
//                                                           color: Colors
//                                                               .grey.shade600),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                           const SizedBox(width: 12),
//                                           // Actions
//                                           IconButton(
//                                             tooltip: 'Copy ID',
//                                             onPressed: id.isEmpty
//                                                 ? null
//                                                 : () async {
//                                                     await Clipboard.setData(
//                                                         ClipboardData(
//                                                             text: id));
//                                                     if (!mounted) return;
//                                                     ScaffoldMessenger.of(
//                                                             context)
//                                                         .showSnackBar(
//                                                       const SnackBar(
//                                                         content: Text(
//                                                             'User ID copied'),
//                                                       ),
//                                                     );
//                                                   },
//                                             icon: const Icon(
//                                               Icons.copy_all_outlined,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                       ),
//                     ],
//                   ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/admin_scaffold.dart';
import '../widgets/admin_required.dart';
import '../widgets/admin_async_gate.dart';
import '../providers/admin_orders_provider.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminRequired(
      child: Consumer<AdminOrdersProvider>(
        builder: (context, p, _) => AdminAsyncGate(
          title: 'Orders',
          load: () => p.bootstrap(),
          child: const AdminScaffold(
            body: _OrdersBody(),
          ),
        ),
      ),
    );
  }
}

//                   Padding(
//                     padding: const EdgeInsets.only(top: 12),
//                     child: Row(
//                       children: [
//                         Text('Update status:',
//                             style: TextStyle(
//                                 color: Colors.grey.shade800,
//                                 fontWeight: FontWeight.w600)),
//                         const SizedBox(width: 10),
//                         SizedBox(
//                           width: 220,
//                           child: DropdownButtonFormField<String>(
//                             value: status,
//                             isExpanded: true,
//                             decoration: InputDecoration(
//                               isDense: true,
//                               contentPadding: const EdgeInsets.symmetric(
//                                   horizontal: 12, vertical: 10),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                                 borderSide:
//                                     BorderSide(color: Colors.grey.shade300),
//                               ),
//                               enabledBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                                 borderSide:
//                                     BorderSide(color: Colors.grey.shade300),
//                               ),
//                             ),
//                             items: const [
//                               DropdownMenuItem(
//                                   value: 'NEW', child: Text('NEW')),
//                               DropdownMenuItem(
//                                   value: 'ACCEPTED', child: Text('ACCEPTED')),
//                               DropdownMenuItem(
//                                   value: 'ASSIGNED', child: Text('ASSIGNED')),
//                               DropdownMenuItem(
//                                   value: 'IN_PROGRESS',
//                                   child: Text('IN_PROGRESS')),
//                               DropdownMenuItem(
//                                   value: 'COMPLETED', child: Text('COMPLETED')),
//                               DropdownMenuItem(
//                                   value: 'CANCELED', child: Text('CANCELED')),
//                             ],
//                             onChanged: (v) async {
//                               if (v == null) return;
//                               await context
//                                   .read<AdminOrdersProvider>()
//                                   .updateStatus(id as int, v);
//                               if (context.mounted) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                     const SnackBar(
//                                         content: Text('Status updated')));
//                               }
//                             },
//                           ),
//                         ),
//                         const Spacer(),
//                         Row(
//                           children: [
//                             Icon(Icons.summarize_outlined,
//                                 size: 18, color: Colors.grey.shade700),
//                             const SizedBox(width: 6),
//                             Text(
//                               'Total: ${total is num ? total.toStringAsFixed(2) : total.toString()}',
//                               style:
//                                   const TextStyle(fontWeight: FontWeight.w700),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

class _OrdersBody extends StatefulWidget {
  const _OrdersBody();

  @override
  State<_OrdersBody> createState() => _OrdersBodyState();
}

class _OrdersBodyState extends State<_OrdersBody> {
  String? _statusFilter;

  Color _statusColor(String s) {
    switch (s) {
      case 'NEW':
        return Colors.blueGrey.shade600;
      case 'ACCEPTED':
        return Colors.blue.shade700;
      case 'ASSIGNED':
        return Colors.indigo.shade700;
      case 'IN_PROGRESS':
        return Colors.orange.shade700;
      case 'COMPLETED':
        return Colors.green.shade700;
      case 'CANCELED':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AdminOrdersProvider>();
    final green = Colors.green.shade600;

    if (p.lastError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Error: ${p.lastError}',
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    // Apply filter
    final allItems = p.rows;
    final items = _statusFilter == null
        ? allItems
        : allItems
            .where((o) =>
                (o['status'] ?? '').toString().toUpperCase() ==
                _statusFilter!.toUpperCase())
            .toList();

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'No Orders Found',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => setState(() => _statusFilter = null),
              icon: Icon(Icons.clear, size: 30, color: Colors.green.shade400),
              label: Text(
                'Clear Filter',
                style: TextStyle(color: Colors.green.shade400),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                elevation: 0,
                side: BorderSide(color: Colors.green.shade400),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      color: Colors.grey.shade50,
      child: Column(
        children: [
          // FILTER BAR
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    // ignore: deprecated_member_use
                    value: _statusFilter,
                    decoration: InputDecoration(
                      labelText: 'Filter by Status',
                      labelStyle: TextStyle(color: Colors.grey.shade700),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.green.shade700),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.green.shade700),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            BorderSide(color: Colors.green.shade800, width: 2),
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 14),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    dropdownColor: Colors.white,

                    iconEnabledColor: Colors.green.shade700,
                    style: TextStyle(color: Colors.grey.shade900),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('All')),
                      DropdownMenuItem(value: 'NEW', child: Text('NEW')),
                      DropdownMenuItem(
                          value: 'ACCEPTED', child: Text('ACCEPTED')),
                      DropdownMenuItem(
                          value: 'ASSIGNED', child: Text('ASSIGNED')),
                      DropdownMenuItem(
                          value: 'IN_PROGRESS', child: Text('IN_PROGRESS')),
                      DropdownMenuItem(
                          value: 'COMPLETED', child: Text('COMPLETED')),
                      DropdownMenuItem(
                          value: 'CANCELED', child: Text('CANCELED')),
                    ],
                    onChanged: (v) => setState(() => _statusFilter = v),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () => setState(() => _statusFilter = null),
                  icon:
                      Icon(Icons.clear, size: 18, color: Colors.green.shade400),
                  label: Text(
                    'Clear',
                    style: TextStyle(color: Colors.green.shade400),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    elevation: 0,
                    side: BorderSide(color: Colors.green.shade400),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                        vertical: 13, horizontal: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),

          // 📋 LIST VIEW
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: items.length,
              itemBuilder: (_, i) {
                // ignore: unnecessary_cast
                final o = items[i] as Map<String, dynamic>;
                final id = o['id'];
                final status = (o['status'] ?? '').toString();
                final total = (o['total'] ?? 0);
                final user = (o['user'] as Map<String, dynamic>?) ?? const {};
                final addr =
                    (o['address'] as Map<String, dynamic>?) ?? const {};
                final createdAt = (o['created_at'] ?? '').toString();
                final scheduled = (o['scheduled_at'] ?? '').toString();
                final pm = (o['payment_method'] ?? '').toString();

                return Card(
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header row
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Order #$id',
                                style: TextStyle(
                                  color: green,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: _statusColor(status).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  color: _statusColor(status),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                const Icon(Icons.payments_outlined,
                                    size: 18, color: Colors.black54),
                                const SizedBox(width: 4),
                                Text(
                                  pm.isEmpty ? '-' : pm,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // Meta row
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            _MetaChip(
                                icon: Icons.calendar_today_outlined,
                                label: 'Created',
                                value: createdAt.isEmpty ? '-' : createdAt),
                            _MetaChip(
                                icon: Icons.schedule,
                                label: 'Scheduled',
                                value: scheduled.isEmpty ? '-' : scheduled),
                            _MetaChip(
                                icon: Icons.attach_money,
                                label: 'Total',
                                value: total is num
                                    ? total.toStringAsFixed(2)
                                    : total.toString()),
                          ],
                        ),

                        const SizedBox(height: 12),
                        const Divider(height: 1),

                        // Customer & Address
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _InfoBlock(
                                  title: 'Customer',
                                  lines: [
                                    user['full_name']?.toString() ?? '-',
                                    if ((user['phone'] ?? '')
                                        .toString()
                                        .isNotEmpty)
                                      user['phone'].toString(),
                                    if ((user['email'] ?? '')
                                        .toString()
                                        .isNotEmpty)
                                      user['email'].toString(),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _InfoBlock(
                                  title: 'Address',
                                  lines: [
                                    (addr['label'] ?? '').toString(),
                                    [
                                      (addr['line1'] ?? '').toString(),
                                      (addr['city'] ?? '').toString(),
                                    ].where((e) => e.isNotEmpty).join(', '),
                                  ].where((e) => e.isNotEmpty).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),
                        const Divider(height: 1),

                        // Items
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Items',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              ...(((o['items'] as List?) ?? []).map((it) {
                                final m = Map<String, dynamic>.from(it as Map);
                                final svc = Map<String, dynamic>.from(
                                    (m['service'] ?? {}) as Map);
                                final addons =
                                    ((m['addons'] as List?) ?? []).cast<Map>();
                                final qty = m['qty'];
                                final lineTotal = m['line_total'];

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    border:
                                        Border.all(color: Colors.grey.shade200),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.home_repair_service,
                                              size: 18, color: Colors.black54),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              '${svc['name'] ?? 'Service'}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                          Text(
                                            'x$qty  •  ${lineTotal ?? '-'}',
                                            style: TextStyle(
                                                color: Colors.grey.shade700,
                                                fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                      if (addons.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: addons.map((a) {
                                            final aa =
                                                Map<String, dynamic>.from(
                                                    a as Map);
                                            final ad =
                                                Map<String, dynamic>.from(
                                                    (aa['addon'] ?? {}) as Map);
                                            final label =
                                                '${ad['name']} (${aa['price']})';
                                            return Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4),
                                              decoration: BoxDecoration(
                                                color: Colors.green.shade50,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                label,
                                                style: TextStyle(
                                                  color: Colors.green.shade800,
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              })).cast<Widget>().toList(),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),
                        const Divider(height: 1),

                        // Footer action: update status
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Row(
                            children: [
                              Text('Update status:',
                                  style: TextStyle(
                                      color: Colors.grey.shade800,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 220,
                                child: DropdownButtonFormField<String>(
                                  value: status,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                          color: Colors.grey.shade300),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                          color: Colors.grey.shade300),
                                    ),
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'NEW', child: Text('NEW')),
                                    DropdownMenuItem(
                                        value: 'ACCEPTED',
                                        child: Text('ACCEPTED')),
                                    DropdownMenuItem(
                                        value: 'ASSIGNED',
                                        child: Text('ASSIGNED')),
                                    DropdownMenuItem(
                                        value: 'IN_PROGRESS',
                                        child: Text('IN_PROGRESS')),
                                    DropdownMenuItem(
                                        value: 'COMPLETED',
                                        child: Text('COMPLETED')),
                                    DropdownMenuItem(
                                        value: 'CANCELED',
                                        child: Text('CANCELED')),
                                  ],
                                  onChanged: (v) async {
                                    if (v == null) return;
                                    await context
                                        .read<AdminOrdersProvider>()
                                        .updateStatus(id as int, v);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text('Status updated')));
                                    }
                                  },
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  Icon(Icons.summarize_outlined,
                                      size: 18, color: Colors.grey.shade700),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Total: ${total is num ? total.toStringAsFixed(2) : total.toString()}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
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
        ],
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
          Text(
            '$label: ',
            style: TextStyle(color: muted, fontWeight: FontWeight.w600),
          ),
          Flexible(child: Text(value, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final String title;
  final List<String> lines;
  const _InfoBlock({required this.title, required this.lines});

  @override
  Widget build(BuildContext context) {
    final label = TextStyle(color: Colors.grey.shade900);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(fontSize: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: label.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            ...lines.map((e) => Text(e)),
          ],
        ),
      ),
    );
  }
}

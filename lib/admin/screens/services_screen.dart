// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'dart:async';
// import '../widgets/admin_scaffold.dart';
// import '../widgets/master_detail.dart';
// import '../widgets/admin_async_gate.dart';
// import '../providers/admin_catalog_provider.dart';
// import '../widgets/option_builder.dart';

// class AdminServicesScreen extends StatefulWidget {
//   const AdminServicesScreen({super.key});
//   @override
//   State<AdminServicesScreen> createState() => _AdminServicesScreenState();
// }

// class _AdminServicesScreenState extends State<AdminServicesScreen> {
//   Map<String, dynamic>? _selectedRow;

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<AdminCatalogProvider>(
//       builder: (ctx, p, _) => AdminAsyncGate(
//         title: 'Services',
//         load: () async => p.bootstrap(),
//         child: AdminScaffold(
//           body: MasterDetail(
//             master: _ServicesMaster(
//               onSelect: (row) => setState(() => _selectedRow = row),
//               onCreate: () => setState(() => _selectedRow = {'id': 0}),
//             ),
//             detail: _ServiceDetail(row: _selectedRow),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _ServicesMaster extends StatefulWidget {
//   final void Function(Map<String, dynamic> row) onSelect;
//   final VoidCallback onCreate;
//   const _ServicesMaster({required this.onSelect, required this.onCreate});

//   @override
//   State<_ServicesMaster> createState() => _ServicesMasterState();
// }

// class _ServicesMasterState extends State<_ServicesMaster> {
//   final _q = TextEditingController();
//   int? _filterCategoryId;
//   Timer? _deb;

//   @override
//   void dispose() {
//     _deb?.cancel();
//     _q.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final p = context.watch<AdminCatalogProvider>();
//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.all(12),
//           child: TextField(
//             controller: _q,
//             decoration: const InputDecoration(
//               prefixIcon: Icon(Icons.search),
//               hintText: 'Search services',
//             ),
//             onChanged: (v) {
//               _deb?.cancel();
//               _deb = Timer(const Duration(milliseconds: 250), () {
//                 if (!mounted) return;
//                 WidgetsBinding.instance.addPostFrameCallback((_) {
//                   p.loadServices(categoryId: _filterCategoryId, q: v);
//                 });
//               });
//             },
//           ),
//         ),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 12),
//           child: DropdownButtonFormField<int?>(
//             isExpanded: true,
//             value: _filterCategoryId,
//             items: [
//               const DropdownMenuItem(value: null, child: Text('All categories')),
//               ...p.categories.map((c) => DropdownMenuItem<int?>(
//                     value: c['id'] as int,
//                     child: Text(c['name'] as String),
//                   )),
//             ],
//             onChanged: (v) {
//               setState(() => _filterCategoryId = v);
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 p.loadServices(categoryId: v, q: _q.text);
//               });
//             },
//           ),
//         ),
//         const SizedBox(height: 8),
//         ElevatedButton.icon(
//           onPressed: widget.onCreate,
//           icon: const Icon(Icons.add),
//           label: const Text('New service'),
//         ),
//         const Divider(),
//         Expanded(
//           child: ListView.builder(
//             itemCount: p.services.length,
//             itemBuilder: (_, i) {
//               final row = Map<String, dynamic>.from(p.services[i]);
//               return ListTile(
//                 title: Text((row['name'] ?? '') as String),
//                 subtitle: Text('ID ${row['id'] ?? 'new'}'),
//                 onTap: () => widget.onSelect(row),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _ServiceDetail extends StatefulWidget {
//   final Map<String, dynamic>? row;
//   const _ServiceDetail({required this.row});

//   @override
//   State<_ServiceDetail> createState() => _ServiceDetailState();
// }

// class _ServiceDetailState extends State<_ServiceDetail> {
//   final _form = GlobalKey<FormState>();
//   final _data = <String, dynamic>{};
//   int? _catId;
//   final _addonNameCtrl = TextEditingController();
//   final _addonPriceCtrl = TextEditingController();

//   @override
//   void dispose() {
//     _addonNameCtrl.dispose();
//     _addonPriceCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (widget.row == null) {
//       return const Center(child: Text('Select a service or create new'));
//     }

//     final p = context.read<AdminCatalogProvider>();
//     final row = widget.row!;
//     final dynamic initSchema = row['options_schema'];

//     void setField(String k, dynamic v) => _data[k] = v;

//     return Form(
//       key: _form,
//       child: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           DropdownButtonFormField<int>(
//             isExpanded: true,
//             value: () {
//               final ids = p.categories.map((c) => c['id'] as int).toSet();
//               final incoming = _catId ?? (row['category_id'] as int?);
//               return (incoming != null && ids.contains(incoming)) ? incoming : null;
//             }(),
//             items: p.categories
//                 .map((c) => DropdownMenuItem<int>(
//                       value: c['id'] as int,
//                       child: Text(c['name'] as String),
//                     ))
//                 .toList(),
//             decoration: const InputDecoration(labelText: 'Category'),
//             validator: (v) => v == null ? 'Select category' : null,
//             onChanged: (v) {
//               setState(() => _catId = v);
//               setField('category_id', v);
//             },
//           ),
//           const SizedBox(height: 8),
          // Image uploader replaces free-text icon selection
          // ImageUploader(
          //   folder: 'service-icons',
          //   initialUrl: row['icon_path'] as String?,
          //   onChanged: (url, objectPath) {
          //     setField('icon_path', url);
          //     if (mounted) setState(() {});
          //   },
          // ),
          // const SizedBox(height: 8),
//           TextFormField(
//             initialValue: row['name'] as String?,
//             decoration: const InputDecoration(labelText: 'Name'),
//             validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
//             onChanged: (v) => setField('name', v),
//           ),
//           TextFormField(
//             initialValue: row['description'] as String?,
//             maxLines: 3,
//             decoration: const InputDecoration(labelText: 'Description'),
//             onChanged: (v) => setField('description', v),
//           ),
//           TextFormField(
//             initialValue: (row['base_price'] ?? '').toString(),
//             keyboardType: TextInputType.number,
//             decoration: const InputDecoration(labelText: 'Base price'),
//             validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
//             onChanged: (v) => setField('base_price', num.tryParse(v)),
//           ),
//           TextFormField(
//             initialValue: row['price_unit'] as String?,
//             decoration: const InputDecoration(labelText: 'Price unit'),
//             onChanged: (v) => setField('price_unit', v),
//           ),
//           ImageUploader(
//             folder: 'service-icons',
//             initialUrl: row['icon_path'] as String?,
//             onChanged: (url, objectPath) {
//               setField('icon_path', url);
//               if (mounted) setState(() {});
//             },
//           ),
//           SwitchListTile(
//             value: (row['is_active'] as bool?) ?? true,
//             onChanged: (v) {
//               setState(() => row['is_active'] = v);
//               setField('is_active', v);
//             },
//             title: const Text('Active'),
//           ),
//           SwitchListTile(
//             value: (row['is_focus'] as bool?) ?? false,
//             onChanged: (v) {
//               setState(() => row['is_focus'] = v);
//               setField('is_focus', v);
//             },
//             title: const Text('Focus on Home'),
//           ),
//           SwitchListTile(
//             value: (row['requires_options'] as bool?) ?? false,
//             onChanged: (v) {
//               setState(() => row['requires_options'] = v);
//               setField('requires_options', v);
//             },
//             title: const Text('Requires options form'),
//           ),
//           Row(children: [
//             Expanded(
//               child: TextFormField(
//                 initialValue: (row['included_area'] ?? '').toString(),
//                 keyboardType: TextInputType.number,
//                 decoration: const InputDecoration(labelText: 'Included area'),
//                 onChanged: (v) => setField('included_area', num.tryParse(v)),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: TextFormField(
//                 initialValue: (row['per_unit_rate'] ?? '').toString(),
//                 keyboardType: TextInputType.number,
//                 decoration: const InputDecoration(labelText: 'Per unit rate'),
//                 onChanged: (v) => setField('per_unit_rate', num.tryParse(v)),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: TextFormField(
//                 initialValue: (row['unit_size'] ?? '').toString(),
//                 keyboardType: TextInputType.number,
//                 decoration: const InputDecoration(labelText: 'Unit size'),
//                 onChanged: (v) => setField('unit_size', num.tryParse(v)),
//               ),
//             ),
//           ]),
//           const SizedBox(height: 8),
//           OptionBuilder(
//             key: ValueKey<int?>(row['id'] as int?),
//             initial: initSchema,
//             onChanged: (list) {
//               setField('options_schema', list);
//               if (mounted) setState(() {});
//             },
//           ),
//           const SizedBox(height: 16),
//           Row(children: [
//             ElevatedButton(
//               onPressed: () async {
//                 if (!_form.currentState!.validate()) return;
//                 final data = <String, dynamic>{...row, ..._data};
//                 if (_catId != null) data['category_id'] = _catId;
//                 await context.read<AdminCatalogProvider>().upsertService(data);
//                 if (!mounted) return;
//                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
//                 WidgetsBinding.instance.addPostFrameCallback((_) {
//                   context.read<AdminCatalogProvider>().loadServices(categoryId: data['category_id'] as int?);
//                 });
//               },
//               child: const Text('Save'),
//             ),
//             const SizedBox(width: 12),
//             if ((row['id'] ?? 0) != 0)
//               OutlinedButton(
//                 onPressed: () async {
//                   final ok = await showDialog<bool>(
//                         context: context,
//                         builder: (_) => AlertDialog(
//                           title: const Text('Delete service'),
//                           content: const Text('Are you sure?'),
//                           actions: [
//                             TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
//                             ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
//                           ],
//                         ),
//                       ) ??
//                       false;
//                   if (!ok) return;
//                   await context.read<AdminCatalogProvider>().deleteService(row['id'] as int);
//                   if (!mounted) return;
//                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deleted')));
//                 },
//                 child: const Text('Delete'),
//               ),
//           ]),
//           const SizedBox(height: 24),
//           if ((row['id'] ?? 0) != 0) ...[
//             const Text('Service Add-ons', style: TextStyle(fontWeight: FontWeight.bold)),
//             const SizedBox(height: 8),
//             Row(children: [
//               Expanded(
//                 child: TextField(
//                   decoration: const InputDecoration(labelText: 'Add-on name'),
//                   onChanged: (v) {},
//                   controller: _addonNameCtrl,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               SizedBox(
//                 width: 160,
//                 child: TextField(
//                   controller: _addonPriceCtrl,
//                   keyboardType: TextInputType.number,
//                   decoration: const InputDecoration(labelText: 'Price'),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               ElevatedButton(
//                 onPressed: () async {
//                   final name = _addonNameCtrl.text.trim();
//                   final price = num.tryParse(_addonPriceCtrl.text.trim());
//                   if (name.isEmpty || price == null) return;
//                   await context.read<AdminCatalogProvider>().upsertServiceAddon({
//                     'service_id': row['id'] as int,
//                     'name': name,
//                     'price': price,
//                     'is_active': true,
//                   });
//                   _addonNameCtrl.clear();
//                   _addonPriceCtrl.clear();
//                 },
//                 child: const Text('Add'),
//               ),
//             ]),
//             const SizedBox(height: 8),
//             Builder(builder: (_) {
//               final list = p.serviceAddons[row['id'] as int] ?? const [];
//               if (list.isEmpty) return const Text('No add-ons yet.');
//               return ListView.builder(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 itemCount: list.length,
//                 itemBuilder: (_, i) {
//                   final a = list[i];
//                   return ListTile(
//                     dense: true,
//                     title: Text('${a['name']}'),
//                     subtitle: Text('Price: ${a['price']}'),
//                     trailing: IconButton(
//                       icon: const Icon(Icons.delete_outline),
//                       onPressed: () => context.read<AdminCatalogProvider>()
//                           .deleteServiceAddon(a['id'] as int, row['id'] as int),
//                     ),
//                   );
//                 },
//               );
//             }),
//           ],
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';

import '../widgets/admin_scaffold.dart';
import '../widgets/master_detail.dart';
import '../widgets/admin_async_gate.dart';
import '../providers/admin_catalog_provider.dart';
import '../widgets/option_builder.dart';
import '../widgets/admin_image_picker.dart';
import '../widgets/admin_addon_dialog.dart';
import '../widgets/admin_bulk_addons_dialog.dart';

class AdminServicesScreen extends StatefulWidget {
  const AdminServicesScreen({super.key});
  @override
  State<AdminServicesScreen> createState() => _AdminServicesScreenState();
}

class _AdminServicesScreenState extends State<AdminServicesScreen> {
  Map<String, dynamic>? _selectedRow;

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminCatalogProvider>(
      builder: (ctx, p, _) => AdminAsyncGate(
        title: 'Services',
        load: () async => p.bootstrap(),
        child: AdminScaffold(
          body: MasterDetail(
            master: _ServicesMaster(
              onSelect: (row) => setState(() => _selectedRow = row),
              onCreate: () => setState(() => _selectedRow = {'id': 0}),
            ),
            detail: _ServiceDetail(row: _selectedRow),
          ),
        ),
      ),
    );
  }
}

class _ServicesMaster extends StatefulWidget {
  final void Function(Map<String, dynamic> row) onSelect;
  final VoidCallback onCreate;
  const _ServicesMaster({required this.onSelect, required this.onCreate});

  @override
  State<_ServicesMaster> createState() => _ServicesMasterState();
}

class _ServicesMasterState extends State<_ServicesMaster> {
  final _q = TextEditingController();
  int? _filterCategoryId;
  Timer? _deb;

  @override
  void dispose() {
    _deb?.cancel();
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AdminCatalogProvider>();
    final green = Colors.green.shade600;

    return Column(
      children: [
        // Header bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade200, width: 1),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Services',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: green,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: widget.onCreate,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New'),
              ),
            ],
          ),
        ),

        // Filters + search
        Container(
          color: Colors.grey.shade50,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Row(
            children: [
              // Search
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _q,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search services',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  onChanged: (v) {
                    _deb?.cancel();
                    _deb = Timer(const Duration(milliseconds: 250), () {
                      if (!mounted) return;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!mounted) return;
                        p.loadServices(categoryId: _filterCategoryId, q: v);
                      });
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Category filter
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<int?>(
                  isExpanded: true,
                  value: _filterCategoryId,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All categories')),
                    ...p.categories.map((c) => DropdownMenuItem<int?>(
                          value: c['id'] as int,
                          child: Text(c['name'] as String),
                        )),
                  ],
                  onChanged: (v) {
                    setState(() => _filterCategoryId = v);
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      p.loadServices(categoryId: v, q: _q.text);
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Filter',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // List
        Expanded(
          child: Container(
            color: Colors.grey.shade50,
            child: Card(
              margin: const EdgeInsets.all(12),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: p.services.isEmpty
                  ? const Center(child: Text('No services'))
                  : ListView.separated(
                      itemCount: p.services.length,
                      separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
                      itemBuilder: (_, i) {
                        final row = Map<String, dynamic>.from(p.services[i]);
                        return InkWell(
                          onTap: () => widget.onSelect(row),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.green.shade100,
                                  child: const Icon(Icons.home_repair_service, color: Colors.black54, size: 18),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (row['name'] ?? '') as String,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'ID ${row['id'] ?? 'new'}'
                                        '${row['category_id'] != null ? '  •  Cat ${row['category_id']}' : ''}'
                                        '${row['base_price'] != null ? '  •  ${row['base_price']}' : ''}',
                                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      (row['is_active'] == true) ? Icons.check_circle : Icons.block,
                                      size: 18,
                                      color: (row['is_active'] == true) ? Colors.green : Colors.redAccent,
                                    ),
                                    const SizedBox(width: 10),
                                    if (row['is_focus'] == true)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Focus',
                                          style: TextStyle(
                                            color: Colors.green.shade700,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceDetail extends StatefulWidget {
  final Map<String, dynamic>? row;
  const _ServiceDetail({required this.row});

  @override
  State<_ServiceDetail> createState() => _ServiceDetailState();
}

class _ServiceDetailState extends State<_ServiceDetail> {
  final _form = GlobalKey<FormState>();
  final _data = <String, dynamic>{};
  int? _catId;
  final _addonNameCtrl = TextEditingController();
  final _addonPriceCtrl = TextEditingController();
  String? _iconUrl;
  dynamic _optionsSchema;
  bool _uploading = false;
  int? _currentId;
  Future<void>? _addonsFuture;

  @override
  void initState() {
    super.initState();
    _syncFromRow();
  }

  @override
  void didUpdateWidget(covariant _ServiceDetail oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldId = oldWidget.row?['id'] as int?;
    final newId = widget.row?['id'] as int?;
    if (oldId != newId) {
      _syncFromRow();
    }
  }

  void _syncFromRow() {
    final r = widget.row;
    final incomingId = r?['id'] as int?;
    _iconUrl = r?['icon_path'] as String?;
    _optionsSchema = r?['options_schema'];

    if (incomingId != null && incomingId != 0) {
      _currentId = incomingId;
      _addonsFuture = context.read<AdminCatalogProvider>().loadServiceAddons(_currentId!);
    } else {
      // If parent still passes id 0 after we just saved and set _currentId, keep the known id
      if (_currentId == null || _currentId == 0) {
        _currentId = incomingId; // remains null or 0
        _addonsFuture = null;
      }
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _addonNameCtrl.dispose();
    _addonPriceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.read<AdminCatalogProvider>();
    final green = Colors.green.shade600;

    if (widget.row == null) {
      return Center(
        child: Text(
          'Select a service or create new',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey.shade600),
        ),
      );
    }

    final row = widget.row!;
    void setField(String k, dynamic v) => _data[k] = v;

    return Container(
      color: Colors.grey.shade50,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Title bar
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                children: [
                  Icon((row['id'] ?? 0) == 0 ? Icons.add : Icons.edit, color: green),
                  const SizedBox(width: 10),
                  Text(
                    (row['id'] ?? 0) == 0 ? 'New Service' : 'Edit Service',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: (row['is_active'] == true) ? Colors.green.shade50 : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      (row['is_active'] == true) ? 'Active' : 'Inactive',
                      style: TextStyle(
                        color: (row['is_active'] == true) ? green : Colors.redAccent,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Form
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _form,
                child: Column(
                  children: [
                    DropdownButtonFormField<int>(
                      isExpanded: true,
                      value: () {
                        final ids = p.categories.map((c) => c['id'] as int).toSet();
                        final incoming = _catId ?? (row['category_id'] as int?);
                        return (incoming != null && ids.contains(incoming)) ? incoming : null;
                      }(),
                      items: p.categories
                          .map((c) => DropdownMenuItem<int>(
                                value: c['id'] as int,
                                child: Text(c['name'] as String),
                              ))
                          .toList(),
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v == null ? 'Select category' : null,
                      onChanged: (v) {
                        setState(() => _catId = v);
                        setField('category_id', v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: row['name'] as String?,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                      onChanged: (v) => setField('name', v),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: row['description'] as String?,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => setField('description', v),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: (row['base_price'] ?? '').toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Base price',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                      onChanged: (v) => setField('base_price', num.tryParse(v)),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: row['price_unit'] as String?,
                      decoration: const InputDecoration(
                        labelText: 'Price unit',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => setField('price_unit', v),
                    ),
                    const SizedBox(height: 12),
                    AdminImagePicker(
                      key: ValueKey<int?>(_currentId),
                      folder: 'service-icons',
                      rowId: _currentId,
                      initialUrl: _iconUrl ?? (row['icon_path'] as String?),
                      onUploaded: (url, _) {
                        setField('icon_path', url);
                        if (mounted) setState(() => _iconUrl = url);
                      },
                      onUploading: (b) => setState(() => _uploading = b),
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      value: (row['is_active'] as bool?) ?? true,
                      onChanged: (v) {
                        setState(() => row['is_active'] = v);
                        setField('is_active', v);
                      },
                      title: const Text('Active'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    SwitchListTile(
                      value: (row['is_focus'] as bool?) ?? false,
                      onChanged: (v) {
                        setState(() => row['is_focus'] = v);
                        setField('is_focus', v);
                      },
                      title: const Text('Focus on Home'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    SwitchListTile(
                      value: (row['requires_options'] as bool?) ?? false,
                      onChanged: (v) {
                        setState(() => row['requires_options'] = v);
                        setField('requires_options', v);
                      },
                      title: const Text('Requires options form'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: (row['included_area'] ?? '').toString(),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Included area',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (v) => setField('included_area', num.tryParse(v)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            initialValue: (row['per_unit_rate'] ?? '').toString(),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Per unit rate',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (v) => setField('per_unit_rate', num.tryParse(v)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            initialValue: (row['unit_size'] ?? '').toString(),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Unit size',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (v) => setField('unit_size', num.tryParse(v)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Options builder
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: OptionBuilder(
                key: ValueKey<int?>(_currentId),
                initial: _optionsSchema,
                onChanged: (list) {
                  setField('options_schema', list);
                  if (mounted) setState(() {});
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Actions
          Row(
            children: [
              SizedBox(
                height: 44,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _uploading ? null : () async {
                    if (!_form.currentState!.validate()) return;
                    // Merge current form changes into a payload; drop id when creating
                    final isEditing = (row['id'] ?? 0) != 0;
                    final data = <String, dynamic>{...row, ..._data};
                    if (_catId != null) data['category_id'] = _catId;
                    if (!isEditing) data.remove('id');
                    final newId = await context.read<AdminCatalogProvider>().upsertService(data);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
                    // If this was a new service, activate Add-ons section
                    if (!isEditing) {
                      try { widget.row?['id'] = newId; } catch (_) {}
                      setState(() {
                        _currentId = newId;
                        _addonsFuture = context.read<AdminCatalogProvider>().loadServiceAddons(newId);
                      });
                    }
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      context.read<AdminCatalogProvider>().loadServices(categoryId: data['category_id'] as int?);
                    });
                  },
                  child: const Text('Save'),
                ),
              ),
              const SizedBox(width: 10),
              if ((row['id'] ?? 0) != 0)
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Delete service'),
                              content: const Text('Are you sure?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                              ],
                            ),
                          ) ??
                          false;
                      if (!ok) return;
                      await context.read<AdminCatalogProvider>().deleteService(row['id'] as int);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deleted')));
                    },
                  ),
                ),
            ],
          ),

          const SizedBox(height: 24),

          // Add-ons section
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Add-ons',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      if ((_currentId ?? 0) != 0) ...[
                        FilledButton.icon(
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (_) => AdminAddonDialog(
                                    row: null,
                                    serviceId: _currentId!,
                                    onSave: (payload) => context.read<AdminCatalogProvider>().upsertServiceAddon(payload),
                                  ),
                                ) ??
                                false;
                            if (!mounted) return;
                            if (ok) {
                              await context.read<AdminCatalogProvider>().loadServiceAddons(_currentId!);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add-on saved')));
                            }
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add add-on'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (_) => AdminBulkAddonsDialog(
                                    serviceId: _currentId!,
                                    onSaveBulk: (rows) => context
                                        .read<AdminCatalogProvider>()
                                        .upsertServiceAddonsBulk(_currentId!, rows),
                                  ),
                                ) ??
                                false;
                            if (!mounted) return;
                            if (ok) {
                              await context.read<AdminCatalogProvider>().loadServiceAddons(_currentId!);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add-ons saved')));
                            }
                          },
                          icon: const Icon(Icons.playlist_add),
                          label: const Text('Bulk add'),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 8),
                  if ((_currentId ?? 0) == 0)
                    const Text('Save the service first to manage add-ons.')
                  else if (_addonsFuture != null)
                    FutureBuilder<void>(
                      future: _addonsFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        }
                        return Consumer<AdminCatalogProvider>(
                          builder: (_, prov, __) {
                            final list = prov.addonsByService[_currentId!] ?? const <Map<String, dynamic>>[];
                            if (list.isEmpty) {
                              return Text('No add-ons yet.', style: TextStyle(color: Colors.grey.shade700));
                            }
                            return Card(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              child: ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: list.length,
                                separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
                                itemBuilder: (_, i) {
                                  final a = list[i];
                                  return ListTile(
                                    dense: true,
                                    title: Text('${a['name']}'),
                                    subtitle: Text('Price: ${a['price']}'),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          (a['is_active'] == true) ? Icons.check_circle : Icons.block,
                                          size: 18,
                                          color: (a['is_active'] == true) ? Colors.green : Colors.redAccent,
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          tooltip: 'Edit',
                                          icon: const Icon(Icons.edit_outlined),
                                          onPressed: () async {
                                            final ok = await showDialog<bool>(
                                                  context: context,
                                                  builder: (_) => AdminAddonDialog(
                                                    row: a,
                                                    serviceId: _currentId!,
                                                    onSave: (payload) => context
                                                        .read<AdminCatalogProvider>()
                                                        .upsertServiceAddon(payload),
                                                  ),
                                                ) ??
                                                false;
                                            if (!mounted) return;
                                            if (ok) {
                                              await context.read<AdminCatalogProvider>().loadServiceAddons(_currentId!);
                                              if (!mounted) return;
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(const SnackBar(content: Text('Add-on saved')));
                                            }
                                          },
                                        ),
                                        IconButton(
                                          tooltip: 'Delete',
                                          icon: const Icon(Icons.delete_outline),
                                          onPressed: () async {
                                            final ok = await showDialog<bool>(
                                                  context: context,
                                                  builder: (_) => AlertDialog(
                                                    title: const Text('Delete add-on'),
                                                    content: const Text('Are you sure?'),
                                                    actions: [
                                                      TextButton(
                                                          onPressed: () => Navigator.pop(context, false),
                                                          child: const Text('Cancel')),
                                                      FilledButton(
                                                          onPressed: () => Navigator.pop(context, true),
                                                          child: const Text('Delete')),
                                                    ],
                                                  ),
                                                ) ??
                                                false;
                                            if (!ok) return;
                                            await context
                                                .read<AdminCatalogProvider>()
                                                .deleteServiceAddon(a['id'] as int, _currentId!);
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(content: Text('Deleted')));
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

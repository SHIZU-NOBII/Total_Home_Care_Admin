// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../widgets/admin_scaffold.dart';
// import '../widgets/master_detail.dart';
// import '../widgets/admin_async_gate.dart';
// import '../providers/admin_catalog_provider.dart';

// class AdminCategoriesScreen extends StatelessWidget {
//   const AdminCategoriesScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<AdminCatalogProvider>(
//       builder: (context, p, _) => AdminAsyncGate(
//         title: 'Categories',
//         load: () => p.bootstrap(),
//         child: AdminScaffold(body: const _CategoriesBody()),
//       ),
//     );
//   }
// }

// class _CategoriesBody extends StatefulWidget {
//   const _CategoriesBody();
//   @override State<_CategoriesBody> createState() => _CategoriesBodyState();
// }

// class _CategoriesBodyState extends State<_CategoriesBody> {
//   int? _selectedId;

//   @override
//   Widget build(BuildContext context) {
//     final p = context.watch<AdminCatalogProvider>();
//     return MasterDetail(
//       master: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(12),
//             child: Row(
//               children: [
//                 ElevatedButton.icon(
//                   onPressed: () => setState(() => _selectedId = 0),
//                   icon: const Icon(Icons.add),
//                   label: const Text('New category'),
//                 ),
//               ],
//             ),
//           ),
//           const Divider(),
//           Expanded(
//             child: ListView.builder(
//               itemCount: p.categories.length,
//               itemBuilder: (_, i) {
//                 final c = p.categories[i];
//                 return ListTile(
//                   selected: _selectedId == c['id'],
//                   title: Text('${c['name'] ?? ''}'),
//                   subtitle: Text('ID ${c['id']}  •  sort ${c['sort_order'] ?? 0}'),
//                   trailing: (c['is_active'] == true) ? const Icon(Icons.check, size: 16) : const Icon(Icons.block, size: 16),
//                   onTap: () => setState(() => _selectedId = c['id'] as int),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//       detail: _CategoryForm(key: ValueKey<int?>(_selectedId), selectedId: _selectedId),
//     );
//   }
// }

// class _CategoryForm extends StatefulWidget {
//   final int? selectedId;
//   const _CategoryForm({super.key, required this.selectedId});
//   @override State<_CategoryForm> createState() => _CategoryFormState();
// }

// class _CategoryFormState extends State<_CategoryForm> {
//   final _form = GlobalKey<FormState>();
//   final _data = <String, dynamic>{};

//   @override
//   Widget build(BuildContext context) {
//     final p = context.watch<AdminCatalogProvider>();
//     if (widget.selectedId == null) {
//       return const Center(child: Text('Select a category or create new'));
//     }
//     final isNew = widget.selectedId == 0;
//     final row = isNew ? null : p.categories.firstWhere((e) => e['id'] == widget.selectedId, orElse: () => {});

//     void setField(String k, dynamic v) => _data[k] = v;

//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Form(
//         key: _form,
//         child: ListView(
//           children: [
//             TextFormField(
//               initialValue: row?['name'],
//               decoration: const InputDecoration(labelText: 'Name'),
//               validator: (v) => v == null || v.isEmpty ? 'Required' : null,
//               onChanged: (v) => setField('name', v),
//             ),
//             TextFormField(
//               initialValue: row?['icon_path'],
//               decoration: const InputDecoration(labelText: 'Icon path'),
//               onChanged: (v) => setField('icon_path', v),
//             ),
//             TextFormField(
//               initialValue: row?['sort_order']?.toString() ?? '0',
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(labelText: 'Sort order'),
//               onChanged: (v) => setField('sort_order', int.tryParse(v) ?? 0),
//             ),
//             SwitchListTile(
//               value: (row?['is_active'] as bool?) ?? true,
//               onChanged: (v) => setField('is_active', v),
//               title: const Text('Active'),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 ElevatedButton(
//                   onPressed: () async {
//                     if (!_form.currentState!.validate()) return;
//                     if (!isNew) _data['id'] = row?['id'];
//                     await context.read<AdminCatalogProvider>().upsertCategory(_data);
//                     if (!mounted) return;
//                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
//                   },
//                   child: const Text('Save'),
//                 ),
//                 const SizedBox(width: 12),
//                 if (!isNew)
//                   OutlinedButton(
//                     onPressed: () async {
//                       final ok = await showDialog<bool>(
//                         context: context,
//                         builder: (_) => AlertDialog(
//                           title: const Text('Delete category'),
//                           content: const Text('Are you sure?'),
//                           actions: [
//                             TextButton(onPressed: ()=>Navigator.pop(context,false), child: const Text('Cancel')),
//                             ElevatedButton(onPressed: ()=>Navigator.pop(context,true), child: const Text('Delete')),
//                           ],
//                         ),
//                       ) ?? false;
//                       if (!ok) return;
//                       await context.read<AdminCatalogProvider>().deleteCategory(row!['id'] as int);
//                       if (!mounted) return;
//                       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deleted')));
//                     },
//                     child: const Text('Delete'),
//                   ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/admin_scaffold.dart';
import '../widgets/master_detail.dart';
import '../widgets/admin_async_gate.dart';
import '../providers/admin_catalog_provider.dart';
import '../widgets/image_uploader.dart';

class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminCatalogProvider>(
      builder: (context, p, _) => AdminAsyncGate(
        title: 'Categories',
        load: () => p.bootstrap(),
        child: const AdminScaffold(
          body: _CategoriesBody(),
        ),
      ),
    );
  }
}

class _CategoriesBody extends StatefulWidget {
  const _CategoriesBody();

  @override
  State<_CategoriesBody> createState() => _CategoriesBodyState();
}

class _CategoriesBodyState extends State<_CategoriesBody> {
  int? _selectedId;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AdminCatalogProvider>();
    final green = Colors.green.shade600;

    return MasterDetail(
      // LEFT: list pane
      master: Column(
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
                    'Categories',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => setState(() => _selectedId = 0),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('New'),
                ),
              ],
            ),
          ),

          // List surface
          Expanded(
            child: Container(
              color: Colors.grey.shade50,
              child: Card(
                margin: const EdgeInsets.all(12),
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: p.categories.isEmpty
                    ? const Center(child: Text('No categories'))
                    : ListView.separated(
                        itemCount: p.categories.length,
                        separatorBuilder: (_, __) =>
                            Divider(height: 1, color: Colors.grey.shade200),
                        itemBuilder: (_, i) {
                          final c = p.categories[i];
                          final selected = _selectedId == c['id'];
                          return InkWell(
                            onTap: () =>
                                setState(() => _selectedId = c['id'] as int),
                            child: Container(
                              color: selected ? Colors.green.shade50 : null,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: Colors.green.shade100,
                                    child: const Icon(Icons.category,
                                        color: Colors.black54, size: 18),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${c['name'] ?? ''}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'ID ${c['id']}  •  sort ${c['sort_order'] ?? 0}',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(
                                    (c['is_active'] == true)
                                        ? Icons.check_circle
                                        : Icons.block,
                                    size: 18,
                                    color: (c['is_active'] == true)
                                        ? Colors.green
                                        : Colors.redAccent,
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
      ),

      // RIGHT: detail pane (form)
      detail: _CategoryForm(
          key: ValueKey<int?>(_selectedId), selectedId: _selectedId),
    );
  }
}

class _CategoryForm extends StatefulWidget {
  final int? selectedId;
  const _CategoryForm({super.key, required this.selectedId});

  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  final _form = GlobalKey<FormState>();
  final _data = <String, dynamic>{};

  bool _iconUploading = false;
  bool _isActive = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final p = context.read<AdminCatalogProvider>();

    if (widget.selectedId != null && widget.selectedId != 0) {
      final row = p.categories.firstWhere(
        (e) => e['id'] == widget.selectedId,
        orElse: () => {},
      );

      if (row.isNotEmpty) {
        _isActive = (row['is_active'] as bool?) ?? true;
      }
    } else {
      _isActive = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AdminCatalogProvider>();
    final green = Colors.green.shade600;

    if (widget.selectedId == null) {
      return Center(
        child: Text(
          'Select a category or create new',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: Colors.grey.shade600),
        ),
      );
    }

    final isNew = widget.selectedId == 0;
    final row = isNew
        ? null
        : p.categories.firstWhere(
            (e) => e['id'] == widget.selectedId,
            orElse: () => {},
          );

    void setField(String k, dynamic v) => _data[k] = v;

    return Container(
      color: Colors.grey.shade50,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Title bar
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                children: [
                  Icon(isNew ? Icons.add : Icons.edit, color: green),
                  const SizedBox(width: 10),
                  Text(
                    isNew ? 'New Category' : 'Edit Category',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  if (!isNew)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: _isActive
                            ? Colors.green.shade50
                            : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                          color: _isActive ? green : Colors.redAccent,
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

          // 🧾 Form fields
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _form,
                child: Column(
                  children: [
                    TextFormField(
                      initialValue: row?['name'],
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                      onChanged: (v) => setField('name', v),
                    ),
                    const SizedBox(height: 12),
                    ImageUploader(
                      key: ValueKey<int?>(widget.selectedId),
                      folder: 'category-icons',
                      initialUrl: row?['icon_path'] as String?,
                      idHint: (row?['id'] as int?),
                      onChanged: (url, objectPath) {
                        setField('icon_path', url);
                        if (mounted) setState(() {});
                      },
                      onUploading: (b) => setState(() => _iconUploading = b),
                      label: 'Icon',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: row?['sort_order']?.toString() ?? '0',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Sort order',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) =>
                          setField('sort_order', int.tryParse(v) ?? 0),
                    ),
                    const SizedBox(height: 8),

                    // switch toggle
                    SwitchListTile(
                      value: _isActive,
                      onChanged: (v) {
                        setState(() => _isActive = v);
                        setField('is_active', v);
                      },
                      title: const Text('Active'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 🧩 Buttons
          Row(
            children: [
              SizedBox(
                height: 44,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _iconUploading
                      ? null
                      : () async {
                          if (!_form.currentState!.validate()) return;

                          if (!isNew && row?['id'] != null) {
                            _data['id'] = row!['id'];
                          }

                          _data['is_active'] = _isActive;
                          _data['name'] ??= row?['name'] ?? '';
                          _data['icon_path'] ??= row?['icon_path'] ?? '';
                          _data['sort_order'] ??= row?['sort_order'] ?? 0;

                          _data.removeWhere((k, v) => v == null);

                          try {
                            await context
                                .read<AdminCatalogProvider>()
                                .upsertCategory(_data);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Saved')));
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Save failed: $e')),
                            );
                          }
                        },
                  child: const Text('Save'),
                ),
              ),
              const SizedBox(width: 10),
              if (!isNew)
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Delete category'),
                              content: const Text('Are you sure?'),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel')),
                                FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          ) ??
                          false;
                      if (!ok) return;
                      await context
                          .read<AdminCatalogProvider>()
                          .deleteCategory(row!['id'] as int);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Deleted')));
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

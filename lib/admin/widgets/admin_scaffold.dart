// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';

// int _indexFromLocation(String loc) {
//   if (loc.startsWith('/admin/services')) return 2;
//   if (loc.startsWith('/admin/orders'))   return 3;
//   if (loc.startsWith('/admin/users'))    return 4;
//   return 1; // categories default after dashboard
// }

// class AdminScaffold extends StatelessWidget {
//   final Widget body;
//   const AdminScaffold({super.key, required this.body});

//   @override
//   Widget build(BuildContext context) {
//     final state = GoRouterState.of(context);
//     final loc = state.matchedLocation;
//     final selected = _indexFromLocation(loc);

//     return Scaffold(
//       appBar: AppBar(title: const Text('Admin Panel')),
//       body: Row(
//         children: [
//           NavigationRail(
//             selectedIndex: selected,
//             labelType: NavigationRailLabelType.all,
//             destinations: const [
//               NavigationRailDestination(icon: Tooltip(message:'Dashboard', child: Icon(Icons.dashboard_outlined)), label: Text('Dashboard')),
//               NavigationRailDestination(icon: Tooltip(message:'Categories', child: Icon(Icons.category_outlined)), label: Text('Categories')),
//               NavigationRailDestination(icon: Tooltip(message:'Services', child: Icon(Icons.home_repair_service_outlined)), label: Text('Services')),
//               NavigationRailDestination(icon: Tooltip(message:'Orders', child: Icon(Icons.receipt_long_outlined)), label: Text('Orders')),
//               NavigationRailDestination(icon: Tooltip(message:'Users', child: Icon(Icons.people_outline)), label: Text('Users')),
//             ],
//             onDestinationSelected: (i) {
//               switch (i) {
//                 case 0: context.go('/admin/dashboard'); break;
//                 case 1: context.go('/admin/categories'); break;
//                 case 2: context.go('/admin/services');   break;
//                 case 3: context.go('/admin/orders');     break;
//                 case 4: context.go('/admin/users');      break;
//               }
//             },
//           ),
//           const VerticalDivider(width: 1),
//           Expanded(child: body),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

int _indexFromLocation(String loc) {
  if (loc.startsWith('/admin/services')) return 2;
  if (loc.startsWith('/admin/orders')) return 3;
  if (loc.startsWith('/admin/users')) return 4;
  if (loc.startsWith('/admin/categories')) return 1;
  return 0;
}

// Cross-version safe way to read current location
String _currentLocation(BuildContext context) {
  try {
    final rip = GoRouter.of(context).routeInformationProvider;
    // ignore: deprecated_member_use
    final loc = rip.value.location;
    if (loc.isNotEmpty) return loc;
  } catch (_) {}
  final name = ModalRoute.of(context)?.settings.name;
  if (name != null && name.isNotEmpty) return name;
  return '/admin/dashboard';
}

class AdminScaffold extends StatelessWidget {
  final Widget body;
  const AdminScaffold({super.key, required this.body});

  @override
  Widget build(BuildContext context) {
    final loc = _currentLocation(context);
    final selected = _indexFromLocation(loc);
    final green = Colors.green.shade600;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: green,
        elevation: 2,
        centerTitle: true,
        title: const Text(
          'Admin Panel',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await context.read<AuthProvider>().signOut();
              if (!Navigator.of(context).mounted) return;
              context.go('/login');
            },
          ),
        ],
      ),
      body: Row(
        children: [
          // ✅ Give the rail pane a finite height so Column/Expanded can layout
          SizedBox(
            height: double.infinity,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                    right: BorderSide(color: Colors.grey.shade200, width: 1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisSize:
                      MainAxisSize.max, // ✅ bounded by SizedBox height
                  children: [
                    const SizedBox(height: 10),
                    // Logo block
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.shade100),
                      ),
                      child: Image.asset(
                        'asset/images/Total Homecare Services Design.png',
                        height: 52,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ✅ Let the rail take remaining vertical space (now it's finite)
                    Expanded(
                      child: NavigationRail(
                        selectedIndex: selected,
                        labelType: NavigationRailLabelType.all,
                        minWidth: 72,
                        groupAlignment: -0.9,
                        backgroundColor: Colors.white,
                        selectedIconTheme: IconThemeData(color: green),
                        selectedLabelTextStyle: TextStyle(
                          color: green,
                          fontWeight: FontWeight.w700,
                        ),
                        unselectedLabelTextStyle: const TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                        indicatorColor: Colors.green.shade50,
                        destinations: const [
                          NavigationRailDestination(
                            icon: Tooltip(
                                message: 'Dashboard',
                                child: Icon(Icons.dashboard_outlined)),
                            selectedIcon: Icon(Icons.dashboard),
                            label: Text('Dashboard'),
                          ),
                          NavigationRailDestination(
                            icon: Tooltip(
                                message: 'Categories',
                                child: Icon(Icons.category_outlined)),
                            selectedIcon: Icon(Icons.category),
                            label: Text('Categories'),
                          ),
                          NavigationRailDestination(
                            icon: Tooltip(
                                message: 'Services',
                                child:
                                    Icon(Icons.home_repair_service_outlined)),
                            selectedIcon: Icon(Icons.home_repair_service),
                            label: Text('Services'),
                          ),
                          NavigationRailDestination(
                            icon: Tooltip(
                                message: 'Orders',
                                child: Icon(Icons.receipt_long_outlined)),
                            selectedIcon: Icon(Icons.receipt_long),
                            label: Text('Orders'),
                          ),
                          NavigationRailDestination(
                            icon: Tooltip(
                                message: 'Users',
                                child: Icon(Icons.people_outline)),
                            selectedIcon: Icon(Icons.people),
                            label: Text('Users'),
                          ),
                        ],
                        onDestinationSelected: (i) {
                          switch (i) {
                            case 0:
                              context.go('/admin/dashboard');
                              break;
                            case 1:
                              context.go('/admin/categories');
                              break;
                            case 2:
                              context.go('/admin/services');
                              break;
                            case 3:
                              context.go('/admin/orders');
                              break;
                            case 4:
                              context.go('/admin/users');
                              break;
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content area
          Expanded(
            child: SafeArea(
              top: false,
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

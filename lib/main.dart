import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'env.dart';
import 'routes/app_router.dart';
import 'providers/auth_provider.dart';
import 'admin/providers/admin_catalog_provider.dart';
import 'admin/providers/admin_orders_provider.dart';
import 'admin/providers/admin_auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: Env.supabaseUrl,
    anonKey: Env.supabaseAnonKey,
  );
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AdminAuthProvider(Supabase.instance.client)),
        ChangeNotifierProvider(create: (_) => AuthProvider(Supabase.instance.client)..bootstrap()),
        ChangeNotifierProvider(create: (_) => AdminCatalogProvider(Supabase.instance.client)),
        ChangeNotifierProvider(create: (_) => AdminOrdersProvider(Supabase.instance.client)),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Admin Panel',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF0A7BC2),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        routerConfig: appRouter,
      ),
    );
  }
}

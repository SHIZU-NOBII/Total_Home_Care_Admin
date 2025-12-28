import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../screens/forbidden_screen.dart';

class AdminRequired extends StatelessWidget {
  final Widget child;
  const AdminRequired({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.booted) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!auth.isAdmin) {
      return const ForbiddenScreen();
    }
    return child;
  }
}

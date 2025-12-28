// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:total_homecare_admin/main.dart';
import 'package:total_homecare_admin/env.dart';

void main() {
  testWidgets('AdminApp renders Login screen', (WidgetTester tester) async {
    WidgetsFlutterBinding.ensureInitialized();
    await Supabase.initialize(url: Env.supabaseUrl, anonKey: Env.supabaseAnonKey);

    await tester.pumpWidget(const AdminApp());
    await tester.pumpAndSettle();

    expect(find.text('Admin Login'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });
}

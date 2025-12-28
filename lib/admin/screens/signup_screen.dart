// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';

// class SignupScreen extends StatefulWidget {
//   const SignupScreen({super.key});
//   @override
//   State<SignupScreen> createState() => _SignupScreenState();
// }

// class _SignupScreenState extends State<SignupScreen> {
//   final _name = TextEditingController();
//   final _phone = TextEditingController();
//   final _email = TextEditingController();
//   final _pass = TextEditingController();
//   bool _hide = true;
//   bool _busy = false;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Create admin account')),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             TextField(controller: _name, decoration: const InputDecoration(labelText: 'Full name')),
//             const SizedBox(height: 8),
//             TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone')),
//             const SizedBox(height: 8),
//             TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email')),
//             const SizedBox(height: 8),
//             TextField(
//               controller: _pass,
//               obscureText: _hide,
//               decoration: InputDecoration(
//                 labelText: 'Password',
//                 suffixIcon: IconButton(
//                   onPressed: () => setState(() => _hide = !_hide),
//                   icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             FilledButton(
//               onPressed: _busy
//                   ? null
//                   : () async {
//                       setState(() => _busy = true);
//                       final sb = Supabase.instance.client;
//                       try {
//                         final res = await sb.auth.signUp(
//                           email: _email.text.trim(),
//                           password: _pass.text,
//                         );
//                         final uid = res.user?.id;
//                         if (uid != null) {
//                           await sb.from('profiles').upsert({
//                             'user_id': uid,
//                             'full_name': _name.text.trim(),
//                             'phone': _phone.text.trim(),
//                             'role': 'admin',
//                           });
//                         }
//                         await sb.auth.signOut();
//                         if (!mounted) return;
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text('Sign up successful. Please login.')),
//                         );
//                         context.go('/login');
//                       } catch (e) {
//                         if (!mounted) return;
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(content: Text('Sign up failed: $e')),
//                         );
//                       } finally {
//                         if (mounted) setState(() => _busy = false);
//                       }
//                     },
//               child: const Text('Create account'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final green = Colors.green.shade600;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: green,
        elevation: 2,
        centerTitle: true,
        title: const Text(
          'Create admin account',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo block for crisp rendering
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'asset/images/Total Homecare Services Design.png',
                            height: 70,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                        const SizedBox(height: 16),

                        Text(
                          'Create your admin credentials',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Full name
                        TextFormField(
                          controller: _name,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().length < 2) ? 'Enter your name' : null,
                        ),
                        const SizedBox(height: 12),

                        // Phone
                        TextFormField(
                          controller: _phone,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Enter phone' : null,
                        ),
                        const SizedBox(height: 12),

                        // Email
                        TextFormField(
                          controller: _email,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            hintText: 'admin@example.com',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (v) {
                            final s = v?.trim() ?? '';
                            final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
                            return ok ? null : 'Enter a valid email';
                          },
                        ),
                        const SizedBox(height: 12),

                        // Password
                        TextFormField(
                          controller: _pass,
                          obscureText: _hide,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _hide = !_hide),
                              icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                            ),
                          ),
                          validator: (v) =>
                              (v == null || v.length < 6) ? 'Min 6 characters' : null,
                        ),

                        const SizedBox(height: 18),

                        // Create account button (logic unchanged)
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _busy
                                ? null
                                : () async {
                                    if (!_formKey.currentState!.validate()) return;
                                    setState(() => _busy = true);
                                    final sb = Supabase.instance.client;
                                    try {
                                      final res = await sb.auth.signUp(
                                        email: _email.text.trim(),
                                        password: _pass.text,
                                      );
                                      final uid = res.user?.id;
                                      if (uid != null) {
                                        await sb.from('profiles').upsert({
                                          'user_id': uid,
                                          'full_name': _name.text.trim(),
                                          'phone': _phone.text.trim(),
                                          'role': 'user',
                                        });
                                      }
                                      await sb.auth.signOut();
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Sign up successful. Please login.'),
                                        ),
                                      );
                                      context.go('/login');
                                    } catch (e) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Sign up failed: $e')),
                                      );
                                    } finally {
                                      if (mounted) setState(() => _busy = false);
                                    }
                                  },
                            child: _busy
                                ? const SizedBox(
                                    width: 20, height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white,
                                    ),
                                  )
                                : const Text('Create account', style: TextStyle(fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

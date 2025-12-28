// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:go_router/go_router.dart';
// import '../../providers/auth_provider.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _form = GlobalKey<FormState>();
//   final _email = TextEditingController();
//   final _password = TextEditingController();
//   String? _error;
//   bool _loading = false;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: ConstrainedBox(
//           constraints: const BoxConstraints(maxWidth: 420),
//           child: Card(
//             margin: const EdgeInsets.all(24),
//             child: Padding(
//               padding: const EdgeInsets.all(24),
//               child: Form(
//                 key: _form,
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Text('Admin Login', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: _email,
//                       keyboardType: TextInputType.emailAddress,
//                       decoration: const InputDecoration(labelText: 'Email'),
//                       validator: (v) => (v==null || v.isEmpty) ? 'Email required' : null,
//                     ),
//                     const SizedBox(height: 12),
//                     TextFormField(
//                       controller: _password,
//                       obscureText: true,
//                       decoration: const InputDecoration(labelText: 'Password'),
//                       validator: (v) => (v==null || v.isEmpty) ? 'Password required' : null,
//                     ),
//                     const SizedBox(height: 12),
//                     if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
//                     const SizedBox(height: 12),
//                     SizedBox(
//                       width: double.infinity,
//                       child: FilledButton(
//                         onPressed: _loading ? null : () async {
//                           if (!_form.currentState!.validate()) return;
//                           setState(() { _error = null; _loading = true; });
//                           try {
//                             await context.read<AuthProvider>().signIn(_email.text.trim(), _password.text);
//                             if (!mounted) return;
//                             // Go to Splash so it fetches role and routes appropriately
//                             context.go('/splash');
//                           } catch (e) {
//                             setState(() => _error = '$e');
//                           } finally {
//                             if (mounted) setState(() => _loading = false);
//                           }
//                         },
//                         child: _loading ? const CircularProgressIndicator() : const Text('Login'),
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     TextButton(
//                       onPressed: () => context.push('/signup'),
//                       child: const Text('Sign up'),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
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
          'Admin Login',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  child: Form(
                    key: _form,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo block (crisp on any bg)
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
                          'Sign in to your admin panel',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Email
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            hintText: 'admin@example.com',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Email required' : null,
                        ),
                        const SizedBox(height: 12),

                        // Password
                        TextFormField(
                          controller: _password,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _obscure ? 'Show password' : 'Hide password',
                              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Password required' : null,
                        ),

                        const SizedBox(height: 10),

                        // Error text (if any)
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              _error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),

                        const SizedBox(height: 16),

                        // Login button (logic unchanged)
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _loading
                                ? null
                                : () async {
                                    if (!_form.currentState!.validate()) return;
                                    setState(() {
                                      _error = null;
                                      _loading = true;
                                    });
                                    try {
                                      await context
                                          .read<AuthProvider>()
                                          .signIn(_email.text.trim(), _password.text);
                                      if (!mounted) return;
                                      // Go to Splash so it fetches role and routes appropriately
                                      context.go('/splash');
                                    } catch (e) {
                                      setState(() => _error = '$e');
                                    } finally {
                                      if (mounted) setState(() => _loading = false);
                                    }
                                  },
                            child: _loading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Login', style: TextStyle(fontWeight: FontWeight.w600)),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Optional footer link (kept for parity with user app)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Need an account?', style: TextStyle(color: Colors.grey.shade700)),
                            TextButton(
                              onPressed: () => context.push('/signup'),
                              child: const Text('Sign up'),
                            ),
                          ],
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

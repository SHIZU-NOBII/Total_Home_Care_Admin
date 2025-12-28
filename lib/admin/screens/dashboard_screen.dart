// import 'package:flutter/material.dart';
// import '../widgets/admin_scaffold.dart';

// class DashboardScreen extends StatelessWidget {
//   const DashboardScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return AdminScaffold(
//       body: Center(
//         child: Wrap(
//           spacing: 24,
//           runSpacing: 24,
//           children: const [
//             _StatCard(title: 'Welcome to Admin Panel'),
//             _StatCard(title: 'Use the left menu to manage Catalog and Orders'),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _StatCard extends StatelessWidget {
//   final String title;
//   const _StatCard({required this.title});
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: 320,
//       height: 120,
//       child: Card(
//         child: Center(child: Text(title, textAlign: TextAlign.center)),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import '../widgets/admin_scaffold.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final green = Colors.green.shade600;

    return AdminScaffold(
      // backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green.shade100),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.dashboard_customize_outlined,
                            color: Colors.green),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Welcome to Admin Panel',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Info cards (same content, just styled)
              const Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _StatCard(
                      title: 'Use the left menu to manage Catalog and Orders'),
                  _StatCard(
                      title:
                          'Review recent activity and keep services up to date'),
                ],
              ),

              const SizedBox(height: 20),

              // Optional: quick tip card (pure UI)
              Card(
                elevation: 1.5,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline, color: green),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tip: Keep categories/icons optimized so they load fast on web and mobile.',
                          style: TextStyle(
                              color: Colors.grey.shade800, height: 1.2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  const _StatCard({required this.title});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 120,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade100),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.info_outline, color: Colors.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

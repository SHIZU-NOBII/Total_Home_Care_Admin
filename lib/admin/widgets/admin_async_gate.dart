import 'package:flutter/material.dart';

class AdminAsyncGate extends StatelessWidget {
  final Future<void> Function() load;
  final String title;
  final Widget child;
  const AdminAsyncGate({super.key, required this.load, required this.child, required this.title});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: load(),
      builder: (_, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(appBar: AppBar(title: Text(title)), body: const Center(child: CircularProgressIndicator()));
        }
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Error: ${snap.error}', style: const TextStyle(color: Colors.red)),
              ),
            ),
          );
        }
        return child;
      },
    );
  }
}

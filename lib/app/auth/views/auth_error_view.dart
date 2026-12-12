import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthErrorView extends ConsumerWidget {
  final Object err;
  final StackTrace st;
  const AuthErrorView({super.key, required this.err, required this.st});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text('Authentication Error')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          child: Column(
            children: [
              Text(err.toString()),
              const SizedBox(height: 20),
              SelectableText(st.toString()),
            ],
          ),
        ),
      ),
    );
  }
}

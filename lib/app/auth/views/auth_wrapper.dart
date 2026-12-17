import 'package:ask_jimmy/app/auth/logic/user_provider.dart';
import 'package:ask_jimmy/app/auth/views/app_wrapper.dart';
import 'package:ask_jimmy/app/auth/views/auth.dart';
import 'package:ask_jimmy/app/auth/views/auth_error_view.dart';
import 'package:ask_jimmy/shared/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authStateChanges = ref.watch(authStateChangesProvider);
    return authStateChanges.when(
      data: (user) {
        if (user == null) {
          return Auth();
        }
        return AppWrapper();
      },
      error: (err, st) => AuthErrorView(err: err, st: st),
      loading: () => Scaffold(body: UI.loader.loader()),
    );
  }
}

import 'package:ask_jimmy/app/auth/logic/user_provider.dart';
import 'package:ask_jimmy/app/auth/views/auth_error_view.dart';
import 'package:ask_jimmy/app/auth/views/set_profile.dart';
import 'package:ask_jimmy/app/features/home/views/home.dart';
import 'package:ask_jimmy/shared/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppWrapper extends ConsumerWidget {
  const AppWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(watchUserProvider);
    return userAsync.when(
      data: (user) {
        if (user == null) {
          return AuthErrorView(
            err: "User not found",
            st: StackTrace.fromString(""),
          );
        }
        if (user.avatar.isEmpty) {
          return SetProfile(user: user);
        }
        return Home(user: user);
      },
      error: (err, st) => AuthErrorView(err: err, st: st),
      loading: () => Scaffold(body: UI.loader.loader()),
    );
  }
}

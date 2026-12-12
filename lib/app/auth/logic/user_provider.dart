import 'package:ask_jimmy/app/auth/logic/auth_providers.dart';
import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authStateChangesProvider = StreamProvider(
  (ref) => ref.watch(authServiceProvider).authStateChanges(),
);

final getUserProvider = FutureProvider.family<UserModel?, String?>((
  ref,
  uid,
) async {
  final authState = await ref.watch(authStateChangesProvider.future);

  if (authState == null) return null;

  return ref.watch(authServiceProvider).getUser(uid: uid ?? authState.uid);
});
final watchUserProvider = StreamProvider<UserModel?>((ref) {
  final auth = ref.watch(authServiceProvider);

  return auth.authStateChanges().asyncExpand((user) {
    if (user == null) {
      return Stream.value(null);
    }

    return auth.watchUser(uid: user.uid);
  });
});
final getAnyUserProvider = FutureProvider.family<UserModel?, String>(
  (ref, uid) => ref.watch(authServiceProvider).getUser(uid: uid),
);
final watchAnyUserProvider = StreamProvider.family<UserModel?, String>(
  (ref, uid) => ref.watch(authServiceProvider).watchUser(uid: uid),
);

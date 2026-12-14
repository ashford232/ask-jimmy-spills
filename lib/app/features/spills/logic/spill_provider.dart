import 'package:ask_jimmy/app/features/activity/logic/activity_service.dart';
import 'package:ask_jimmy/app/features/spills/logic/feed_algorithm.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_pagination_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final firebaseAuthProvider = Provider((_) => FirebaseAuth.instance);
final firebaseFirestoreProvider = Provider((_) => FirebaseFirestore.instance);
final uuidProvider = Provider((_) => Uuid());
final activityProvider = Provider(
  (ref) => ActivityService(
    auth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firebaseFirestoreProvider),
    uuid: ref.watch(uuidProvider),
  ),
);

final spillServiceProvider = Provider((ref) {
  final activity = ref.watch(activityProvider);
  return FeedAlgorithm(
    auth: activity.auth,
    firestore: activity.firestore,
    activityService: activity,
  );
});
//

final getSpillLikeUsersProvider =
    FutureProvider.family<SpillLikeUsersPaginatedResult, SpillModel>(
      (ref, spill) =>
          ref.watch(spillServiceProvider).getSpillLikesUser(spill: spill),
    );
final getSpillReplies = FutureProvider.family<SpillPaginatedResult, SpillModel>(
  (ref, spill) => ref.watch(spillServiceProvider).getSpillReplies(spill: spill),
);
final getUserSpills = FutureProvider.family<SpillPaginatedResult, String>(
  (ref, userId) =>
      ref.watch(spillServiceProvider).getUserSpills(userId: userId),
);
final getUserSpillsReplies =
    FutureProvider.family<SpillPaginatedResult, String>(
      (ref, userId) =>
          ref.watch(spillServiceProvider).getUserReplies(userId: userId),
    );
final getSpillsFeed = FutureProvider.family<SpillPaginatedResult, String>(
  (ref, userId) =>
      ref.watch(spillServiceProvider).getSpillsFeed(userId: userId),
);

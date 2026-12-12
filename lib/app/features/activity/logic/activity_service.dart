import 'package:ask_jimmy/app/features/activity/logic/models/activity_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

class ActivityService {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final Uuid uuid;

  ActivityService({
    required this.auth,
    required this.firestore,
    required this.uuid,
  });

  // references
  DocumentReference activityRef({required String id, required String uid}) {
    return firestore
        .collection("users")
        .doc(uid)
        .collection("activities")
        .doc(id);
  }
  // welcome

  Future<ActivityResult> sendWelcomeActivity() async {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return .failure;
    }
    final activity = ActivityModel(
      id: uuid.v8(),
      type: .system,
      recipientId: uid,
      targetId: "system",
      uid: "system",
      isRead: false,
      createdAt: Timestamp.now(),
    );
    final ref = activityRef(id: activity.id, uid: uid);

    final doc = await ref.get();
    if (doc.exists) {
      return .alreadyExist;
    }

    ref.set(activity.toMap());
    return .success;
  }

  Future<ActivityResult> sendActivity(ActivityModel activity) async {
    final ref = activityRef(id: activity.id, uid: activity.recipientId);
    final doc = await ref.get();
    if (doc.exists) {
      return .alreadyExist;
    }
    await ref.set(activity.copyWith(createdAt: Timestamp.now()).toMap());
    return .success;
  }

  Future<ActivityResult> deleteActivity(ActivityModel activity) async {
    final ref = activityRef(id: activity.id, uid: activity.recipientId);
    final doc = await ref.get();
    if (!doc.exists) {
      return .notFound;
    }
    await ref.delete();
    return .success;
  }

  Future<ActivityResult> unReadActivity(String activityId) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return .failure;
    }
    final ref = activityRef(id: activityId, uid: uid);
    final doc = await ref.get();

    if (!doc.exists) {
      return .notFound;
    }

    await ref.update({"isRead": true});
    return .success;
  }
}

enum ActivityResult { success, alreadyExist, notFound, failure }

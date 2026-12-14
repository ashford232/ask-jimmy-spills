import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:ask_jimmy/app/features/activity/logic/activity_service.dart';
import 'package:ask_jimmy/app/features/activity/logic/models/activity_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_algorithm_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_like_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_pagination_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_reply_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_report_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SpillService {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final ActivityService activityService;

  SpillService({
    required this.auth,
    required this.firestore,
    required this.activityService,
  });
  // references
  DocumentReference spillRef(String id) {
    return firestore.collection("spills").doc(id);
  }

  DocumentReference userRef(String uid) {
    return firestore.collection("users").doc(uid);
  }

  DocumentReference userFavoriteRef({
    required String uid,
    required String spillId,
  }) {
    return firestore
        .collection("users")
        .doc(uid)
        .collection('favorites')
        .doc(spillId);
  }
  DocumentReference favoriteRef({
    required String uid,
    required String spillId,
  }) {
    return firestore
        .collection("spills")
        .doc(spillId)
        .collection('favorites')
        .doc(uid);
  }

  DocumentReference replyRef({required String spillId, required String id}) {
    return firestore
        .collection("spills")
        .doc(spillId)
        .collection('replies')
        .doc(id);
  }

  DocumentReference likeRef({required String spillId, required String id}) {
    return firestore
        .collection("spills")
        .doc(spillId)
        .collection('likes')
        .doc(id);
  }

  DocumentReference reportRef(String id) {
    return firestore.collection("reports").doc(id);
  }

  DocumentReference algorithmRef(String userId) {
    return firestore
        .collection("users")
        .doc(userId)
        .collection("algorithm")
        .doc(userId);
  }

  // create
  Future<SpillResult> createSpill(SpillModel spill) async {
    final ref = spillRef(spill.id);
    final doc = await ref.get();
    if (!doc.exists) {
      await ref.set(
        spill
            .copyWith(createdAt: Timestamp.now(), updatedAt: Timestamp.now())
            .toMap(),
      );
      return .success;
    }
    return .alreadyExists;
  }

  Future<SpillResult> createReply(SpillModel spill) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return .failure;
    }
    final isNotOwner = spill.uid != uid;
    final parentId = spill.parentId;

    if (parentId == null) {
      return .failure;
    }

    final parentRef = spillRef(parentId);
    final reply = replyRef(spillId: parentId, id: spill.id);
    final replySpillRef = spillRef(spill.id);
    final activityId = "${uid}_${spill.id}_reply";
    final activityRef = activityService.activityRef(
      id: activityId,
      uid: spill.uid,
    );

    try {
      return await firestore.runTransaction((transaction) async {
        final parentDoc = await transaction.get(parentRef);

        if (!parentDoc.exists) {
          return .notFound;
        }

        final replyDoc = await transaction.get(reply);
        final replySpillDoc = await transaction.get(replySpillRef);
        final activityDoc = await transaction.get(activityRef);
        if (replyDoc.exists || replySpillDoc.exists) {
          return .alreadyExists;
        }

        final now = Timestamp.now();

        final newReply = spill.copyWith(createdAt: now, updatedAt: now);

        final replyReference = SpillReplyModel(
          id: spill.id,
          likeCount: 0,
          createdAt: now,
        );

        transaction.set(replySpillRef, newReply.toMap());
        transaction.set(reply, replyReference.toMap());

        transaction.update(parentRef, {'updatedAt': now});
        if (!activityDoc.exists && isNotOwner) {
          final activity = ActivityModel(
            id: activityId,
            type: .replyReceived,
            recipientId: spill.uid,
            targetId: spill.id,
            uid: uid,
            isRead: false,
            createdAt: Timestamp.now(),
          );
          transaction.set(activityRef, activity.toMap());
        }
        return .success;
      });
    } catch (e) {
      return .failure;
    }
  }

  // update
  Future<SpillResult> updateSpill(SpillModel spill) async {
    final ref = spillRef(spill.id);
    final doc = await ref.get();
    if (!doc.exists) {
      return .notFound;
    }
    await ref.update(spill.copyWith(updatedAt: Timestamp.now()).toMap());
    return .success;
  }

  Future<SpillResult> updateReply(SpillModel spill) async {
    if (spill.parentId == null) {
      return .failure;
    }
    final ref = replyRef(spillId: spill.id, id: spill.parentId!);
    final doc = await ref.get();
    if (!doc.exists) {
      return .notFound;
    }
    await ref.update(spill.copyWith(updatedAt: Timestamp.now()).toMap());
    return .success;
  }

  // trash
  Future<SpillResult> trashSpill(SpillModel spill) async {
    return updateSpill(spill.copyWith(isTrashed: true));
  }

  // delete
  Future<SpillResult> deleteSpill(String spillId) async {
    final ref = spillRef(spillId);
    final doc = await ref.get();
    if (!doc.exists) {
      return .notFound;
    }

    await ref.delete();
    return .success;
  }

  Future<SpillResult> deleteReply(SpillModel spill) async {
    if (spill.parentId == null) {
      return .failure;
    }
    final ref = replyRef(spillId: spill.id, id: spill.parentId!);
    final doc = await ref.get();
    if (!doc.exists) {
      return .notFound;
    }

    await ref.delete();
    return .success;
  }

  // likes
  Future<SpillLikePaginatedResult> getSpillLikes({
    required String spillId,
    int limit = 10,
    DocumentSnapshot<Map<String, dynamic>>? lastDoc,
  }) async {
    final ref = spillRef(spillId);
    final doc = await ref.get();

    if (!doc.exists) {
      return SpillLikePaginatedResult(items: []);
    }

    var query = ref
        .collection("likes")
        .orderBy("createdAt", descending: true)
        .limit(limit);

    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }

    final snapshot = await query.get();

    return SpillLikePaginatedResult(
      items: snapshot.docs
          .map((like) => SpillLikeModel.fromMap(like.data()))
          .toList(),
      lastDoc: snapshot.docs.isEmpty ? null : snapshot.docs.last,
    );
  }

  Future<SpillLikeUsersPaginatedResult> getSpillLikesUser({
    required SpillModel spill,
    int limit = 10,
    DocumentSnapshot<Map<String, dynamic>>? lastDoc,
  }) async {
    final likes = await getSpillLikes(
      spillId: spill.id,
      limit: limit,
      lastDoc: lastDoc,
    );

    final users = await Future.wait(
      likes.items.map((like) async {
        final doc = await userRef(like.id).get();

        if (!doc.exists || doc.data() == null) return null;

        return UserModel.fromMap(doc.data()! as Map<String, dynamic>);
      }),
    );

    return SpillLikeUsersPaginatedResult(
      items: users.whereType<UserModel>().toList(),
      lastDoc: likes.lastDoc,
    );
  }

  // replies
  Future<SpillReplyPaginatedResult> getSpillRepliesIds({
    required String spillId,
    int limit = 10,
    DocumentSnapshot<Map<String, dynamic>>? lastDoc,
  }) async {
    final ref = spillRef(spillId);
    final doc = await ref.get();

    if (!doc.exists) {
      return SpillReplyPaginatedResult(items: []);
    }

    var query = ref
        .collection("replies")
        .orderBy("createdAt", descending: true)
        .limit(limit);

    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }

    final repliesSnapshot = await query.get();

    return SpillReplyPaginatedResult(
      items: repliesSnapshot.docs
          .map((reply) => SpillReplyModel.fromMap(reply.data()))
          .toList(),
      lastDoc: repliesSnapshot.docs.isEmpty ? null : repliesSnapshot.docs.last,
    );
  }

  Future<SpillPaginatedResult> getSpillReplies({
    required SpillModel spill,
    int limit = 10,
    DocumentSnapshot<Map<String, dynamic>>? lastDoc,
  }) async {
    final replyIds = await getSpillRepliesIds(
      spillId: spill.id,
      limit: limit,
      lastDoc: lastDoc,
    );

    final replies = await Future.wait(
      replyIds.items.map((reply) async {
        final doc = await spillRef(reply.id).get();

        if (!doc.exists || doc.data() == null) {
          return null;
        }

        return SpillModel.fromMap(doc.data()! as Map<String, dynamic>);
      }),
    );

    return SpillPaginatedResult(
      items: replies.whereType<SpillModel>().toList(),
      lastDoc: replyIds.lastDoc,
    );
  }

  // report
  Future<SpillResult> reportSpill(SpillReportModel report) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return .failure;
    }
    final spillId = report.spillId;
    final spillReference = spillRef(spillId);
    final spillDoc = await spillReference.get();
    if (!spillDoc.exists) {
      return .notFound;
    }
    final ref = reportRef(spillId);
    final doc = await ref.get();
    if (doc.exists) {
      return .alreadyExists;
    }
    await ref.set(report.copyWith(createdAt: Timestamp.now()).toMap());
    return .success;
  }

  Future<SpillResult> deleteSpillReport(SpillReportModel report) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return .failure;
    }
    final spillId = report.spillId;
    final spillReference = spillRef(spillId);
    final spillDoc = await spillReference.get();
    if (!spillDoc.exists) {
      return .notFound;
    }
    final ref = reportRef(spillId);
    final doc = await ref.get();
    if (!doc.exists) {
      return .notFound;
    }
    await ref.delete();

    return .success;
  }

  // Spills
  Future<SpillPaginatedResult> getUserSpills({
    required String userId,
    int limit = 10,
    DocumentSnapshot<Map<String, dynamic>>? lastDoc,
  }) async {
    final userDoc = await userRef(userId).get();

    if (!userDoc.exists) {
      return SpillPaginatedResult(items: []);
    }

    var query = firestore
        .collection("spills")
        .where("uid", isEqualTo: userId)
        .where("parentId", isNull: true)
        .orderBy("createdAt", descending: true)
        .limit(limit);

    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }

    final snapshots = await query.get();

    final items = await Future.wait(
      snapshots.docs.map((doc) async {
        final spill = SpillModel.fromMap(doc.data());

        final spillRef = firestore.collection("spills").doc(spill.id);

        final results = await Future.wait([
          spillRef.collection("likes").get(),
          spillRef.collection("favorites").get(),
          spillRef.collection("replies").get(),
        ]);

        return spill.copyWith(
          likes: results[0].docs.map((doc) => doc.id).toList(),
          favorites: results[1].docs.map((doc) => doc.id).toList(),
          replies: results[2].docs.map((doc) => doc.id).toList(),
        );
      }),
    );

    return SpillPaginatedResult(
      items: items,
      lastDoc: snapshots.docs.isEmpty ? null : snapshots.docs.last,
    );
  }

  // Replies
  Future<SpillPaginatedResult> getUserReplies({
    required String userId,
    int limit = 10,
    DocumentSnapshot<Map<String, dynamic>>? lastDoc,
  }) async {
    final userDoc = await userRef(userId).get();

    if (!userDoc.exists) {
      return SpillPaginatedResult(items: []);
    }

    var query = firestore
        .collection("spills")
        .where("uid", isEqualTo: userId)
        .where("parentId", isNull: false)
        .orderBy("parentId")
        .orderBy("createdAt", descending: true)
        .limit(limit);

    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }

    final snapshots = await query.get();

    final items = await Future.wait(
      snapshots.docs.map((doc) async {
        final spill = SpillModel.fromMap(doc.data());

        final spillRef = firestore.collection("spills").doc(spill.id);

        final results = await Future.wait([
          spillRef.collection("likes").get(),
          spillRef.collection("favorites").get(),
          spillRef.collection("replies").get(),
        ]);

        return spill.copyWith(
          likes: results[0].docs.map((doc) => doc.id).toList(),
          favorites: results[1].docs.map((doc) => doc.id).toList(),
          replies: results[2].docs.map((doc) => doc.id).toList(),
        );
      }),
    );

    return SpillPaginatedResult(
      items: items,
      lastDoc: snapshots.docs.isEmpty ? null : snapshots.docs.last,
    );
  }

  Future<SpillAlgorithmModel?> getUserAlgorithm(String uid) async {
    final ref = algorithmRef(uid);
    final doc = await ref.get();
    if (!doc.exists || doc.data() == null) {
      return null;
    }
    return SpillAlgorithmModel.fromMap(doc.data()! as Map<String, dynamic>);
  }
}

enum SpillResult { success, notFound, alreadyExists, failure }

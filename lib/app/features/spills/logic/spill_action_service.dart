import 'package:ask_jimmy/app/features/activity/logic/models/activity_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_favorite_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_like_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/spill_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SpillActionService extends SpillService {
  SpillActionService({
    required super.auth,
    required super.firestore,
    required super.activityService,
  });
  // toggle like
  Future<SpillResult> toggleLike({required SpillModel spill}) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return .failure;
    }
    final isNotOwner = spill.uid != uid;
    final spillId = spill.id;
    final spillRef = super.spillRef(spillId);
    final likeRef = super.likeRef(spillId: spillId, id: uid);
 //   final replyRef = super.replyRef(spillId: spillId, id: uid);

    final activityId = '${uid}_${spillId}_like';
    final activityRef = super.activityService.activityRef(
      id: activityId,
      uid: uid,
    );
    return await firestore.runTransaction((transaction) async {
      //final replyDoc = await transaction.get(replyRef);
      final activityDoc = await transaction.get(activityRef);

      final spillDoc = await transaction.get(spillRef);
      if (!spillDoc.exists) {
        return .notFound;
      }

      final likeDoc = await transaction.get(likeRef);
      if (likeDoc.exists) {
        transaction.delete(likeRef);
        if (activityDoc.exists && isNotOwner) {
          transaction.delete(activityRef);
        }
        return .success;
      }
      transaction.set(
        likeRef,
        SpillLikeModel(id: spillId, createdAt: Timestamp.now()).toMap(),
      );
      if (!activityDoc.exists && isNotOwner) {
        final activity = ActivityModel(
          id: activityId,
          type: spill.parentId == null ? .spillLiked : .replyLiked,
          recipientId: spill.uid,
          targetId: spillId,
          uid: uid,
          isRead: false,
          createdAt: Timestamp.now(),
        );
        transaction.set(activityRef, activity);
      }
      return .success;
    });
  }

  // reply
  Future<SpillResult> reply(SpillModel spill) async {
    return super.createReply(spill);
  }

  // update reply
  Future<SpillResult> updateParentReply(SpillModel spill) async {
    return super.updateReply(spill);
  }

  // delete reply
  Future<SpillResult> deleteParentReply(SpillModel spill) async {
    return super.deleteReply(spill);
  }

  // toggle favorites
  Future<SpillResult> toggleFavorite({required SpillModel spill}) async {
    final spillId = spill.id;
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return .failure;
    }
    final isNotOwner = spill.uid != uid;

    final spillRef = super.spillRef(spillId);
    final userFavRef = super.userFavoriteRef(spillId: spillId, uid: uid);
    final favRef = super.favoriteRef(spillId: spillId, uid: uid);
    final activityId = '${uid}_${spillId}_favorite';
    final activityRef = super.activityService.activityRef(
      id: activityId,
      uid: uid,
    );
    return await firestore.runTransaction((transaction) async {
      // 1. READS FIRST
      final spillDoc = await transaction.get(spillRef);
      final userFavDoc = await transaction.get(userFavRef);
      final favDoc = await transaction.get(favRef);
      final activityDoc = await transaction.get(activityRef);

      if (!spillDoc.exists) return .notFound;

      // 2. CHECK STATE
      final isFavorited = userFavDoc.exists || favDoc.exists;

      // 3. WRITES
      if (isFavorited) {
        transaction.delete(userFavRef);
        transaction.delete(favRef);

        if (activityDoc.exists && isNotOwner) {
          transaction.delete(activityRef);
        }

        return .success;
      }

      final timestamp = Timestamp.now();

      transaction.set(
        userFavRef,
        SpillFavoriteModel(id: spillId, createdAt: timestamp).toMap(),
      );

      transaction.set(
        favRef,
        SpillFavoriteModel(id: uid, createdAt: timestamp).toMap(),
      );

      if (!activityDoc.exists && isNotOwner) {
        final activity = ActivityModel(
          id: activityId,
          type: spill.parentId == null ? .spillFavorited : .replyFavorited,
          recipientId: spill.uid,
          targetId: spillId,
          uid: uid,
          isRead: false,
          createdAt: timestamp,
        );

        transaction.set(activityRef, activity);
      }

      return .success;
    });
  }
}

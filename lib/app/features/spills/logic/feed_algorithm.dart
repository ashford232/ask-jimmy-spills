import 'dart:math';

import 'package:ask_jimmy/app/features/spills/logic/models/spill_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_pagination_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/spill_action_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FeedAlgorithm extends SpillActionService {
  FeedAlgorithm({
    required super.auth,
    required super.firestore,
    required super.activityService,
  });

  // seen
  CollectionReference<Map<String, dynamic>> seenCol(String uid) =>
      firestore.collection("users").doc(uid).collection("seen");

  Future<Set<String>> _getSeenIds(String uid, List<String> ids) async {
    if (ids.isEmpty) return {};
    final chunks = <List<String>>[
      for (var i = 0; i < ids.length; i += 30)
        ids.sublist(i, min(i + 30, ids.length)),
    ];
    final snaps = await Future.wait(
      chunks.map(
        (c) => seenCol(uid).where(FieldPath.documentId, whereIn: c).get(),
      ),
    );
    return {
      for (final s in snaps)
        for (final d in s.docs) d.id,
    };
  }

  Future<void> markSeen(String uid, List<String> spillIds) async {
    if (spillIds.isEmpty) return;
    final batch = firestore.batch();
    for (final id in spillIds) {
      batch.set(seenCol(uid).doc(id), {'at': FieldValue.serverTimestamp()});
    }
    await batch.commit();
  }

  // ranking
  int _hash(String s) {
    var h = 0x811c9dc5; // FNV-1a, stable across runs
    for (final c in s.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
    }
    return h;
  }

  double _score(SpillModel s, String userId, DateTime now) {
    final created = s.createdAt.toDate();
    final ageH = now.difference(created).inMinutes / 60;
    final engagement = s.likeCount + 2 * s.replyCount + 1;
    final base = engagement / pow(ageH + 2, 1.3); // time decay
    final jitter = _hash('$userId:${s.id}') / 0xFFFFFFFF; // per-user, stable
    return base * (0.6 + 0.8 * jitter);
  }

  // feed
  Future<SpillPaginatedResult> getSpillsFeed({
    required String userId,
    int limit = 10,
    DocumentSnapshot<Map<String, dynamic>>? lastDoc,
  }) async {
    const poolMultiplier = 5;
    const maxRounds = 4;

    final unseen = <SpillModel>[];
    final taken = <String>{};
    DocumentSnapshot<Map<String, dynamic>>? cursor = lastDoc;

    for (var round = 0; round < maxRounds && unseen.length < limit; round++) {
      var q = firestore
          .collection("spills")
          .where("parentId", isNull: true)
          .where("isTrashed", isEqualTo: false)
          .orderBy("createdAt", descending: true)
          .limit(limit * poolMultiplier);
      if (cursor != null) q = q.startAfterDocument(cursor);

      final snap = await q.get();
      if (snap.docs.isEmpty) break;
      cursor = snap.docs.last;

      final pool = snap.docs
          .map((d) => SpillModel.fromMap(d.data()))
          .where((s) => s.uid != userId)
          .toList();

      final seen = await _getSeenIds(userId, pool.map((s) => s.id).toList());
      for (final s in pool) {
        if (!seen.contains(s.id) && taken.add(s.id)) unseen.add(s);
      }
      if (snap.docs.length < limit * poolMultiplier) break; // exhausted
    }

    final now = DateTime.now();
    unseen.sort(
      (a, b) => _score(b, userId, now).compareTo(_score(a, userId, now)),
    );
    final page = unseen.take(limit).toList();

    await markSeen(userId, page.map((s) => s.id).toList());

    return SpillPaginatedResult(items: page, lastDoc: cursor);
  }
}










  // // feed algorithm

  // // Inside SpillService:

  // // Track seen IDs in-memory during the current session so paginated batches
  // // never repeat even before Firestore sync finishes.
  // final Set<String> _sessionSeenSpillIds = {};

  // void markSpillsAsSeen(Iterable<String> spillIds) {
  //   _sessionSeenSpillIds.addAll(spillIds);
  // }

  // Future<void> persistSeenSpills({
  //   required String userId,
  //   required List<String> spillIds,
  // }) async {
  //   if (spillIds.isEmpty) return;
  //   _sessionSeenSpillIds.addAll(spillIds);

  //   // Cap stored array size to stay well below Firestore's 1 MB doc limit.
  //   // For large scale, move to a `users/{userId}/seenSpills/{spillId}` subcollection.
  //   await algorithmRef(userId).set({
  //     'seenSpills': FieldValue.arrayUnion(spillIds.take(500).toList()),
  //     'updatedAt': Timestamp.now(),
  //   }, SetOptions(merge: true));
  // }

  // double _computeFeedScore({
  //   required SpillModel spill,
  //   required String userId,
  //   required SpillAlgorithmModel? algorithm,
  //   required DateTime now,
  // }) {
  //   final ageHours = math.max(
  //     0.0,
  //     now.difference(spill.createdAt.toDate()).inMinutes / 60.0,
  //   );

  //   // Engagement score from likes and replies.
  //   final engagement = (spill.likeCount * 1.0) + (spill.replyCount * 1.8);

  //   // Recency boost that decays smoothly over ~48 hours (gravity = 1.4).
  //   final recencyBoost = 12.0 / math.pow(1.0 + (ageHours / 24.0), 1.4);

  //   // Optional topic affinity if SpillModel has a category/tag and
  //   // SpillAlgorithmModel stores weights like Map<String, double> topicWeights.
  //   double affinityBoost = 0.0;
  //   // Example if you add a `topic` field to SpillModel and `topicWeights` to SpillAlgorithmModel:
  //   // final weight = algorithm?.topicWeights[spill.topic] ?? 0.0;
  //   // affinityBoost = weight * 4.0;

  //   // Deterministic per-user jitter (0.0 to 0.4) so feeds diverge per user
  //   // without jumping randomly on every rebuild.
  //   final seed = Object.hash(userId, spill.id, now.day);
  //   final userJitter = ((seed & 0xFFFF) / 0xFFFF) * 0.4;

  //   return engagement + recencyBoost + affinityBoost + userJitter;
  // }

  // Future<SpillPaginatedResult> getSpillsFeed({
  //   required String userId,
  //   int limit = 10,
  //   DocumentSnapshot? lastDoc,
  // }) async {
  //   final algorithm = await getUserAlgorithm(userId);
  //   final seenIds = <String>{
  //     ..._sessionSeenSpillIds,
  //     ...?algorithm?.seenSpills,
  //   };

  //   // Over-fetch a pool of recent top-level spills so ranking and seen-filtering
  //   // still return a full `limit` page.
  //   final candidateLimit = math.max(limit * 3, 25);

  //   var query = firestore
  //       .collection("spills")
  //       .where("parentId", isNull: true)
  //       .orderBy("createdAt", descending: true)
  //       .limit(candidateLimit);

  //   if (lastDoc != null) {
  //     query = query.startAfterDocument(lastDoc);
  //   }

  //   final snapshots = await query.get();
  //   if (snapshots.docs.isEmpty) {
  //     return SpillPaginatedResult(items: [], lastDoc: null);
  //   }

  //   // Advance cursor based on the raw Firestore window fetched.
  //   final nextCursor = snapshots.docs.last;
  //   final now = DateTime.now();

  //   final scored = <({SpillModel spill, double score})>[];
  //   for (final doc in snapshots.docs) {
  //     final spill = SpillModel.fromMap(doc.data());
  //     if (seenIds.contains(spill.id)) continue;
  //     if (spill.isTrashed == true) {
  //       continue;
  //     }

  //     final score = _computeFeedScore(
  //       spill: spill,
  //       userId: userId,
  //       algorithm: algorithm,
  //       now: now,
  //     );
  //     scored.add((spill: spill, score: score));
  //   }

  //   scored.sort((a, b) => b.score.compareTo(a.score));

  //   final pageItems = scored.take(limit).map((e) => e.spill).toList();
  //   _sessionSeenSpillIds.addAll(pageItems.map((s) => s.id));

  //   return SpillPaginatedResult(items: pageItems, lastDoc: nextCursor);
  // }
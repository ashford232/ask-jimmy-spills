import 'package:ask_jimmy/app/auth/logic/user_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_like_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_model.dart';
import 'package:ask_jimmy/app/features/spills/logic/models/spill_reply_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SpillPaginatedResult {
  final List<SpillModel> items;
  final DocumentSnapshot? lastDoc;

  const SpillPaginatedResult({
    required this.items,
    this.lastDoc,
  });
}


class SpillReplyPaginatedResult {
  final List<SpillReplyModel> items;
  final DocumentSnapshot? lastDoc;

  const SpillReplyPaginatedResult({
    required this.items,
    this.lastDoc,
  });
}
class SpillLikePaginatedResult {
  final List<SpillLikeModel> items;
  final DocumentSnapshot? lastDoc;

  const SpillLikePaginatedResult({
    required this.items,
    this.lastDoc,
  });
}
class SpillLikeUsersPaginatedResult {
  final List<UserModel> items;
  final DocumentSnapshot? lastDoc;

  const SpillLikeUsersPaginatedResult({
    required this.items,
    this.lastDoc,
  });
}
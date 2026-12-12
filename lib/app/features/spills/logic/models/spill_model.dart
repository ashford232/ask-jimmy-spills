import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class SpillModel {
  final String id;
  final String uid;
  final String content;
  final String? parentId;
  final int likeCount;
  final int replyCount;
  final int favoriteCount;
  final bool isTrashed;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  SpillModel({
    required this.id,
    required this.uid,
    required this.content,
    required this.parentId,
    required this.likeCount,
    required this.replyCount,
    required this.favoriteCount,
    required this.isTrashed,
    required this.createdAt,
    required this.updatedAt,
  });

  SpillModel copyWith({
    String? id,
    String? uid,
    String? content,
    String? parentId,
    int? likeCount,
    int? replyCount,
    int? favoriteCount,
    bool? isTrashed,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return SpillModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      content: content ?? this.content,
      parentId: parentId ?? this.parentId,
      likeCount: likeCount ?? this.likeCount,
      isTrashed: isTrashed ?? this.isTrashed,
      replyCount: replyCount ?? this.replyCount,
      favoriteCount: favoriteCount ?? this.favoriteCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'uid': uid,
      'content': content,
      'parentId': parentId,
      'likeCount': likeCount,
      'replyCount': replyCount,
      'favoriteCount': favoriteCount,
      'isTrashed': isTrashed,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory SpillModel.fromMap(Map<String, dynamic> map) {
    return SpillModel(
      id: map['id'] as String,
      uid: map['uid'] as String,
      content: map['content'] as String,
      parentId: map['parentId'] as String?,
      likeCount: (map['likeCount'] as num?)?.toInt() ?? 0,
      replyCount: (map['replyCount'] as num?)?.toInt() ?? 0,
      favoriteCount: (map['favoriteCount'] as num?)?.toInt() ?? 0,
      isTrashed: (map['isTrashed'] as bool?) ?? false,
      createdAt: map['createdAt'] as Timestamp,
      updatedAt: map['updatedAt'] as Timestamp,
    );
  }

  String toJson() => json.encode(toMap());

  factory SpillModel.fromJson(String source) =>
      SpillModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

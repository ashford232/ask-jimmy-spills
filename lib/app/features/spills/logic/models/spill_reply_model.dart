import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class SpillReplyModel {
  final String id;
  final int likeCount;
  final Timestamp createdAt;

  SpillReplyModel({required this.id, required this.createdAt, required this.likeCount});

  SpillReplyModel copyWith({String? id, Timestamp? createdAt, int? likeCount}) {
    return SpillReplyModel(
      id: id ?? this.id,
      likeCount:likeCount ?? this.likeCount,

      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'id': id, 
    'likeCount':likeCount,
    'createdAt': createdAt, };
  }

  factory SpillReplyModel.fromMap(Map<String, dynamic> map) {
    return SpillReplyModel(
      id: map['id'] as String,
      likeCount: (map['likeCount'] as num?)?.toInt() ?? 0,

      createdAt: map['createdAt'] as Timestamp,
    );
  }

  String toJson() => json.encode(toMap());

  factory SpillReplyModel.fromJson(String source) =>
      SpillReplyModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

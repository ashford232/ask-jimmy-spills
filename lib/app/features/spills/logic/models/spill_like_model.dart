import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class SpillLikeModel {
  final String id;
  final Timestamp createdAt;

  SpillLikeModel({required this.id, required this.createdAt});

  SpillLikeModel copyWith({String? id, Timestamp? createdAt}) {
    return SpillLikeModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'id': id, 'createdAt': createdAt};
  }

  factory SpillLikeModel.fromMap(Map<String, dynamic> map) {
    return SpillLikeModel(
      id: map['id'] as String,
      createdAt: map['createdAt'] as Timestamp,
    );
  }

  String toJson() => json.encode(toMap());

  factory SpillLikeModel.fromJson(String source) =>
      SpillLikeModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

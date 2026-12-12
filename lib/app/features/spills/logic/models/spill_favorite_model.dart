import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class SpillFavoriteModel {
  final String id;
  final Timestamp createdAt;

  SpillFavoriteModel({required this.id, required this.createdAt});

  SpillFavoriteModel copyWith({String? id, Timestamp? createdAt}) {
    return SpillFavoriteModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'id': id, 'createdAt': createdAt};
  }

  factory SpillFavoriteModel.fromMap(Map<String, dynamic> map) {
    return SpillFavoriteModel(
      id: map['id'] as String,
      createdAt: map['createdAt'] as Timestamp,
    );
  }

  String toJson() => json.encode(toMap());

  factory SpillFavoriteModel.fromJson(String source) =>
      SpillFavoriteModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

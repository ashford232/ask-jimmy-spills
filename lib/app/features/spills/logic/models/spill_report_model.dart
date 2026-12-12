import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class SpillReportModel {
  final String id;
  final String content;
  final String spillId;
  final String uid;
  final Timestamp createdAt;

  SpillReportModel({
    required this.id,
    required this.content,
    required this.spillId,
    required this.uid,
    required this.createdAt,
  });
  SpillReportModel copyWith({
    String? id,
    String? content,
    String? spillId,
    String? uid,
    Timestamp? createdAt,
  }) {
    return SpillReportModel(
      id: id ?? this.id,
      content: content ?? this.content,
      spillId: spillId ?? this.spillId,
      uid: uid ?? this.uid,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'content': content,
      'spillId': spillId,
      'uid': uid,
      'createdAt': createdAt,
    };
  }

  factory SpillReportModel.fromMap(Map<String, dynamic> map) {
    return SpillReportModel(
      id: map['id'] as String,
      content: map['content'] as String,
      spillId: map['spillId'] as String,
      uid: map['uid'] as String,
      createdAt: map['createdAt'],
    );
  }

  String toJson() => json.encode(toMap());

  factory SpillReportModel.fromJson(String source) =>
      SpillReportModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ask_jimmy/app/features/activity/logic/models/activity_enums.dart';

class ActivityModel {
  final String id;
  final ActivityType type;
  final String recipientId;
  final String targetId;
  final String uid;
  final bool isRead;
  final Timestamp createdAt;

  ActivityModel({
    required this.id,
    required this.type,
    required this.recipientId,
    required this.targetId,
    required this.uid,
    required this.isRead,
    required this.createdAt,
  });

  ActivityModel copyWith({
    String? id,
    ActivityType? type,
    String? recipientId,
    String? targetId,
    String? uid,
    bool? isRead,
    Timestamp? createdAt,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      type: type ?? this.type,
      recipientId: recipientId ?? this.recipientId,
      targetId: targetId ?? this.targetId,
      uid: uid ?? this.uid,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'type': type.name,
      'recipientId': recipientId,
      'targetId': targetId,
      'uid': uid,
      'isRead': isRead,
      'createdAt': createdAt,
    };
  }

  factory ActivityModel.fromMap(Map<String, dynamic> map) {
    return ActivityModel(
      id: map['id'] as String,
      type: getActivity(map['type']),
      recipientId: map['recipientId'] as String,
      targetId: map['targetId'] as String,
      uid: map['uid'] as String,
      isRead: map['isRead'] as bool,
      createdAt: map['createdAt'] as Timestamp,
    );
  }

  String toJson() => json.encode(toMap());

  factory ActivityModel.fromJson(String source) =>
      ActivityModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

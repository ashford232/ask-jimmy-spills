import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class SpillModel {
  final String id;
  final String uid;
  final String username;
  final String avatar;
  final String content;
  final String? parentId;
  final bool isTrashed;
  final List<String> likes;
  final List<String> replies;
  final List<String> favorites;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  SpillModel({
    required this.id,
    required this.uid,
    required this.content,
    required this.username,
    required this.avatar,
    required this.parentId,
    required this.isTrashed,
    required this.createdAt,
    required this.updatedAt,
    required this.likes,
    required this.replies,
    required this.favorites,
  });

  int get likeCount => likes.length;
  int get replyCount => replies.length;
  int get favoriteCount => favorites.length;
  SpillModel copyWith({
    String? id,
    String? uid,
    String? username,
    String? avatar,
    String? content,
    String? parentId,
    List<String>? favorites,
    List<String>? likes,
    List<String>? replies,
    bool? isTrashed,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return SpillModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      username: username ?? this.username,
      avatar: avatar ?? this.avatar,
      content: content ?? this.content,
      parentId: parentId ?? this.parentId,
      isTrashed: isTrashed ?? this.isTrashed,
      favorites: favorites ?? this.favorites,
      likes: likes ?? this.likes,
      replies: replies ?? this.replies,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'uid': uid,
      'username': username,
      'avatar': avatar,
      'content': content,
      'parentId': parentId,
      'isTrashed': isTrashed,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory SpillModel.fromMap(Map<String, dynamic> map) {
    return SpillModel(
      id: map['id'] as String,
      uid: map['uid'] as String,
      username: map['username'] as String? ?? "",
      avatar: map['avatar'] as String? ?? "",
      content: map['content'] as String? ?? "",
      parentId: map['parentId'] as String?,
      favorites: List<String>.from(map['favorites'] ?? []),
      likes: List<String>.from(map['likes'] ?? []),
      replies: List<String>.from(map['replies'] ?? []),

      isTrashed: (map['isTrashed'] as bool?) ?? false,
      createdAt: map['createdAt'] as Timestamp,
      updatedAt: map['updatedAt'] as Timestamp,
    );
  }

  String toJson() => json.encode(toMap());

  factory SpillModel.fromJson(String source) =>
      SpillModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

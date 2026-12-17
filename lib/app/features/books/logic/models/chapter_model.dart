// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:ask_jimmy/app/features/books/logic/models/book_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChapterModel {
  final String id;
  final String bookId;
  final String title;
  final String content;
  final int position;
  final WorkStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChapterModel({
    required this.id,
    required this.bookId,
    required this.title,
    required this.content,
    required this.position,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  ChapterModel copyWith({
    String? id,
    String? bookId,
    String? title,
    String? content,
    int? position,
    WorkStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChapterModel(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      content: content ?? this.content,
      position: position ?? this.position,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'bookId': bookId,
      'title': title,
      'content': content,
      'position': position,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory ChapterModel.fromMap(Map<String, dynamic> map) {
    return ChapterModel(
      id: map['id'] as String,
      bookId: map['bookId'] as String,
      title: map['title'] as String,
      content: map['content'] as String,
      position: map['position'] as int,
      status: getWorkStatus(map['status']),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),

      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory ChapterModel.fromJson(String source) =>
      ChapterModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  bool operator ==(covariant ChapterModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.bookId == bookId &&
        other.title == title &&
        other.content == content &&
        other.position == position &&
        other.status == status &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        bookId.hashCode ^
        title.hashCode ^
        content.hashCode ^
        position.hashCode ^
        status.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }
}

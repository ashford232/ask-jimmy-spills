import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

// ignore_for_file: public_member_api_docs, sort_constructors_first
class BookModel {
  final String id;
  final String uid;

  final String title;
  final String? subtitle;
  final String? synopsis;
  final String? cover;

  final String? primaryGenre;
  final List<String> genres;
  final List<String> tags;
  final String? ageRating;
  final List<String> contentWarnings;
  final String language;
  final WorkStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? publishedAt;

  BookModel({
    required this.id,
    required this.uid,
    required this.title,
    required this.subtitle,
    required this.synopsis,
    required this.cover,
    required this.primaryGenre,
    this.genres = const [],
    this.tags = const [],
    required this.ageRating,
    this.contentWarnings = const [],
    required this.language,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.publishedAt,
  });

  BookModel copyWith({
    String? id,
    String? uid,
    String? title,
    String? subtitle,
    String? synopsis,
    String? cover,
    String? primaryGenre,
    List<String>? genres,
    List<String>? tags,
    String? ageRating,
    List<String>? contentWarnings,
    String? language,
    WorkStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? publishedAt,
  }) {
    return BookModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      synopsis: synopsis ?? this.synopsis,
      cover: cover ?? this.cover,
      primaryGenre: primaryGenre ?? this.primaryGenre,
      genres: genres ?? this.genres,
      tags: tags ?? this.tags,
      ageRating: ageRating ?? this.ageRating,
      contentWarnings: contentWarnings ?? this.contentWarnings,
      language: language ?? this.language,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      publishedAt: publishedAt ?? this.publishedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'uid': uid,
      'title': title,
      'subtitle': subtitle,
      'synopsis': synopsis,
      'cover': cover,
      'primaryGenre': primaryGenre,
      'genres': genres,
      'tags': tags,
      'ageRating': ageRating,
      'contentWarnings': contentWarnings,
      'language': language,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'publishedAt': publishedAt == null
          ? null
          : Timestamp.fromDate(publishedAt!),
    };
  }

  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      id: map['id'] as String,
      uid: map['uid'] as String,
      title: map['title'] as String,
      subtitle: map['subtitle'] != null ? map['subtitle'] as String : null,
      synopsis: map['synopsis'] != null ? map['synopsis'] as String : null,
      cover: map['cover'] != null ? map['cover'] as String : null,
      primaryGenre: map['primaryGenre'] != null
          ? map['primaryGenre'] as String
          : null,
      genres: List<String>.from(map['genres'] ?? []),
      tags: List<String>.from(map['tags'] ?? []),
      ageRating: map['ageRating'] != null ? map['ageRating'] as String : null,
      contentWarnings: List<String>.from(map['contentWarnings'] ?? []),
      language: map['language'] as String,
      status: getWorkStatus(map['status']),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      publishedAt: map['publishedAt'] != null
          ? (map['publishedAt'] as Timestamp?)?.toDate() ?? DateTime.now()
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory BookModel.fromJson(String source) =>
      BookModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  bool operator ==(covariant BookModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.uid == uid &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.synopsis == synopsis &&
        other.cover == cover &&
        other.primaryGenre == primaryGenre &&
        listEquals(other.genres, genres) &&
        listEquals(other.tags, tags) &&
        other.ageRating == ageRating &&
        listEquals(other.contentWarnings, contentWarnings) &&
        other.language == language &&
        other.status == status &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.publishedAt == publishedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        uid.hashCode ^
        title.hashCode ^
        subtitle.hashCode ^
        synopsis.hashCode ^
        cover.hashCode ^
        primaryGenre.hashCode ^
        genres.hashCode ^
        tags.hashCode ^
        ageRating.hashCode ^
        contentWarnings.hashCode ^
        language.hashCode ^
        status.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        publishedAt.hashCode;
  }
}

enum WorkStatus { draft, published, trash }

WorkStatus getWorkStatus(String? value) {
  return WorkStatus.values.asNameMap()[value] ?? WorkStatus.draft;
}

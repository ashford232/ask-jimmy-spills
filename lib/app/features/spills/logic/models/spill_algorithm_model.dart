import 'dart:convert';

class SpillAlgorithmModel {
  final String id;
  final List<String> seenSpills;

  SpillAlgorithmModel({required this.id, required this.seenSpills});

  SpillAlgorithmModel copyWith({
    String? id,
    List<String>? seenSpills,
  }) {
    return SpillAlgorithmModel(
      id: id ?? this.id,
      seenSpills: seenSpills ?? this.seenSpills,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'seenSpills': seenSpills,
    };
  }

  factory SpillAlgorithmModel.fromMap(Map<String, dynamic> map) {
    return SpillAlgorithmModel(
      id: map['id'] as String,
      seenSpills: List<String>.from(map['seenSpills'] as List<String>),
    );
  }

  String toJson() => json.encode(toMap());

  factory SpillAlgorithmModel.fromJson(String source) => SpillAlgorithmModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

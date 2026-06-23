import 'dart:convert';

class RepairResult {
  final String id;
  final DateTime timestamp;
  final String imagePath;
  final String diagnosis;
  final String difficulty;
  final String estimatedCost;
  final List<String> steps;
  final List<String> materials;

  RepairResult({
    required this.id,
    required this.timestamp,
    required this.imagePath,
    required this.diagnosis,
    required this.difficulty,
    required this.estimatedCost,
    required this.steps,
    required this.materials,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'imagePath': imagePath,
      'diagnosis': diagnosis,
      'difficulty': difficulty,
      'estimatedCost': estimatedCost,
      'steps': steps,
      'materials': materials,
    };
  }

  factory RepairResult.fromMap(Map<String, dynamic> map) {
    return RepairResult(
      id: map['id'],
      timestamp: DateTime.parse(map['timestamp']),
      imagePath: map['imagePath'],
      diagnosis: map['diagnosis'],
      difficulty: map['difficulty'],
      estimatedCost: map['estimatedCost'],
      steps: List<String>.from(map['steps'] ?? []),
      materials: List<String>.from(map['materials'] ?? []),
    );
  }

  String toJson() => json.encode(toMap());

  factory RepairResult.fromJson(String source) => RepairResult.fromMap(json.decode(source));
}
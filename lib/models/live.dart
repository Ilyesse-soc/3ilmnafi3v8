import 'student.dart';

class Live {
  final String id;
  final String title;
  final String description;
  final bool isActive;
  final String videoUrl;
  final Student student;

  Live({
    required this.id,
    required this.title,
    required this.description,
    required this.isActive,
    required this.videoUrl,
    required this.student,
  });

  factory Live.fromJson(Map<String, dynamic> json) => Live(
    id: json['_id'] ?? json['id'],
    title: json['title'],
    description: json['description'],
    isActive: json['isActive'],
    videoUrl: json['videoUrl'] ?? '',
    student: Student.fromJson(json['student']),
  );
}

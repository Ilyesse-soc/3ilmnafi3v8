class Student {
  final String id;
  final String email;
  final String name;

  Student({required this.id, required this.email, required this.name});

  factory Student.fromJson(Map<String, dynamic> json) => Student(
    id: json['_id'] ?? json['id'],
    email: json['email'],
    name: json['name'],
  );
}

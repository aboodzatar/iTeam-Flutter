class Doctor {
  final int id;
  final String name;
  final String email;
  final String department;

  Doctor({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      department: json['department'] ?? '',
    );
  }

  @override
  String toString() {
    return 'Doctor(id: $id, name: $name, email: $email, department: $department)';
  }
}

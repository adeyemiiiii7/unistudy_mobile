class Course {
  final String id;
  final String name;
  final String courseCode;
  final String department;

  Course({
    required this.id,
    required this.name,
    required this.courseCode,
    required this.department,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'],
      name: json['name'],
      courseCode: json['courseCode'],
      department: json['department'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'courseCode': courseCode,
      'department': department,
    };
  }
} 
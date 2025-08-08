class Course {
  final String courseCode;
  final String name;

  Course({
    required this.courseCode,
    required this.name,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      courseCode: json['courseCode'] ?? '',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'courseCode': courseCode,
      'name': name,
    };
  }
}

class StudyGroup {
  final String id;
  final String name;
  final String description;
  final Course course;
  final int totalStudents;

  StudyGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.course,
    required this.totalStudents,
  });

  factory StudyGroup.fromJson(Map<String, dynamic> json) {
    return StudyGroup(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      course: Course.fromJson(json['course'] ?? {}),
      totalStudents: json['totalStudents'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'course': course.toJson(),
      'totalStudents': totalStudents,
    };
  }
}

class Leader {
  final String id;
  final String name;
  final String email;

  Leader({
    required this.id,
    required this.name,
    required this.email,
  });

  factory Leader.fromJson(Map<String, dynamic> json) {
    return Leader(
      id: json['id'],
      name: json['name'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
    };
  }
}

class Attachment {
  final String url;
  final String filename;
  final String mimetype;

  Attachment({
    required this.url,
    required this.filename,
    required this.mimetype,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      url: json['url'] ?? '',
      filename: json['filename'] ?? '',
      mimetype: json['mimetype'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'filename': filename,
      'mimetype': mimetype,
    };
  }
}

class Announcement {
  final String id;
  final String studyGroupId;
  final String title;
  final String content;
  final List<Attachment> attachments;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;
  final StudyGroup studyGroup;

  Announcement({
    required this.id,
    required this.studyGroupId,
    required this.title,
    required this.content,
    required this.attachments,
    required this.isPinned,
    required this.createdAt,
    required this.updatedAt,
    required this.studyGroup,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] ?? '',
      studyGroupId: json['studyGroupId'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      attachments: (json['attachments'] as List? ?? [])
          .map((attachment) => Attachment.fromJson(attachment))
          .toList(),
      isPinned: json['isPinned'] ?? false,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      studyGroup: StudyGroup.fromJson(json['studyGroup'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'attachments': attachments.map((attachment) => attachment.toJson()).toList(),
      'studyGroupId': studyGroupId,
      'isPinned': isPinned,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'studyGroup': studyGroup.toJson(),
    };
  }
} 
import 'package:unistudy_mobile/models/course.dart';

/// Class to provide mock course data for development
class MockCourses {
  /// Returns a list of mock courses for testing
  static List<Course> getMockCourses() {
    return [
      Course(
        id: "261d01af-dbbf-4c04-b01a-cf6c909129a5",
        courseCode: "CMP6213",
        name: "Mobile and Wearable Application Development",
        department: "School of Computing and Digital Technology",
      ),
      Course(
        id: "fe2e3754-2a09-4966-aa26-e9f81aa37df0",
        courseCode: "CMP6214",
        name: "User Experience Design",
        department: "School of Computing and Digital Technology",
      ),
      Course(
        id: "0654a8d4-a53b-42ee-87c8-51b6eadd2072",
        courseCode: "CMP6215",
        name: "Advanced Web Development",
        department: "School of Computing and Digital Technology",
      ),
      Course(
        id: "5ea2f3c8-2bfa-4831-a7d9-01365f282068",
        courseCode: "CMP6216",
        name: "Artificial Intelligence Applications",
        department: "School of Computing and Digital Technology",
      ),
      Course(
        id: "34d64fbc-0983-4a5f-b19f-7358e19345d2",
        courseCode: "CMP6217",
        name: "Cybersecurity Strategies",
        department: "School of Computing and Digital Technology",
      ),
    ];
  }
} 
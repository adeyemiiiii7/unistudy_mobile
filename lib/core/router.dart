import 'package:flutter/material.dart';
import 'package:unistudy_mobile/Features/Auth/login_screen.dart';
import 'package:unistudy_mobile/Features/Auth/signup_screen.dart';
import 'package:unistudy_mobile/Features/navigation/bottom_nav.dart';
import 'package:unistudy_mobile/Features/group_leaders/home/leader_home_screen.dart';
import 'package:unistudy_mobile/Features/group_leaders/manage/leader_manage_group_screen.dart';
import 'package:unistudy_mobile/Features/group_leaders/manage/create_group_screen.dart';
import 'package:unistudy_mobile/Features/student/home/student_home_screen.dart';
import 'package:unistudy_mobile/onboarding_screen.dart';
import 'package:unistudy_mobile/Features/group_leaders/sessions/create_session_screen.dart';
import 'package:unistudy_mobile/Features/group_leaders/sessions/manage_session_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case OnboardingScreen.routeName:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case '/signup':
        return MaterialPageRoute(builder: (_) => const SignUpPage());
      case '/home':
      case '/actual-home':
        return MaterialPageRoute(builder: (_) => const BottomNav());
      case '/leader-home':
        return MaterialPageRoute(builder: (_) => const LeaderHomeScreen());
      case '/student-home':
        return MaterialPageRoute(builder: (_) => const StudentHomeScreen());
      case LeaderManageGroupScreen.routeName:
        final groupId = settings.arguments as String?;
        return MaterialPageRoute(builder: (_) => LeaderManageGroupScreen(groupId: groupId));
      case CreateSessionScreen.routeName:
        return MaterialPageRoute(builder: (_) => const CreateSessionScreen());
      case CreateGroupScreen.routeName:
        return MaterialPageRoute(builder: (_) => const CreateGroupScreen());
      case ManageSessionScreen.routeName:
        final session = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(builder: (_) => ManageSessionScreen(session: session));
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
} 
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:unistudy_mobile/Features/group_leaders/home/leader_home_screen.dart' as group_leader;
import 'package:unistudy_mobile/Features/group_leaders/manage/leader_manage_group_screen.dart';
import 'package:unistudy_mobile/Features/group_leaders/profile/leader_profile_screen.dart';
import 'package:unistudy_mobile/Features/group_leaders/announcements/leader_announcements_screen.dart';
import 'package:unistudy_mobile/Features/student/home/student_home_screen.dart';
import 'package:unistudy_mobile/Features/student/groups/student_groups_screen.dart';
import 'package:unistudy_mobile/Features/student/groups/available_groups_screen.dart';
import 'package:unistudy_mobile/Features/student/profile/student_profile_screen.dart';
import 'package:unistudy_mobile/constants/colors.dart';
import 'package:unistudy_mobile/providers/user_provider.dart';

class BottomNav extends StatefulWidget {
  static const String routeName = '/home';
  const BottomNav({super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
}
//SecurePass123!
class _BottomNavState extends State<BottomNav> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final isLeader = userProvider.user?.role == 'leader';
    
    // If user is not logged in, redirect to login
    if (userProvider.user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
     
    // Define separate page lists for each user type
    final List<Widget> studentPages = [
      const StudentHomeScreen(),
      const StudentGroupsScreen(),
      const AvailableGroupsScreen(),
      const StudentProfileScreen(),
    ];
    
    final List<Widget> leaderPages = [
      const group_leader.LeaderHomeScreen(),
      const LeaderManageGroupScreen(),
      const LeaderAnnouncementsScreen(),
      const StudentGroupsScreen(),
      const AvailableGroupsScreen(),
      const LeaderProfileScreen(),
    ];

    // Use the appropriate page list based on user type
    final pages = isLeader ? leaderPages : studentPages;

    // Handle tap navigation
    void handleNavTap(int index) {
      setState(() {
        _currentIndex = index;
      });
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: isLeader 
                ? _buildLeaderNavBar() 
                : _buildStudentNavBar(),
          ),
        ),
      ),
    );
  }

  Widget _buildStudentNavBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildNavItem(0, Icons.home_rounded, 'Home', false),
        _buildNavItem(1, Icons.group, 'My Groups', false),
        _buildNavItem(2, Icons.add_circle_outline, 'Available', false),
        _buildNavItem(3, Icons.person_rounded, 'Profile', false),
      ],
    );
  }

  Widget _buildLeaderNavBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildCompactNavItem(0, Icons.home_rounded, 'Home', true),
        _buildCompactNavItem(1, Icons.assignment, 'Manage', true),
        _buildCompactNavItem(2, Icons.announcement_outlined, 'Announcements', true),
        _buildCompactNavItem(3, Icons.group, 'Groups', true),
        _buildCompactNavItem(4, Icons.forum, 'Available', true),
        _buildCompactNavItem(5, Icons.person_rounded, 'Profile', true),
      ],
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, bool isLeader) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : Colors.grey,
              size: 20,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 9,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.primary : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactNavItem(int index, IconData icon, String label, bool isLeader) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : Colors.grey,
              size: 18,
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 8,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.primary : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 
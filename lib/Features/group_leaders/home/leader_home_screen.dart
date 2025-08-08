import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:unistudy_mobile/Features/group_leaders/providers/leader_provider.dart';
import 'package:unistudy_mobile/providers/user_provider.dart';
import 'package:unistudy_mobile/Features/services/auth_service.dart';
import 'package:unistudy_mobile/Features/group_leaders/sessions/create_session_screen.dart';
import 'package:unistudy_mobile/Features/group_leaders/manage/leader_manage_group_screen.dart';
import 'package:unistudy_mobile/Features/group_leaders/providers/group_provider.dart';
import 'package:unistudy_mobile/Features/group_leaders/sessions/manage_session_screen.dart';
import 'package:unistudy_mobile/Features/group_leaders/manage/create_group_screen.dart';

class LeaderHomeScreen extends StatefulWidget {
  const LeaderHomeScreen({super.key});

  @override
  State<LeaderHomeScreen> createState() => _LeaderHomeScreenState();
}

class _LeaderHomeScreenState extends State<LeaderHomeScreen> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    print('LeaderHomeScreen initState'); // Debug log
    // Use post-frame callback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  Future<void> _initializeData() async {
    print('LeaderHomeScreen _initializeData'); // Debug log
    if (!mounted) return;

    try {
      final authService = await AuthService.create();
      print('AuthService token: ${authService.token != null ? 'exists' : 'null'}'); // Debug log

      if (authService.token == null) {
        print('No token found in AuthService'); // Debug log
        return;
      }

      final leaderProvider = Provider.of<LeaderProvider?>(context, listen: false);
      final groupProvider = Provider.of<GroupProvider>(context, listen: false);
      print('LeaderProvider found: ${leaderProvider != null}'); // Debug log

      // Check if user has any groups
      await groupProvider.fetchMyStudyGroups();

      if (leaderProvider != null) {
        print('LeaderProvider found, refreshing data'); // Debug log
        
        // First refresh leader statistics
        await leaderProvider.fetchLeaderStatistics();
        print('Statistics refreshed: ${leaderProvider.statistics}'); // Debug log
        
        // Then fetch upcoming sessions
        await leaderProvider.fetchUpcomingSessions();
        print('Upcoming sessions refreshed: ${leaderProvider.upcomingSessions.length}'); // Debug log
        
        // Additional debug info for sessions
        if (leaderProvider.upcomingSessions.isNotEmpty) {
          print('First session: ${leaderProvider.upcomingSessions[0]}'); // Debug log
        } else {
          print('No upcoming sessions found'); // Debug log
        }
      }

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      print('Error initializing data: $e'); // Debug log
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if user has any groups first
    final groupProvider = Provider.of<GroupProvider>(context);
    final studyGroups = groupProvider.studyGroups;
    
    // If no study groups, show the create group screen
    if (studyGroups != null && studyGroups.isEmpty) {
      return const CreateGroupScreen();
    }

    final leaderProvider = Provider.of<LeaderProvider?>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;
    
    print('LeaderHomeScreen build - LeaderProvider: ${leaderProvider != null}'); // Debug log

    if (leaderProvider == null || !_isInitialized) {
      print('Showing loading indicator'); // Debug log
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // If statistics loading is still in progress, show loading indicator
    if (leaderProvider.isLoadingStatistics) {
      print('Provider is loading statistics'); // Debug log
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // If statistics failed completely, show error
    if (leaderProvider.statisticsError != null && leaderProvider.statistics == null) {
      print('Critical error loading statistics: ${leaderProvider.statisticsError}'); // Debug log
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Error loading statistics: ${leaderProvider.statisticsError}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializeData,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final statistics = leaderProvider.statistics ?? {};
    final upcomingSessions = leaderProvider.upcomingSessions ?? [];

    print('Statistics: $statistics'); // Debug log
    print('Upcoming sessions: $upcomingSessions'); // Debug log

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text(
          'Home',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF2D46B9),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: _initializeData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome message
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.waving_hand,
                        size: 28,
                        color: const Color(0xFF2D46B9),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome, ${user != null ? user.firstName : 'Leader'}!',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Manage your study groups and sessions from here.',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Statistics card
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: _buildLeaderStats(statistics),
              ),
              
              // Upcoming sessions section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Upcoming Sessions',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, CreateSessionScreen.routeName)
                          .then((_) => _initializeData());
                    },
                    icon: const Icon(Icons.add, size: 16),
                    label: Text(
                      'New Session',
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D46B9),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Upcoming sessions list
              if (leaderProvider.isLoadingSessions)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (upcomingSessions.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.event_busy,
                          size: 48,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No upcoming sessions',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Create a new session to get started',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Column(
                  children: upcomingSessions
                      .map((session) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildSessionCard(session),
                          ))
                      .toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderStats(Map<String, dynamic> statistics) {
    final totalGroups = statistics['totalGroups'] ?? 0;
    final totalStudents = statistics['totalStudents'] ?? 0;
    final upcomingSessions = statistics['upcomingSessions'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2D46B9),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Study Group Overview',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('Group', totalGroups.toString()),
              _buildStatItem('Students', totalStudents.toString()),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('Sessions', upcomingSessions.toString()),
              // Additional stat can be added here if needed
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> session) {
    // Extract session details with clearer parsing
    final String courseCode = session['courseCode'] ?? 'N/A';
    final String title = session['title'] ?? 'Untitled Session';
    
    // Parse dates properly
    DateTime? startTime;
    try {
      startTime = DateTime.parse(session['startTime']);
    } catch (e) {
      print('Error parsing startTime: $e');
    }
    
    // Format the time nicely
    final String formattedTime = startTime != null 
        ? '${startTime.day}/${startTime.month}/${startTime.year} ${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')}'
        : 'Time not specified';
    
    final String location = session['location'] ?? 'Location not specified';
    
    print('Building session card for: $title at $location on $formattedTime'); // Debug log

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Course information with cleaner layout
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D46B9).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  courseCode,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2D46B9),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Session details with improved spacing
          Row(
            children: [
              // Time information
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        formattedTime,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Location information
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        location,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Action buttons with better alignment
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                icon: const Icon(
                  Icons.edit_calendar,
                  size: 16,
                  color: Color(0xFF2D46B9),
                ),
                onPressed: () {
                  // Navigate to the ManageSessionScreen with the session data
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ManageSessionScreen(session: session),
                    ),
                  ).then((_) {
                    // Refresh data when returning from manage screen
                    _initializeData();
                  });
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF2D46B9)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                label: Text(
                  'Manage',
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF2D46B9),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
} 
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:unistudy_mobile/providers/user_provider.dart';
import 'package:unistudy_mobile/Features/group_leaders/providers/group_provider.dart';
import 'package:unistudy_mobile/Features/group_leaders/providers/session_provider.dart';
import 'package:unistudy_mobile/Features/group_leaders/manage/create_group_screen.dart';
import 'package:unistudy_mobile/Features/group_leaders/services/announcement_service.dart';
import 'package:unistudy_mobile/Features/services/auth_service.dart';
import 'package:unistudy_mobile/Features/group_leaders/services/group_service.dart';

// Sample data for group information
final groupInfo = {
  'name': 'Advanced Data Structures Study Group',
  'courseCode': 'CS402',
  'totalStudents': 43,
};

// Sample data for session history (fallback when API data is not available)
final sampleSessionHistory = [
  {
    'date': 'Feb 18, 2025',
    'time': '10:00 AM - 11:30 AM',
    'location': 'Room 301',
    'status': 'Held', 
    'attendees': 35,
  },
  {
    'date': 'Feb 11, 2025',
    'time': '10:00 AM - 11:30 AM',
    'location': 'Room 301',
    'status': 'Held',
    'attendees': 32,
  },
  {
    'date': 'Feb 4, 2025',
    'time': '10:00 AM - 11:30 AM',
    'location': 'Room 301',
    'status': 'Canceled',
    'attendees': 0,
  },
];

class LeaderManageGroupScreen extends StatefulWidget {
  static const String routeName = '/leader/manage-group';
  
  // Add parameter for groupId
  final String? groupId;
  
  const LeaderManageGroupScreen({super.key, this.groupId});

  @override
  State<LeaderManageGroupScreen> createState() => _LeaderManageGroupScreenState();
}

class _LeaderManageGroupScreenState extends State<LeaderManageGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  String _announcementTitle = '';
  String _announcementContent = '';
  bool _isPinned = false;
  List<File> _selectedFiles = [];
  final ImagePicker _picker = ImagePicker();
  late final AnnouncementService _announcementService;
  GroupService? _groupService; 
  bool _isCreatingAnnouncement = false;
  bool _isInitialized = false;
  Map<String, dynamic>? _currentGroup;
  bool _isLoadingSessionHistory = false;
  List<Map<String, dynamic>>? _sessionHistory;
  String? _sessionHistoryError;
  List<Map<String, dynamic>>? _groupMembers;
  bool _isLoadingMembers = false;
  String? _membersError;
  
  @override
  void initState() {
    super.initState();
    _initializeServices();
    // Initialize data when the screen loads, but after the first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }
  
  Future<void> _initializeServices() async {
    try {
      final authService = await AuthService.create();
      _announcementService = AnnouncementService(authService);
      _groupService = GroupService(authService); // Initialize here
    } catch (e) {
      print('Error initializing services: $e');
    }
  }
  
  Future<void> _initializeData() async {
    print('LeaderManageGroupScreen: Initializing data, group ID: ${widget.groupId}'); // Debug log
    
    if (!mounted) return;
    
    try {
      final groupProvider = Provider.of<GroupProvider?>(context, listen: false);
      
      if (groupProvider == null) {
        print('GroupProvider is null'); // Debug log
        setState(() {
          _isInitialized = true; // Set initialized even if provider is null to avoid infinite loading
        });
        return;
      }
      
      // Set a timeout to prevent infinite loading
      bool hasTimedOut = false;
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted && !_isInitialized) {
          print('Initialization timed out, forcing display'); // Debug log
          setState(() {
            _isInitialized = true;
            hasTimedOut = true;
          });
        }
      });

      print('Study groups before fetch: ${groupProvider.studyGroups}'); // Debug log
      
      // Always fetch groups to ensure we have the latest data
      await groupProvider.fetchMyStudyGroups();
      
      print('Study groups after fetch: ${groupProvider.studyGroups}'); // Debug log
      
      // If we already have a current group details, we might be coming from navigation
      // (like bottom nav directly to this page), so don't overwrite it
      if (_currentGroup != null) {
        print('Already have current group set: ${_currentGroup!['name']}'); // Debug log
        setState(() {
          _isInitialized = true;
        });
        return;
      }
      
      // If we have a specific group ID, fetch details for that group
      if (widget.groupId != null) {
        print('Fetching details for specific group ID: ${widget.groupId}'); // Debug log
        await groupProvider.fetchStudyGroupDetails(widget.groupId!);
        if (mounted) {
          setState(() {
            _currentGroup = groupProvider.currentGroupDetails;
            print('Set current group to: ${_currentGroup?['name']}'); // Debug log
          });
        }
      } 
      // Otherwise use the first group in the list
      else if (groupProvider.studyGroups != null && groupProvider.studyGroups!.isNotEmpty) {
        final firstGroupId = groupProvider.studyGroups![0]['id'];
        print('Using first group with ID: $firstGroupId'); // Debug log
        await groupProvider.fetchStudyGroupDetails(firstGroupId);
        if (mounted) {
          setState(() {
            _currentGroup = groupProvider.currentGroupDetails;
            print('Set current group to first group: ${_currentGroup?['name']}'); // Debug log
          });
        }
      }
      
      // Fetch session history
      await _fetchSessionHistory();
      
      if (mounted && !hasTimedOut) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      print('Error initializing data: $e'); // Debug log
      // Show error if needed or retry
      if (mounted) {
        setState(() {
          _isInitialized = true; // Set initialized even if there's an error to avoid infinite loading
        });
      }
    }
  }

  Future<void> _fetchSessionHistory() async {
    setState(() {
      _isLoadingSessionHistory = true;
      _sessionHistoryError = null;
    });

    try {
      print('Fetching session history in LeaderManageGroupScreen'); // Debug log
      final sessionProvider = Provider.of<SessionProvider?>(context, listen: false);
      
      if (sessionProvider == null) {
        print('SessionProvider is null'); // Debug log
        setState(() {
          _isLoadingSessionHistory = false;
          _sessionHistoryError = 'Session provider not available';
        });
        return;
      }
      
      // Fetch session history from the API
      await sessionProvider.fetchSessionHistory();
      
      // Process the session history to filter for completed/past sessions
      final allSessions = sessionProvider.sessionHistory;
      final pastSessions = allSessions.where((session) {
        // Consider a session "past" if any of these conditions are true
        final bool isCompleted = session['completed'] == true;
        final bool isPast = session['isPast'] == true;
        final String status = (session['status'] ?? '').toLowerCase();
        final bool statusIndicatesPast = 
            status == 'held' || 
            status == 'canceled' || 
            status == 'completed' ||
            status == 'cancelled';
            
        final bool isPastSession = isCompleted || isPast || statusIndicatesPast;
        
        // Debug log to see which filter matched
        if (isPastSession) {
          print('Including past session: ${session['title']} (completed: $isCompleted, isPast: $isPast, status: $status)');
        } else {
          print('Excluding future session: ${session['title']} (completed: $isCompleted, isPast: $isPast, status: $status)');
        }
        
        return isPastSession;
      }).toList();
      
      setState(() {
        _sessionHistory = pastSessions;
        _isLoadingSessionHistory = false;
        
        print('Session history filtered: ${_sessionHistory?.length} past sessions from ${allSessions.length} total sessions'); // Debug log
        if (_sessionHistory != null && _sessionHistory!.isNotEmpty) {
          print('First past session: ${_sessionHistory![0]}'); // Debug log
        } else {
          print('No past sessions found after filtering'); // Debug log
        }
      });
    } catch (e) {
      print('Error fetching session history: $e'); // Debug log
      setState(() {
        _isLoadingSessionHistory = false;
        _sessionHistoryError = e.toString();
      });
    }
  }

  Future<void> _fetchGroupMembers() async {
    if (!mounted) return;

    if (_groupService == null) {
      setState(() {
        _membersError = 'Service not initialized. Please try again.';
        _isLoadingMembers = false;
      });
      return;
    }

    setState(() {
      _isLoadingMembers = true;
      _membersError = null;
    });

    try {
      final members = await _groupService!.getGroupMembers();
      if (mounted) {
        setState(() {
          _groupMembers = members;
          _isLoadingMembers = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _membersError = e.toString();
          _isLoadingMembers = false;
        });
      }
    }
  }

  Future<void> _pickFiles() async {
    try {
      final List<XFile>? images = await _picker.pickMultiImage();
      if (images != null) {
        setState(() {
          _selectedFiles.addAll(images.map((image) => File(image.path)));
        });
      }
    } catch (e) {
      print('Error picking files: $e');
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final groupProvider = Provider.of<GroupProvider?>(context);
    final user = userProvider.user;
    
    print('LeaderManageGroupScreen build - GroupProvider: ${groupProvider != null}'); // Debug log
    print('GroupProvider study groups: ${groupProvider?.studyGroups}'); // Debug log
    
    // Show loading indicator if provider is null or we're still loading data
    if (groupProvider == null || !_isInitialized) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Manage Study Group',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFF2D46B9),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    // Show error if there was a problem loading groups
    if (groupProvider.groupsError != null && groupProvider.studyGroups == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        appBar: AppBar(
          title: Text(
            'Manage Study Group',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFF2D46B9),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Error loading study groups',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                groupProvider.groupsError!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _initializeData,
                child: Text(
                  'Retry',
                  style: GoogleFonts.poppins(),
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    print('Study groups check: ${groupProvider.studyGroups?.length ?? 0}'); // Debug log
    
    // If no groups available, show empty state
    if (groupProvider.studyGroups == null || groupProvider.studyGroups!.isEmpty) {
      print('No study groups found, showing empty state'); // Debug log
      return Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        appBar: AppBar(
          title: Text(
            'My Study Groups',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFF2D46B9),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.group, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                'No Study Groups Yet',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create a group to get started',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  // Navigate to create group screen
                  Navigator.pushNamed(context, CreateGroupScreen.routeName);
                },
                icon: const Icon(Icons.add),
                label: Text(
                  'Create Group',
                  style: GoogleFonts.poppins(),
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    // Show loading for group details
    if (groupProvider.isLoadingGroupDetails || _currentGroup == null) {
      print('Loading group details or _currentGroup is null: ${_currentGroup == null}'); // Debug log
      print('isLoadingGroupDetails: ${groupProvider.isLoadingGroupDetails}'); // Debug log
      
      // If there are groups but no current group selected, automatically select the first one
      if (!groupProvider.isLoadingGroupDetails && _currentGroup == null && 
          groupProvider.studyGroups != null && groupProvider.studyGroups!.isNotEmpty) {
        print('No current group but groups exist, selecting first group'); // Debug log
        final firstGroupId = groupProvider.studyGroups![0]['id'];
        
        // Use Future.microtask to avoid setState during build
        Future.microtask(() async {
          await groupProvider.fetchStudyGroupDetails(firstGroupId);
          if (mounted) {
            setState(() {
              _currentGroup = groupProvider.currentGroupDetails;
              print('Set current group to first group in list: ${_currentGroup?['name']}'); // Debug log
            });
          }
        });
      }
      
      return Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        appBar: AppBar(
          title: Text(
            'Loading Group Details',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFF2D46B9),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    // Get the current group details
    final group = _currentGroup!;
    final courseInfo = group['course'] ?? {};
    
    // Debug logs to see what data we have
    print('Group data available: $group');
    print('Course info: $courseInfo');
    
    // Get the sessions history from provider or use sample data if not available
    final sessionProvider = Provider.of<SessionProvider?>(context);
    final List<Map<String, dynamic>> sessions = _sessionHistory ?? 
        (sessionProvider?.sessionHistory.where((session) {
          // Consider a session "past" if any of these conditions are true
          final bool isCompleted = session['completed'] == true;
          final bool isPast = session['isPast'] == true;
          final String status = (session['status'] ?? '').toLowerCase();
          final bool statusIndicatesPast = 
              status == 'held' || 
              status == 'canceled' || 
              status == 'completed' ||
              status == 'cancelled';
              
          return isCompleted || isPast || statusIndicatesPast;
        }).toList() ?? []);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text(
          'Manage Study Group',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF2D46B9),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Group Info Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2D46B9),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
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
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      courseInfo is Map ? (courseInfo['courseCode'] ?? 'N/A') : 'N/A',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    group['name'] ?? 'Unnamed Group',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  if (courseInfo is Map && courseInfo.containsKey('name'))
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        courseInfo['name'],
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Scrollable content
            Expanded(
              child: RefreshIndicator(
                onRefresh: _initializeData,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Student Statistics Card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        child: _buildStudentStatsCard(group),
                      ),
                      
                      // Session History Section (Replace with real API data)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Recent Sessions',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                if (!_isLoadingSessionHistory)
                                  IconButton(
                                    icon: const Icon(Icons.refresh, color: Color(0xFF2D46B9)),
                                    onPressed: _fetchSessionHistory,
                                    tooltip: 'Refresh session history',
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            
                            // Show loading indicator if fetching session history
                            if (_isLoadingSessionHistory)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            // Show error message if there was an error
                            else if (_sessionHistoryError != null)
                              Container(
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
                                    Text(
                                      'Could not load session history',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _sessionHistoryError!,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        OutlinedButton.icon(
                                          icon: const Icon(
                                            Icons.refresh,
                                            size: 16,
                                            color: Color(0xFF2D46B9),
                                          ),
                                          onPressed: _fetchSessionHistory,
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
                                            'Retry',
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
                              )
                            // Show "no sessions" message if the list is empty
                            else if (sessions.isEmpty)
                              Container(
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
                                child: Center(
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.event_note,
                                        size: 48,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No past sessions found',
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Past sessions will appear here after completion',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            // Show session history if available
                            else
                              _buildSessionHistoryList(sessions),
                          ],
                        ),
                      ),
                      
                      // Announcements Section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Announcements',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () => _showCreateAnnouncementDialog(context),
                                  icon: const Icon(Icons.add, size: 16),
                                  label: Text(
                                    'New',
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
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  // Navigate to a separate page to view all announcements
                                  // Implementation will be in another screen
                                },
                                icon: const Icon(
                                  Icons.announcement_outlined,
                                  size: 16,
                                  color: Color(0xFF2D46B9),
                                ),
                                label: Text(
                                  'View All Announcements',
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF2D46B9),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFF2D46B9)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20), // Add some space at the bottom
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentStatsCard(Map<String, dynamic> group) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Student Statistics',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D46B9).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_groupMembers?.length ?? 0} Students',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2D46B9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: _buildStatItem(
              icon: Icons.people_outline,
              value: '${_groupMembers?.length ?? 0}',
              label: 'Total Students',
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoadingMembers ? null : () => _showStudentsModal(context),
              icon: _isLoadingMembers 
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.group_outlined),
              label: Text(
                _isLoadingMembers ? 'Loading...' : 'View All Students',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D46B9),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Icon(
            icon,
            size: 24,
            color: const Color(0xFF2D46B9),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D46B9),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showStudentsModal(BuildContext context) {
    if (_groupService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Service not initialized. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_groupMembers == null) {
      _fetchGroupMembers();
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Students',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${_groupMembers?.length ?? 0} total',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search students...',
                    hintStyle: GoogleFonts.poppins(
                      color: Colors.grey[400],
                    ),
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Students list
              Expanded(
                child: _isLoadingMembers
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : _membersError != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Error loading students',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[800],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _membersError!,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _fetchGroupMembers,
                              icon: const Icon(Icons.refresh),
                              label: Text(
                                'Retry',
                                style: GoogleFonts.poppins(),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2D46B9),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : _groupMembers == null || _groupMembers!.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.group_outlined,
                                size: 48,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No students found',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Students will appear here when they join',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _groupMembers!.length,
                          itemBuilder: (context, index) {
                            final student = _groupMembers![index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.withOpacity(0.2),
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Avatar
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2D46B9).withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${student['firstName'][0]}${student['lastName'][0]}',
                                        style: GoogleFonts.poppins(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF2D46B9),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  // Student info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${student['firstName']} ${student['lastName']}',
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${student['major']} • Year ${student['year']}',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // More options button
                                  IconButton(
                                    icon: const Icon(Icons.more_vert),
                                    onPressed: () {
                                      // Show student options menu
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSessionHistoryList(List<Map<String, dynamic>> sessions) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sessions.length,
      itemBuilder: (context, index) {
        final session = sessions[index];
        
        // Extract data from session with proper fallbacks
        final String title = session['title'] ?? 'Untitled Session';
        
        // Get date and time, making it compact
        String dateTime;
        final String date = session['date'] ?? '';
        final String time = session['time'] ?? '';
        if (date.isNotEmpty && time.isNotEmpty) {
          // Make the date format more compact: "Apr 7" instead of "Apr 7, 2025"
          final List<String> dateParts = date.split(', ');
          if (dateParts.length > 1) {
            dateTime = '${dateParts[0]} - $time'; // "Apr 7 - 10:09 PM - 11:09 PM"
          } else {
            dateTime = '$date - $time';
          }
        } else {
          dateTime = date.isNotEmpty ? date : time.isNotEmpty ? time : 'Unknown time';
        }
        
        final String location = session['location'] ?? 'Unknown Location';
        final String status = session['status'] ?? 'Unknown Status';
        final int attendeeCount = session['attendeeCount'] ?? session['attendees'] ?? 0;
        final String notes = session['notes'] ?? '';
        
        // For status color
        final bool isHeld = status == 'Held' || status == 'Completed';
        final Color statusColor = isHeld ? Colors.green : Colors.red;
        
        print('Building history card: $title, date: $date, status: $status'); // Debug log
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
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
              // Status indicator
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 6, right: 8), // Adjusted positioning
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor,
                ),
              ),
              
              // Session details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6), // Increased spacing for better readability
                    
                    // Date and time - in its own row
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            dateTime,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    
                    // Location - in its own row
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            location,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    
                    // Show notes if available
                    if (notes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Notes: $notes',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey[600],
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
                  ],
                ),
              ),
              
              // Status label and attendance
              SizedBox(
                width: 80, // Reduced width to avoid overflow
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        status,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: statusColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isHeld && attendeeCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '$attendeeCount attended',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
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
        );
      },
    );
  }

  void _showCreateAnnouncementDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                'Create Announcement',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Title',
                          labelStyle: GoogleFonts.poppins(),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a title';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          _announcementTitle = value;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Content',
                          labelStyle: GoogleFonts.poppins(),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter content';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          _announcementContent = value;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Checkbox(
                            value: _isPinned,
                            onChanged: (value) {
                              setState(() {
                                _isPinned = value ?? false;
                              });
                            },
                          ),
                          Text(
                            'Pin this announcement',
                            style: GoogleFonts.poppins(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _pickFiles,
                        icon: const Icon(Icons.attach_file),
                        label: Text(
                          'Add Attachments',
                          style: GoogleFonts.poppins(),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF2D46B9)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                      if (_selectedFiles.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          height: 120, // Fixed height for the attachments list
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _selectedFiles.length,
                            itemBuilder: (context, index) {
                              final file = _selectedFiles[index];
                              return ListTile(
                                leading: const Icon(Icons.attachment),
                                title: Text(
                                  file.path.split('/').last,
                                  style: GoogleFonts.poppins(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.close, size: 20),
                                  onPressed: () => _removeFile(index),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _isCreatingAnnouncement
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            setState(() {
                              _isCreatingAnnouncement = true;
                            });
                            try {
                              await _announcementService.createAnnouncement(
                                title: _announcementTitle,
                                content: _announcementContent,
                                isPinned: _isPinned,
                                attachments: _selectedFiles,
                              );
                              if (context.mounted) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Announcement posted successfully'),
                                    backgroundColor: Color(0xFF2D46B9),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error: ${e.toString()}'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            } finally {
                              setState(() {
                                _isCreatingAnnouncement = false;
                              });
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D46B9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isCreatingAnnouncement
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          'Post',
                          style: GoogleFonts.poppins(),
                        ),
                ),
              ],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            );
          },
        );
      },
    );
  }
} 
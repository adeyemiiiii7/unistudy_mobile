import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:unistudy_mobile/core/config.dart';
import 'package:unistudy_mobile/providers/user_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AvailableGroupsScreen extends StatefulWidget {
  const AvailableGroupsScreen({super.key});

  @override
  State<AvailableGroupsScreen> createState() => _AvailableGroupsScreenState();
}

class _AvailableGroupsScreenState extends State<AvailableGroupsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _groups = [];
  bool _isLoading = true;
  String? _error;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_handleSearch);
    print('🔄 [AvailableGroupsScreen] initState called');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('🔄 [AvailableGroupsScreen] Post-frame callback - starting data fetch');
      _fetchGroups();
    });
  }

  void _handleSearch() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_handleSearch);
    _searchController.dispose();
    super.dispose();
  }

  // Helper method to get token
  Future<String?> _getToken() async {
    try {
      // First try to get token from UserProvider
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      String? token = userProvider.token;
      
      if (token != null && token.isNotEmpty) {
        print('🔑 [AvailableGroupsScreen] Token found in UserProvider');
        return token;
      }
      
      // If not found, try SharedPreferences with correct key as fallback
      print('⚠️ [AvailableGroupsScreen] Token not found in UserProvider, trying SharedPreferences');
      final prefs = await SharedPreferences.getInstance();
      
      // First try with 'token' key
      token = prefs.getString('token');
      
      if (token != null && token.isNotEmpty) {
        print('🔑 [AvailableGroupsScreen] Token found in SharedPreferences with key "token"');
        // Update UserProvider for future use
        userProvider.setToken(token);
        return token;
      }
      
      // Then try with 'auth_token' key (from AuthService)
      token = prefs.getString('auth_token');
      
      if (token != null && token.isNotEmpty) {
        print('🔑 [AvailableGroupsScreen] Token found in SharedPreferences with key "auth_token"');
        // Update UserProvider for future use
        userProvider.setToken(token);
        return token;
      }
      
      print('❌ [AvailableGroupsScreen] No token found in any storage');
      return null;
    } catch (e) {
      print('❌ [AvailableGroupsScreen] Error getting token: $e');
      return null;
    }
  }

  Future<void> _fetchGroups() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final token = await _getToken();
      
      print('🔄 [AvailableGroupsScreen] Fetching available study groups...'); 
      print('🔑 [AvailableGroupsScreen] Token available: ${token != null}');
      
      if (token == null || token.isEmpty) {
        print('❌ [AvailableGroupsScreen] WARNING: Empty token!');
        setState(() {
          _error = 'Authentication error: Please log in again';
          _isLoading = false;
        });
        return;
      }
      
      // First few characters of token for debugging (don't print full token)
      print('🔑 [AvailableGroupsScreen] Using token: ${token.length > 10 ? token.substring(0, 10) + '...' : 'invalid token'}');
      
      final url = Uri.parse('${Config.apiBaseUrl}/study-group-student/available-groups');
      print('🔍 [AvailableGroupsScreen] Requesting URL: $url');
      
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(milliseconds: 30000), // 30 seconds timeout
        onTimeout: () {
          print('⏰ [AvailableGroupsScreen] Connection timeout occurred');
          throw Exception('Connection timeout. Please check your internet connection and try again.');
        },
      );

      print('📡 [AvailableGroupsScreen] Response status code: ${response.statusCode}');
      print('📦 [AvailableGroupsScreen] Response body: ${response.body}');
      
      // Print headers for debugging (can help with CORS or auth issues)
      print('📋 [AvailableGroupsScreen] Request headers: ${response.request?.headers}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> data = responseData['data'] ?? [];
        print('✅ [AvailableGroupsScreen] Available groups data received: ${data.length} groups');
        
        setState(() {
          _groups = data.map((group) => Map<String, dynamic>.from(group)).toList();
          _isLoading = false;
        });
      } else if (response.statusCode == 401) {
        print('❌ [AvailableGroupsScreen] Authentication error: Token might be invalid or expired');
        setState(() {
          _error = 'Authentication error: Please log in again';
          _isLoading = false;
        });
      } else if (response.statusCode == 404) {
        print('ℹ️ [AvailableGroupsScreen] No groups found (404)');
        setState(() {
          _groups = [];
          _isLoading = false;
        });
      } else {
        try {
          final error = jsonDecode(response.body);
          print('❌ [AvailableGroupsScreen] Error from server: ${error['message']}');
          setState(() {
            _error = error['message'] ?? 'Failed to load groups';
            _isLoading = false;
          });
        } catch (e) {
          print('❌ [AvailableGroupsScreen] Error parsing error response: $e');
          setState(() {
            _error = 'Failed to load groups: Unknown error';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('💥 [AvailableGroupsScreen] Error in _fetchGroups: $e');
      
      if (!mounted) return;
      
      setState(() {
        _error = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredGroups {
    if (_searchController.text.isEmpty) return _groups;
    
    final query = _searchController.text.toLowerCase();
    return _groups.where((group) {
      return group['name'].toString().toLowerCase().contains(query) ||
             group['courseCode'].toString().toLowerCase().contains(query) ||
             group['courseName'].toString().toLowerCase().contains(query) ||
             group['leader']['name'].toString().toLowerCase().contains(query);
    }).toList();
  }

  // Helper method to join a study group
  Future<void> _joinStudyGroup(String groupId) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Get token
      final token = await _getToken();
      
      if (token == null || token.isEmpty) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentication error: Please log in again'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      
      print('🔄 [AvailableGroupsScreen] Attempting to join study group: $groupId');
      
      // Make API request to join
      final response = await http.post(
        Uri.parse('${Config.apiBaseUrl}/study-group-student/join'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'studyGroupId': groupId,
        }),
      );
      
      // Close loading dialog
      if (context.mounted) Navigator.of(context).pop();
      
      print('📡 [AvailableGroupsScreen] Join response status: ${response.statusCode}');
      print('📦 [AvailableGroupsScreen] Join response body: ${response.body}');
      
      if (response.statusCode == 200) {
        // Success
        final data = json.decode(response.body);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['message'] ?? 'Successfully joined study group'),
              backgroundColor: Colors.green,
            ),
          );
          
          // Refresh the list
          _fetchGroups();
        }
      } else {
        // Error
        final error = json.decode(response.body);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error['message'] ?? 'Failed to join study group'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Close loading dialog if still open
      if (context.mounted) Navigator.of(context).pop();
      
      print('❌ [AvailableGroupsScreen] Error joining study group: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text(
          'Available Study Groups',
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
            // Search Section
            Container(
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
                  Text(
                    'Join available study groups in your year',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search study groups...',
                      hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Groups List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _error!.contains('Authentication') 
                                  ? Icons.lock_outline 
                                  : Icons.error_outline,
                                size: 60,
                                color: _error!.contains('Authentication') 
                                  ? Colors.orange
                                  : Colors.red,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _error!,
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              if (_error!.contains('Authentication'))
                                ElevatedButton.icon(
                                  onPressed: () {
                                    // Navigate to login screen
                                    Navigator.of(context).pushReplacementNamed('/login');
                                  },
                                  icon: const Icon(Icons.login),
                                  label: const Text('Go to Login'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                  ),
                                )
                              else
                                ElevatedButton(
                                  onPressed: _fetchGroups,
                                  child: const Text('Retry'),
                                ),
                            ],
                          ),
                        )
                      : _filteredGroups.isEmpty
                          ? Center(
                              child: Text(
                                'No available study groups found',
                                style: GoogleFonts.poppins(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _fetchGroups,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(20),
                                itemCount: _filteredGroups.length,
                                itemBuilder: (context, index) {
                                  final group = _filteredGroups[index];
                                  return _buildGroupCard(group);
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupCard(Map<String, dynamic> group) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
          // Course Code and Level
          Wrap(
            spacing: 8,
            runSpacing: 8,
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
                  'Year ${group['level']}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2D46B9),
                  ),
                ),
              ),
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
                  group['courseCode'],
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2D46B9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Group Name
          Text(
            group['name'],
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          
          // Course Name and Department
          Text(
            '${group['courseName']} - ${group['department']}',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          
          // Description
          Text(
            group['description'],
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          
          // Group Info
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoItem(
                Icons.person,
                '${group['currentMembers']}/${group['maxMembers']} members',
              ),
              const SizedBox(height: 8),
              _buildInfoItem(
                Icons.location_on,
                group['location'],
              ),
              const SizedBox(height: 8),
              _buildInfoItem(
                Icons.calendar_today,
                '${group['semester']} ${group['academicYear']}',
              ),
              const SizedBox(height: 8),
              _buildInfoItem(
                Icons.person,
                'Led by ${group['leader']['name']}',
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Join Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _joinStudyGroup(group['id']),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D46B9),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Join Study Group',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
} 
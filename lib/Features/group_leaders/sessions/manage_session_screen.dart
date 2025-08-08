import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:unistudy_mobile/Features/group_leaders/providers/session_provider.dart';
import 'package:unistudy_mobile/Features/services/auth_service.dart';
import 'package:unistudy_mobile/Features/group_leaders/services/session_service.dart';
import 'package:intl/intl.dart';

class ManageSessionScreen extends StatefulWidget {
  static const String routeName = '/leader/manage-session';
  
  final Map<String, dynamic> session;
  
  const ManageSessionScreen({super.key, required this.session});

  @override
  State<ManageSessionScreen> createState() => _ManageSessionScreenState();
}

class _ManageSessionScreenState extends State<ManageSessionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  String _selectedStatus = 'Held'; // Default status
  int _attendeeCount = 0;
  bool _isSubmitting = false;
  
  @override
  void initState() {
    super.initState();
    
    // Set initial values
    _attendeeCount = 1; // Default to 1 attendee
  }
  
  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _recordAttendance() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isSubmitting = true;
    });

    // If the status is "Canceled" or "Missed", set attendee count to 0
    if (_selectedStatus == "Canceled" || _selectedStatus == "Missed") {
      _attendeeCount = 0;
    }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Text('Recording attendance...', style: GoogleFonts.poppins()),
            ],
          ),
        );
      },
    );

    try {
      // Initialize providers with auth token
      final authService = await AuthService.create();
      if (authService.token == null) {
        // Close loading dialog if no token
        if (mounted) Navigator.of(context).pop();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Authentication expired. Please log in again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
      
      print('Using authenticated token: ${authService.token!.substring(0, 10)}...');
      
      // Get or create a SessionProvider with the authenticated service
      final sessionService = SessionService(authService);
      
      // Check if we should use existing provider or create a temporary one
      SessionProvider sessionProvider;
      try {
        // Try to get existing provider
        sessionProvider = Provider.of<SessionProvider>(context, listen: false);
        // Update service just to be sure
        sessionProvider.updateService(sessionService);
        print('Using existing session provider with updated auth service');
      } catch (e) {
        // If that fails, create a temporary one
        print('Creating temporary session provider: $e');
        sessionProvider = SessionProvider(sessionService);
      }
      
      final result = await sessionProvider.recordSessionAttendance(
        sessionId: widget.session['id'],
        status: _selectedStatus,
        attendeeCount: _attendeeCount,
        notes: _notesController.text,
      );

      // Close the loading dialog
      if (mounted) Navigator.of(context).pop();

      if (result != null) {
        if (mounted) {
          Navigator.pop(context); // Go back to previous screen
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Session attendance recorded successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to record attendance'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Close the loading dialog
      if (mounted) Navigator.of(context).pop();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Parse dates
    DateTime? startTime;
    try {
      startTime = DateTime.parse(widget.session['startTime']);
    } catch (e) {
      print('Error parsing startTime: $e');
    }
    
    final String title = widget.session['title'] ?? 'Untitled Session';
    final String description = widget.session['description'] ?? 'No description';
    final String location = widget.session['location'] ?? 'No location specified';
    final String courseCode = widget.session['courseCode'] ?? 'N/A';
    final String courseName = widget.session['courseName'] ?? '';
    
    // Format the time more compactly
    final String formattedTime = startTime != null 
        ? DateFormat('MMM d, yyyy').format(startTime) + ' ' + 
          DateFormat('h:mm a').format(startTime)
        : 'Time not specified';
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Manage Session',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Session Details Card
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Course Code Badge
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
                            if (courseName.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  courseName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        
                        // Session Title
                        Text(
                          title,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.visible,
                        ),
                        const SizedBox(height: 4),
                        
                        // Description
                        Text(
                          description,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                          overflow: TextOverflow.visible,
                        ),
                        const SizedBox(height: 16),
                        
                        // Time and Location - Keep these in separate rows for better layout
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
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
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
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
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                
                // Record Attendance Section
                Text(
                  'Record Attendance',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Session Status
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Session Status',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        // Status Radio Buttons
                        _buildStatusRadio('Held', 'The session was conducted successfully'),
                        _buildStatusRadio('Canceled', 'The session was canceled in advance'),
                        _buildStatusRadio('Missed', 'The session was missed or not conducted'),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Attendee Count (only visible if status is "Held")
                if (_selectedStatus == 'Held')
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Attendee Count',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // Attendee Counter with + and - buttons - Fix overflow by using Expanded and better layout
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Number of students present:',
                                  style: GoogleFonts.poppins(fontSize: 14),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: _attendeeCount > 1
                                    ? () {
                                        setState(() {
                                          _attendeeCount--;
                                        });
                                      }
                                    : null,
                                color: _attendeeCount > 1 ? Colors.red : Colors.grey,
                                padding: const EdgeInsets.all(4),
                                constraints: const BoxConstraints(),
                              ),
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  _attendeeCount.toString(),
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () {
                                  setState(() {
                                    _attendeeCount++;
                                  });
                                },
                                color: const Color(0xFF2D46B9),
                                padding: const EdgeInsets.all(4),
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                
                const SizedBox(height: 16),
                
                // Notes
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notes (Optional)',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        // Notes TextField
                        TextFormField(
                          controller: _notesController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Add any notes about the session...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _recordAttendance,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D46B9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _isSubmitting ? 'Submitting...' : 'Submit Attendance',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildStatusRadio(String value, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedStatus = value;
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Radio<String>(
                value: value,
                groupValue: _selectedStatus,
                onChanged: (newValue) {
                  setState(() {
                    _selectedStatus = newValue!;
                  });
                },
                activeColor: const Color(0xFF2D46B9),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      description,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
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
    );
  }
} 
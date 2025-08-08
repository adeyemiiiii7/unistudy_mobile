import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:unistudy_mobile/Features/group_leaders/announcements/announcement.dart';
import 'package:unistudy_mobile/Features/group_leaders/announcements/announcement_service.dart';
import 'package:unistudy_mobile/Features/services/auth_service.dart';
import 'package:url_launcher/url_launcher.dart';

class LeaderAnnouncementsScreen extends StatefulWidget {
  static const String routeName = '/leader/announcements';

  const LeaderAnnouncementsScreen({super.key});

  @override
  State<LeaderAnnouncementsScreen> createState() => _LeaderAnnouncementsScreenState();
}

class _LeaderAnnouncementsScreenState extends State<LeaderAnnouncementsScreen> {
  List<Announcement> _announcements = [];
  bool _isLoading = true;
  String? _error;
  late final AnnouncementService _announcementService;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  Future<void> _initializeService() async {
    try {
      final authService = await AuthService.create();
      _announcementService = AnnouncementService(authService);
      await _fetchAnnouncements();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to initialize service: $e';
      });
    }
  }

  Future<void> _fetchAnnouncements() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final announcements = await _announcementService.getAnnouncements();
      setState(() {
        _announcements = announcements;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to load announcements: $e';
      });
    }
  }

  Future<void> _handleAttachmentTap(Attachment attachment) async {
    final Uri uri = Uri.parse(attachment.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open attachment')),
        );
      }
    }
  }

  Future<void> _togglePinStatus(Announcement announcement) async {
    try {
      final updatedAnnouncement = await _announcementService.togglePin(announcement.id);
      
      setState(() {
        final index = _announcements.indexWhere((a) => a.id == announcement.id);
        if (index != -1) {
          _announcements[index] = updatedAnnouncement;
        }
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(updatedAnnouncement.isPinned 
              ? 'Announcement pinned' 
              : 'Announcement unpinned'),
            backgroundColor: const Color(0xFF2D46B9),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to toggle pin status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildAnnouncementCard(Announcement announcement) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            announcement.title,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2D46B9),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${announcement.studyGroup.course.courseCode} - ${announcement.studyGroup.course.name}',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: announcement.isPinned ? const Color(0xFF2D46B9).withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        icon: Icon(
                          announcement.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                          color: announcement.isPinned ? const Color(0xFF2D46B9) : Colors.grey,
                          size: 20,
                        ),
                        onPressed: () => _togglePinStatus(announcement),
                        tooltip: announcement.isPinned ? 'Unpin announcement' : 'Pin announcement',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  announcement.content,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    height: 1.5,
                    color: Colors.grey[800],
                  ),
                ),
                if (announcement.attachments.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Attachments',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...announcement.attachments.map((attachment) => InkWell(
                              onTap: () => _handleAttachmentTap(attachment),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2D46B9).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Icon(
                                        Icons.attachment,
                                        color: Color(0xFF2D46B9),
                                        size: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        attachment.filename,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          color: const Color(0xFF2D46B9),
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              announcement.studyGroup.name,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[700],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D46B9).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _formatDate(announcement.createdAt),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF2D46B9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            'Announcements',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFF2D46B9),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            'Announcements',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFF2D46B9),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _error!,
                style: GoogleFonts.poppins(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchAnnouncements,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D46B9),
                ),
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

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Announcements',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: const Color(0xFF2D46B9),
      ),
      body: _announcements.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.announcement_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No announcements yet',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _fetchAnnouncements,
              child: ListView.builder(
                itemCount: _announcements.length,
                itemBuilder: (context, index) => _buildAnnouncementCard(_announcements[index]),
              ),
            ),
    );
  }
} 
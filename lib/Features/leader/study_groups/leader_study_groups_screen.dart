import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:unistudy_mobile/providers/user_provider.dart';

class LeaderStudyGroupsScreen extends StatefulWidget {
  const LeaderStudyGroupsScreen({super.key});

  @override
  State<LeaderStudyGroupsScreen> createState() => _LeaderStudyGroupsScreenState();
}

class _LeaderStudyGroupsScreenState extends State<LeaderStudyGroupsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Study Groups',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TODO: Add study groups list
                const Center(
                  child: Text('Study Groups List'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 
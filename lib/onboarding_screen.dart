import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:unistudy_mobile/Features/Auth/login_screen.dart';
import 'package:unistudy_mobile/Features/Auth/signup_screen.dart';


class OnboardingScreen extends StatefulWidget {
  
  const OnboardingScreen({super.key});
   static const String routeName = '/onboarding';
  static const String signUpRouteName = '/sign-up-screen';
static const String loginRouteName = '/login-screen';
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.height < 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
            ),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  // App Logo and Name Section
                  Container(
                    height: isSmallScreen ? size.height * 0.35 : size.height * 0.4,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2D46B9),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // School Icon
                        Container(
                          padding: EdgeInsets.all(isSmallScreen ? 15 : 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Icon(
                            Icons.school,
                            size: isSmallScreen ? 50 : 60,
                            color: const Color(0xFF2D46B9),
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 15 : 20),
                        // App Name
                        Text(
                          'UniStudy',
                          style: GoogleFonts.poppins(
                            fontSize: isSmallScreen ? 32 : 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 5 : 10),
                        Text(
                          'Your Department Study Partner',
                          style: GoogleFonts.poppins(
                            fontSize: isSmallScreen ? 14 : 16,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Features Section
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(isSmallScreen ? 15 : 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildFeatureItem(
                            icon: Icons.group,
                            title: 'Department-Based Groups',
                            description: 'Find study partners in your department',
                            isSmallScreen: isSmallScreen,
                          ),
                          _buildFeatureItem(
                            icon: Icons.calendar_today,
                            title: 'Organized Sessions',
                            description: 'Schedule and join study sessions easily',
                            isSmallScreen: isSmallScreen,
                          ),
                          _buildFeatureItem(
                            icon: Icons.school_outlined,
                            title: 'Level-Specific',
                            description: 'Connect with students in your year',
                            isSmallScreen: isSmallScreen,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Action Buttons
                  Padding(
                    padding: EdgeInsets.all(isSmallScreen ? 15 : 20),
                    child: Column(
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            // Navigate to Sign Up
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignUpPage(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2D46B9),
                            minimumSize: Size(size.width, isSmallScreen ? 45 : 55),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Text(
                            'Get Started',
                            style: GoogleFonts.poppins(
                              fontSize: isSmallScreen ? 16 : 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(height: isSmallScreen ? 10 : 15),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginPage(),
                              ),
                            );
                          },
                          child: Text(
                            'Already have an account? Sign In',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF2D46B9),
                              fontSize: isSmallScreen ? 14 : 16,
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
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
    required bool isSmallScreen,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 5 : 8),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isSmallScreen ? 10 : 12),
            decoration: BoxDecoration(
              color: const Color(0xFF2D46B9).withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF2D46B9),
              size: isSmallScreen ? 24 : 30,
            ),
          ),
          SizedBox(width: isSmallScreen ? 10 : 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: isSmallScreen ? 16 : 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: isSmallScreen ? 12 : 14,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
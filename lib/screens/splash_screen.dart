import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../config/app_config.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // Artificial delay for branding impact
    await Future.delayed(2500.ms);

    if (!mounted) return;

    // Check auth state
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      // User is logged in, go to Dashboard
      Navigator.pushReplacementNamed(context, '/');
    } else {
      // No user, go to Login
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient & Orbs (Consistent with Login Screen)
          _buildBackground(),
          
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Logo
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGreen.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.leaf,
                    size: 80,
                    color: AppTheme.accentGreen,
                  ),
                )
                .animate()
                .scale(
                  duration: 800.ms,
                  curve: Curves.easeOutBack,
                  begin: const Offset(0.5, 0.5),
                )
                .shimmer(delay: 1200.ms, duration: 1.seconds),

                const SizedBox(height: 24),

                // App Name
                Text(
                  "UrbanClean",
                  style: GoogleFonts.inter(
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -1.5,
                  ),
                )
                .animate()
                .fadeIn(delay: 400.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0, curve: Curves.easeOutCubic),

                const SizedBox(height: 8),

                // Subtitle
                Text(
                  "Building a Greener Future together",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 16,
                    letterSpacing: 0.5,
                  ),
                )
                .animate()
                .fadeIn(delay: 700.ms, duration: 600.ms),
              ],
            ),
          ),

          // Bottom Loading Indicator
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.primaryBlue.withOpacity(0.5),
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 1500.ms),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: AppTheme.darkBg,
      ),
      child: Stack(
        children: [
          // Background Animated Orbs
          Positioned(
            top: -100,
            left: -100,
            child: _buildOrb(300, AppTheme.primaryBlue.withOpacity(0.15), 5.seconds),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: _buildOrb(250, AppTheme.accentGreen.withOpacity(0.1), 7.seconds),
          ),
        ],
      ),
    );
  }

  Widget _buildOrb(double size, Color color, Duration duration) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    )
    .animate(onPlay: (controller) => controller.repeat())
    .move(
      begin: const Offset(0, 0),
      end: const Offset(50, 30),
      duration: duration,
      curve: Curves.easeInOut,
    )
    .then()
    .move(
      begin: const Offset(50, 30),
      end: const Offset(0, 0),
      duration: duration,
      curve: Curves.easeInOut,
    );
  }
}

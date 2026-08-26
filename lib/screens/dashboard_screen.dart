import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../services/theme_service.dart';
import '../config/app_config.dart';
import '../constants/whatsapp_constants.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final user = FirebaseAuth.instance.currentUser;
    final String uid = user?.uid ?? 'anonymous';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: themeService.isDarkMode 
              ? [AppTheme.darkBg, AppTheme.darkBg.withOpacity(0.8)]
              : [Colors.grey[100]!, Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, user, themeService),
                const SizedBox(height: 32),
                _buildImpactStats(context, uid),
                const SizedBox(height: 32),
                const Text(
                  "Civic Actions",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildActionGrid(context),
                const SizedBox(height: 32),
                _buildSectionHeader(context, "Recent Updates", "/track"),
                const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () => _openWhatsAppBot(),
      backgroundColor: const Color(0xFF25D366),
      child: const Icon(LucideIcons.messageCircle, color: Colors.white, size: 28),
    ).animate(onPlay: (controller) => controller.repeat(reverse: true))
     .scale(duration: 1000.ms, begin: const Offset(1, 1), end: const Offset(1.1, 1.1))
     .boxShadow(begin: const BoxShadow(color: Colors.transparent), end: const BoxShadow(color: Color(0x4025D366), blurRadius: 20)),
  );
}

  Future<void> _openWhatsAppBot() async {
    final uri = Uri.parse('https://wa.me/${WhatsAppConstants.botNumber}');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Could not launch WhatsApp: $e');
    }
  }

  Widget _buildHeader(BuildContext context, User? user, ThemeService themeService) {
    final String name = user?.displayName ?? "Eco Hero";
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "UrbanClean",
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryBlue,
                  letterSpacing: -1,
                ),
              ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2),
              const SizedBox(height: 4),
              Text(
                "Welcome back, $name",
                style: TextStyle(
                  fontSize: 14,
                  color: themeService.isDarkMode ? Colors.white60 : Colors.black54,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ).animate().fadeIn(delay: 200.ms),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _buildUserMenu(context, themeService),
      ],
    );
  }

  Widget _buildUserMenu(BuildContext context, ThemeService themeService) {
    return PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'theme') {
              themeService.toggleTheme();
            } else if (value == 'impact') {
              Navigator.pushNamed(context, '/impact');
            } else if (value == 'logout') {
              if (AppConfig.firebaseAvailable) {
                await FirebaseAuth.instance.signOut();
              }
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            }
          },
          offset: const Offset(0, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'impact',
              child: Row(
                children: [
                  const Icon(LucideIcons.award, size: 18, color: AppTheme.accentGreen),
                  const SizedBox(width: 12),
                  const Text("My Impact"),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'theme',
              child: Row(
                children: [
                  Icon(themeService.isDarkMode ? LucideIcons.sun : LucideIcons.moon, size: 18),
                  const SizedBox(width: 12),
                  Text(themeService.isDarkMode ? "Light Mode" : "Dark Mode"),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(LucideIcons.logOut, size: 18, color: Colors.redAccent),
                  const SizedBox(width: 12),
                  Text("Logout", style: TextStyle(color: Colors.redAccent)),
                ],
              ),
            ),
          ],
          child: CircleAvatar(
            radius: 24,
            backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
            child: const Icon(LucideIcons.user, color: AppTheme.primaryBlue),
          ).animate().fadeIn(delay: 400.ms).scale(),
        );
  }

  Widget _buildImpactStats(BuildContext context, String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('reports')
          .where('reporterId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        int reportCount = snapshot.data?.docs.length ?? 0;
        int fixedCount = snapshot.data?.docs.where((d) => (d.data() as Map)['status'] == 'Resolved').length ?? 0;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                "Reports Filed",
                "$reportCount Issues",
                LucideIcons.messageSquare,
                AppTheme.primaryBlue,
                '/track',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                "Waste Fixed",
                "$fixedCount Resolved",
                LucideIcons.leaf,
                AppTheme.accentGreen,
                '/impact',
              ),
            ),
          ],
        ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1);
      }
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon, Color color, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.glassDecoration(context: context, opacity: 0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 16),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.white60)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, String route) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pushNamed(context, route),
          child: const Row(
            children: [
              Text("View History", style: TextStyle(color: AppTheme.primaryBlue)),
              SizedBox(width: 4),
              Icon(LucideIcons.arrowRight, size: 16, color: AppTheme.primaryBlue),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionGrid(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildActionTile(context, "Report Issue", "Snap & Geotag", LucideIcons.camera, AppTheme.primaryBlue, '/report'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionTile(context, "Track Files", "Live Status", LucideIcons.clipboardList, AppTheme.accentYellow, '/track'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionTile(context, "Activities", "Join NGOs", LucideIcons.users, AppTheme.accentGreen, '/activities'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionTile(context, "Education", "Learn Hub", LucideIcons.bookOpen, Colors.purpleAccent, '/education'),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildActionTile(BuildContext context, String title, String subtitle, IconData icon, Color color, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: AppTheme.glassDecoration(context: context, opacity: 0.05).copyWith(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivityStream(String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('reports')
          .where('reporterId', isEqualTo: uid)
          .limit(3)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Text("No recent activity found.", style: TextStyle(color: Colors.white24, fontSize: 12)),
          ));
        }

        final reports = snapshot.data!.docs;
        return Column(
          children: reports.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return _buildReportItem(context, data);
          }).toList(),
        );
      },
    );
  }

  Widget _buildReportItem(BuildContext context, Map<String, dynamic> report) {
    final status = report['status'] ?? 'Pending';
    Color color = status == 'Resolved' ? AppTheme.accentGreen : (status == 'In Progress' ? AppTheme.primaryBlue : Colors.amber);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.05),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(LucideIcons.mapPin, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report['category'] ?? 'Issue', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(report['description'] ?? 'Submitted report', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 11)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(status, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
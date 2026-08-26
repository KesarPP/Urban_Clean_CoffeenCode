import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../theme/app_theme.dart';
import '../constants/whatsapp_constants.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  String _selectedCategory = 'All';
  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Fallback data for Safe Mode
  final List<Map<String, dynamic>> _mockActivities = [
    {
      "id": "1",
      "title": "Marina Beach Cleanup",
      "organizer": "Green Earth NGO",
      "date": "Oct 25, 2023",
      "time": "06:00 AM",
      "location": "Marina Beach, Chennai",
      "category": "Beach Cleanup",
      "participants": 45,
      "color": "accentGreen",
      "icon": "palmtree",
    },
    {
      "id": "2",
      "title": "Urban Tree Plantation",
      "organizer": "TreePulse",
      "date": "Oct 28, 2023",
      "time": "08:00 AM",
      "location": "Anna Nagar Park",
      "category": "Plantation",
      "participants": 28,
      "color": "accentGreen",
      "icon": "leaf",
    },
    {
      "id": "3",
      "title": "Plastic-Free Workshop",
      "organizer": "EcoTeach",
      "date": "Nov 02, 2023",
      "time": "10:30 AM",
      "location": "Adyar Library",
      "category": "Workshop",
      "participants": 82,
      "color": "primaryBlue",
      "icon": "box",
    },
  ];

  IconData _mapIcon(String iconName) {
    switch (iconName) {
      case 'palmtree': return LucideIcons.palmtree;
      case 'leaf': return LucideIcons.leaf;
      case 'box': return LucideIcons.box;
      case 'mapPin': return LucideIcons.mapPin;
      case 'users': return LucideIcons.users;
      case 'calendar': return LucideIcons.calendar;
      case 'clock': return LucideIcons.clock;
      default: return LucideIcons.activity;
    }
  }

  Color _mapColor(String colorName) {
    switch (colorName) {
      case 'accentGreen': return AppTheme.accentGreen;
      case 'primaryBlue': return AppTheme.primaryBlue;
      case 'primary': return AppTheme.primaryBlue;
      default: return AppTheme.primaryBlue;
    }
  }

  /// Checks the activity's `registeredUsers` array for the current user's UID.
  bool _isUserRegistered(Map<String, dynamic> activity) {
    final List registeredUsers = activity['registeredUsers'] ?? [];
    return registeredUsers.contains(_currentUserId);
  }

  /// Writes the user's UID into the activity doc using arrayUnion (idempotent).
  Future<void> _registerForActivity(String activityId, String title) async {
    if (_currentUserId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please log in to register for activities"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('activities')
          .doc(activityId)
          .update({
        'registeredUsers': FieldValue.arrayUnion([_currentUserId]),
        'participants': FieldValue.increment(1),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Registered for $title!"),
            backgroundColor: AppTheme.primaryBlue,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Registration failed: $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.firebaseAvailable) {
      return _buildMainLayout(_mockActivities.where((a) {
        if (_selectedCategory == 'All') return true;
        return a['category'] == _selectedCategory;
      }).toList());
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('activities').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text("Error loading activities"));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? [];
        List<Map<String, dynamic>> activities = docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return data;
        }).toList();

        // Apply filtering
        final filteredActivities = activities.where((a) {
          if (_selectedCategory == 'All') return true;
          return a['category'] == _selectedCategory;
        }).toList();

        return _buildMainLayout(filteredActivities);
      },
    );
  }

  Widget _buildMainLayout(List<Map<String, dynamic>> activities) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Community Activities",
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(
            child: activities.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.calendarX, size: 64, color: Colors.white10),
                        const SizedBox(height: 16),
                        const Text("No activities found in this category", style: TextStyle(color: Colors.white24)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: activities.length,
                    itemBuilder: (context, index) {
                      return _buildActivityCard(activities[index]).animate().fadeIn(delay: (index * 100).ms).slideY(begin: 0.1);
                    },
                  ),
          ),
        ],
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
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Could not launch WhatsApp: $e');
    }
  }

  Widget _buildCategoryFilter() {
    final categories = ['All', 'Beach Cleanup', 'Plantation', 'Workshop'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (val) => setState(() => _selectedCategory = cat),
              backgroundColor: Colors.transparent,
              selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
              checkmarkColor: AppTheme.primaryBlue,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.primaryBlue : Colors.white60,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: isSelected ? AppTheme.primaryBlue : Colors.white10),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActivityCard(Map<String, dynamic> activity) {
    final bool isRegistered = _isUserRegistered(activity);
    final Color cardColor = _mapColor(activity['color'] ?? 'primary');
    final IconData cardIcon = _mapIcon(activity['icon'] ?? 'activity');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.05).copyWith(
        border: Border.all(color: cardColor.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(cardIcon, color: cardColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity['title'] ?? 'Untitled Activity',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "by ${activity['organizer'] ?? 'Unknown NGO'}",
                        style: TextStyle(color: cardColor.withOpacity(0.8), fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildInfoTag(LucideIcons.calendar, activity['date'] ?? 'TBD'),
                _buildInfoTag(LucideIcons.clock, activity['time'] ?? 'TBD'),
                _buildInfoTag(LucideIcons.mapPin, activity['location'] ?? 'Chennai'),
                _buildInfoTag(LucideIcons.users, "${activity['participants'] ?? 0} joined"),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {},
                    child: const Text("View Details", style: TextStyle(color: Colors.white60)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    // Disable the button entirely if user is already registered
                    onPressed: isRegistered
                        ? null
                        : () => _registerForActivity(activity['id'], activity['title'] ?? ''),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isRegistered
                          ? AppTheme.accentGreen.withOpacity(0.15)
                          : cardColor,
                      foregroundColor: isRegistered
                          ? AppTheme.accentGreen
                          : Colors.white,
                      disabledBackgroundColor: AppTheme.accentGreen.withOpacity(0.15),
                      disabledForegroundColor: AppTheme.accentGreen,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: isRegistered
                            ? BorderSide(color: AppTheme.accentGreen.withOpacity(0.3))
                            : BorderSide.none,
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isRegistered) ...[
                          const Icon(LucideIcons.checkCircle2, size: 16),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          isRegistered ? "Joined ✓" : "Register Now",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTag(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white38),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12)),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../config/app_config.dart';
import '../constants/whatsapp_constants.dart';

class TrackComplaintScreen extends StatefulWidget {
  const TrackComplaintScreen({super.key});

  @override
  State<TrackComplaintScreen> createState() => _TrackComplaintScreenState();
}

class _TrackComplaintScreenState extends State<TrackComplaintScreen> {
  final TextEditingController _idController = TextEditingController();
  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Track & History", style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "My Reports",
                    style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "View the live status of all your submitted issues.",
                    style: TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                  const SizedBox(height: 32),
                  _buildSearchBar(),
                  const SizedBox(height: 40),
                  const Text(
                    "RECENT SUBMISSIONS",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue, letterSpacing: 1.2),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          _buildReportsList(),
          const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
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

  Widget _buildSearchBar() {
    return Container(
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.05).copyWith(
        borderRadius: BorderRadius.circular(24),
      ),
      child: TextField(
        controller: _idController,
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          hintText: "Search by Tracking ID...",
          hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
          prefixIcon: const Icon(LucideIcons.search, size: 18, color: AppTheme.primaryBlue),
          suffixIcon: IconButton(
            icon: const Icon(LucideIcons.arrowRight, color: AppTheme.primaryBlue),
            onPressed: () => _handleSearch(_idController.text),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        ),
      ),
    );
  }

  Widget _buildReportsList() {
    if (!AppConfig.firebaseAvailable) {
      return const SliverFillRemaining(
        child: Center(child: Text("Firebase not available")),
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('reports')
          .where('reporterId', isEqualTo: _currentUserId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SliverFillRemaining(
            child: Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.redAccent))),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
            child: Center(child: Padding(
              padding: EdgeInsets.all(40.0),
              child: CircularProgressIndicator(color: AppTheme.primaryBlue),
            )),
          );
        }

        final docs = snapshot.data?.docs ?? [];
        // Sort client-side to avoid needing a composite Firestore index
        docs.sort((a, b) {
          final aTime = (a.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
          final bTime = (b.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
          if (aTime == null && bTime == null) return 0;
          if (aTime == null) return 1;
          if (bTime == null) return -1;
          return bTime.compareTo(aTime); // descending
        });

        if (docs.isEmpty) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.clipboardList, size: 48, color: Colors.white10),
                  const SizedBox(height: 16),
                  const Text("No reports found", style: TextStyle(color: Colors.white38)),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/report'),
                    child: const Text("File your first report"),
                  ),
                ],
              ),
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final report = docs[index].data() as Map<String, dynamic>;
              final reportId = docs[index].id;
              return _buildReportCard(report, reportId).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.05);
            },
            childCount: docs.length,
          ),
        );
      },
    );
  }

  Widget _buildReportCard(Map<String, dynamic> report, String id) {
    final status = report['status'] ?? 'Pending';
    final timestamp = report['timestamp'] as Timestamp?;
    final dateStr = timestamp != null ? DateFormat('MMM dd, yyyy').format(timestamp.toDate()) : 'Recent';
    
    Color statusColor;
    switch (status.toLowerCase()) {
      case 'resolved':
      case 'fixed':
        statusColor = AppTheme.accentGreen;
        break;
      case 'in progress':
        statusColor = AppTheme.primaryBlue;
        break;
      case 'rejected':
        statusColor = Colors.redAccent;
        break;
      default:
        statusColor = Colors.amber;
    }

    return GestureDetector(
      onTap: () => _showDetailSheet(report, id),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.glassDecoration(context: context, opacity: 0.05).copyWith(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: statusColor.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: report['imageUrl'] != null
                  ? Image.network(report['imageUrl'], fit: BoxFit.cover, 
                      errorBuilder: (_, __, ___) => Icon(LucideIcons.image, color: statusColor.withOpacity(0.5)))
                  : Icon(LucideIcons.mapPin, color: statusColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          id.substring(0, 8).toUpperCase(), 
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white24, letterSpacing: 1),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(dateStr, style: const TextStyle(fontSize: 10, color: Colors.white38)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(report['description'] ?? 'No description',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(status, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailSheet(Map<String, dynamic> report, String id) {
     showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ReportDetailSheet(report: report, id: id),
    );
  }

  void _handleSearch(String id) {
    if (id.isEmpty) return;
    // Logic to search for a specific report ID even if not owned by the user
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Searching for tracking ID: $id...')),
    );
  }
}

class _ReportDetailSheet extends StatelessWidget {
  final Map<String, dynamic> report;
  final String id;

  const _ReportDetailSheet({required this.report, required this.id});

  @override
  Widget build(BuildContext context) {
    final status = report['status'] ?? 'Pending';
    final timestamp = report['timestamp'] as Timestamp?;
    final dateStr = timestamp != null ? DateFormat('MMM dd, hh:mm a').format(timestamp.toDate()) : 'N/A';
    
    Color statusColor;
    switch (status.toLowerCase()) {
      case 'resolved': statusColor = AppTheme.accentGreen; break;
      case 'in progress': statusColor = AppTheme.primaryBlue; break;
      default: statusColor = Colors.amber;
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Report ID", style: TextStyle(color: Colors.white38, fontSize: 12)),
                      Text(id.toUpperCase(), 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 32),
            if (report['imageUrl'] != null)
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  image: DecorationImage(image: NetworkImage(report['imageUrl']), fit: BoxFit.cover),
                ),
              ),
            const SizedBox(height: 32),
            const Text("Description", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),
            Text(report['description'] ?? 'No description provided.',
                style: const TextStyle(color: Colors.white60, height: 1.6)),
            const SizedBox(height: 32),
            _buildInfoRow(LucideIcons.calendar, "Submitted On", dateStr),
            const SizedBox(height: 16),
            _buildInfoRow(LucideIcons.tag, "Category", report['category'] ?? 'General'),
            const SizedBox(height: 48),
            _buildTimeline(status),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.primaryBlue),
        const SizedBox(width: 12),
        Text("$label: ", style: TextStyle(color: Colors.white38, fontSize: 14)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    );
  }

  Widget _buildTimeline(String currentStatus) {
    final steps = ['Reported', 'Verified', 'In Progress', 'Resolved'];
    int currentIdx = steps.indexWhere((s) => s.toLowerCase() == currentStatus.toLowerCase());
    if (currentIdx == -1) currentIdx = 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Trace Progress", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 24),
        ...steps.asMap().entries.map((entry) {
          int idx = entry.key;
          bool isDone = idx <= currentIdx;
          bool isLast = idx == steps.length - 1;

          return Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 24, height: 24,
                    decoration: BoxDecoration(
                      color: isDone ? AppTheme.accentGreen : Colors.white10,
                      shape: BoxShape.circle,
                    ),
                    child: isDone ? const Icon(LucideIcons.check, size: 14, color: Colors.white) : null,
                  ),
                  if (!isLast) Container(width: 2, height: 30, color: isDone ? AppTheme.accentGreen : Colors.white10),
                ],
              ),
              const SizedBox(width: 16),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(entry.value, style: TextStyle(color: isDone ? Colors.white : Colors.white24, fontWeight: isDone ? FontWeight.bold : FontWeight.normal)),
              ),
            ],
          );
        }).toList(),
      ],
    );
  }
}
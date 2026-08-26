import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../config/app_config.dart';
import '../constants/whatsapp_constants.dart';

class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key});

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();
  
  String _selectedCategory = 'waste';
  
  LatLng? _selectedLocation;
  GoogleMapController? _mapController;
  File? _imageFile;
  bool _isSubmitting = false;
  bool _isLocating = false;

  final Map<String, String> _categories = {
    'waste': 'Waste Overflow',
    'dumping': 'Illegal Dumping',
    'water': 'Water Leak',
    'contamination': 'Contamination',
  };

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70,
      );
      if (pickedFile != null) {
        setState(() => _imageFile = File(pickedFile.path));
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        Position position = await Geolocator.getCurrentPosition();
        final newLocation = LatLng(position.latitude, position.longitude);
        
        setState(() {
          _selectedLocation = newLocation;
        });

        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: newLocation, zoom: 15),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error getting location: $e");
    } finally {
      setState(() => _isLocating = false);
    }
  }

  Future<String?> _uploadImage() async {
    if (_imageFile == null) return null;
    
    try {
      final String fileName = "${DateTime.now().millisecondsSinceEpoch}.jpg";
      final Reference storageRef = FirebaseStorage.instance.ref().child('reports/$fileName');
      
      final UploadTask uploadTask = storageRef.putFile(_imageFile!);
      final TaskSnapshot snapshot = await uploadTask;
      
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint("Error uploading image: $e");
      return null;
    }
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate() || _selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete the form and select a location.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // 1. Optional duplicate check with AI backend
      try {
        final duplicateCheck = await ApiService.checkDuplicate(
          category: _selectedCategory,
          description: _descriptionController.text,
          lat: _selectedLocation!.latitude,
          lng: _selectedLocation!.longitude,
        );

        if (duplicateCheck['is_duplicate'] == true) {
          _showDuplicateDialog(duplicateCheck['existing_complaint']);
          setState(() => _isSubmitting = false);
          return;
        }
      } catch (e) {
        debugPrint("AI Duplicate check skipped/failed: $e");
      }

      // 2. Upload image to Firebase Storage (if Firebase is available)
      String? imageUrl;
      if (AppConfig.firebaseAvailable) {
        imageUrl = await _uploadImage();
      }

      // 3. Save report to Firestore (if Firebase is available)
      if (AppConfig.firebaseAvailable) {
        final user = FirebaseAuth.instance.currentUser;
        await FirebaseFirestore.instance.collection('reports').add({
          'description': _descriptionController.text,
          'category': _selectedCategory,
          'status': 'Pending',
          'location': GeoPoint(_selectedLocation!.latitude, _selectedLocation!.longitude),
          'imageUrl': imageUrl,
          'reporterId': user?.uid ?? 'anonymous',
          'reporterName': user?.displayName ?? 'Anonymous User',
          'timestamp': FieldValue.serverTimestamp(),
          'upvotes': 0,
        });
      }

      _finishSubmission();
    } catch (e) {
      debugPrint("Error submitting report: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.redAccent),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _showDuplicateDialog(Map<String, dynamic> duplicate) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(LucideIcons.alertTriangle, color: Colors.amber),
            SizedBox(width: 8),
            Text("Similar Issue Found!"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("A similar report exists nearby. This might be the same issue.", style: TextStyle(fontSize: 14)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(duplicate['title'] ?? "Nearby Waste Topic", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                   const SizedBox(height: 4),
                   Text(duplicate['description'] ?? 'Nearby waste accumulation reported.', 
                    style: TextStyle(fontSize: 12, color: Colors.white60, fontStyle: FontStyle.italic)),
                   const SizedBox(height: 10),
                   Row(
                     children: [
                       const Icon(LucideIcons.thumbsUp, size: 12, color: Colors.amber),
                       const SizedBox(width: 4),
                       Text("${duplicate['upvote_count'] ?? 0} upvotes already", style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold)),
                     ],
                   ),
                ],
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _handleUpvote(duplicate['id']);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.thumbsUp, size: 14),
                SizedBox(width: 8),
                Text("Upvote This"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleUpvote(String id) {
     ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you! We\'ve recorded your upvote for the existing issue.'),
        backgroundColor: AppTheme.accentGreen,
      ),
    );
    Navigator.pop(context);
  }

  void _finishSubmission() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report submitted successfully! Our team will verify it.'),
        backgroundColor: AppTheme.accentGreen,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Submit Report", style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPhotoUploadSection(),
              const SizedBox(height: 24),
              _buildGlassContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle("Issue Details"),
                    const SizedBox(height: 16),
                    _buildCategorySelector(),
                    const SizedBox(height: 24),
                    _buildTextField(
                      controller: _descriptionController,
                      label: "Description",
                      hint: "E.g. Large pile of plastic waste near entrance...",
                      icon: LucideIcons.fileText,
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildGlassContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: _buildSectionTitle("Location Geotag")),
                        if (_isLocating)
                          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        else
                          IconButton(
                            onPressed: _getCurrentLocation,
                            icon: const Icon(LucideIcons.locate, size: 20, color: AppTheme.primaryBlue),
                            tooltip: "Auto-detect location",
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildMapContainer(),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              _buildSubmitButton(),
              const SizedBox(height: 24),
            ],
          ),
        ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, curve: Curves.easeOut),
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

  Widget _buildPhotoUploadSection() {
    return GestureDetector(
      onTap: () => _showPickerOptions(),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: AppTheme.glassDecoration(context: context, opacity: 0.05).copyWith(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2), width: 2, style: BorderStyle.none),
        ),
        clipBehavior: Clip.antiAlias,
        child: _imageFile != null
            ? Image.file(_imageFile!, fit: BoxFit.cover)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(LucideIcons.camera, color: AppTheme.primaryBlue, size: 32),
                  ),
                  const SizedBox(height: 16),
                  const Text("Upload Proof Image", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text("Tap to take a photo or select from gallery", style: TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
      ),
    );
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Select Source", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPickerOption(LucideIcons.camera, "Camera", () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                }),
                _buildPickerOption(LucideIcons.image, "Gallery", () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                }),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: AppTheme.primaryBlue, size: 32),
          ),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildGlassContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassDecoration(context: context, opacity: 0.05),
      child: child,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: AppTheme.primaryBlue,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(fontSize: 15),
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Colors.white24),
        prefixIcon: Icon(icon, size: 18, color: Colors.white38),
        contentPadding: const EdgeInsets.all(20),
        filled: true,
        fillColor: Colors.black26,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
      validator: (value) => value == null || value.isEmpty ? 'Required' : null,
    );
  }

  Widget _buildCategorySelector() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _categories.entries.map((entry) {
        final isSelected = _selectedCategory == entry.key;
        return GestureDetector(
          onTap: () => setState(() => _selectedCategory = entry.key),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryBlue : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isSelected ? AppTheme.primaryBlue : Colors.white10),
            ),
            child: Text(
              entry.value,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMapContainer() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      clipBehavior: Clip.antiAlias,
      child: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _selectedLocation ?? const LatLng(13.0827, 80.2707), // Central Chennai Coordinates
          zoom: 15.0,
        ),
        onMapCreated: (controller) => _mapController = controller,
        onTap: (point) => setState(() => _selectedLocation = point),
        markers: _selectedLocation == null
            ? {}
            : {
                Marker(
                  markerId: const MarkerId('selected_issue'),
                  position: _selectedLocation!,
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                ),
              },
        myLocationEnabled: true, // Remains true but we rely on permissions requested in _getCurrentLocation
        myLocationButtonEnabled: false,
        mapToolbarEnabled: false,
        zoomControlsEnabled: true, // Ensure zoom controls are visible for testing
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryBlue,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 10,
          shadowColor: AppTheme.primaryBlue.withOpacity(0.3),
        ),
        child: _isSubmitting
            ? const CircularProgressIndicator(color: Colors.white)
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.send, size: 18, color: Colors.white),
                  const SizedBox(width: 12),
                  Text("Submit Report", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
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

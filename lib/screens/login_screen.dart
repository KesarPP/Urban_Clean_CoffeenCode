import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/app_config.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (!AppConfig.firebaseAvailable) {
        // Mock Authentication Fallback
        await Future.delayed(1500.ms); // Simulate network delay
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/');
        }
        return;
      }

      if (_tabController.index == 0) {
        // Sign In
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        // Sign Up
        UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        
        // Update Profile
        await userCredential.user?.updateDisplayName(_nameController.text.trim());
        
        // Save to Firestore
        await FirebaseFirestore.instance.collection('users').doc(userCredential.user?.uid).set({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'role': 'citizen',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = e.message;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().contains("No Firebase App [default] has been created")
            ? "Firebase not initialized. Check google-services.json."
            : "An unexpected error occurred: $e";
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Animated Orbs
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
            ).animate(onPlay: (controller) => controller.repeat())
             .move(begin: const Offset(0, 0), end: const Offset(50, 50), duration: 5.seconds, curve: Curves.easeInOut)
             .then()
             .move(begin: const Offset(50, 50), end: const Offset(0, 0), duration: 5.seconds, curve: Curves.easeInOut),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: AppTheme.accentGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ).animate(onPlay: (controller) => controller.repeat())
             .move(begin: const Offset(0, 0), end: const Offset(-40, -40), duration: 7.seconds, curve: Curves.easeInOut)
             .then()
             .move(begin: const Offset(-40, -40), end: const Offset(0, 0), duration: 7.seconds, curve: Curves.easeInOut),
          ),

          // Main Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Brand Logo/Title
                    Column(
                      children: [
                        const Icon(LucideIcons.leaf, size: 64, color: AppTheme.accentGreen)
                            .animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                        const SizedBox(height: 16),
                        const Text(
                          "UrbanClean",
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1,
                          ),
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
                        const Text(
                          "Stay connected to your smart city",
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 16,
                          ),
                        ).animate().fadeIn(delay: 400.ms),
                        if (!AppConfig.firebaseAvailable)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.amber.withOpacity(0.2)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(LucideIcons.alertCircle, color: Colors.amber, size: 14),
                                  SizedBox(width: 6),
                                  Text(
                                    "Safe Mode (Firebase Offline)",
                                    style: TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ).animate().fadeIn(delay: 500.ms),
                      ],
                    ),
                    const SizedBox(height: 48),

                    // Auth Card (Glassmorphism)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(32),
                          decoration: AppTheme.glassDecoration(context: context, opacity: 0.1),
                          child: Column(
                            children: [
                              // Tabs
                              Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.black26,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: TabBar(
                                  controller: _tabController,
                                  indicator: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: AppTheme.primaryBlue,
                                  ),
                                  labelColor: Colors.white,
                                  unselectedLabelColor: Colors.white60,
                                  labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                                  tabs: const [
                                    Tab(text: "Sign In"),
                                    Tab(text: "Sign Up"),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 32),

                              // Form
                              Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    // Animated Switcher for Sign Up specific fields
                                    AnimatedBuilder(
                                      animation: _tabController,
                                      builder: (context, child) {
                                        return AnimatedCrossFade(
                                          firstChild: Column(
                                            children: [
                                              _buildTextField(
                                                controller: _nameController,
                                                hint: "Full Name",
                                                icon: LucideIcons.user,
                                              ),
                                              const SizedBox(height: 16),
                                            ],
                                          ),
                                          secondChild: const SizedBox.shrink(),
                                          crossFadeState: _tabController.index == 1 
                                              ? CrossFadeState.showFirst 
                                              : CrossFadeState.showSecond,
                                          duration: 300.ms,
                                        );
                                      },
                                    ),

                                    _buildTextField(
                                      controller: _emailController,
                                      hint: "Email Address",
                                      icon: LucideIcons.mail,
                                      keyboardType: TextInputType.emailAddress,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildTextField(
                                      controller: _passwordController,
                                      hint: "Password",
                                      icon: LucideIcons.lock,
                                      isPassword: true,
                                    ),
                                    
                                    if (_errorMessage != null) ...[
                                      const SizedBox(height: 16),
                                      Text(
                                        _errorMessage!,
                                        style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],

                                    const SizedBox(height: 32),

                                    // Action Button
                                    SizedBox(
                                      width: double.infinity,
                                      height: 56,
                                      child: ElevatedButton(
                                        onPressed: _isLoading ? null : _handleAuth,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.primaryBlue,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          elevation: 8,
                                          shadowColor: AppTheme.primaryBlue.withOpacity(0.5),
                                        ),
                                        child: _isLoading
                                            ? const SizedBox(
                                                height: 24,
                                                width: 24,
                                                child: CircularProgressIndicator(
                                                  color: Colors.white,
                                                  strokeWidth: 2,
                                                ),
                                              )
                                            : Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  AnimatedBuilder(
                                                    animation: _tabController,
                                                    builder: (context, child) {
                                                      return Text(
                                                        _tabController.index == 0 ? "Sign In" : "Create Account",
                                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                                      );
                                                    },
                                                  ),
                                                  const SizedBox(width: 8),
                                                  const Icon(LucideIcons.arrowRight, size: 18),
                                                ],
                                              ),
                                      ),
                                    ).animate().shimmer(delay: 2.seconds, duration: 1500.ms),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: Colors.white60),
        filled: true,
        fillColor: Colors.black26,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppTheme.primaryBlue),
        ),
      ),
    );
  }
}

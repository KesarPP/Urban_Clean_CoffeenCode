import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FirebaseHelper {
  static Future<void> seedActivities() async {
    final CollectionReference activities = FirebaseFirestore.instance.collection('activities');

    final List<Map<String, dynamic>> defaultActivities = [
      {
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
      {
        "title": "Besant Nagar Cleaning",
        "organizer": "Citizen Watch",
        "date": "Nov 15, 2023",
        "time": "06:30 AM",
        "location": "Besant Nagar",
        "category": "Beach Cleanup",
        "participants": 120,
        "color": "accentGreen",
        "icon": "mapPin",
      },
    ];

    for (var activity in defaultActivities) {
      // Check if already exists to avoid duplicates (optional check)
      final existing = await activities.where('title', isEqualTo: activity['title']).get();
      if (existing.docs.isEmpty) {
        await activities.add(activity);
      }
    }
    
    debugPrint("Activities seeded successfully!");
  }
}

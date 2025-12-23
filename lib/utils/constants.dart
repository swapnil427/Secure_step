import 'package:flutter/material.dart';

// App-wide constants for colors, text styles, and values
class AppConstants {
  // Colors
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFF1976D2);
  static const Color accentColor = Color(0xFFFF5722);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color dangerColor = Color(0xFFF44336);
  
  // User Roles
  static const String roleAgent = 'agent';
  static const String roleResident = 'resident';
  static const String roleGuard = 'guard';
  static const String roleAdmin = 'admin';
  
  // Mock credentials for demo
  // Format: email -> password
  static const Map<String, String> mockCredentials = {
    'agent@demo.com': 'agent123',
    'resident@demo.com': 'resident123',
    'guard@demo.com': 'guard123',
    'admin@demo.com': 'admin123',
  };
  
  // Text Styles
  static const TextStyle headingStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.black87,
  );
  
  static const TextStyle subheadingStyle = TextStyle(
    fontSize: 16,
    color: Colors.black54,
  );
  
  // Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
}
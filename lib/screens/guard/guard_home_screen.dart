
import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../utils/constants.dart';
import 'guard_resident_verification_screen.dart';
import 'guard_sos_dashboard.dart';

// Guard home screen - Security guard dashboard
class GuardHomeScreen extends StatelessWidget {
  final UserModel user;
  
  const GuardHomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guard Dashboard'),
        actions: [
          // Logout button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Go back to role selection (logout)
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome card
            _buildWelcomeCard(user),
            const SizedBox(height: 24),
            
            // Quick actions heading
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Action cards grid
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildActionCard(
                    context,
                    icon: Icons.home_work,
                    title: 'Society Room',
                    subtitle: 'Monitor entries',
                    color: Colors.blue,
                  ),
                  _buildActionCard(
                    context,
                    icon: Icons.person_search,
                    title: 'Verify Agent',
                    subtitle: 'Check visitor',
                    color: Colors.green,
                  ),
                  _buildActionCard(
                    context,
                    icon: Icons.face_unlock_outlined,
                    title: 'Verify Resident',
                    subtitle: 'Face scan',
                    color: Colors.purple,
                  ),
                  _buildActionCard(
                    context,
                    icon: Icons.warning,
                    title: 'SOS Alerts',
                    subtitle: 'View alerts',
                    color: Colors.red,
                  ),
                  _buildActionCard(
                    context,
                    icon: Icons.history,
                    title: 'Entry Logs',
                    subtitle: 'View history',
                    color: Colors.orange,
                  ),
                  _buildActionCard(
                    context,
                    icon: Icons.analytics,
                    title: 'Reports',
                    subtitle: 'View stats',
                    color: Colors.teal,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Welcome card widget
  Widget _buildWelcomeCard(UserModel user) {
    return Card(
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // User avatar
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.orange,
              child: Text(
                user.name[0],
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            
            // User info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ${user.name}!',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Action card widget
  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          if (title == 'Verify Resident') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const GuardResidentVerificationScreen(),
              ),
            );
          } else if (title == 'SOS Alerts') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const GuardSOSDashboard(),
              ),
            );
          } else {
            _showComingSoon(context, title);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon container
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 40),
              ),
              const SizedBox(height: 12),
              
              // Title
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              
              // Subtitle
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Show coming soon dialog
  void _showComingSoon(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Coming Soon'),
        content: Text('$feature will be available in next phases'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../utils/constants.dart';

// Screen to select user role
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Your Role'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Header text
              const Text(
                'Who are you?',
                style: AppConstants.headingStyle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                'Select your role to continue',
                style: AppConstants.subheadingStyle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              
              // Role cards
              _buildRoleCard(
                context,
                icon: Icons.delivery_dining,
                title: 'Agent',
                subtitle: 'Delivery & Service Agent',
                role: AppConstants.roleAgent,
                color: Colors.blue,
              ),
              const SizedBox(height: 16),
              
              _buildRoleCard(
                context,
                icon: Icons.home,
                title: 'Resident',
                subtitle: 'Flat Owner / Tenant',
                role: AppConstants.roleResident,
                color: Colors.green,
              ),
              const SizedBox(height: 16),
              
              _buildRoleCard(
                context,
                icon: Icons.shield,
                title: 'Security Guard',
                subtitle: 'Society Security',
                role: AppConstants.roleGuard,
                color: Colors.orange,
              ),
              const SizedBox(height: 16),
              
              _buildRoleCard(
                context,
                icon: Icons.admin_panel_settings,
                title: 'Admin',
                subtitle: 'System Administrator',
                role: AppConstants.roleAdmin,
                color: Colors.red,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Reusable role card widget
  Widget _buildRoleCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String role,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to login screen with selected role
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LoginScreen(selectedRole: role),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              
              // Title and subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Arrow icon
              Icon(Icons.arrow_forward_ios, color: color, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
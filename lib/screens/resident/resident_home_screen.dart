import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../utils/constants.dart';
import 'resident_scan_qr_screen.dart';
import 'resident_face_registration_screen.dart';
import 'resident_scan_agent_face_screen.dart';
import 'resident_sos_screen.dart';

class ResidentHomeScreen extends StatelessWidget {
  final UserModel user;
  
  const ResidentHomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resident Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeCard(user),
            const SizedBox(height: 24),
            const Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildActionCard(context, Icons.face_unlock_outlined, 'Scan Agent Face', 'Verify visitor', Colors.blue),
                  _buildActionCard(context, Icons.qr_code_scanner, 'Scan QR Code', 'QR verify', Colors.green),
                  _buildActionCard(context, Icons.face, 'My Face ID', 'Register face', Colors.orange),
                  _buildActionCard(context, Icons.sos, 'SOS Alert', 'Emergency', Colors.red),
                  _buildActionCard(context, Icons.history, 'Visit History', 'View logs', Colors.purple),
                  _buildActionCard(context, Icons.person, 'My Profile', 'View details', Colors.teal),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(UserModel user) {
    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.green,
              child: Text(user.name[0], style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome, ${user.name}!', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(user.email, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title, String subtitle, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          if (title == 'Scan Agent Face') {
            // Navigate to agent face scanner
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ResidentScanAgentFaceScreen()),
            );
          } else if (title == 'Scan QR Code') {
            // Navigate to QR scanner
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ResidentScanQRScreen()),
            );
          } else if (title == 'My Face ID') {
            // Navigate to face registration
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ResidentFaceRegistrationScreen(residentEmail: user.email),
              ),
            );
          } else if (title == 'SOS Alert') {
            // Navigate to SOS screen
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ResidentSOSScreen(user: user)),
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
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color, size: 40),
              ),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Coming Soon'),
        content: Text('$feature will be available in next phases'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import 'resident_face_verification_screen.dart';

class AgentVerificationResultScreen extends StatelessWidget {
  final Map<String, dynamic> agentData;

  const AgentVerificationResultScreen({
    super.key,
    required this.agentData,
  });

  @override
  Widget build(BuildContext context) {
    final String name = agentData['name'] ?? 'Unknown';
    final String id = agentData['id'] ?? 'N/A';
    final String company = agentData['company'] ?? 'N/A';
    final String purpose = agentData['purpose'] ?? 'N/A';
    final String phone = agentData['phone'] ?? 'N/A';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agent Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Success icon
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 60,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            const Text(
              'QR Code Scanned Successfully',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Agent Information',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            
            // Agent details card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildDetailRow(Icons.person, 'Name', name),
                    const Divider(height: 24),
                    _buildDetailRow(Icons.badge, 'ID', id),
                    const Divider(height: 24),
                    _buildDetailRow(Icons.business, 'Company', company),
                    const Divider(height: 24),
                    _buildDetailRow(Icons.work, 'Purpose', purpose),
                    const Divider(height: 24),
                    _buildDetailRow(Icons.phone, 'Phone', phone),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            // Action buttons
            ElevatedButton.icon(
              onPressed: () {
                final agentEmail = agentData['email'] ?? agentData['id'] ?? '';
                if (agentEmail.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cannot verify: Agent email not found'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ResidentFaceVerificationScreen(
                      agentEmail: agentEmail,
                      agentData: agentData,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.face),
              label: const Text('Verify Agent Face'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 12),
            
            ElevatedButton(
              onPressed: () {
                // TODO: Report suspicious activity
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Report functionality coming soon'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Report Suspicious Activity'),
            ),
            const SizedBox(height: 12),
            
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppConstants.primaryColor, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/agent_model.dart';
import '../../services/mock_data_service.dart';
import '../../utils/constants.dart';
import 'dart:convert';

// Agent QR Code screen - Shows agent's unique QR code
class AgentQRScreen extends StatefulWidget {
  final String agentEmail;
  
  const AgentQRScreen({super.key, required this.agentEmail});

  @override
  State<AgentQRScreen> createState() => _AgentQRScreenState();
}

class _AgentQRScreenState extends State<AgentQRScreen> {
  AgentModel? _agent;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAgentData();
  }

  void _loadAgentData() {
    // Simulate loading delay
    Future.delayed(const Duration(seconds: 1), () {
      final agent = MockDataService().getAgentByEmail(widget.agentEmail);
      setState(() {
        _agent = agent;
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My QR Code'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _agent == null
              ? _buildErrorView()
              : _buildQRView(),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text(
            'Agent data not found',
            style: TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildQRView() {
    // Create QR data with agent info
    final qrData = jsonEncode({
      'id': _agent!.id,
      'name': _agent!.name,
      'email': widget.agentEmail,
      'company': _agent!.company,
      'verified': _agent!.isVerified,
      'score': _agent!.safetyScore,
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.paddingLarge),
      child: Column(
        children: [
          // Verification status badge
          _buildStatusBadge(),
          const SizedBox(height: 24),
          
          // QR Code
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 250.0,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          
          // Agent info card
          _buildInfoCard(),
          const SizedBox(height: 16),
          
          // Instructions
          _buildInstructions(),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    final isVerified = _agent!.isVerified;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isVerified ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isVerified ? Colors.green : Colors.orange,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isVerified ? Icons.verified : Icons.pending,
            color: isVerified ? Colors.green : Colors.orange,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            isVerified ? 'Verified Agent' : 'Verification Pending',
            style: TextStyle(
              color: isVerified ? Colors.green : Colors.orange,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoRow(Icons.person, 'Name', _agent!.name),
            const Divider(),
            _buildInfoRow(Icons.business, 'Company', _agent!.company),
            const Divider(),
            _buildInfoRow(Icons.badge, 'Agent ID', _agent!.id),
            const Divider(),
            _buildInfoRow(
              Icons.star,
              'Safety Score',
              '${_agent!.safetyScore}/100',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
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
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions() {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Text(
                  'How to use',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInstructionItem('1. Show this QR code to the resident'),
            _buildInstructionItem('2. Resident will scan to verify your identity'),
            _buildInstructionItem('3. Wait for verification confirmation'),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.blue.shade900,
          fontSize: 14,
        ),
      ),
    );
  }
}
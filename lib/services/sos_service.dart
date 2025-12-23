import 'dart:convert';
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;
import '../models/sos_event_model.dart';
import '../models/user_model.dart';

class SOSService {
  static final SOSService _instance = SOSService._internal();
  factory SOSService() => _instance;
  SOSService._internal();

  final Uuid _uuid = const Uuid();
  final List<SOSEvent> _activeAlerts = [];
  final List<SOSEvent> _offlineQueue = [];
  
  // API endpoint for police portal (will be configured)
  static const String _apiBaseUrl = 'YOUR_API_URL'; // To be replaced
  
  // Stream controller for real-time alerts
  final StreamController<List<SOSEvent>> _alertStreamController = 
      StreamController<List<SOSEvent>>.broadcast();
  
  Stream<List<SOSEvent>> get alertStream => _alertStreamController.stream;
  
  /// Trigger SOS Alert
  Future<SOSEvent> triggerSOS({
    required UserModel user,
    String? flatNumber,
    String? agentId,
    String? agentName,
    String? agentCompany,
    String? description,
  }) async {
    try {
      // Get current location
      Position? position;
      String? address;
      
      try {
        position = await _getCurrentLocation();
        if (position != null) {
          address = await _getAddressFromCoordinates(
            position.latitude, 
            position.longitude
          );
        }
      } catch (e) {
        print('Error getting location: $e');
      }
      
      // Create SOS event
      final sosEvent = SOSEvent(
        id: _uuid.v4(),
        userId: user.email,
        userName: user.name,
        userRole: user.role,
        flatNumber: flatNumber,
        timestamp: DateTime.now(),
        latitude: position?.latitude.toString(),
        longitude: position?.longitude.toString(),
        locationAddress: address,
        status: 'active',
        agentId: agentId,
        agentName: agentName,
        agentCompany: agentCompany,
        description: description,
      );
      
      // Add to active alerts
      _activeAlerts.add(sosEvent);
      _alertStreamController.add(_activeAlerts);
      
      // Save locally
      await _saveEventLocally(sosEvent);
      
      // Try to send to server
      final sent = await _sendToServer(sosEvent);
      
      if (!sent) {
        // Add to offline queue
        _offlineQueue.add(sosEvent);
        await _saveOfflineQueue();
        
        // Trigger mesh network propagation
        _propagateViaMesh(sosEvent);
      }
      
      return sosEvent;
      
    } catch (e) {
      throw Exception('Failed to trigger SOS: $e');
    }
  }
  
  /// Get current GPS location
  Future<Position?> _getCurrentLocation() async {
    try {
      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        return null;
      }
      
      // Get current position
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 5),
      );
      
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }
  
  /// Convert coordinates to address
  Future<String?> _getAddressFromCoordinates(double lat, double lon) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
      
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        return '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.postalCode}';
      }
      
      return null;
    } catch (e) {
      print('Error getting address: $e');
      return null;
    }
  }
  
  /// Send alert to server/police portal
  Future<bool> _sendToServer(SOSEvent event) async {
    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/sos/alert'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(event.toJson()),
      ).timeout(Duration(seconds: 5));
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Mark as synced
        final index = _activeAlerts.indexWhere((e) => e.id == event.id);
        if (index != -1) {
          _activeAlerts[index] = event.copyWith(isSynced: true);
          _alertStreamController.add(_activeAlerts);
        }
        return true;
      }
      
      return false;
    } catch (e) {
      print('Error sending to server: $e');
      return false;
    }
  }
  
  /// Propagate alert via mesh network (Bluetooth/WiFi Direct)
  Future<void> _propagateViaMesh(SOSEvent event) async {
    // This is a placeholder for mesh network implementation
    // In production, you would use:
    // - nearby_connections package for Android
    // - MultipeerConnectivity for iOS
    // - Bluetooth Low Energy for cross-platform
    
    print('Propagating SOS via mesh network: ${event.id}');
    
    // Store for later propagation attempts
    await _saveForMeshPropagation(event);
  }
  
  /// Save event locally using SharedPreferences
  Future<void> _saveEventLocally(SOSEvent event) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final events = await _getLocalEvents();
      events.add(event);
      
      final jsonList = events.map((e) => json.encode(e.toJson())).toList();
      await prefs.setStringList('sos_events', jsonList);
    } catch (e) {
      print('Error saving event locally: $e');
    }
  }
  
  /// Get all locally stored events
  Future<List<SOSEvent>> _getLocalEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = prefs.getStringList('sos_events') ?? [];
      
      return jsonList
          .map((jsonStr) => SOSEvent.fromJson(json.decode(jsonStr)))
          .toList();
    } catch (e) {
      print('Error getting local events: $e');
      return [];
    }
  }
  
  /// Save offline queue
  Future<void> _saveOfflineQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _offlineQueue.map((e) => json.encode(e.toJson())).toList();
      await prefs.setStringList('sos_offline_queue', jsonList);
    } catch (e) {
      print('Error saving offline queue: $e');
    }
  }
  
  /// Load offline queue on startup
  Future<void> loadOfflineQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = prefs.getStringList('sos_offline_queue') ?? [];
      
      _offlineQueue.clear();
      _offlineQueue.addAll(
        jsonList.map((jsonStr) => SOSEvent.fromJson(json.decode(jsonStr)))
      );
      
      // Try to sync if we have internet
      if (_offlineQueue.isNotEmpty) {
        _syncOfflineQueue();
      }
    } catch (e) {
      print('Error loading offline queue: $e');
    }
  }
  
  /// Sync offline queue when connection available
  Future<void> _syncOfflineQueue() async {
    final toRemove = <SOSEvent>[];
    
    for (var event in _offlineQueue) {
      final sent = await _sendToServer(event);
      if (sent) {
        toRemove.add(event);
      }
    }
    
    _offlineQueue.removeWhere((e) => toRemove.contains(e));
    await _saveOfflineQueue();
  }
  
  /// Save event for mesh propagation
  Future<void> _saveForMeshPropagation(SOSEvent event) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = prefs.getStringList('mesh_queue') ?? [];
      existing.add(json.encode(event.toJson()));
      await prefs.setStringList('mesh_queue', existing);
    } catch (e) {
      print('Error saving for mesh: $e');
    }
  }
  
  /// Acknowledge SOS alert (Guard response)
  Future<void> acknowledgeAlert(String eventId, String guardId) async {
    final index = _activeAlerts.indexWhere((e) => e.id == eventId);
    
    if (index != -1) {
      _activeAlerts[index] = _activeAlerts[index].copyWith(
        status: 'acknowledged',
        guardId: guardId,
        acknowledgedAt: DateTime.now(),
      );
      
      _alertStreamController.add(_activeAlerts);
      await _saveEventLocally(_activeAlerts[index]);
      await _sendToServer(_activeAlerts[index]);
    }
  }
  
  /// Resolve SOS alert
  Future<void> resolveAlert(String eventId, String resolutionNotes) async {
    final index = _activeAlerts.indexWhere((e) => e.id == eventId);
    
    if (index != -1) {
      _activeAlerts[index] = _activeAlerts[index].copyWith(
        status: 'resolved',
        resolvedAt: DateTime.now(),
        resolutionNotes: resolutionNotes,
      );
      
      _alertStreamController.add(_activeAlerts);
      await _saveEventLocally(_activeAlerts[index]);
      await _sendToServer(_activeAlerts[index]);
    }
  }
  
  /// Mark as false alarm
  Future<void> markAsFalseAlarm(String eventId, String reason) async {
    final index = _activeAlerts.indexWhere((e) => e.id == eventId);
    
    if (index != -1) {
      _activeAlerts[index] = _activeAlerts[index].copyWith(
        status: 'false_alarm',
        resolvedAt: DateTime.now(),
        resolutionNotes: 'False Alarm: $reason',
      );
      
      _alertStreamController.add(_activeAlerts);
      await _saveEventLocally(_activeAlerts[index]);
      await _sendToServer(_activeAlerts[index]);
    }
  }
  
  /// Get all active alerts
  List<SOSEvent> getActiveAlerts() {
    return _activeAlerts.where((e) => e.status == 'active').toList();
  }
  
  /// Get all alerts (for history)
  Future<List<SOSEvent>> getAllAlerts() async {
    return await _getLocalEvents();
  }
  
  /// Get alerts for a specific status
  Future<List<SOSEvent>> getAlertsByStatus(String status) async {
    final all = await _getLocalEvents();
    return all.where((e) => e.status == status).toList();
  }
  
  /// Check location permissions
  Future<bool> checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    
    return permission != LocationPermission.denied && 
           permission != LocationPermission.deniedForever;
  }
  
  /// Dispose
  void dispose() {
    _alertStreamController.close();
  }
}

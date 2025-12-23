// User model to store user data
class UserModel {
  final String email;
  final String role; // agent, resident, guard, admin
  final String name;
  
  UserModel({
    required this.email,
    required this.role,
    required this.name,
  });
  
  // Convert user object to JSON (for storing in SharedPreferences later)
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'role': role,
      'name': name,
    };
  }
  
  // Convert user object to Map
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'name': name,
      'flat': 'A-${email.hashCode.abs() % 500 + 100}', // Generate mock flat number
    };
  }
  
  // Create user object from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      email: json['email'],
      role: json['role'],
      name: json['name'],
    );
  }
}
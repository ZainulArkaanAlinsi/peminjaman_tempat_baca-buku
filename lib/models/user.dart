import 'json_util.dart';

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.role = 'member',
    this.status,
  });

  final int id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String? status;

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: asInt(json['id']) ?? 0,
    name: '${json['name'] ?? ''}',
    email: '${json['email'] ?? ''}',
    phone: json['phone'] as String?,
    role: '${json['role'] ?? 'member'}',
    status: json['status'] as String?,
  );
}

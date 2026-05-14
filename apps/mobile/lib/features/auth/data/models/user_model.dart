class UserModel {
  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    this.status,
  });

  final String id;
  final String name;
  final String phone;
  final String? email;
  final String role;
  final String? status;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      role: json['role'] as String,
      status: json['status'] as String?,
    );
  }
}

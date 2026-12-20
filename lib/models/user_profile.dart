enum UserRole { admin, customer }

class UserProfile {
  final String id;
  final String fullName;
  final String? phone;
  final String? address;
  final UserRole role;
  final DateTime? createdAt;

  const UserProfile({
    required this.id,
    required this.fullName,
    this.phone,
    this.address,
    this.role = UserRole.customer,
    this.createdAt,
  });

  bool get isAdmin => role == UserRole.admin;

  String get displayName => fullName.trim().isEmpty ? 'مستخدم' : fullName.trim();

  String get initials {
    final String name = displayName;
    if (name.isEmpty) return 'A';
    final List<String> parts = name.split(' ').where((String e) => e.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts.first[0];
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      fullName: (map['full_name'] ?? '') as String,
      phone: map['phone'] as String?,
      address: map['address'] as String?,
      role: (map['role'] as String?) == 'admin'
          ? UserRole.admin
          : UserRole.customer,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())?.toLocal()
          : null,
    );
  }

  Map<String, dynamic> toUpdateMap() => <String, dynamic>{
        'full_name': fullName,
        'phone': phone,
        'address': address,
      };

  UserProfile copyWith({
    String? fullName,
    String? phone,
    String? address,
    UserRole? role,
  }) {
    return UserProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      role: role ?? this.role,
      createdAt: createdAt,
    );
  }
}

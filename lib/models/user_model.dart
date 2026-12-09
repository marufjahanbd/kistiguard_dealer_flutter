class UserModel {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? shopName;
  final int tokenBalance;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.shopName,
    required this.tokenBalance,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? 'dealer',
      shopName: json['shop_name'],
      tokenBalance: json['token_balance'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'role': role,
    'shop_name': shopName,
    'token_balance': tokenBalance,
  };
}

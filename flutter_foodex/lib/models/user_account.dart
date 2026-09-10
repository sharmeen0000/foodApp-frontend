class UserAccount {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;
  final String defaultAddress;
  final List<String> savedAddresses;

  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
    required this.defaultAddress,
    this.savedAddresses = const [],
  });

  UserAccount copyWith({
    String? name,
    String? email,
    String? phone,
    String? passwordHash,
    String? salt,
    String? defaultAddress,
    List<String>? savedAddresses,
  }) {
    return UserAccount(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      passwordHash: passwordHash ?? this.passwordHash,
      salt: salt ?? this.salt,
      createdAt: createdAt,
      defaultAddress: defaultAddress ?? this.defaultAddress,
      savedAddresses: savedAddresses ?? this.savedAddresses,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'passwordHash': passwordHash,
      'salt': salt,
      'createdAt': createdAt.toIso8601String(),
      'defaultAddress': defaultAddress,
      'savedAddresses': savedAddresses,
    };
  }

  factory UserAccount.fromMap(Map<String, dynamic> map) {
    return UserAccount(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      passwordHash: map['passwordHash'] ?? '',
      salt: map['salt'] ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      defaultAddress: map['defaultAddress'] ?? '',
      savedAddresses: List<String>.from(map['savedAddresses'] ?? []),
    );
  }
}

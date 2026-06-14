class User {
  final String id;
  final String first_name;
  final String last_name;
  final String phone;
  final String password;

  User({
    required this.id,
    required this.first_name,
    required this.last_name,
    required this.phone,
    required this.password,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      first_name: json['first_name'] ?? '',
      last_name: json['last_name'] ?? '',
      phone: json['phone'] ?? '',
      password: json['password'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': first_name,
      'second_name': last_name,
      'phone': phone,
      'password': password,
    };
  }
}
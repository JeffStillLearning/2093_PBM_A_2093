class User {
  final int id;
  final String name;
  final String nim;
  final String role;
  final String className;

  User({
    required this.id,
    required this.name,
    required this.nim,
    required this.role,
    required this.className,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final roleMap = json['role'];
    final classMap = json['class'];
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      nim: json['username'] as String,
      role: roleMap != null ? (roleMap as Map<String, dynamic>)['name'] as String : 'Unknown',
      className: classMap != null ? (classMap as Map<String, dynamic>)['name'] as String : 'Unknown',
    );
  }
}

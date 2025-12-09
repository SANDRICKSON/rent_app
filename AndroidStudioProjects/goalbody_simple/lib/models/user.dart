import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 0)
class User {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String email;
  
  @HiveField(2)
  final String name;
  
  @HiveField(3)
  final String password;
  
  @HiveField(4)
  final String? gender;
  
  @HiveField(5)
  final int? age;
  
  @HiveField(6)
  final double? currentWeight;
  
  @HiveField(7)
  final double? targetWeight;
  
  @HiveField(8)
  final DateTime createdAt;
  
  User({
    required this.id,
    required this.email,
    required this.name,
    required this.password,
    this.gender,
    this.age,
    this.currentWeight,
    this.targetWeight,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();


  User copyWith({
    String? id,
    String? email,
    String? name,
    String? password,
    String? gender,
    int? age,
    double? currentWeight,
    double? targetWeight,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      password: password ?? this.password,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      currentWeight: currentWeight ?? this.currentWeight,
      targetWeight: targetWeight ?? this.targetWeight,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'password': password,
      'gender': gender,
      'age': age,
      'currentWeight': currentWeight,
      'targetWeight': targetWeight,
      'createdAt': createdAt.toIso8601String(),
    };
  }


  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      password: json['password'],
      gender: json['gender'],
      age: json['age'],
      currentWeight: json['currentWeight']?.toDouble(),
      targetWeight: json['targetWeight']?.toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
  

  @override
  String toString() {
    return 'User(id: $id, email: $email, name: $name, gender: $gender, age: $age)';
  }


  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
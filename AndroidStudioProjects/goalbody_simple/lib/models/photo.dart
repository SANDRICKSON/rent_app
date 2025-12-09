import 'package:hive/hive.dart';

part 'photo.g.dart';

@HiveType(typeId: 1)
class Photo {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String userId;
  
  @HiveField(2)
  final String imagePath;
  
  @HiveField(3)
  final DateTime date;
  
  Photo({
    required this.id,
    required this.userId,
    required this.imagePath,
    required this.date,
  });

  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'imagePath': imagePath,
      'date': date.toIso8601String(),
    };
  }

  factory Photo.fromJson(Map<String, dynamic> json) {
    return Photo(
      id: json['id'],
      userId: json['userId'],
      imagePath: json['imagePath'],
      date: DateTime.parse(json['date']),
    );
  }

  @override
  String toString() {
    return 'Photo(id: $id, userId: $userId, date: $date)';
  }


  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Photo && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
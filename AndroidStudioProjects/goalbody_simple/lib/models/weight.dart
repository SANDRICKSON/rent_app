import 'package:hive/hive.dart';

part 'weight.g.dart';

@HiveType(typeId: 2)
class Weight {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String userId;
  
  @HiveField(2)
  final double weight;
  
  @HiveField(3)
  final DateTime date;
  
  Weight({
    required this.id,
    required this.userId,
    required this.weight,
    required this.date,
  });


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'weight': weight,
      'date': date.toIso8601String(),
    };
  }


  factory Weight.fromJson(Map<String, dynamic> json) {
    return Weight(
      id: json['id'],
      userId: json['userId'],
      weight: json['weight'].toDouble(),
      date: DateTime.parse(json['date']),
    );
  }


  @override
  String toString() {
    return 'Weight(id: $id, weight: $weight, date: $date)';
  }


  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Weight && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
import 'package:hive/hive.dart';
import 'user.dart';
import 'photo.dart';
import 'weight.dart';


class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 0;

  @override
  User read(BinaryReader reader) {
    final id = reader.readString();
    final email = reader.readString();
    final name = reader.readString();
    final password = reader.readString();
    final gender = reader.readString();
    final age = reader.readInt();
    final currentWeight = reader.readDouble();
    final targetWeight = reader.readDouble();
    final createdAt = DateTime.parse(reader.readString());

    return User(
      id: id,
      email: email,
      name: name,
      password: password,
      gender: gender.isEmpty ? null : gender,
      age: age == 0 ? null : age,
      currentWeight: currentWeight == 0 ? null : currentWeight,
      targetWeight: targetWeight == 0 ? null : targetWeight,
      createdAt: createdAt,
    );
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.email);
    writer.writeString(obj.name);
    writer.writeString(obj.password);
    writer.writeString(obj.gender ?? '');
    writer.writeInt(obj.age ?? 0);
    writer.writeDouble(obj.currentWeight ?? 0);
    writer.writeDouble(obj.targetWeight ?? 0);
    writer.writeString(obj.createdAt.toIso8601String());
  }
}


class PhotoAdapter extends TypeAdapter<Photo> {
  @override
  final int typeId = 1;

  @override
  Photo read(BinaryReader reader) {
    return Photo(
      id: reader.readString(),
      userId: reader.readString(),
      imagePath: reader.readString(),
      date: DateTime.parse(reader.readString()),
    );
  }

  @override
  void write(BinaryWriter writer, Photo obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.userId);
    writer.writeString(obj.imagePath);
    writer.writeString(obj.date.toIso8601String());
  }
}


class WeightAdapter extends TypeAdapter<Weight> {
  @override
  final int typeId = 2;

  @override
  Weight read(BinaryReader reader) {
    return Weight(
      id: reader.readString(),
      userId: reader.readString(),
      weight: reader.readDouble(),
      date: DateTime.parse(reader.readString()),
    );
  }

  @override
  void write(BinaryWriter writer, Weight obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.userId);
    writer.writeDouble(obj.weight);
    writer.writeString(obj.date.toIso8601String());
  }
}
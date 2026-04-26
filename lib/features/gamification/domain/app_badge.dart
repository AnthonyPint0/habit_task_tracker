import 'package:hive/hive.dart';

class AppBadge {
  AppBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.unlockedAt,
  });

  final String id;
  final String title;
  final String description;
  final DateTime unlockedAt;
}

class AppBadgeAdapter extends TypeAdapter<AppBadge> {
  @override
  final int typeId = 4;

  @override
  AppBadge read(BinaryReader reader) {
    return AppBadge(
      id: reader.readString(),
      title: reader.readString(),
      description: reader.readString(),
      unlockedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, AppBadge obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.title)
      ..writeString(obj.description)
      ..writeInt(obj.unlockedAt.millisecondsSinceEpoch);
  }
}

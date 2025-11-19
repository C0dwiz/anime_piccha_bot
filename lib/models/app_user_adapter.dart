import 'package:hive/hive.dart';
import 'user_model.dart';

class AppUserAdapter extends TypeAdapter<AppUser> {
  @override
  final int typeId = 0;

  @override
  AppUser read(BinaryReader reader) {
    final id = reader.readInt();
    final username = reader.readString();
    final firstName = reader.readString();
    final lastName = reader.readString();
    final firstSeenStr = reader.readString();
    final lastActiveStr = reader.readString();
    final requestCount = reader.readInt();

    return AppUser(
      id: id,
      username: username,
      firstName: firstName,
      lastName: lastName.isEmpty ? null : lastName,
      firstSeen: DateTime.parse(firstSeenStr),
      lastActive: DateTime.parse(lastActiveStr),
      requestCount: requestCount,
    );
  }

  @override
  void write(BinaryWriter writer, AppUser obj) {
    writer.writeInt(obj.id);
    writer.writeString(obj.username);
    writer.writeString(obj.firstName);
    writer.writeString(obj.lastName ?? '');
    writer.writeString(obj.firstSeen.toIso8601String());
    writer.writeString(obj.lastActive.toIso8601String());
    writer.writeInt(obj.requestCount);
  }
}

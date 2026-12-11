import 'package:isar/isar.dart';

part 'app_record.g.dart';

enum RecordType {
  calendar,
  bill,
  diary,
  nestAction,
  priceCompare,
  chat,
  callSignal
}

@collection
class AppRecord {
  Id id = Isar.autoIncrement;
  @enumerated
  late RecordType type;
  late String payloadJson;
  late int createdAt;

  static int get cutoff =>
      DateTime.now().subtract(const Duration(days: 90)).millisecondsSinceEpoch;
}

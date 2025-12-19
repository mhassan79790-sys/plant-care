import 'package:hive/hive.dart';

part 'plant_model.g.dart';

@HiveType(typeId: 0)
class Plant extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String type;

  @HiveField(3)
  int wateringIntervalDays;

  @HiveField(4)
  String? imagePath;

  @HiveField(5)
  DateTime lastWatered;

  Plant({
    required this.id,
    required this.name,
    required this.type,
    required this.wateringIntervalDays,
    required this.lastWatered,
    this.imagePath,
  });

  DateTime get nextWateringDate => lastWatered.add(Duration(days: wateringIntervalDays));

  bool get isOverdue => nextWateringDate.isBefore(DateTime.now());

  String get wateringStatus {
    final now = DateTime.now();
    final difference = nextWateringDate.difference(now);

    if (isOverdue) {
      final daysOver = now.difference(nextWateringDate).inDays;
      if (daysOver == 0) return "Water today!";
      return "Overdue by $daysOver ${daysOver == 1 ? 'day' : 'days'}";
    } else {
      final daysLeft = difference.inDays;
      if (daysLeft == 0) return "Water today!";
      return "Water in $daysLeft ${daysLeft == 1 ? 'day' : 'days'}";
    }
  }
}
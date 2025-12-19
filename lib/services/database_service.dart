import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:plant_new/models/plant_model.dart';

class PlantRepository {
  static const String boxName = 'plants';

  Box<Plant> get _box => Hive.box<Plant>(boxName);

  ValueListenable<Box<Plant>> listenable() => _box.listenable();

  List<Plant> getPlants() => _box.values.toList();

  Future<void> addPlant(Plant plant) async {
    await _box.put(plant.id, plant);
  }

  Future<void> updateLastWatered(Plant plant, DateTime dateTime) async {
    plant.lastWatered = dateTime;
    await plant.save();
  }

  Future<void> updatePlant(Plant plant) async {
    await _box.put(plant.id, plant);
  }

  Future<void> deletePlant(Plant plant) async {
    await _box.delete(plant.id);
  }
}

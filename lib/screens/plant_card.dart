import 'package:flutter/material.dart';
import 'package:plant_new/models/plant_model.dart';
import 'package:plant_new/models/color_constants.dart';
import 'package:intl/intl.dart';
import 'dart:io'; // ADD import for File

class ModernPlantCard extends StatelessWidget {
  final Plant plant;
  final VoidCallback onWaterPressed;
  final VoidCallback? onEditPressed;

  const ModernPlantCard({
    super.key,
    required this.plant,
    required this.onWaterPressed,
    this.onEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOverdue = plant.isOverdue;

    return InkWell(
      onTap: onEditPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kCardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
        children: [
          // Image and Status Icon
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: (plant.imagePath != null)
                    ? Image.file(
                  File(plant.imagePath!), // Load image from local file path
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                )
                    : Container(
                  width: 80,
                  height: 80,
                  color: kSoftGreen,
                  child: const Icon(Icons.local_florist_outlined, color: kPrimaryColor, size: 40),
                ),
              ),
              // "Sad Plant Icon" or "Happy Plant Icon"
              Positioned(
                bottom: -6,
                right: -6,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: kCardColor,
                  child: Icon(
                    isOverdue ? Icons.sentiment_very_dissatisfied : Icons.sentiment_very_satisfied,
                    size: 20,
                    color: isOverdue ? Colors.red[700] : Colors.green[800],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),

          // Plant Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plant.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  plant.type,
                  style: const TextStyle(
                    fontSize: 14,
                    color: kGreyColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Last: ${DateFormat.yMd().format(plant.lastWatered)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: kGreyColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Action
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                plant.wateringStatus,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: isOverdue ? Colors.red[700] : kPrimaryColor,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: onWaterPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: isOverdue ? Colors.blue[600] : kPrimaryColor.withValues(alpha: 0.1),
                  foregroundColor: isOverdue ? Colors.white : kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: const Text('Water'),
              ),
            ],
          )
        ],
      ),
      ),
    );

  }
}
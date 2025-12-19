import 'package:flutter/material.dart';
import 'package:plant_new/models/color_constants.dart';

class StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSoftGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // 👈 Prevents unnecessary height expansion
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.15),
            foregroundColor: color,
            radius: 20,
            child: Icon(icon, size: 20),
          ),
          const SizedBox(height: 12), // 👈 Adds breathing room
          Text(
            title,
            style: const TextStyle(
              color: kGreyColor,
              fontSize: 14,
              height: 1.2, // 👈 Helps prevent pixel overflow from line height
            ),
          ),
          const SizedBox(height: 4),
          FittedBox( // 👈 Prevents text overflow or scaling issues
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: kTextColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

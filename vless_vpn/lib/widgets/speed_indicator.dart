import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Виджет отображения скорости входящего и исходящего трафика.
class SpeedIndicator extends StatelessWidget {
  final String uploadSpeed;
  final String downloadSpeed;

  const SpeedIndicator({
    super.key,
    required this.uploadSpeed,
    required this.downloadSpeed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _SpeedTile(
            icon: Icons.arrow_upward_rounded,
            label: 'Исходящий',
            speed: uploadSpeed.isEmpty ? '0 B/s' : uploadSpeed,
            color: AppTheme.primaryBlue,
          ),
          // Разделитель
          Container(width: 1, height: 44, color: Colors.white10),
          _SpeedTile(
            icon: Icons.arrow_downward_rounded,
            label: 'Входящий',
            speed: downloadSpeed.isEmpty ? '0 B/s' : downloadSpeed,
            color: AppTheme.primaryPurple,
          ),
        ],
      ),
    );
  }
}

class _SpeedTile extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   speed;
  final Color    color;

  const _SpeedTile({
    required this.icon,
    required this.label,
    required this.speed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Заголовок с иконкой стрелки
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Значение скорости
        Text(
          speed,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}

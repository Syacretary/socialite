import 'package:flutter/material.dart';

class AchievementItem {
  final String id;
  final String titleId;
  final String titleEn;
  final String descriptionId;
  final String descriptionEn;
  final IconData icon;
  final Color accentColor;
  final int currentProgress;
  final int targetProgress;
  final String unitSuffixId;
  final String unitSuffixEn;
  final bool isUnlocked;
  final bool isHeavy;

  const AchievementItem({
    required this.id,
    required this.titleId,
    required this.titleEn,
    required this.descriptionId,
    required this.descriptionEn,
    required this.icon,
    required this.accentColor,
    required this.currentProgress,
    required this.targetProgress,
    this.unitSuffixId = '',
    this.unitSuffixEn = '',
    required this.isUnlocked,
    this.isHeavy = true,
  });

  double get ratio {
    if (targetProgress <= 0) return isUnlocked ? 1.0 : 0.0;
    if (isUnlocked) return 1.0;
    return (currentProgress / targetProgress).clamp(0.0, 1.0);
  }

  int get percentage => (ratio * 100).round();

  String title(String lang) => lang == 'en' ? titleEn : titleId;
  String description(String lang) => lang == 'en' ? descriptionEn : descriptionId;

  String progressText(String lang) {
    final shownCurrent = isUnlocked ? targetProgress : currentProgress.clamp(0, targetProgress);
    final unit = lang == 'en' ? unitSuffixEn : unitSuffixId;
    final unitPart = unit.isNotEmpty ? ' $unit' : '';
    return '$shownCurrent/$targetProgress$unitPart · $percentage%';
  }
}

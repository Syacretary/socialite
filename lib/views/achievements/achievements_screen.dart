import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/motion/staggered_entrance.dart';
import '../../models/achievement_item.dart';
import '../../providers/achievement_provider.dart';
import '../../providers/settings_provider.dart';
import '../widgets/achievement_badge_painter.dart';
import '../widgets/app_management_drawer.dart';
import '../widgets/custom_app_bar.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final loc = AppLocalizations(settings.languageCode);
    final achievements = Provider.of<AchievementProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final sorted = achievements.sortedItems(settings.languageCode);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                CustomHeader(title: loc.get('achievementsTitle')),
                Expanded(
                  child: FeatherScrollWrapper(
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 92),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          StaggeredEntrance(
                            index: 0,
                            child: _buildSummaryCard(
                              context,
                              loc,
                              achievements,
                              isDark,
                              primaryColor,
                            ),
                          ),
                          const SizedBox(height: 18),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: sorted.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 22,
                              childAspectRatio: 0.74,
                            ),
                            itemBuilder: (context, index) {
                              final item = sorted[index];
                              return StaggeredEntrance(
                                index: index + 1,
                                child: _buildFloatingBadgeItem(
                                  context,
                                  item,
                                  settings.languageCode,
                                  isDark,
                                  primaryColor,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    AppLocalizations loc,
    AchievementProvider achievements,
    bool isDark,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final pct = (achievements.overallProgress * 100).round();
    final surfaceBg = isDark ? const Color(0xFF0F0F0F) : const Color(0xFFF1F2F4);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                color: primaryColor,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.get('achievementsSubtitle'),
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${achievements.unlockedCount}/${achievements.totalCount} ${loc.get('badgesUnlocked')}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pct%',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Container(
              height: 7,
              width: double.infinity,
              color: primaryColor.withOpacity(isDark ? 0.10 : 0.09),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: achievements.overallProgress.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingBadgeItem(
    BuildContext context,
    AchievementItem item,
    String lang,
    bool isDark,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final unlocked = item.isUnlocked;

    return PressableScale(
      onTap: () {
        HapticFeedback.selectionClick();
        _showDetailSheet(context, item, lang, isDark, primaryColor);
      },
      pressedScale: 0.95,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Enlarged, centered, unwrapped custom vector badge
            AchievementBadgeVector(
              id: item.id,
              isUnlocked: unlocked,
              primaryColor: primaryColor,
              size: 84,
            ),
            const SizedBox(height: 10),
            Text(
              item.title(lang),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: unlocked
                    ? primaryColor
                    : primaryColor.withOpacity(isDark ? 0.72 : 0.68),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                item.description(lang),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 110,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  height: 5,
                  color: primaryColor.withOpacity(isDark ? 0.12 : 0.10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: item.ratio,
                      child: Container(
                        decoration: BoxDecoration(
                          color: unlocked
                              ? primaryColor
                              : primaryColor.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.progressText(lang),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: unlocked
                    ? primaryColor
                    : theme.textTheme.bodyMedium?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailSheet(
    BuildContext context,
    AchievementItem item,
    String lang,
    bool isDark,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final loc = AppLocalizations(lang);
    final unlocked = item.isUnlocked;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFFFFFFF),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 22),
              AchievementBadgeVector(
                id: item.id,
                isUnlocked: unlocked,
                primaryColor: primaryColor,
                size: 108,
              ),
              const SizedBox(height: 16),
              Text(
                item.title(lang),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                item.description(lang),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  height: 8,
                  width: double.infinity,
                  color: primaryColor.withOpacity(0.10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: item.ratio,
                      child: Container(
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                unlocked
                    ? '${loc.get('achievementUnlocked')} · ${item.progressText(lang)}'
                    : item.progressText(lang),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: unlocked ? primaryColor : theme.textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/motion/staggered_entrance.dart';
import '../../models/achievement_item.dart';
import '../../providers/achievement_provider.dart';
import '../../providers/settings_provider.dart';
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
                          const SizedBox(height: 12),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: achievements.items.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: 0.78,
                            ),
                            itemBuilder: (context, index) {
                              final item = achievements.items[index];
                              return StaggeredEntrance(
                                index: index + 1,
                                child: _buildBadgeCard(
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
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(isDark ? 0.12 : 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.workspace_premium_rounded,
                  color: primaryColor,
                  size: 22,
                ),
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

  Widget _buildBadgeCard(
    BuildContext context,
    AchievementItem item,
    String lang,
    bool isDark,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final unlocked = item.isUnlocked;
    final cardBg = isDark ? const Color(0xFF0F0F0F) : const Color(0xFFF1F2F4);
    final mutedColor = isDark ? const Color(0xFF555555) : const Color(0xFF9CA3AF);
    final badgeTint = unlocked ? item.accentColor : mutedColor;

    return PressableScale(
      onTap: () {
        HapticFeedback.selectionClick();
        _showDetailSheet(context, item, lang, isDark, primaryColor);
      },
      pressedScale: 0.96,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22),
          border: unlocked
              ? Border.all(color: item.accentColor.withOpacity(0.35), width: 1.2)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: badgeTint.withOpacity(unlocked ? 0.16 : 0.10),
                    borderRadius: BorderRadius.circular(14),
                    border: unlocked
                        ? Border.all(color: item.accentColor.withOpacity(0.45), width: 1)
                        : null,
                  ),
                  child: Icon(
                    item.icon,
                    color: unlocked ? item.accentColor : mutedColor,
                    size: 22,
                  ),
                ),
                if (unlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: item.accentColor.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: item.accentColor,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              item.title(lang),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: unlocked
                    ? primaryColor
                    : primaryColor.withOpacity(isDark ? 0.78 : 0.72),
              ),
            ),
            const SizedBox(height: 5),
            Expanded(
              child: Text(
                item.description(lang),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: Container(
                height: 5,
                width: double.infinity,
                color: primaryColor.withOpacity(isDark ? 0.10 : 0.08),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: item.ratio,
                    child: Container(
                      decoration: BoxDecoration(
                        color: unlocked ? item.accentColor : primaryColor.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.progressText(lang),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: unlocked ? item.accentColor : theme.textTheme.bodyMedium?.color,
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
              const SizedBox(height: 20),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: (unlocked ? item.accentColor : primaryColor).withOpacity(0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: unlocked
                      ? Border.all(color: item.accentColor.withOpacity(0.5), width: 1.5)
                      : null,
                ),
                child: Icon(
                  item.icon,
                  size: 32,
                  color: unlocked ? item.accentColor : primaryColor.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 14),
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
                          color: unlocked ? item.accentColor : primaryColor,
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
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: unlocked ? item.accentColor : theme.textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/motion/staggered_entrance.dart';
import '../../providers/app_management_provider.dart';
import '../../providers/screentime_provider.dart';
import '../../providers/settings_provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/app_management_drawer.dart';

class ScreentimeScreen extends StatelessWidget {
  const ScreentimeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final loc = AppLocalizations(settings.languageCode);
    final appsProvider = Provider.of<AppManagementProvider>(context);
    final screentimeProvider = Provider.of<ScreentimeProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);

    final totalMinutes = screentimeProvider.calculateTotalUsageMinutes(appsProvider);
    final totalFormatted = screentimeProvider.formatMinutes(
      totalMinutes,
      hourSuffix: loc.get('hourShort'),
      minSuffix: loc.get('minuteShort'),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                // Clean Header
                CustomHeader(title: loc.get('screentimeTitle')),

                // Feather scroll wrapper with stable native scroll
                Expanded(
                  child: FeatherScrollWrapper(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                      child: Column(
                        mainAxisSize: MainAxisSize.min, // Hug content tightly
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // PERMISSION CARD
                          StaggeredEntrance(
                            index: 0,
                            child: _buildPermissionBanner(context, loc, isDark, screentimeProvider, settings, primaryColor),
                          ),

                          const SizedBox(height: 12),

                          // HERO STAT CARD
                          StaggeredEntrance(
                            index: 1,
                            child: _buildHeroStatCard(context, loc, isDark, totalFormatted, totalMinutes, primaryColor),
                          ),

                          const SizedBox(height: 12),

                          // WEEKLY 7-DAY MINI BAR CHART
                          StaggeredEntrance(
                            index: 2,
                            child: _buildWeeklyTrendCard(context, loc, isDark, screentimeProvider, primaryColor),
                          ),

                          const SizedBox(height: 12),

                          // BREAKDOWN APPS LIST (Enlarged Unboxed Authentic Logos)
                          StaggeredEntrance(
                            index: 3,
                            child: _buildAppBreakdownList(context, loc, isDark, appsProvider, totalMinutes, primaryColor),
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

  Widget _buildPermissionBanner(
    BuildContext context,
    AppLocalizations loc,
    bool isDark,
    ScreentimeProvider screentimeProvider,
    SettingsProvider settings,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final hasPermission = screentimeProvider.hasUsagePermission || settings.usagePermissionGranted;

    if (hasPermission) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF101012) : const Color(0xFFF0F1F4),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: primaryColor, size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Akses Screentime aktif',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: primaryColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                screentimeProvider.toggleUsagePermission();
                settings.setUsagePermission(!hasPermission);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1C1C1E) : const Color(0xFFE2E4E9),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Ubah',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141416) : const Color(0xFFEBECEF),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, color: primaryColor, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.get('permissionCardTitle'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  loc.get('permissionCardSubtitle'),
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    screentimeProvider.grantUsagePermission();
                    settings.setUsagePermission(true);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: Text(
                    loc.get('grantPermission'),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStatCard(
    BuildContext context,
    AppLocalizations loc,
    bool isDark,
    String totalFormatted,
    int totalMinutes,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final ratio = (totalMinutes / 360).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101012) : const Color(0xFFF0F1F4),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Hug content
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.get('todayUsage'),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 10.5,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1A1A1C) : const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.trending_down_rounded, size: 12, color: primaryColor),
                    const SizedBox(width: 4),
                    Text(
                      loc.get('usageComparison'),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              totalFormatted,
              style: theme.textTheme.displayLarge?.copyWith(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                letterSpacing: -2.2,
                height: 1.0,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Expressive pill track
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 8,
              width: double.infinity,
              color: isDark ? const Color(0xFF1E1E20) : const Color(0xFFE0E2E7),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: ratio,
                  child: Container(
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.get('dailyGoal'),
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11.5),
              ),
              Text(
                '${(ratio * 100).toInt()}% terpakai',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyTrendCard(
    BuildContext context,
    AppLocalizations loc,
    bool isDark,
    ScreentimeProvider provider,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final days = provider.weeklyTrend;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101012) : const Color(0xFFF0F1F4),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Hug content
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.get('weeklyOverview'),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 10.5,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Icon(Icons.bar_chart_rounded, size: 16, color: primaryColor),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 76,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.asMap().entries.map((entry) {
                final idx = entry.key;
                final day = entry.value;
                final isToday = idx == days.length - 1;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: 22,
                        height: (52 * day.ratioOfMax).clamp(10.0, 52.0),
                        decoration: BoxDecoration(
                          color: isToday
                              ? primaryColor
                              : (isDark ? const Color(0xFF222224) : const Color(0xFFDADCE2)),
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        day.dayName,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontSize: 9.5,
                          fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                          color: isToday
                              ? primaryColor
                              : (isDark ? const Color(0xFF777777) : const Color(0xFF888888)),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBreakdownList(
    BuildContext context,
    AppLocalizations loc,
    bool isDark,
    AppManagementProvider provider,
    int totalMinutes,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final sortedApps = List.of(provider.allApps)
      ..sort((a, b) => b.usageMinutesToday.compareTo(a.usageMinutesToday));

    if (sortedApps.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Center(
          child: Text(
            loc.get('noInstalledApps'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 11,
              color: isDark ? const Color(0xFF666666) : const Color(0xFF999999),
            ),
          ),
        ),
      );
    }

    final maxAppMinutes = sortedApps.first.usageMinutesToday;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101012) : const Color(0xFFF0F1F4),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Hug content
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              loc.get('topUsedApps'),
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: 10.5,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedApps.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final app = sortedApps[index];
              final ratio = maxAppMinutes > 0 ? (app.usageMinutesToday / maxAppMinutes) : 0.0;
              final isFirst = index == 0;
              final isLast = index == sortedApps.length - 1;
              final itemRadius = BorderRadius.vertical(
                top: Radius.circular(isFirst ? 20 : 12),
                bottom: Radius.circular(isLast ? 20 : 12),
              );

              return PressableScale(
                onTap: () {
                  AppManagementDrawer.show(context, app.id);
                },
                pressedScale: 0.97,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF171719) : const Color(0xFFFFFFFF),
                    borderRadius: itemRadius,
                  ),
                  child: Row(
                    children: [
                      // Prominent authentic app icon (NO CIRCLE BORDER, ENLARGED to 34px)
                      SizedBox(
                        width: 36,
                        height: 36,
                        child: Center(
                          child: app.buildLogo(size: 34, isDark: isDark),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      app.name,
                                      style: theme.textTheme.labelLarge?.copyWith(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (app.isRestricted) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: isDark ? const Color(0xFF252528) : const Color(0xFFEAECEF),
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          'BATAS',
                                          style: TextStyle(
                                            fontSize: 8.5,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.5,
                                            color: primaryColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  app.formattedUsage,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                height: 5,
                                width: double.infinity,
                                color: isDark ? const Color(0xFF242427) : const Color(0xFFE5E7EC),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: ratio,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: primaryColor,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/motion/smooth_toggle.dart';
import '../../core/motion/staggered_entrance.dart';
import '../../providers/screentime_provider.dart';
import '../../providers/settings_provider.dart';
import '../widgets/custom_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final screentime = Provider.of<ScreentimeProvider>(context);
    final loc = AppLocalizations(settings.languageCode);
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
                // Clean Header
                CustomHeader(title: loc.get('settingsTitle')),

                // Feather scroll wrapper with stable native scroll
                Expanded(
                  child: FeatherScrollWrapper(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                      child: Column(
                        mainAxisSize: MainAxisSize.min, // Hug content
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // LANGUAGE SELECTOR
                          StaggeredEntrance(
                            index: 0,
                            child: _buildLanguageSection(context, loc, isDark, settings, primaryColor),
                          ),

                          const SizedBox(height: 12),

                          // THEME SELECTOR
                          StaggeredEntrance(
                            index: 1,
                            child: _buildThemeSection(context, loc, isDark, settings, primaryColor),
                          ),

                          const SizedBox(height: 12),

                          // PERMISSIONS SECTION
                          StaggeredEntrance(
                            index: 2,
                            child: _buildPermissionsSection(context, loc, isDark, settings, screentime, primaryColor),
                          ),

                          const SizedBox(height: 12),

                          // ABOUT & VERSION
                          StaggeredEntrance(
                            index: 3,
                            child: _buildAboutSection(context, loc, isDark, primaryColor),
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

  Widget _buildLanguageSection(
    BuildContext context,
    AppLocalizations loc,
    bool isDark,
    SettingsProvider settings,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101012) : const Color(0xFFF0F1F4),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.language_rounded, size: 15, color: primaryColor),
              const SizedBox(width: 8),
              Text(
                loc.get('languageSection'),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _buildChoiceChip(
                  context: context,
                  label: 'Bahasa Indonesia',
                  codeLabel: 'ID',
                  isSelected: settings.languageCode == 'id',
                  isDark: isDark,
                  primaryColor: primaryColor,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    settings.setLanguage('id');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildChoiceChip(
                  context: context,
                  label: 'English',
                  codeLabel: 'EN',
                  isSelected: settings.languageCode == 'en',
                  isDark: isDark,
                  primaryColor: primaryColor,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    settings.setLanguage('en');
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSection(
    BuildContext context,
    AppLocalizations loc,
    bool isDark,
    SettingsProvider settings,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101012) : const Color(0xFFF0F1F4),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.contrast_rounded, size: 15, color: primaryColor),
              const SizedBox(width: 8),
              Text(
                loc.get('themeSection'),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _buildChoiceChip(
                  context: context,
                  label: loc.get('themeAmoled'),
                  codeLabel: 'DARK',
                  isSelected: settings.themeMode == ThemeMode.dark,
                  isDark: isDark,
                  primaryColor: primaryColor,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    settings.setThemeMode(ThemeMode.dark);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildChoiceChip(
                  context: context,
                  label: loc.get('themeMilk'),
                  codeLabel: 'LIGHT',
                  isSelected: settings.themeMode == ThemeMode.light,
                  isDark: isDark,
                  primaryColor: primaryColor,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    settings.setThemeMode(ThemeMode.light);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionsSection(
    BuildContext context,
    AppLocalizations loc,
    bool isDark,
    SettingsProvider settings,
    ScreentimeProvider screentime,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final isUsageActive = settings.usagePermissionGranted || screentime.hasUsagePermission;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101012) : const Color(0xFFF0F1F4),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_outlined, size: 15, color: primaryColor),
              const SizedBox(width: 8),
              Text(
                loc.get('permissionsSection'),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          _buildPermissionTile(
            context: context,
            title: loc.get('permissionUsage'),
            subtitle: loc.get('permissionUsageDesc'),
            isActive: isUsageActive,
            isDark: isDark,
            primaryColor: primaryColor,
            onToggle: () {
              HapticFeedback.lightImpact();
              final next = !isUsageActive;
              settings.setUsagePermission(next);
              if (next) {
                screentime.grantUsagePermission();
              } else {
                screentime.toggleUsagePermission();
              }
            },
          ),
          const SizedBox(height: 8),

          _buildPermissionTile(
            context: context,
            title: loc.get('permissionNotification'),
            subtitle: loc.get('permissionNotificationDesc'),
            isActive: settings.notificationPermissionGranted,
            isDark: isDark,
            primaryColor: primaryColor,
            onToggle: () {
              HapticFeedback.lightImpact();
              settings.toggleNotificationPermission();
            },
          ),
          const SizedBox(height: 8),

          _buildPermissionTile(
            context: context,
            title: loc.get('permissionOverlay'),
            subtitle: loc.get('permissionOverlayDesc'),
            isActive: settings.overlayPermissionGranted,
            isDark: isDark,
            primaryColor: primaryColor,
            onToggle: () {
              HapticFeedback.lightImpact();
              settings.requestOverlayPermission();
            },
          ),
          const SizedBox(height: 8),

          _buildPermissionTile(
            context: context,
            title: loc.get('permissionAccessibility'),
            subtitle: loc.get('permissionAccessibilityDesc'),
            isActive: settings.accessibilityPermissionGranted,
            isDark: isDark,
            primaryColor: primaryColor,
            onToggle: () {
              HapticFeedback.lightImpact();
              settings.requestAccessibilityPermission();
            },
          ),
          const SizedBox(height: 8),

          _buildPermissionTile(
            context: context,
            title: loc.get('permissionBattery'),
            subtitle: loc.get('permissionBatteryDesc'),
            isActive: settings.batteryOptimizationIgnored,
            isDark: isDark,
            primaryColor: primaryColor,
            onToggle: () {
              HapticFeedback.lightImpact();
              settings.requestBatteryOptimization();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool isActive,
    required bool isDark,
    required Color primaryColor,
    required VoidCallback onToggle,
  }) {
    final theme = Theme.of(context);

    return PressableScale(
      onTap: onToggle,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF171719) : const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Slow in, slow out toggle with stretch
            SmoothToggle(
              value: isActive,
              onChanged: (_) => onToggle(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChoiceChip({
    required BuildContext context,
    required String label,
    required String codeLabel,
    required bool isSelected,
    required bool isDark,
    required Color primaryColor,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: '$label ($codeLabel)',
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.95,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? primaryColor
                : Theme.of(context).colorScheme.surfaceContainer,
            // Expressive shape morphing: pill-rounded when active, softer squircle when inactive
            borderRadius: BorderRadius.circular(isSelected ? 22 : 16),
          ),
          child: Column(
            children: [
              Text(
                codeLabel,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: isSelected
                      ? (isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF))
                      : primaryColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: isSelected
                      ? (isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF))
                      : (isDark ? const Color(0xFF777777) : const Color(0xFF888888)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAboutSection(
    BuildContext context,
    AppLocalizations loc,
    bool isDark,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101012) : const Color(0xFFF0F1F4),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Image.asset(
            isDark ? 'assets/icons/lifelit_white.png' : 'assets/icons/lifelit_black.png',
            width: 22,
            height: 22,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lifelit',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  loc.get('version'),
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

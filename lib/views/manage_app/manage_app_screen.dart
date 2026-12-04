import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/motion/pressable_scale.dart';
import '../../core/motion/staggered_entrance.dart';
import '../../models/app_item.dart';
import '../../providers/app_management_provider.dart';
import '../../providers/settings_provider.dart';
import '../widgets/app_management_drawer.dart';
import '../widgets/custom_app_bar.dart';

class ManageAppScreen extends StatelessWidget {
  const ManageAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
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
                CustomHeader(title: loc.get('manageTitle')),

                // Feather scroll wrapper with zero-glitter native scroll
                Expanded(
                  child: FeatherScrollWrapper(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                      child: Column(
                        mainAxisSize: MainAxisSize.min, // Hug content tightly
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ZONA DIBATASI (RESTRICTED ZONE DROP TARGET)
                          StaggeredEntrance(
                            index: 0,
                            child: _buildRestrictedZone(context, loc, isDark, primaryColor),
                          ),

                          const SizedBox(height: 12),

                          // EXPRESSIVE DRAG CONNECTOR PILL
                          StaggeredEntrance(
                            index: 1,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF121212) : const Color(0xFFECEEF2),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.swap_vert_rounded,
                                      size: 14,
                                      color: isDark ? const Color(0xFF888888) : const Color(0xFF666666),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      loc.get('dragHint'),
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? const Color(0xFF888888) : const Color(0xFF666666),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // ZONA APLIKASI BEBAS (AVAILABLE APPS LIST & DROP TARGET)
                          StaggeredEntrance(
                            index: 2,
                            child: _buildAvailableZone(context, loc, isDark, primaryColor),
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

  Widget _buildRestrictedZone(
    BuildContext context,
    AppLocalizations loc,
    bool isDark,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final provider = Provider.of<AppManagementProvider>(context);

    return DragTarget<String>(
      onWillAcceptWithDetails: (details) {
        provider.setDraggingOverRestricted(true);
        HapticFeedback.selectionClick();
        return true;
      },
      onLeave: (data) {
        provider.setDraggingOverRestricted(false);
      },
      onAcceptWithDetails: (details) {
        provider.setDraggingOverRestricted(false);
        provider.restrictApp(details.data);
        HapticFeedback.mediumImpact();
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty || provider.isDraggingOverRestrictedZone;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isHovered
                ? (isDark ? const Color(0xFF1A1A1C) : const Color(0xFFE6E8EC))
                : (isDark ? const Color(0xFF101012) : const Color(0xFFF0F1F4)),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // Strictly hug content
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: provider.restrictedApps.isNotEmpty
                              ? primaryColor
                              : (isDark ? const Color(0xFF444444) : const Color(0xFFBBBBBB)),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        loc.get('restrictedZoneTitle'),
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: provider.restrictedApps.isNotEmpty
                          ? primaryColor
                          : (isDark ? const Color(0xFF1D1D1F) : const Color(0xFFE2E4E9)),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${provider.restrictedApps.length}',
                      style: TextStyle(
                        fontSize: 11,
                        color: provider.restrictedApps.isNotEmpty
                            ? (isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF))
                            : primaryColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Content of restricted zone
              if (provider.allApps.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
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
                )
              else if (provider.restrictedApps.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Center(
                    child: Text(
                      loc.get('restrictedZoneEmpty').replaceAll('\n', ' '),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 11,
                        color: isDark ? const Color(0xFF555555) : const Color(0xFFAAAAAA),
                      ),
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: provider.restrictedApps.map((app) {
                    return _buildDraggableAppCard(
                      context: context,
                      app: app,
                      isRestricted: true,
                      isDark: isDark,
                      primaryColor: primaryColor,
                      onTap: () {
                        // Open new App Management Drawer
                        AppManagementDrawer.show(context, app.id);
                      },
                      onTapEject: () {
                        HapticFeedback.lightImpact();
                        provider.unrestrictApp(app.id);
                      },
                    );
                  }).toList(),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvailableZone(
    BuildContext context,
    AppLocalizations loc,
    bool isDark,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    final provider = Provider.of<AppManagementProvider>(context);

    return DragTarget<String>(
      onWillAcceptWithDetails: (details) {
        provider.setDraggingOverAvailable(true);
        HapticFeedback.selectionClick();
        return true;
      },
      onLeave: (data) {
        provider.setDraggingOverAvailable(false);
      },
      onAcceptWithDetails: (details) {
        provider.setDraggingOverAvailable(false);
        provider.unrestrictApp(details.data);
        HapticFeedback.mediumImpact();
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty || provider.isDraggingOverAvailableZone;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isHovered
                ? (isDark ? const Color(0xFF1A1A1C) : const Color(0xFFE6E8EC))
                : (isDark ? const Color(0xFF101012) : const Color(0xFFF0F1F4)),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // Strictly hug content
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    loc.get('availableZoneTitle'),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1D1D1F) : const Color(0xFFE2E4E9),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${provider.availableApps.length}',
                      style: TextStyle(
                        fontSize: 11,
                        color: primaryColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (provider.allApps.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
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
                )
              else if (provider.availableApps.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: Text(
                      loc.get('allAppsRestricted'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 11,
                        color: isDark ? const Color(0xFF666666) : const Color(0xFF999999),
                      ),
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: provider.availableApps.map((app) {
                    return _buildDraggableAppCard(
                      context: context,
                      app: app,
                      isRestricted: false,
                      isDark: isDark,
                      primaryColor: primaryColor,
                      onTap: () {
                        // Open new App Management Drawer
                        AppManagementDrawer.show(context, app.id);
                      },
                      onTapEject: () {},
                    );
                  }).toList(),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDraggableAppCard({
    required BuildContext context,
    required AppItem app,
    required bool isRestricted,
    required bool isDark,
    required Color primaryColor,
    required VoidCallback onTap,
    required VoidCallback onTapEject,
  }) {
    final theme = Theme.of(context);

    final cardContent = PressableScale(
      onTap: onTap,
      pressedScale: 0.94,
      child: Container(
        width: 88, // Expressive squircle tile
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF18181A) : const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Hug content
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Prominent unboxed authentic app icon
                SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: app.buildLogo(size: 38, isDark: isDark),
                  ),
                ),
                if (isRestricted)
                  Positioned(
                    top: -3,
                    right: -5,
                    child: Semantics(
                      button: true,
                      label: 'Hapus batas ${app.name}',
                      child: GestureDetector(
                        onTap: onTapEject,
                        child: Container(
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            color: isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
                            size: 9,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              app.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              app.formattedUsage,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );

    // Draggable wrapper with enlarged feedback logo
    return Draggable<String>(
      data: app.id,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.08,
          child: Container(
            width: 82,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.6 : 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                app.buildLogo(size: 40, isDark: isDark),
                const SizedBox(height: 4),
                Text(
                  app.name,
                  maxLines: 1,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.15,
        child: cardContent,
      ),
      child: cardContent,
    );
  }
}

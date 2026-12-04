import 'package:flutter/material.dart';

class CustomHeader extends StatelessWidget {
  final String title;

  const CustomHeader({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            isDark ? 'assets/icons/lifelit_white.png' : 'assets/icons/lifelit_black.png',
            width: 26,
            height: 26,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.displayMedium?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.1,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FeatherScrollWrapper extends StatelessWidget {
  final Widget child;

  const FeatherScrollWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF000000) : const Color(0xFFF8F9FA);

    return Stack(
      children: [
        // Native rock-solid scrollable child without shader repaint overhead
        Positioned.fill(child: child),

        // Feather gradient overlay at the top: content gracefully fades underneath
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 22,
          child: RepaintBoundary(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      bgColor,
                      bgColor.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

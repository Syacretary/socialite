import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/achievement_item.dart';
import '../services/feature_block_service.dart';
import 'app_management_provider.dart';
import 'settings_provider.dart';

class AchievementProvider extends ChangeNotifier {
  final Set<String> _unlockedIds = {};
  final Set<String> _notifiedIds = {};
  int? _allFeaturesLockedSinceMs;
  int _mindfulTriggerCount = 0;
  String _lastSocialOpenDate = '';
  String _firstTrackedDate = '';
  String _todayDate = '';
  bool _loaded = false;

  List<AchievementItem> _items = const [];

  List<AchievementItem> get items => _items;

  /// Sorts achievements:
  /// 1. In-progress (> 0% and not unlocked) sorted by highest percentage first.
  /// 2. Unlocked (100%) sorted alphabetically by title.
  /// 3. Zero progress (0%) sorted alphabetically by title.
  List<AchievementItem> sortedItems(String lang) {
    final copy = List<AchievementItem>.from(_items);
    copy.sort((a, b) {
      int groupOf(AchievementItem item) {
        if (!item.isUnlocked && item.ratio > 0.0) return 0; // Active progress
        if (item.isUnlocked) return 1; // Completed
        return 2; // Zero progress
      }

      final ga = groupOf(a);
      final gb = groupOf(b);
      if (ga != gb) return ga.compareTo(gb);

      if (ga == 0) {
        final cmp = b.ratio.compareTo(a.ratio);
        if (cmp != 0) return cmp;
      }
      return a.title(lang).toLowerCase().compareTo(b.title(lang).toLowerCase());
    });
    return copy;
  }
  int get unlockedCount => _items.where((e) => e.isUnlocked).length;
  int get totalCount => _items.length;
  double get overallProgress =>
      totalCount == 0 ? 0.0 : (unlockedCount / totalCount).clamp(0.0, 1.0);

  Future<void> refresh(
    AppManagementProvider appsProvider,
    SettingsProvider settingsProvider,
  ) async {
    if (!_loaded) {
      await _loadPersistedState();
      _loaded = true;
    }

    final stats = await FeatureBlockService.getAchievementStats();
    _mindfulTriggerCount = (stats['mindfulTriggerCount'] as int?) ?? _mindfulTriggerCount;
    _lastSocialOpenDate = (stats['lastSocialOpenDate'] as String?) ?? _lastSocialOpenDate;
    _firstTrackedDate = (stats['firstTrackedDate'] as String?) ?? _firstTrackedDate;
    _todayDate = (stats['today'] as String?) ?? _todayStr();

    _evaluateAll(appsProvider, settingsProvider);
    _notifyHeavyUnlocks(settingsProvider.languageCode);
    await _savePersistedState();
    notifyListeners();
  }

  void evaluateSync(
    AppManagementProvider appsProvider,
    SettingsProvider settingsProvider,
  ) {
    if (_todayDate.isEmpty) {
      _todayDate = _todayStr();
    }
    _evaluateAll(appsProvider, settingsProvider);
    _notifyHeavyUnlocks(settingsProvider.languageCode);
    _savePersistedState();
    notifyListeners();
  }

  void _notifyHeavyUnlocks(String lang) {
    for (final item in _items) {
      if (item.isHeavy && item.isUnlocked && !_notifiedIds.contains(item.id)) {
        _notifiedIds.add(item.id);
        final prefix = lang == 'en' ? 'Achievement Unlocked: ' : 'Pencapaian Terbuka: ';
        FeatureBlockService.showAchievementNotification(
          title: '$prefix${item.title(lang)}',
          body: item.description(lang),
        );
      }
    }
  }

  String _todayStr() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  void _evaluateAll(
    AppManagementProvider appsProvider,
    SettingsProvider settingsProvider,
  ) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final today = _todayDate.isNotEmpty ? _todayDate : _todayStr();

    // 1. "Hari yang sunyi ya?" — 1 full day without opening any social media
    bool quietDayUnlocked = _unlockedIds.contains('quiet_day');
    int quietDayHours = 0;
    if (!quietDayUnlocked) {
      final hasCompletedPriorDay =
          _firstTrackedDate.isNotEmpty && _firstTrackedDate.compareTo(today) < 0;
      final openedYesterdayOrToday =
          _lastSocialOpenDate == today || _lastSocialOpenDate == _yesterdayStr(today);
      if (hasCompletedPriorDay && !openedYesterdayOrToday) {
        quietDayUnlocked = true;
        _unlockedIds.add('quiet_day');
      } else if (_lastSocialOpenDate != today) {
        // Live progress for today while social media hasn't been opened yet
        quietDayHours = DateTime.now().hour.clamp(0, 23);
      }
    } else {
      quietDayHours = 24;
    }

    // 2. "Zaman Dahulu..." — 1 full day with ALL feature blocks enabled across all installed block-capable apps
    bool oldDaysUnlocked = _unlockedIds.contains('old_days');
    int oldDaysHours = 0;
    final blockCapableApps =
        appsProvider.allApps.where((a) => a.hasFeatureBlocks).toList();
    final allFeaturesBlocked = blockCapableApps.isNotEmpty &&
        blockCapableApps.every((app) => app.featureBlocks.every((f) => f.isBlocked));

    if (!oldDaysUnlocked) {
      if (allFeaturesBlocked) {
        _allFeaturesLockedSinceMs ??= nowMs;
        final elapsedHours =
            ((nowMs - _allFeaturesLockedSinceMs!) / (1000 * 60 * 60)).floor();
        oldDaysHours = elapsedHours.clamp(0, 24);
        if (elapsedHours >= 24) {
          oldDaysUnlocked = true;
          _unlockedIds.add('old_days');
        }
      } else {
        _allFeaturesLockedSinceMs = null;
        oldDaysHours = 0;
      }
    } else {
      oldDaysHours = 24;
    }

    // 3. "Tarik Garis Batas" — Restrict at least 1 app
    final restrictedCount = appsProvider.restrictedApps.length;
    final firstBoundaryUnlocked =
        _unlockedIds.contains('first_boundary') || restrictedCount >= 1;
    if (firstBoundaryUnlocked) _unlockedIds.add('first_boundary');

    // 4. "Minimalis Digital" — Have >= 5 feature block rules active simultaneously
    int activeBlockRules = 0;
    for (final app in blockCapableApps) {
      activeBlockRules += app.featureBlocks.where((f) => f.isBlocked).length;
    }
    final minimalistUnlocked =
        _unlockedIds.contains('digital_minimalist') || activeBlockRules >= 5;
    if (minimalistUnlocked) _unlockedIds.add('digital_minimalist');

    // 5. "Rem Mendadak" — 10 MindfulShake interventions
    final impulseUnlocked =
        _unlockedIds.contains('impulse_breaker') || _mindfulTriggerCount >= 10;
    if (impulseUnlocked) _unlockedIds.add('impulse_breaker');

    // 6. "Tahan Banting" — 50 MindfulShake interventions
    final ironWillUnlocked =
        _unlockedIds.contains('iron_will') || _mindfulTriggerCount >= 50;
    if (ironWillUnlocked) _unlockedIds.add('iron_will');

    // 7. "Siap Tempur" — All 3 core permissions active
    int permsCount = 0;
    if (settingsProvider.accessibilityPermissionGranted) permsCount++;
    if (settingsProvider.overlayPermissionGranted) permsCount++;
    if (settingsProvider.usagePermissionGranted) permsCount++;
    final guardianUnlocked =
        _unlockedIds.contains('guardian_setup') || permsCount >= 3;
    if (guardianUnlocked) _unlockedIds.add('guardian_setup');

    // 8. "Master Ketenangan" — Unlock 5 other achievements
    final otherUnlockedCount = _unlockedIds.where((id) => id != 'zen_master').length;
    final zenMasterUnlocked =
        _unlockedIds.contains('zen_master') || otherUnlockedCount >= 5;
    if (zenMasterUnlocked) _unlockedIds.add('zen_master');

    _items = [
      AchievementItem(
        id: 'quiet_day',
        titleId: 'Hari yang sunyi ya?',
        titleEn: 'Quiet Day, huh?',
        descriptionId: 'Satu hari penuh tanpa membuka aplikasi sosial media sama sekali.',
        descriptionEn: 'A full day without opening any social media app at all.',
        icon: Icons.nights_stay_rounded,
        accentColor: const Color(0xFF38BDF8),
        currentProgress: quietDayUnlocked ? 24 : quietDayHours,
        targetProgress: 24,
        unitSuffixId: 'jam',
        unitSuffixEn: 'h',
        isUnlocked: quietDayUnlocked,
      ),
      AchievementItem(
        id: 'old_days',
        titleId: 'Zaman Dahulu...',
        titleEn: 'Old Days...',
        descriptionId:
            'Bertahan 1 hari penuh dengan semua fitur blokir aktif di tiap app terinstal.',
        descriptionEn:
            'Survive 1 full day with every feature block active across all installed apps.',
        icon: Icons.hourglass_full_rounded,
        accentColor: const Color(0xFFF59E0B),
        currentProgress: oldDaysUnlocked ? 24 : oldDaysHours,
        targetProgress: 24,
        unitSuffixId: 'jam',
        unitSuffixEn: 'h',
        isUnlocked: oldDaysUnlocked,
      ),
      AchievementItem(
        id: 'first_boundary',
        titleId: 'Tarik Garis Batas',
        titleEn: 'Drawing the Line',
        descriptionId: 'Masukkan minimal 1 aplikasi ke dalam Zona Batas.',
        descriptionEn: 'Place at least 1 social media app into the Restricted Zone.',
        icon: Icons.shield_rounded,
        accentColor: const Color(0xFF10B981),
        currentProgress: restrictedCount,
        targetProgress: 1,
        unitSuffixId: 'app',
        unitSuffixEn: 'app',
        isUnlocked: firstBoundaryUnlocked,
        isHeavy: false,
      ),
      AchievementItem(
        id: 'digital_minimalist',
        titleId: 'Minimalis Digital',
        titleEn: 'Digital Minimalist',
        descriptionId: 'Aktifkan minimal 5 aturan blokir fitur secara bersamaan.',
        descriptionEn: 'Keep at least 5 feature block rules enabled at the same time.',
        icon: Icons.auto_awesome_rounded,
        accentColor: const Color(0xFFA855F7),
        currentProgress: activeBlockRules,
        targetProgress: 5,
        unitSuffixId: 'fitur',
        unitSuffixEn: 'rules',
        isUnlocked: minimalistUnlocked,
        isHeavy: false,
      ),
      AchievementItem(
        id: 'impulse_breaker',
        titleId: 'Rem Mendadak',
        titleEn: 'Impulse Breaker',
        descriptionId:
            'Ditahan MindfulShake saat hampir terjebak Shorts, Reels, atau FYP sebanyak 10x.',
        descriptionEn:
            'Caught by MindfulShake before falling into Shorts, Reels, or FYP 10 times.',
        icon: Icons.bolt_rounded,
        accentColor: const Color(0xFFEC4899),
        currentProgress: _mindfulTriggerCount,
        targetProgress: 10,
        unitSuffixId: 'kali',
        unitSuffixEn: 'x',
        isUnlocked: impulseUnlocked,
      ),
      AchievementItem(
        id: 'iron_will',
        titleId: 'Tahan Banting',
        titleEn: 'Iron Will',
        descriptionId: 'Melewati 50 kali intervensi pengalihan konten adiktif.',
        descriptionEn: 'Overcome 50 addictive content redirect interventions.',
        icon: Icons.fitness_center_rounded,
        accentColor: const Color(0xFFEF4444),
        currentProgress: _mindfulTriggerCount,
        targetProgress: 50,
        unitSuffixId: 'kali',
        unitSuffixEn: 'x',
        isUnlocked: ironWillUnlocked,
      ),
      AchievementItem(
        id: 'guardian_setup',
        titleId: 'Siap Tempur',
        titleEn: 'Battle Ready',
        descriptionId: 'Aktifkan seluruh izin penting Lifelit agar proteksi maksimal.',
        descriptionEn: 'Grant all 3 core Lifelit permissions for full protection.',
        icon: Icons.verified_user_rounded,
        accentColor: const Color(0xFF14B8A6),
        currentProgress: permsCount,
        targetProgress: 3,
        unitSuffixId: 'izin',
        unitSuffixEn: 'perms',
        isUnlocked: guardianUnlocked,
        isHeavy: false,
      ),
      AchievementItem(
        id: 'zen_master',
        titleId: 'Master Ketenangan',
        titleEn: 'Zen Master',
        descriptionId: 'Buka 5 pencapaian lainnya untuk membuktikan kendali fokusmu.',
        descriptionEn: 'Unlock 5 other achievements to prove mastery over your focus.',
        icon: Icons.workspace_premium_rounded,
        accentColor: const Color(0xFFEAB308),
        currentProgress: otherUnlockedCount,
        targetProgress: 5,
        unitSuffixId: 'lencana',
        unitSuffixEn: 'badges',
        isUnlocked: zenMasterUnlocked,
      ),
    ];
  }

  String _yesterdayStr(String todayStr) {
    try {
      final dt = DateTime.parse(todayStr).subtract(const Duration(days: 1));
      final m = dt.month.toString().padLeft(2, '0');
      final d = dt.day.toString().padLeft(2, '0');
      return '${dt.year}-$m-$d';
    } catch (_) {
      return '';
    }
  }

  Future<void> _loadPersistedState() async {
    try {
      final raw = await FeatureBlockService.loadAchievementsState();
      if (raw == null || raw.isEmpty) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final list = (data['unlockedIds'] as List<dynamic>?) ?? [];
      _unlockedIds
        ..clear()
        ..addAll(list.map((e) => e.toString()));
      final notified = (data['notifiedIds'] as List<dynamic>?) ?? [];
      _notifiedIds
        ..clear()
        ..addAll(notified.map((e) => e.toString()));
      _allFeaturesLockedSinceMs = data['allFeaturesLockedSinceMs'] as int?;
    } catch (_) {}
  }

  Future<void> _savePersistedState() async {
    try {
      final payload = jsonEncode({
        'unlockedIds': _unlockedIds.toList(),
        'notifiedIds': _notifiedIds.toList(),
        'allFeaturesLockedSinceMs': _allFeaturesLockedSinceMs,
      });
      await FeatureBlockService.saveAchievementsState(payload);
    } catch (_) {}
  }
}

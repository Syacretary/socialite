# Graph Report - Socialite  (2026-11-27)

## Corpus Check
- Corpus is ~32,284 words - fits in a single context window. You may not need a graph.

## Summary
- 810 nodes · 1408 edges · 52 communities (41 shown, 11 thin omitted)
- Extraction: 98% EXTRACTED · 2% INFERRED · 0% AMBIGUOUS · INFERRED: 34 edges (avg confidence: 0.81)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Instagram Navigation
- Native Enforcement Service
- Overlay Interventions
- Module any
- TikTok Navigation
- Platform Feature Handlers
- Module flpluginregistry
- App Management State
- App Management Models
- Permission Management
- Main Navigation Shell
- Module icondata
- Usage Management
- Module core_motion_pressable_scale_dart
- Module hittestbehavior
- Module pubspec
- Module android_app_src_main_kotlin_com_syacretary_lifelit_lifelitacces
- Module color
- Module animation
- Native Platform Channel
- Windows Entry Point
- Module lib_core_localization_app_localizations
- Module rect
- Module dwmapi
- App Settings Screens
- Module web_manifest
- Module flutterviewcontroller
- Theme Palette
- Module optional
- Module package_flutter_test_flutter_test_dart
- Module windows_runner_win32_window_cpp_hwnd
- Module analysis_options
- Usage Permissions
- Reusable UI Animations
- Module plugin_registry
- Module windows_runner_win32_window_cpp_wchar_t
- Product Capabilities
- Module lib_views_widgets_custom_app_bar
- Module lib_models_screentime_data
- Module windows_runner_win32_window_win32window_point
- Module windows_runner_win32_window_win32window_size
- Android Brand Assets
- Cross Platform Icons
- Linux Runner Build
- Windows Runner Build
- Module assets_icons_facebook_social_platform_icon
- Module web_index_lifelit_web_shell

## God Nodes (most connected - your core abstractions)
1. `LifelitAccessibilityService` - 47 edges
2. `LifelitOverlayManager` - 43 edges
3. `Win32Window` - 27 edges
4. `SettingsProvider` - 23 edges
5. `TikTokNavigation` - 17 edges
6. `InstagramNavigation` - 15 edges
7. `YouTubeHandler` - 15 edges
8. `AppFeatureHandler` - 14 edges
9. `AppManagementProvider` - 14 edges
10. `AccessibilityUtils` - 13 edges

## Surprising Connections (you probably didn't know these)
- `iOS App Icon` --semantically_similar_to--> `macOS App Icon`  [INFERRED] [semantically similar]
  ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png → macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png
- `iOS App Icon` --semantically_similar_to--> `Web App Icon`  [INFERRED] [semantically similar]
  ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png → web/icons/Icon-512.png
- `Lifelit app brand mark` --conceptually_related_to--> `Lifelit Android notification mark`  [INFERRED]
  assets/icon-app.png → android/app/src/main/res/drawable/ic_notification.png
- `Lifelit app brand mark` --conceptually_related_to--> `Lifelit Android launcher icon`  [INFERRED]
  assets/icon-app.png → android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Flutter Desktop Runner Builds** — linux_cmakelists_linux_runner_build, linux_runner_cmakelists_linux_executable, windows_cmakelists_windows_runner_build, windows_runner_cmakelists_windows_executable [EXTRACTED 1.00]
- **Cross-platform App Identity** — ios_runner_assets_xcassets_appicon_appiconset_icon_app_1024x1024_1x_app_icon, macos_runner_assets_xcassets_appicon_appiconset_app_icon_1024_app_icon, web_icons_icon_512_app_icon [INFERRED 0.95]

## Communities (52 total, 11 thin omitted)

### Community 0 - "Instagram Navigation"
Cohesion: 0.07
Nodes (13): AccessibilityUtils, InstagramHandler, InstagramHomeFeature, InstagramNavigation, InstagramTab, DM, HOME, PROFILE (+5 more)

### Community 1 - "Native Enforcement Service"
Cohesion: 0.07
Nodes (3): LifelitAccessibilityService, BroadcastReceiver, NativeAppLimit

### Community 2 - "Overlay Interventions"
Cohesion: 0.07
Nodes (9): FeedBounds, InstagramFeedsFeature, TikTokExploreFeature, Runnable, LifelitOverlayManager, LimitInterventionMode, BLOCK, NOTIFY (+1 more)

### Community 3 - "Module any"
Cohesion: 0.06
Nodes (13): Cocoa, Flutter, FlutterMacOS, Foundation, AppDelegate, SceneDelegate, RunnerTests, RegisterGeneratedPlugins() (+5 more)

### Community 4 - "TikTok Navigation"
Cohesion: 0.14
Nodes (9): TikTokHandler, TikTokNavigation, TikTokTab, CREATE, FRIENDS, HOME, INBOX, PROFILE (+1 more)

### Community 5 - "Platform Feature Handlers"
Cohesion: 0.17
Nodes (3): AppFeatureHandler, TwitterHandler, YouTubeHandler

### Community 6 - "Module flpluginregistry"
Cohesion: 0.09
Nodes (14): fl_register_plugins(), main(), first_frame_cb(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line() (+6 more)

### Community 7 - "App Management State"
Cohesion: 0.07
Nodes (24): _apps, availableApps, checkInstalledApps, _configLoaded, getAppById, _hasCheckedInstalledApps, incrementUsage, _installedChecked (+16 more)

### Community 8 - "App Management Models"
Cohesion: 0.08
Nodes (24): actionOnLimit, AppFeatureBlock, appHasFeatureBlocks, AppItem, brandColor, buildLogo, category, copyWith (+16 more)

### Community 9 - "Permission Management"
Cohesion: 0.09
Nodes (18): _accessibilityPermissionGranted, _batteryOptimizationIgnored, _languageCode, _notificationPermissionGranted, _overlayPermissionGranted, refreshPermissions, requestAccessibilityPermission, requestBatteryOptimization (+10 more)

### Community 10 - "Main Navigation Shell"
Cohesion: 0.10
Nodes (12): _buildNavItem, createState, _currentIndex, dispose, _fromIndex, MainScaffold, _MainScaffoldState, _navController (+4 more)

### Community 11 - "Module icondata"
Cohesion: 0.10
Nodes (20): LimitAction, action, _ActionOption, _activeTab, appId, AppManagementDrawer, _AppManagementDrawerState, build (+12 more)

### Community 12 - "Usage Management"
Cohesion: 0.15
Nodes (13): AppManagementProvider, ScreentimeProvider, didChangeAppLifecycleState, initState, _buildAvailableZone, _buildDraggableAppCard, _buildRestrictedZone, build (+5 more)

### Community 13 - "Module core_motion_pressable_scale_dart"
Cohesion: 0.12
Nodes (9): getScrollPhysics, LifelitScrollBehavior, main, _buildAboutSection, _buildChoiceChip, _buildLanguageSection, _buildPermissionsSection, _buildPermissionTile (+1 more)

### Community 14 - "Module hittestbehavior"
Cohesion: 0.11
Nodes (16): behavior, build, child, _controller, createState, dispose, duration, enableHaptic (+8 more)

### Community 15 - "Module pubspec"
Cohesion: 0.11
Nodes (18): dependencies, flutter, google_fonts, provider, description, dev_dependencies, flutter_lints, flutter_test (+10 more)

### Community 17 - "Module color"
Cohesion: 0.12
Nodes (14): activeColor, build, _controller, createState, didUpdateWidget, dispose, _handleTap, inactiveColor (+6 more)

### Community 18 - "Module animation"
Cohesion: 0.12
Nodes (11): build, child, _controller, createState, dispose, index, initState, offset (+3 more)

### Community 19 - "Native Platform Channel"
Cohesion: 0.12
Nodes (14): _channel, FeatureBlockService, getInstalledPackages, isAccessibilityGranted, isBatteryOptimizationIgnored, isOverlayGranted, isUsageStatsGranted, loadAppConfig (+6 more)

### Community 20 - "Windows Entry Point"
Cohesion: 0.18
Nodes (4): wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16()

### Community 21 - "Module lib_core_localization_app_localizations"
Cohesion: 0.15
Nodes (8): AppLocalizations, languageCode, of, instance, LimitEnforcementService, resetDailyTriggered, start, stop

### Community 22 - "Module rect"
Cohesion: 0.17
Nodes (6): Win32Window::Destroy(), Win32Window::GetClientArea(), Win32Window, child_content_, quit_on_close_, window_handle_

### Community 23 - "Module dwmapi"
Cohesion: 0.21
Nodes (4): Win32Window::Show(), EnableNonClientDpiScaling, Scale(), Win32Window::Win32Window()

### Community 24 - "App Settings Screens"
Cohesion: 0.20
Nodes (11): build, LifelitApp, SettingsProvider, build, build, ManageAppScreen, build, SettingsScreen (+3 more)

### Community 26 - "Module web_manifest"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 27 - "Module flutterviewcontroller"
Cohesion: 0.20
Nodes (5): FlutterWindow::OnDestroy(), FlutterWindow, flutter_controller_, project_, Win32Window::OnDestroy()

### Community 28 - "Theme Palette"
Cohesion: 0.20
Nodes (7): amoledBlack, AppTheme, darkMuted, lightMuted, milkWhite, pureBlack, pureWhite

### Community 32 - "Module analysis_options"
Cohesion: 0.22
Nodes (8): analyzer, exclude, include, linter, rules, avoid_print, prefer_const_constructors, prefer_const_literals_to_create_immutables

### Community 33 - "Usage Permissions"
Cohesion: 0.22
Nodes (5): calculateTotalUsageMinutes, formatMinutes, grantUsagePermission, _hasUsagePermission, toggleUsagePermission

### Community 34 - "Reusable UI Animations"
Cohesion: 0.33
Nodes (6): PressableScale, _PressableScaleState, SmoothToggle, _SmoothToggleState, StaggeredEntrance, _StaggeredEntranceState

### Community 35 - "Module plugin_registry"
Cohesion: 0.25
Nodes (3): RegisterPlugins(), FlutterWindow::OnCreate(), Win32Window::OnCreate()

### Community 36 - "Module windows_runner_win32_window_cpp_wchar_t"
Cohesion: 0.25
Nodes (3): WindowClassRegistrar, class_registered_, instance_

### Community 37 - "Product Capabilities"
Cohesion: 0.29
Nodes (4): Manage App Restricted Zone, Screen Time Monitoring, Settings Preferences, Socialite Screen Time Boundary Manager

### Community 38 - "Module lib_views_widgets_custom_app_bar"
Cohesion: 0.33
Nodes (4): build, child, CustomHeader, title

### Community 39 - "Module lib_models_screentime_data"
Cohesion: 0.40
Nodes (4): DailyUsagePoint, dayName, ratioOfMax, totalMinutes

### Community 40 - "Module windows_runner_win32_window_win32window_point"
Cohesion: 0.50
Nodes (3): Point, x, y

### Community 41 - "Module windows_runner_win32_window_win32window_size"
Cohesion: 0.50
Nodes (3): Size, height, width

### Community 42 - "Android Brand Assets"
Cohesion: 0.67
Nodes (3): Lifelit Android notification mark, Lifelit Android launcher icon, Lifelit app brand mark

### Community 43 - "Cross Platform Icons"
Cohesion: 0.67
Nodes (3): iOS App Icon, macOS App Icon, Web App Icon

### Community 44 - "Linux Runner Build"
Cohesion: 0.67
Nodes (3): Linux Flutter Runner Build, Linux Flutter GTK Embedder, Linux Runner Executable

### Community 45 - "Windows Runner Build"
Cohesion: 0.67
Nodes (3): Windows Flutter Runner Build, Windows Flutter Windows Embedder, Windows Runner Executable

## Knowledge Gaps
- **229 isolated node(s):** `NOTIFY`, `POPUP`, `BLOCK`, `HOME`, `REELS` (+224 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 377 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `LifelitOverlayManager` connect `Overlay Interventions` to `Instagram Navigation`, `Native Enforcement Service`, `TikTok Navigation`, `Platform Feature Handlers`?**
  _High betweenness centrality (0.275) - this node is a cross-community bridge._
- **What connects `NOTIFY`, `POPUP`, `BLOCK` to the rest of the system?**
  _229 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Instagram Navigation` be split into smaller, more focused modules?**
  _Cohesion score 0.06874717322478517 - nodes in this community are weakly interconnected._
- **Why does `Win32Window` connect `Module rect` to `Module plugin_registry`, `Module windows_runner_win32_window_win32window_point`, `Module windows_runner_win32_window_win32window_size`, `Module dwmapi`, `Module dart_project`, `Module flutterviewcontroller`, `Module windows_runner_win32_window_cpp_hwnd`?**
  _High betweenness centrality (0.081) - this node is a cross-community bridge._
- **Should `Native Enforcement Service` be split into smaller, more focused modules?**
  _Cohesion score 0.07115384615384615 - nodes in this community are weakly interconnected._
- **Why does `LifelitAccessibilityService` connect `Native Enforcement Service` to `Module android_app_src_main_kotlin_com_syacretary_lifelit_lifelitacces`, `Overlay Interventions`, `Platform Feature Handlers`?**
  _High betweenness centrality (0.077) - this node is a cross-community bridge._
- **Should `Overlay Interventions` be split into smaller, more focused modules?**
  _Cohesion score 0.0707070707070707 - nodes in this community are weakly interconnected._
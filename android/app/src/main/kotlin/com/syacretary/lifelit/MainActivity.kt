package com.syacretary.lifelit

import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import android.text.TextUtils
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.syacretary.lifelit/features"
    private val PREFS_CONFIG = "lifelit_app_config"
    private val KEY_CONFIG = "app_configurations"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isAccessibilityGranted" -> {
                    result.success(isAccessibilityServiceEnabled())
                }
                "openAccessibilitySettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                "isOverlayGranted" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        result.success(Settings.canDrawOverlays(this))
                    } else {
                        result.success(true)
                    }
                }
                "openOverlaySettings" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            ).apply {
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(intent)
                            result.success(true)
                        } else {
                            result.success(true)
                        }
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                "isUsageStatsGranted" -> {
                    result.success(isUsageStatsGranted())
                }
                "openUsageStatsSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                "isBatteryOptimizationIgnored" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                        result.success(pm.isIgnoringBatteryOptimizations(packageName))
                    } else {
                        result.success(true)
                    }
                }
                "requestIgnoreBatteryOptimization" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        try {
                            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                                data = Uri.parse("package:$packageName")
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            try {
                                val fallback = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).apply {
                                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                                }
                                startActivity(fallback)
                                result.success(true)
                            } catch (ex: Exception) {
                                result.error("ERROR", ex.message, null)
                            }
                        }
                    } else {
                        result.success(true)
                    }
                }
                "saveAppConfig" -> {
                    try {
                        val configJson = call.argument<String>("config") ?: ""
                        val prefs = getSharedPreferences(PREFS_CONFIG, Context.MODE_PRIVATE)
                        prefs.edit().putString(KEY_CONFIG, configJson).apply()
                        LifelitAccessibilityService.loadLimitsFromPrefs(this)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                "loadAppConfig" -> {
                    try {
                        val prefs = getSharedPreferences(PREFS_CONFIG, Context.MODE_PRIVATE)
                        val configJson = prefs.getString(KEY_CONFIG, null)
                        result.success(configJson)
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                "syncFeatureRules" -> {
                    try {
                        @Suppress("UNCHECKED_CAST")
                        val rules = call.arguments as? Map<String, List<String>> ?: emptyMap()
                        LifelitAccessibilityService.syncRules(this, rules)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                "getInstalledPackages" -> {
                    try {
                        @Suppress("UNCHECKED_CAST")
                        val candidates = call.argument<List<String>>("packages") ?: emptyList()
                        val installed = mutableListOf<String>()
                        val pm = packageManager
                        for (pkg in candidates) {
                            try {
                                pm.getPackageInfo(pkg, 0)
                                installed.add(pkg)
                            } catch (e: Exception) {
                                // Specific alias check (e.g. TikTok international vs SEA package)
                                if (pkg == "com.zhiliaoapp.musically") {
                                    try {
                                        pm.getPackageInfo("com.ss.android.ugc.trill", 0)
                                        installed.add(pkg)
                                    } catch (_: Exception) {}
                                }
                            }
                        }
                        result.success(installed)
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                "getAchievementStats" -> {
                    try {
                        val prefs = getSharedPreferences("lifelit_achievements", Context.MODE_PRIVATE)
                        val today = java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.US)
                            .format(java.util.Date())
                        var firstDate = prefs.getString("first_tracked_date", null)
                        if (firstDate.isNullOrEmpty()) {
                            firstDate = today
                            prefs.edit().putString("first_tracked_date", today).apply()
                        }
                        val lastSocialOpenDate = prefs.getString("last_social_open_date", "") ?: ""
                        val triggerCount = prefs.getInt("mindful_trigger_count", 0)
                        result.success(
                            mapOf(
                                "mindfulTriggerCount" to triggerCount,
                                "lastSocialOpenDate" to lastSocialOpenDate,
                                "firstTrackedDate" to firstDate,
                                "today" to today
                            )
                        )
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                "saveAchievementsState" -> {
                    try {
                        val jsonState = call.argument<String>("state") ?: ""
                        val prefs = getSharedPreferences("lifelit_achievements", Context.MODE_PRIVATE)
                        prefs.edit().putString("flutter_achievements_state", jsonState).apply()
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                "loadAchievementsState" -> {
                    try {
                        val prefs = getSharedPreferences("lifelit_achievements", Context.MODE_PRIVATE)
                        result.success(prefs.getString("flutter_achievements_state", null))
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                "showAchievementNotification" -> {
                    try {
                        val title = call.argument<String>("title") ?: "Pencapaian Baru!"
                        val body = call.argument<String>("body") ?: ""
                        sendAchievementNotification(title, body)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        if (LifelitAccessibilityService.isServiceRunning()) return true

        val expectedComponentName = "$packageName/${LifelitAccessibilityService::class.java.canonicalName}"
        val enabledServicesSetting = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false

        val colonSplitter = TextUtils.SimpleStringSplitter(':')
        colonSplitter.setString(enabledServicesSetting)

        while (colonSplitter.hasNext()) {
            val componentName = colonSplitter.next()
            if (componentName.equals(expectedComponentName, ignoreCase = true) ||
                componentName.contains("LifelitAccessibilityService", ignoreCase = true)) {
                return true
            }
        }
        return false
    }

    private fun isUsageStatsGranted(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun sendAchievementNotification(title: String, body: String) {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as? android.app.NotificationManager ?: return
        val channelId = "lifelit_achievement_channel"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = android.app.NotificationChannel(
                channelId,
                "Pencapaian Fokus",
                android.app.NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Notifikasi saat kamu membuka pencapaian penting di Lifelit"
            }
            nm.createNotificationChannel(channel)
        }

        val iconResId = resources.getIdentifier("ic_notification", "drawable", packageName).let {
            if (it != 0) it else android.R.drawable.star_big_on
        }

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            android.app.Notification.Builder(this, channelId)
        } else {
            @Suppress("DEPRECATION")
            android.app.Notification.Builder(this)
        }

        val notification = builder
            .setSmallIcon(iconResId)
            .setContentTitle(title)
            .setContentText(body)
            .setAutoCancel(true)
            .build()

        nm.notify((System.currentTimeMillis() % 100000).toInt(), notification)
    }
}

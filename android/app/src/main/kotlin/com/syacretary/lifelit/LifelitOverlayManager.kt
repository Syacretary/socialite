package com.syacretary.lifelit

import android.animation.AnimatorSet
import android.animation.ObjectAnimator
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.PixelFormat
import android.graphics.RectF
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.text.TextUtils
import android.view.Gravity
import android.view.HapticFeedbackConstants
import android.view.View
import android.view.WindowManager
import android.view.animation.AccelerateInterpolator
import android.view.animation.DecelerateInterpolator
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import kotlin.math.roundToInt

/**
 * How the time-limit intervention should be presented over the restricted app.
 */
enum class LimitInterventionMode {
    /** Small, non-blocking heads-up banner at the top of the screen. */
    NOTIFY,

    /** Centered, dismissible intervention dialog over the restricted app. */
    POPUP,

    /** Full-screen blocker that stays until the user leaves the app. */
    BLOCK
}

/**
 * Manages adaptive feed-masking overlay views over restricted app areas.
 *
 * Adaptive Positioning Architecture:
 * - Dynamic Bounds: Accepts exact pixel coordinates (customTopPx, customHeightPx)
 *   measured dynamically from AccessibilityNodeInfo (e.g. bottom of toolbar down to
 *   top of pivot_bar).
 * - Leaves top search bar / header and bottom navigation bar completely uncovered
 *   so 100% of touches reach the underlying app natively.
 *
 * It also renders the native time-limit intervention windows (banner, popup, and
 * full-screen blocker) using TYPE_ACCESSIBILITY_OVERLAY so they appear on top of
 * the specific social media app instead of only inside Lifelit.
 */
class LifelitOverlayManager(private val context: Context) {

    private val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val handler = Handler(Looper.getMainLooper())

    // ── Feed mask overlay ────────────────────────────────────────────────
    private var overlayView: View? = null
    private var currentParams: WindowManager.LayoutParams? = null
    private var isOverlayShowing = false
    private var currentActiveApp: String? = null

    // ── Time-limit intervention overlay ──────────────────────────────────
    private var interventionView: View? = null
    private var interventionParams: WindowManager.LayoutParams? = null
    private var interventionShowing = false
    private var interventionPackage: String? = null
    private var interventionMode: LimitInterventionMode? = null
    private var bannerHideRunnable: Runnable? = null

    // Default fallback passthrough heights in dp if node bounds are not yet computed
    private val DEFAULT_TOP_PASSTHROUGH_DP = 96   // Status bar (~40dp) + YouTube toolbar (~56dp)
    private val DEFAULT_BOT_PASSTHROUGH_DP = 56   // Bottom navigation bar (~56dp)

    private fun dp(value: Int): Int =
        (value * context.resources.displayMetrics.density).roundToInt()

    private fun accessibilityOverlayType(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_SYSTEM_ALERT
        }
    }

    private fun statusBarHeightPx(): Int {
        val resId = context.resources.getIdentifier("status_bar_height", "dimen", "android")
        return if (resId > 0) {
            context.resources.getDimensionPixelSize(resId)
        } else {
            dp(24)
        }
    }

    fun showFeedBlockOverlay(
        appName: String,
        title: String,
        subtitle: String,
        isDark: Boolean = true,
        customTopPx: Int? = null,
        customHeightPx: Int? = null
    ) {
        // Never stack a feed mask above an active intervention dialog. The dialog
        // owns the screen until the user dismisses it or leaves the app.
        if (interventionShowing && interventionMode != LimitInterventionMode.NOTIFY) {
            return
        }

        val dm = context.resources.displayMetrics
        val density = dm.density
        val screenHeight = dm.heightPixels

        val topMargin = customTopPx ?: (DEFAULT_TOP_PASSTHROUGH_DP * density).toInt()
        val overlayHeight = customHeightPx ?: (screenHeight - topMargin - (DEFAULT_BOT_PASSTHROUGH_DP * density).toInt()).coerceAtLeast((100 * density).toInt())

        // If overlay is already showing for this app, update its layout bounds dynamically if needed
        if (isOverlayShowing && currentActiveApp == appName && overlayView != null && currentParams != null) {
            val params = currentParams!!
            if (params.y != topMargin || params.height != overlayHeight) {
                params.y = topMargin
                params.height = overlayHeight
                try {
                    windowManager.updateViewLayout(overlayView, params)
                } catch (e: Exception) {
                    e.printStackTrace()
                }
            }
            return
        }

        hideFeedBlockOverlay()
        currentActiveApp = appName

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            overlayHeight,
            accessibilityOverlayType(),
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = 0
            y = topMargin
        }
        currentParams = params

        val bgColor = if (isDark) Color.parseColor("#0A0A0A") else Color.parseColor("#F5F5F7")
        val textColor = if (isDark) Color.parseColor("#FFFFFF") else Color.parseColor("#000000")
        val subColor = if (isDark) Color.parseColor("#888888") else Color.parseColor("#666666")
        val badgeColor = if (isDark) Color.parseColor("#555555") else Color.parseColor("#999999")

        val feedBlocker = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(bgColor)
            setPadding(
                (24 * density).toInt(), (20 * density).toInt(),
                (24 * density).toInt(), (20 * density).toInt()
            )
            isClickable = true // Absorb touches in the feed area

            // Lifelit Brand Emblem
            val iconResId = context.resources.getIdentifier("ic_notification", "drawable", context.packageName)
            if (iconResId != 0) {
                addView(android.widget.ImageView(context).apply {
                    setImageResource(iconResId)
                    val iconSize = (32 * density).toInt()
                    layoutParams = LinearLayout.LayoutParams(iconSize, iconSize).apply {
                        gravity = Gravity.CENTER
                        bottomMargin = (12 * density).toInt()
                    }
                    if (!isDark) {
                        setColorFilter(Color.parseColor("#111111"))
                    }
                })
            }

            // Title
            addView(TextView(context).apply {
                text = title
                setTextColor(textColor)
                textSize = 17f
                typeface = Typeface.DEFAULT_BOLD
                gravity = Gravity.CENTER
            })

            // Subtitle
            addView(TextView(context).apply {
                text = subtitle
                setTextColor(subColor)
                textSize = 12f
                gravity = Gravity.CENTER
                setPadding(0, (8 * density).toInt(), 0, (14 * density).toInt())
            })

            // Badge
            addView(TextView(context).apply {
                text = "Lifelit • Search & Navbar Aktif"
                setTextColor(badgeColor)
                textSize = 10f
                gravity = Gravity.CENTER
            })
        }

        overlayView = feedBlocker

        try {
            windowManager.addView(feedBlocker, params)
            isOverlayShowing = true
        } catch (e: Exception) {
            e.printStackTrace()
            overlayView = null
            currentParams = null
            isOverlayShowing = false
        }
    }

    fun hideFeedBlockOverlay() {
        if (!isOverlayShowing || overlayView == null) return
        try {
            windowManager.removeView(overlayView)
        } catch (e: Exception) {
            e.printStackTrace()
        } finally {
            overlayView = null
            currentParams = null
            isOverlayShowing = false
            currentActiveApp = null
        }
    }

    // ══════════════════════════════════════════════════════════════════════
    // Time-limit intervention windows
    // ══════════════════════════════════════════════════════════════════════

    /**
     * Shows a native intervention window above the restricted app.
     *
     * @param appName   Human-readable label of the restricted app.
     * @param packageName Target app package, used to load its launcher icon.
     * @param title     Main headline.
     * @param message   Supporting copy.
     * @param mode      Banner, dismissible popup, or full-screen blocker.
     * @param onDismiss Invoked when the user dismisses a non-blocking intervention.
     * @param onOpenLifelit Invoked when the user taps "Kembali ke Lifelit" on a blocker.
     * @return true when the window was attached successfully.
     */
    fun showLimitIntervention(
        appName: String,
        packageName: String,
        title: String,
        message: String,
        mode: LimitInterventionMode,
        isDark: Boolean = true,
        onDismiss: (() -> Unit)? = null,
        onOpenLifelit: (() -> Unit)? = null
    ): Boolean {
        // Avoid rebuilding the same window on every accessibility event.
        if (interventionShowing && interventionPackage == packageName && interventionMode == mode) {
            return true
        }

        hideLimitIntervention()

        val isBanner = mode == LimitInterventionMode.NOTIFY
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            if (isBanner) WindowManager.LayoutParams.WRAP_CONTENT else WindowManager.LayoutParams.MATCH_PARENT,
            accessibilityOverlayType(),
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = if (isBanner) Gravity.TOP or Gravity.START else Gravity.CENTER
            x = 0
            y = if (isBanner) statusBarHeightPx() else 0
        }

        val view: View = if (isBanner) {
            buildNotificationBanner(appName, packageName, title, message, isDark) {
                hideLimitIntervention()
                onDismiss?.invoke()
            }
        } else {
            buildInterventionDialog(
                packageName = packageName,
                title = title,
                message = message,
                isBlock = mode == LimitInterventionMode.BLOCK,
                isDark = isDark,
                onDismiss = onDismiss,
                onOpenLifelit = onOpenLifelit
            )
        }

        interventionView = view
        interventionParams = params
        interventionPackage = packageName
        interventionMode = mode

        return try {
            windowManager.addView(view, params)
            interventionShowing = true

            if (isBanner) {
                val r = Runnable { hideLimitIntervention() }
                bannerHideRunnable = r
                handler.postDelayed(r, 5_000L)
            }
            true
        } catch (e: Exception) {
            e.printStackTrace()
            interventionView = null
            interventionParams = null
            interventionPackage = null
            interventionMode = null
            interventionShowing = false
            false
        }
    }

    fun hideLimitIntervention() {
        bannerHideRunnable?.let {
            handler.removeCallbacks(it)
            bannerHideRunnable = null
        }

        val view = interventionView
        if (view != null) {
            try {
                windowManager.removeView(view)
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }

        interventionView = null
        interventionParams = null
        interventionPackage = null
        interventionMode = null
        interventionShowing = false
    }

    // ── Mindful Trigger Alert (Exaggeration Shake + Anti-Spam + Graceful Exit) ──
    private var shakeAlertView: View? = null
    private var shakeAlertParams: WindowManager.LayoutParams? = null
    private var isShakeAlertShowing = false
    private var isShakeAlertDismissing = false
    private var shakeAlertDismissRunnable: Runnable? = null
    private var currentShakeAnimator: AnimatorSet? = null
    private var lastShakeAlertShownAt = 0L
    private var lastShakeAlertDismissedAt = 0L
    private var lastShakeBurstAt = 0L
    private var spamBurstCount = 0

    // 5-second warmup cooldown after opening a social media app so default
    // launch redirects (e.g. Home -> DM) do not immediately pop an alert.
    private var appSessionStartedAt = 0L
    private var appSessionPackage: String? = null

    private val APP_OPEN_WARMUP_MS = 5000L
    private val SHAKE_DISPLAY_DURATION_MS = 2300L
    private val SHAKE_REBURST_THROTTLE_MS = 850L
    private val POST_DISMISS_COOLDOWN_MS = 2600L
    private val SPAM_ESCALATION_COOLDOWN_MS = 4500L
    private val MAX_BURSTS_PER_ALERT = 2

    fun onAppSessionStarted(pkg: String) {
        if (pkg != appSessionPackage) {
            appSessionPackage = pkg
            appSessionStartedAt = System.currentTimeMillis()
        }
    }

    fun onAppSessionEnded() {
        appSessionPackage = null
        appSessionStartedAt = 0L
    }

    private fun incrementMindfulTriggerCount() {
        try {
            val prefs = context.getSharedPreferences("lifelit_achievements", Context.MODE_PRIVATE)
            val current = prefs.getInt("mindful_trigger_count", 0)
            prefs.edit().putInt("mindful_trigger_count", current + 1).apply()
        } catch (_: Exception) {}
    }

    /**
     * Shows a mindful pattern-interrupt overlay when the user triggers a blocked feature.
     *
     * Design principles applied:
     * - App-Open Warmup: 5s cooldown after opening an app before alerts can trigger
     * - Anti-Spam: throttles re-shakes while visible, caps bursts, and enforces post-dismiss cooldowns
     * - Exaggeration: dramatic shake-punch on entry snaps attention back
     * - Squash & Stretch: scale 0.86→1.05→1.0 reinforces physical impact
     * - Timing: snappy entry (180ms) and graceful GPU-layered exit (240ms)
     * - Touchable: user can tap the card to dismiss early (no visible close button)
     */
    fun showMindfulShakeAlert(
        @Suppress("UNUSED_PARAMETER") emoji: String = "",
        title: String = "Kamu membuka konten dibatasi",
        message: String = "Tarik napas sejenak. Kamu yang pegang kendali, bukan algoritma.",
        accentHex: String = "#E53935"
    ) {
        if (interventionShowing && interventionMode != LimitInterventionMode.NOTIFY) {
            return
        }

        val now = System.currentTimeMillis()

        // Wait 5 seconds after the user opens the social media app
        if (appSessionStartedAt > 0L && now - appSessionStartedAt < APP_OPEN_WARMUP_MS) {
            return
        }

        // Ignore triggers while the graceful exit animation is in progress
        if (isShakeAlertDismissing) {
            return
        }

        // If already visible, throttle re-shake bursts so rapid events never spam or stack
        if (isShakeAlertShowing && shakeAlertView != null) {
            if (now - lastShakeBurstAt >= SHAKE_REBURST_THROTTLE_MS && spamBurstCount < MAX_BURSTS_PER_ALERT) {
                lastShakeBurstAt = now
                spamBurstCount++
                shakeAlertView?.let { performExaggeratedShake(it, withHaptic = true) }
            }
            return
        }

        // Enforce post-dismiss cooldown (longer if user spammed or tapped to dismiss)
        val requiredCooldown = if (spamBurstCount >= MAX_BURSTS_PER_ALERT) {
            SPAM_ESCALATION_COOLDOWN_MS
        } else {
            POST_DISMISS_COOLDOWN_MS
        }
        if (now - lastShakeAlertDismissedAt < requiredCooldown) {
            return
        }

        spamBurstCount = 0
        lastShakeAlertShownAt = now
        lastShakeBurstAt = now

        hideMindfulShakeAlert(recordDismissTime = false)

        val alertCard = buildShakeAlertCard(title, message, accentHex)
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            accessibilityOverlayType(),
            // Touchable: FLAG_NOT_TOUCHABLE removed so user can tap-to-dismiss
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            x = 0
            y = statusBarHeightPx() + dp(10)
        }

        shakeAlertView = alertCard
        shakeAlertParams = params

        try {
            windowManager.addView(alertCard, params)
            isShakeAlertShowing = true
            isShakeAlertDismissing = false
            incrementMindfulTriggerCount()

            // Entry: GPU-layered fade + drop-in then exaggerated shake
            alertCard.alpha = 0f
            alertCard.translationY = -dp(16).toFloat()
            alertCard.scaleX = 0.94f
            alertCard.scaleY = 0.94f
            alertCard.animate()
                .alpha(1f)
                .translationY(0f)
                .scaleX(1f)
                .scaleY(1f)
                .setDuration(180L)
                .setInterpolator(DecelerateInterpolator(1.6f))
                .withLayer()
                .withEndAction {
                    if (isShakeAlertShowing && !isShakeAlertDismissing) {
                        performExaggeratedShake(alertCard, withHaptic = true)
                    }
                }
                .start()

            // Tap anywhere on card to dismiss early (triggers calm cooldown)
            alertCard.setOnClickListener {
                spamBurstCount = MAX_BURSTS_PER_ALERT
                hideMindfulShakeAlertWithAnimation()
            }

            // Auto-dismiss after SHAKE_DISPLAY_DURATION_MS
            val r = Runnable { hideMindfulShakeAlertWithAnimation() }
            shakeAlertDismissRunnable = r
            handler.postDelayed(r, SHAKE_DISPLAY_DURATION_MS)
        } catch (e: Exception) {
            e.printStackTrace()
            shakeAlertView = null
            shakeAlertParams = null
            isShakeAlertShowing = false
            isShakeAlertDismissing = false
        }
    }

    private fun performExaggeratedShake(view: View, withHaptic: Boolean) {
        currentShakeAnimator?.cancel()
        view.translationX = 0f
        view.scaleX = 1f
        view.scaleY = 1f

        // Squash & stretch scale punch: 0.86 → 1.05 → 0.99 → 1.0
        val sx = ObjectAnimator.ofFloat(view, "scaleX", 0.86f, 1.05f, 0.99f, 1.0f).apply {
            duration = 280L
            interpolator = DecelerateInterpolator(1.4f)
        }
        val sy = ObjectAnimator.ofFloat(view, "scaleY", 0.86f, 1.05f, 0.99f, 1.0f).apply {
            duration = 280L
            interpolator = DecelerateInterpolator(1.4f)
        }
        // Horizontal shake burst (Exaggeration principle)
        val shake = ObjectAnimator.ofFloat(
            view, "translationX",
            0f, -24f, 24f, -18f, 18f, -10f, 10f, -4f, 4f, 0f
        ).apply {
            duration = 400L
            interpolator = DecelerateInterpolator()
        }

        currentShakeAnimator = AnimatorSet().apply {
            playTogether(sx, sy, shake)
            start()
        }

        if (withHaptic) {
            try { view.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS) } catch (_: Exception) {}
        }
    }

    private fun hideMindfulShakeAlertWithAnimation() {
        if (isShakeAlertDismissing) return
        val view = shakeAlertView ?: return
        isShakeAlertDismissing = true
        view.isClickable = false

        shakeAlertDismissRunnable?.let {
            handler.removeCallbacks(it)
            shakeAlertDismissRunnable = null
        }
        currentShakeAnimator?.cancel()
        currentShakeAnimator = null
        view.animate().cancel()

        view.animate()
            .alpha(0f)
            .translationY(-dp(22).toFloat())
            .translationX(0f)
            .scaleX(0.92f)
            .scaleY(0.92f)
            .setDuration(240L)
            .setInterpolator(AccelerateInterpolator(1.25f))
            .withLayer()
            .withEndAction { hideMindfulShakeAlert(recordDismissTime = true) }
            .start()
    }

    fun hideMindfulShakeAlert(recordDismissTime: Boolean = true) {
        shakeAlertDismissRunnable?.let {
            handler.removeCallbacks(it)
            shakeAlertDismissRunnable = null
        }
        currentShakeAnimator?.cancel()
        currentShakeAnimator = null

        val view = shakeAlertView
        if (view != null) {
            view.animate().cancel()
            try { windowManager.removeView(view) } catch (e: Exception) { e.printStackTrace() }
        }
        shakeAlertView = null
        shakeAlertParams = null
        isShakeAlertShowing = false
        isShakeAlertDismissing = false
        if (recordDismissTime) {
            lastShakeAlertDismissedAt = System.currentTimeMillis()
        }
    }

    /**
     * Simple, clean minimalist vector art angry face drawn natively on Canvas
     * without any surrounding box or rounded-rectangle wrapper.
     */
    private inner class AngryFaceBadgeView(
        context: Context,
        private val accentColor: Int
    ) : View(context) {
        private val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = dp(2).toFloat() * 1.15f
            strokeCap = Paint.Cap.ROUND
            strokeJoin = Paint.Join.ROUND
            color = Color.WHITE
        }
        private val accentTintPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.FILL
            color = Color.argb(38, Color.red(accentColor), Color.green(accentColor), Color.blue(accentColor))
        }
        private val eyePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.FILL
            color = Color.WHITE
        }
        private val mouthRect = RectF()

        override fun onDraw(canvas: Canvas) {
            super.onDraw(canvas)
            val w = width.toFloat()
            val h = height.toFloat()
            val cx = w / 2f
            val cy = h / 2f
            val faceR = minOf(w, h) * 0.42f

            // Soft subtle inner tint + crisp vector circle face (no outer box)
            canvas.drawCircle(cx, cy, faceR, accentTintPaint)
            canvas.drawCircle(cx, cy, faceR, strokePaint)

            // Angry slanted eyebrows
            val browYTop = cy - faceR * 0.34f
            val browYInner = cy - faceR * 0.13f
            canvas.drawLine(cx - faceR * 0.50f, browYTop, cx - faceR * 0.16f, browYInner, strokePaint)
            canvas.drawLine(cx + faceR * 0.50f, browYTop, cx + faceR * 0.16f, browYInner, strokePaint)

            // Minimalist dot eyes
            val eyeY = cy + faceR * 0.05f
            val eyeOffsetX = faceR * 0.33f
            val eyeR = dp(1).toFloat() * 1.6f
            canvas.drawCircle(cx - eyeOffsetX, eyeY, eyeR, eyePaint)
            canvas.drawCircle(cx + eyeOffsetX, eyeY, eyeR, eyePaint)

            // Frown arc
            mouthRect.set(
                cx - faceR * 0.36f,
                cy + faceR * 0.28f,
                cx + faceR * 0.36f,
                cy + faceR * 0.76f
            )
            canvas.drawArc(mouthRect, 200f, 140f, false, strokePaint)
        }
    }

    private fun buildShakeAlertCard(
        title: String,
        message: String,
        accentHex: String
    ): View {
        val density = context.resources.displayMetrics.density
        val parsedAccent = try {
            Color.parseColor(accentHex)
        } catch (_: Exception) {
            Color.parseColor("#E53935")
        }

        // ── Outer wrapper (horizontal padding only) ────────────────────
        val root = FrameLayout(context).apply {
            setPadding(dp(14), 0, dp(14), 0)
            isClickable = true
        }

        // ── Card shell (no close button, no countdown bar) ─────────────
        val card = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(14), dp(13), dp(16), dp(13))
            background = GradientDrawable().apply {
                cornerRadius = dp(20).toFloat()
                setColor(Color.parseColor("#F515171C"))       // deep dark glass
                setStroke(dp(1), Color.parseColor("#26FFFFFF")) // subtle hairline border
            }
            clipToOutline = true
            elevation = dp(16).toFloat()
            isClickable = true
        }

        // Enlarged unwrapped vector art angry face
        card.addView(AngryFaceBadgeView(context, parsedAccent), LinearLayout.LayoutParams(dp(48), dp(48)).apply {
            rightMargin = dp(12)
        })

        // Text column
        val textCol = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
        }
        textCol.addView(TextView(context).apply {
            text = title
            setTextColor(Color.WHITE)
            textSize = 13.5f
            typeface = Typeface.DEFAULT_BOLD
            letterSpacing = -0.01f
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
        })
        textCol.addView(TextView(context).apply {
            text = message
            setTextColor(Color.parseColor("#CFD4DC"))
            textSize = 11.5f
            setLineSpacing((density * 1.5f), 1.25f)
            maxLines = 3
            ellipsize = TextUtils.TruncateAt.END
            setPadding(0, dp(3), 0, 0)
        })

        card.addView(textCol, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))

        root.addView(card, FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.WRAP_CONTENT,
            Gravity.CENTER_HORIZONTAL
        ))

        return root
    }

    /** Hides both the feed mask, mindful shake alert, and any active time-limit intervention. */
    fun hideAllOverlays() {
        hideFeedBlockOverlay()
        hideLimitIntervention()
        hideMindfulShakeAlert()
    }

    private fun buildInterventionDialog(
        packageName: String,
        title: String,
        message: String,
        isBlock: Boolean,
        isDark: Boolean,
        onDismiss: (() -> Unit)?,
        onOpenLifelit: (() -> Unit)?
    ): View {
        val textColor = if (isDark) Color.WHITE else Color.BLACK
        val subColor = if (isDark) Color.parseColor("#888888") else Color.parseColor("#777777")

        val root = FrameLayout(context).apply {
            setBackgroundColor(
                if (isBlock) Color.parseColor("#F20A0A0A") else Color.parseColor("#99000000")
            )
            isClickable = true
        }

        if (!isBlock) {
            // Tapping the dimmed background dismisses a reminder popup.
            root.setOnClickListener {
                hideLimitIntervention()
                onDismiss?.invoke()
            }
        } else {
            // Swallow every touch so the blocked app cannot be interacted with.
            root.setOnClickListener { /* consume */ }
        }

        val card = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(24), dp(24), dp(24), dp(24))
            background = GradientDrawable().apply {
                cornerRadius = dp(28).toFloat()
                setColor(if (isDark) Color.parseColor("#0D0D0D") else Color.WHITE)
            }
            isClickable = true
            setOnClickListener { /* consume taps so they don't dismiss the dialog */ }
        }

        // App launcher icon (falls back to Lifelit's notification emblem).
        val iconView = ImageView(context)
        try {
            iconView.setImageDrawable(context.packageManager.getApplicationIcon(packageName))
        } catch (e: Exception) {
            val iconResId = context.resources.getIdentifier("ic_notification", "drawable", context.packageName)
            if (iconResId != 0) iconView.setImageResource(iconResId)
        }
        card.addView(iconView, LinearLayout.LayoutParams(dp(48), dp(48)).apply {
            gravity = Gravity.CENTER_HORIZONTAL
            bottomMargin = dp(16)
        })

        card.addView(TextView(context).apply {
            text = title
            setTextColor(textColor)
            textSize = 18f
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setLineSpacing(0f, 1.2f)
        }, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT
        ))

        card.addView(TextView(context).apply {
            text = message
            setTextColor(subColor)
            textSize = 12f
            gravity = Gravity.CENTER
            setLineSpacing(dp(2).toFloat(), 1.5f)
            setPadding(0, dp(8), 0, dp(20))
        }, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT
        ))

        if (isBlock) {
            val lifelitButton = buildButton(
                text = "Kembali ke Lifelit",
                primary = true,
                isDark = isDark
            ) {
                hideLimitIntervention()
                onOpenLifelit?.invoke()
            }
            card.addView(lifelitButton, LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ))
        } else {
            val row = LinearLayout(context).apply { orientation = LinearLayout.HORIZONTAL }

            val closeButton = buildButton("Tutup", primary = false, isDark = isDark) {
                hideLimitIntervention()
                onDismiss?.invoke()
                try {
                    (context as? android.accessibilityservice.AccessibilityService)
                        ?.performGlobalAction(android.accessibilityservice.AccessibilityService.GLOBAL_ACTION_HOME)
                } catch (_: Exception) {
                    val homeIntent = android.content.Intent(android.content.Intent.ACTION_MAIN).apply {
                        addCategory(android.content.Intent.CATEGORY_HOME)
                        addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    try {
                        context.startActivity(homeIntent)
                    } catch (_: Exception) {
                    }
                }
            }
            val understandButton = buildButton("Paham", primary = true, isDark = isDark) {
                hideLimitIntervention()
                onDismiss?.invoke()
            }

            row.addView(closeButton, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))
            row.addView(View(context), LinearLayout.LayoutParams(dp(10), 1))
            row.addView(understandButton, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))

            card.addView(row, LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ))
        }

        root.addView(card, FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.WRAP_CONTENT,
            Gravity.CENTER
        ).apply {
            leftMargin = dp(28)
            rightMargin = dp(28)
        })

        return root
    }

    private fun buildNotificationBanner(
        appName: String,
        packageName: String,
        title: String,
        message: String,
        isDark: Boolean,
        onTap: () -> Unit
    ): View {
        val outer = FrameLayout(context).apply {
            setPadding(dp(12), dp(12), dp(12), 0)
            isClickable = false
        }

        val banner = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(14), dp(12), dp(14), dp(12))
            background = GradientDrawable().apply {
                cornerRadius = dp(20).toFloat()
                setColor(if (isDark) Color.parseColor("#1A1A1A") else Color.WHITE)
            }
            isClickable = true
            setOnClickListener { onTap() }
            elevation = dp(8).toFloat()
        }

        val iconView = ImageView(context)
        try {
            iconView.setImageDrawable(context.packageManager.getApplicationIcon(packageName))
        } catch (e: Exception) {
            val iconResId = context.resources.getIdentifier("ic_notification", "drawable", context.packageName)
            if (iconResId != 0) iconView.setImageResource(iconResId)
        }
        iconView.contentDescription = appName
        banner.addView(iconView, LinearLayout.LayoutParams(dp(30), dp(30)).apply {
            rightMargin = dp(12)
        })

        val textColumn = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
        }

        textColumn.addView(TextView(context).apply {
            text = title
            setTextColor(if (isDark) Color.WHITE else Color.BLACK)
            textSize = 12f
            typeface = Typeface.DEFAULT_BOLD
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
        })

        textColumn.addView(TextView(context).apply {
            text = message
            setTextColor(if (isDark) Color.parseColor("#AAAAAA") else Color.parseColor("#666666"))
            textSize = 10f
            maxLines = 2
            ellipsize = TextUtils.TruncateAt.END
        })

        banner.addView(textColumn, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))

        banner.addView(TextView(context).apply {
            text = "×"
            setTextColor(if (isDark) Color.parseColor("#888888") else Color.parseColor("#666666"))
            textSize = 18f
            gravity = Gravity.CENTER
            setPadding(dp(8), 0, 0, 0)
            isClickable = true
            setOnClickListener { onTap() }
        }, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.WRAP_CONTENT,
            LinearLayout.LayoutParams.WRAP_CONTENT
        ))

        outer.addView(banner, FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.WRAP_CONTENT
        ))

        return outer
    }

    private fun buildButton(
        text: String,
        primary: Boolean,
        isDark: Boolean,
        onClick: () -> Unit
    ): TextView {
        val backgroundColor = if (primary) {
            if (isDark) Color.WHITE else Color.BLACK
        } else {
            if (isDark) Color.parseColor("#1A1A1A") else Color.parseColor("#F3F4F6")
        }
        val foregroundColor = if (primary) {
            if (isDark) Color.BLACK else Color.WHITE
        } else {
            if (isDark) Color.WHITE else Color.BLACK
        }

        return TextView(context).apply {
            this.text = text
            gravity = Gravity.CENTER
            setTextColor(foregroundColor)
            textSize = 13f
            typeface = Typeface.create(Typeface.DEFAULT, if (primary) Typeface.BOLD else Typeface.NORMAL)
            setPadding(dp(12), dp(13), dp(12), dp(13))
            background = GradientDrawable().apply {
                cornerRadius = dp(16).toFloat()
                setColor(backgroundColor)
            }
            isClickable = true
            setOnClickListener { onClick() }
        }
    }

    val isShowing: Boolean get() = isOverlayShowing
    val isLimitInterventionShowing: Boolean get() = interventionShowing
    val isBlockingInterventionShowing: Boolean
        get() = interventionShowing && interventionMode == LimitInterventionMode.BLOCK
}

package com.syacretary.lifelit.features.instagram

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import com.syacretary.lifelit.LifelitOverlayManager
import com.syacretary.lifelit.core.AppFeatureHandler

/**
 * Modular Instagram Feature Orchestrator.
 * Harmonizes all individual features (Home, Feeds, Reels, Stories, DM/Profile)
 * so they complement each other cleanly without conflicts.
 */
class InstagramHandler : AppFeatureHandler {

    override val supportedPackages: Set<String> = setOf("com.instagram.android")

    private var lastNavTimestamp = 0L
    private val NAV_COOLDOWN_MS = 700L

    override fun onFastRedirect(
        service: AccessibilityService,
        root: AccessibilityNodeInfo,
        event: AccessibilityEvent,
        rules: Set<String>,
        overlayManager: LifelitOverlayManager?
    ): Boolean {
        val now = System.currentTimeMillis()

        val dmOnly = rules.contains("dm_profile_only")
        val homeBlocked = rules.contains("disable_home") || dmOnly
        val feedsBlocked = rules.contains("disable_feeds") || dmOnly
        val reelsBlocked = rules.contains("disable_reels") || dmOnly
        val friendReelsBlocked = rules.contains("disable_friend_reels") || dmOnly
        val storiesBlocked = rules.contains("hide_stories") || dmOnly

        // 0. Always permit safe pages (DM, Notes/Music Note Explore/Player, Own & Other Profiles, Search typing/results, Camera)
        val inSafePage = InstagramNavigation.isInsideDM(service, root) ||
            InstagramNavigation.isInsideProfile(service, root) ||
            InstagramNavigation.isSafeCameraOrCreation(service, root) ||
            InstagramNavigation.isSearchTyping(root) ||
            InstagramNavigation.isSearchResultsVisible(service, root)

        // 1. Stories Blocking (only if not inside Notes/Music)
        if (!InstagramNavigation.isInsideNotesOrMusic(service, root) &&
            storiesBlocked &&
            InstagramStoriesFeature.isStoryActive(service, root, event)
        ) {
            if (now - lastNavTimestamp < NAV_COOLDOWN_MS) return false
            lastNavTimestamp = now
            overlayManager?.showMindfulShakeAlert(
                title = "Kamu membuka Instagram Stories",
                message = "Stories dibatasi agar waktumu tidak habis tanpa sadar.",
                accentHex = "#1565C0"
            )
            InstagramStoriesFeature.blockStory(service)
            return true
        }

        // 2. Reels Blocking
        if (reelsBlocked && InstagramReelsFeature.isReelsActive(service, root, event)) {
            if (now - lastNavTimestamp < NAV_COOLDOWN_MS) return false
            val isNavBarReels = InstagramReelsFeature.isNavbarReelsActive(service, root)
            val isFromDM = (now - InstagramNavigation.lastDMTimestamp) < 2500L

            // If received from DM and friend reels are allowed, permit playback
            if (isFromDM && !friendReelsBlocked && !isNavBarReels) {
                return false
            }

            lastNavTimestamp = now
            overlayManager?.showMindfulShakeAlert(
                title = "Kamu membuka Instagram Reels",
                message = "Scroll Reels dihentikan supaya kamu tetap pegang kendali.",
                accentHex = "#AD1457"
            )
            InstagramReelsFeature.handleReelsBlocked(service, root, rules, isNavBarReels)
            return true
        }

        // Never redirect or cover safe pages
        if (inSafePage) {
            return false
        }

        val activeTab = InstagramNavigation.getActiveTab(root)

        // 3. Zero-latency Explore Feed overlay (before thumbnails can trigger visual cues)
        if (feedsBlocked &&
            (activeTab == InstagramTab.SEARCH || InstagramNavigation.isExploreFeedVisible(service, root))
        ) {
            if (overlayManager != null) {
                val bounds = InstagramFeedsFeature.calculateExploreBounds(service, root)
                InstagramFeedsFeature.showExploreFeedOverlay(overlayManager, bounds)
            }
            return false
        }

        if (activeTab == InstagramTab.SEARCH || activeTab == InstagramTab.DM || activeTab == InstagramTab.PROFILE) {
            return false
        }

        // 4. Fast Home Redirect (Instant redirect away from Beranda to DM without waiting)
        if (homeBlocked && activeTab == InstagramTab.HOME) {
            if (now - lastNavTimestamp < NAV_COOLDOWN_MS) return false
            lastNavTimestamp = now
            overlayManager?.showMindfulShakeAlert(
                title = "Kamu membuka Beranda Instagram",
                message = "Dialihkan ke DM agar kamu tidak terjebak feed tanpa akhir.",
                accentHex = "#00695C"
            )
            val clicked = InstagramHomeFeature.handleHomeBlocked(service, root)
            if (clicked) return true
        }

        return false
    }

    override fun evaluateState(
        service: AccessibilityService,
        root: AccessibilityNodeInfo,
        rules: Set<String>,
        overlayManager: LifelitOverlayManager,
        scheduleHide: (delayMs: Long) -> Unit,
        hideImmediate: () -> Unit
    ) {
        val dmOnly = rules.contains("dm_profile_only")
        val homeBlocked = rules.contains("disable_home") || dmOnly
        val feedsBlocked = rules.contains("disable_feeds") || dmOnly

        // 1. Safe pages are ALWAYS permitted (DM, Notes, Music Note Explore/Player, Own & Other Profiles, Camera)
        if (InstagramNavigation.isInsideDM(service, root) ||
            InstagramNavigation.isInsideProfile(service, root) ||
            InstagramNavigation.isSafeCameraOrCreation(service, root)
        ) {
            hideImmediate()
            return
        }

        // 2. Search typing or search results -> immediately uncover so user can see/tap results
        if (InstagramNavigation.isSearchTyping(root) || InstagramNavigation.isSearchResultsVisible(service, root)) {
            hideImmediate()
            return
        }

        val activeTab = InstagramNavigation.getActiveTab(root)

        if (activeTab == InstagramTab.DM || activeTab == InstagramTab.PROFILE) {
            hideImmediate()
            return
        }

        // 3. Explore Feed (Search tab when NOT typing/viewing search results)
        if (activeTab == InstagramTab.SEARCH || InstagramNavigation.isExploreFeedVisible(service, root)) {
            if (feedsBlocked) {
                val bounds = InstagramFeedsFeature.calculateExploreBounds(service, root)
                InstagramFeedsFeature.showExploreFeedOverlay(overlayManager, bounds)
                return
            }
            scheduleHide(120L)
            return
        }

        // 4. Beranda / Home Feed tab
        if (activeTab == InstagramTab.HOME) {
            if (homeBlocked) {
                val now = System.currentTimeMillis()
                if (now - lastNavTimestamp > NAV_COOLDOWN_MS) {
                    lastNavTimestamp = now
                    InstagramHomeFeature.handleHomeBlocked(service, root)
                }
                hideImmediate()
                return
            }
            scheduleHide(120L)
            return
        }

        // 5. Reels navbar tab
        if (activeTab == InstagramTab.REELS) {
            val reelsBlocked = rules.contains("disable_reels") || dmOnly
            if (reelsBlocked) {
                val now = System.currentTimeMillis()
                if (now - lastNavTimestamp > NAV_COOLDOWN_MS) {
                    lastNavTimestamp = now
                    InstagramNavigation.redirectToAllowedScreen(service, root, rules)
                }
            }
            scheduleHide(120L)
            return
        }

        // 6. Other sub-pages (e.g. post detail, comments, settings, modals) -> leave user undisturbed
        scheduleHide(150L)
    }
}

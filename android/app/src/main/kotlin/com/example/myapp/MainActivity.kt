package com.example.myapp

import android.graphics.Rect
import android.os.Build
import android.os.Bundle
import android.view.View
import android.view.WindowInsets
import android.view.WindowInsetsController
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    private var keyboardWasVisible = false
    private val restoreFullscreen = Runnable { hideSystemBars() }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
            }
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }
        window.decorView.viewTreeObserver.addOnGlobalLayoutListener {
            val keyboardVisible = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                window.decorView.rootWindowInsets?.isVisible(WindowInsets.Type.ime()) == true
            } else {
                val visibleFrame = Rect()
                window.decorView.getWindowVisibleDisplayFrame(visibleFrame)
                window.decorView.rootView.height - visibleFrame.bottom >
                    window.decorView.rootView.height * 0.25
            }
            if (keyboardWasVisible && !keyboardVisible) {
                // Android temporarily prevents hiding bars after IME dismissal.
                window.decorView.removeCallbacks(restoreFullscreen)
                window.decorView.postDelayed(restoreFullscreen, 1100)
            }
            keyboardWasVisible = keyboardVisible
        }
        window.decorView.post(restoreFullscreen)
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) window.decorView.post(restoreFullscreen)
    }

    override fun onPostResume() {
        super.onPostResume()
        window.decorView.post(restoreFullscreen)
    }

    override fun onDestroy() {
        window.decorView.removeCallbacks(restoreFullscreen)
        super.onDestroy()
    }

    @Suppress("DEPRECATION")
    private fun hideSystemBars() {
        // Use immersive visibility, not FLAG_FULLSCREEN, so adjustResize still
        // keeps the login form above the keyboard on older Android versions.
        window.clearFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.setDecorFitsSystemWindows(false)
            window.insetsController?.apply {
                systemBarsBehavior =
                    WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
                hide(WindowInsets.Type.systemBars())
            }
        } else {
            window.decorView.systemUiVisibility =
                View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY or
                View.SYSTEM_UI_FLAG_FULLSCREEN or
                View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or
                View.SYSTEM_UI_FLAG_LAYOUT_STABLE or
                View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN or
                View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
        }
    }
}

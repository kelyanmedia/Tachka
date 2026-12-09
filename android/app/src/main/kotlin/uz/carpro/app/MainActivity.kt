package uz.carpro.app

import android.app.ActivityManager
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
  private val screenshotChannel = "uz.carpro.app/screenshot_blocker"
  private val deviceChannel = "uz.carpro.app/device"

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    stabilizeSystemBars()
  }

  /// Stop One UI (A54) from treating bars as unset and recomputing icon
  /// contrast every frame. Icon light/dark is applied once from Flutter.
  private fun stabilizeSystemBars() {
    WindowCompat.setDecorFitsSystemWindows(window, false)
    val scrim = Color.argb(1, 0, 0, 0)
    window.statusBarColor = scrim
    window.navigationBarColor = scrim
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
      window.isStatusBarContrastEnforced = false
      window.isNavigationBarContrastEnforced = false
    }
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, screenshotChannel)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "enable" -> {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            result.success(null)
          }
          "disable" -> {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            result.success(null)
          }
          else -> result.notImplemented()
        }
      }

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, deviceChannel)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "memoryInfo" -> {
            val am = getSystemService(ACTIVITY_SERVICE) as ActivityManager
            val info = ActivityManager.MemoryInfo()
            am.getMemoryInfo(info)
            result.success(
              mapOf(
                "lowRam" to am.isLowRamDevice,
                "memoryClass" to am.memoryClass,
                "availMem" to info.availMem,
                "totalMem" to info.totalMem,
              ),
            )
          }
          "moveToBackground" -> {
            moveTaskToBack(true)
            result.success(null)
          }
          else -> result.notImplemented()
        }
      }
  }
}

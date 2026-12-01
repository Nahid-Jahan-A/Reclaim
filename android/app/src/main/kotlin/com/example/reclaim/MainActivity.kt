package com.example.reclaim

import android.content.Intent
import com.example.reclaim.widgets.TodayWidget
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext

class MainActivity : FlutterActivity() {
    companion object {
        const val WIDGET_ACTION = "com.example.reclaim.widget.OPEN"
        private val writeLock = Mutex()
    }
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "reclaim/today_widget").also { bridge ->
            bridge.setMethodCallHandler { call, result ->
                when (call.method) {
                    "takeRoute" -> {
                        val route = intent.action?.takeIf { it.startsWith(WIDGET_ACTION) }?.removePrefix(WIDGET_ACTION)
                        if (route != null) intent.action = Intent.ACTION_MAIN
                        result.success(route?.takeIf { it == "/today" || it == "/tasks/new" ||
                            it.matches(Regex("/occurrences/[A-Za-z0-9-]{1,80}")) })
                    }
                    "publish" -> scope.launch {
                        try {
                            withContext(Dispatchers.IO) {
                                writeLock.withLock { TodayWidget.publish(applicationContext, call.arguments as String) }
                            }
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("widget_publish", e.javaClass.simpleName, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (intent.action?.startsWith(WIDGET_ACTION) == true) channel?.invokeMethod("widgetTapped", null)
    }

    override fun onDestroy() {
        channel?.setMethodCallHandler(null)
        scope.cancel()
        super.onDestroy()
    }
}

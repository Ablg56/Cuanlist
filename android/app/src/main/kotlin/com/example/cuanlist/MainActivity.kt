package com.example.cuanlist

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.example.cuanlist/notifications"
    private var channel: MethodChannel? = null
    private var initialTap: Map<String, String>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        channel!!.setMethodCallHandler { call, result ->
            when (call.method) {
                "showNotification" -> {
                    val data = call.argument<Map<String, String>>("data") ?: emptyMap()
                    showNotification(
                        call.argument<String>("title") ?: "Notifikasi",
                        call.argument<String>("body") ?: "",
                        data
                    )
                    result.success(true)
                }
                "getInitialNotification" -> {
                    result.success(initialTap)
                    initialTap = null
                }
                else -> result.notImplemented()
            }
        }

        initialTap = extractTap(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        extractTap(intent)?.let { channel?.invokeMethod("onNotificationTap", it) }
    }

    private fun extractTap(intent: Intent?): Map<String, String>? {
        if (intent?.getBooleanExtra("fromLocalNotif", false) != true) return null
        val obj = JSONObject(intent.getStringExtra("payload") ?: "{}")
        val data = obj.keys().asSequence().associateWith { obj.optString(it) }
        intent.removeExtra("fromLocalNotif")
        intent.removeExtra("payload")
        return data
    }

    private fun showNotification(
        title: String,
        body: String,
        data: Map<String, String>
    ) {
        val channelId = "cuanlist_fcm"
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    channelId,
                    "Cuanlist Notifications",
                    NotificationManager.IMPORTANCE_HIGH
                )
            )
        }

        val id = System.currentTimeMillis().toInt()

        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("fromLocalNotif", true)
            putExtra("payload", JSONObject(data).toString())
        }

        val pendingIntent = PendingIntent.getActivity(
            this,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notification = NotificationCompat.Builder(this, channelId)
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(pendingIntent)
            .build()

        manager.notify(id, notification)
    }
}
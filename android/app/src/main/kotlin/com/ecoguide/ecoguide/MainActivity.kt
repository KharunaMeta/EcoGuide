package com.ecoguide.ecoguide

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Android 8+ needs a channel. High importance lets push notifications
        // appear at the top of the screen. The id matches AndroidManifest.xml.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "ecoguide_alerts",
                "EcoGuide alerts",
                NotificationManager.IMPORTANCE_HIGH,
            )
            channel.description = "Recycling campaigns, collection days and report updates"
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
    }
}

package ae.askvi.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import com.android.installreferrer.api.InstallReferrerClient
import com.android.installreferrer.api.InstallReferrerStateListener
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity is what the app lock (local_auth) needs.
class MainActivity : FlutterFragmentActivity() {
    private val chime: Uri get() = Uri.parse("android.resource://$packageName/raw/askvi_chime")

    // Used as a notification sound, so the phone's silent mode and volume apply.
    private val audio: AudioAttributes
        get() = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_NOTIFICATION).build()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel("askvi_alerts", "AskVi alerts", NotificationManager.IMPORTANCE_HIGH)
        channel.setSound(chime, audio)
        channel.enableVibration(true)
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    // While the app is open Android shows nothing itself, so the app asks for the sound.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "askvi/sound").setMethodCallHandler { call, result ->
            if (call.method != "chime") return@setMethodCallHandler result.notImplemented()
            RingtoneManager.getRingtone(applicationContext, chime)?.let {
                it.audioAttributes = audio
                it.play()
            }
            result.success(null)
        }
        // The Play Store's note of where this install came from (a referral link carries askvi_ref=CODE).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "askvi/install").setMethodCallHandler { call, result ->
            if (call.method != "referrer") return@setMethodCallHandler result.notImplemented()
            readReferrer(result)
        }
    }

    private fun readReferrer(result: MethodChannel.Result) {
        val client = InstallReferrerClient.newBuilder(applicationContext).build()
        var answered = false
        fun answer(value: String?) {
            if (answered) return
            answered = true
            runOnUiThread { result.success(value) }
            try { client.endConnection() } catch (_: Exception) {}
        }
        try {
            client.startConnection(object : InstallReferrerStateListener {
                override fun onInstallReferrerSetupFinished(code: Int) {
                    if (code != InstallReferrerClient.InstallReferrerResponse.OK) return answer(null)
                    answer(try { client.installReferrer.installReferrer } catch (_: Exception) { null })
                }

                override fun onInstallReferrerServiceDisconnected() = answer(null)
            })
        } catch (_: Exception) {
            answer(null)
        }
    }
}

package com.example.flutter_hybrid

import android.content.Context
import android.content.SharedPreferences
import androidx.annotation.NonNull
import com.clevertap.android.sdk.CleverTapAPI
import com.clevertap.android.sdk.CleverTapAPI.setInstances
import com.google.firebase.messaging.FirebaseMessaging
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.flutter_hybrid/clevertap"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            if (call.method == "forceReset") {
                try {
                    forceResetCleverTapInstance()
                    result.success("CleverTap instance reset successfully via force-clear.")
                } catch (e: Exception) {
                    result.error("NATIVE_ERROR", "Failed to force-reset CleverTap instance.", e.toString())
                }
            } else {
                result.notImplemented()
            }
        }
    }

    /**
     * This method implements your requested logic directly.
     * WARNING: Manually clearing SharedPreferences is not a recommended practice
     * as it can break if the CleverTap SDK changes its internal storage keys.
     */
//    private fun forceResetCleverTapInstance() {
//        // Step 1: Clear all shared preference data for "WizRocket"
//        val preferences: SharedPreferences = applicationContext.getSharedPreferences("WizRocket", Context.MODE_PRIVATE)
//        val editor = preferences.edit()
//        editor.clear()
//        editor.apply()
//        setInstances(null)
//
//        // Step 2: Get the new default instance of CleverTap.
//        // After clearing the prefs, this will initialize a new anonymous profile.
//        val cleverTapDefaultInstance = CleverTapAPI.getDefaultInstance(applicationContext)
//
//        // Step 3: Refresh the FCM token and push it to the new instance.
//        if (cleverTapDefaultInstance != null) {
//            FirebaseMessaging.getInstance().deleteToken().addOnCompleteListener { task ->
//                if (task.isSuccessful) {
//                    FirebaseMessaging.getInstance().token.addOnSuccessListener { newToken ->
//                        if (!newToken.isNullOrEmpty()) {
//                            cleverTapDefaultInstance.pushFcmRegistrationId(newToken, true)
//                        }
//                    }
//                }
//            }
//        }
//    }
    private fun forceResetCleverTapInstance() {
        val context = applicationContext

        // 1. Capture the old instance
        val oldInstance = CleverTapAPI.getDefaultInstance(context)

        FirebaseMessaging.getInstance().token.addOnSuccessListener { token ->
            if (!token.isNullOrEmpty()) {

                // --- STEP 1: Unregister from OLD Profile ---
                // We initiate this request immediately while the old ID exists in Prefs.
                oldInstance?.pushFcmRegistrationId(token, false)

                // --- STEP 2: Delay the Wipe ---
                // We wait 2 seconds to allow the SDK to process the unregister event
                // and write it to its local database associated with the Old ID.
                android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({

                    // --- STEP 3: Wipe Data (Sync) ---
                    val preferences: SharedPreferences = context.getSharedPreferences("WizRocket", Context.MODE_PRIVATE)
                    val editor = preferences.edit()
                    editor.clear()
                    // Use commit() to ensure data is gone before moving to the next line
                    editor.commit()

                    // Reset your internal singleton helper
                    setInstances(null)

                    // --- STEP 4: Create NEW Profile ---
                    // Prefs are empty, so this generates a brand new GUID
                    val newInstance = CleverTapAPI.getDefaultInstance(context)

                    // --- STEP 5: Register to NEW Profile ---
                    newInstance?.pushFcmRegistrationId(token, true)

                }, 2000) // 2000 milliseconds = 2 seconds delay
            }
        }
    }
}
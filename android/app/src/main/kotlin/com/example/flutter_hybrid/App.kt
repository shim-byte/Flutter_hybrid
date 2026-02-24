package com.example.flutter_hybrid

import com.clevertap.android.pushtemplates.PushTemplateNotificationHandler
import com.clevertap.android.pushtemplates.TemplateRenderer
import com.clevertap.android.sdk.ActivityLifecycleCallback
import com.clevertap.clevertap_plugin.CleverTapApplication
import com.clevertap.android.sdk.CleverTapAPI
import com.clevertap.android.sdk.interfaces.NotificationHandler

class App : CleverTapApplication() {
    override fun onCreate() {
        ActivityLifecycleCallback.register(this) //<--- Must call this before super.onCreate()
        CleverTapCustomTemplates.registerCustomTemplates(this, "templates.json");
        super.onCreate()
        CleverTapAPI.setNotificationHandler(PushTemplateNotificationHandler() as NotificationHandler)
    }
}
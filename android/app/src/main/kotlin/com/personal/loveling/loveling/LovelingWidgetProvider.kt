package com.personal.loveling.loveling

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

class LovelingWidgetProvider : AppWidgetProvider() {

    companion object {
        const val ACTION_QUICK_REACTION = "com.personal.loveling.loveling.ACTION_QUICK_REACTION"
        const val ACTION_UPDATE_MOOD = "com.personal.loveling.loveling.ACTION_UPDATE_MOOD"
        const val ACTION_PREV_MSG = "com.personal.loveling.loveling.ACTION_PREV_MSG"
        const val ACTION_NEXT_MSG = "com.personal.loveling.loveling.ACTION_NEXT_MSG"
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            
            val currentRole = prefs.getString("currentRole", "ryo")
            val partnerName = if (currentRole == "ryo") "Naila" else "Ryo"
            val myName = if (currentRole == "ryo") "Ryo" else "Naila"
            
            val partnerMood = prefs.getString("partnerMood", "Lovey dovey 😍")
            
            // Read active browser index
            val currentIndex = prefs.getInt("widget_message_index", 0)
            val postsJsonStr = prefs.getString("posts_json", "[]")
            
            var displayMessage = "Menunggu kabar termanis..."
            var displaySender = partnerName
            var mediaIcon = "💬"
            var imagePath: String? = null
            var isVideo = false
            
            try {
                val postsArray = JSONArray(postsJsonStr)
                if (postsArray.length() > 0) {
                    val targetIndex = currentIndex.coerceIn(0, postsArray.length() - 1)
                    val post = postsArray.getJSONObject(targetIndex)
                    
                    val isLocked = post.optBoolean("isLocked", false)
                    val content = post.optString("content", "")
                    val senderName = post.optString("senderName", "")
                    
                    displaySender = senderName
                    
                    if (isLocked) {
                        displayMessage = "Surat tertutup baru untukmu ❤"
                        mediaIcon = "🔒"
                    } else {
                        displayMessage = content
                        val pAudio = post.optString("audioPath", "")
                        val pMedia = post.optString("mediaPath", "")
                        val pVideo = post.optBoolean("isVideo", false)
                        
                        if (!pAudio.isNullOrEmpty()) {
                            mediaIcon = "🎤"
                        } else if (!pMedia.isNullOrEmpty()) {
                            imagePath = pMedia
                            if (pVideo) {
                                mediaIcon = "🎥"
                                isVideo = true
                            } else {
                                mediaIcon = "📸"
                            }
                        } else {
                            mediaIcon = "💬"
                        }
                    }
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }

            val views = RemoteViews(context.packageName, R.layout.loveling_widget).apply {
                setTextViewText(R.id.widget_message, displayMessage)
                setTextViewText(R.id.widget_sender, "Dari: $displaySender")
                setTextViewText(R.id.widget_media_icon, mediaIcon)
                
                setTextViewText(R.id.widget_mood, "$partnerName: $partnerMood")
                
                // Colors based on current active role
                val titleColor = if (currentRole == "ryo") 0xFF3B82F6.toInt() else 0xFFEC4899.toInt()
                val accentColor = if (currentRole == "ryo") 0xFF3B82F6.toInt() else 0xFFEC4899.toInt()
                
                setTextColor(R.id.widget_title, titleColor)
                setInt(R.id.widget_accent_bar, "setBackgroundColor", accentColor)
                
                if (!imagePath.isNullOrEmpty() && imagePath != "simulated_card_lovey" && imagePath != "simulated_video.mp4") {
                    setViewVisibility(R.id.widget_image_container, android.view.View.VISIBLE)
                    setImageViewUri(R.id.widget_image, android.net.Uri.parse(imagePath))
                    setViewVisibility(R.id.widget_video_play, if (isVideo) android.view.View.VISIBLE else android.view.View.GONE)
                } else if (imagePath == "simulated_card_lovey" || imagePath == "simulated_video.mp4") {
                    setViewVisibility(R.id.widget_image_container, android.view.View.VISIBLE)
                    setImageViewResource(R.id.widget_image, R.drawable.widget_button_bg)
                    setViewVisibility(R.id.widget_video_play, if (isVideo) android.view.View.VISIBLE else android.view.View.GONE)
                } else {
                    setViewVisibility(R.id.widget_image_container, android.view.View.GONE)
                }

                // --- Click pending intents ---

                // Spotify-like cycle controls
                val prevIntent = Intent(context, LovelingWidgetProvider::class.java).apply {
                    action = ACTION_PREV_MSG
                }
                val prevPendingIntent = PendingIntent.getBroadcast(
                    context, appWidgetId * 10 + 1, prevIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                )
                setOnClickPendingIntent(R.id.widget_btn_prev, prevPendingIntent)

                val nextIntent = Intent(context, LovelingWidgetProvider::class.java).apply {
                    action = ACTION_NEXT_MSG
                }
                val nextPendingIntent = PendingIntent.getBroadcast(
                    context, appWidgetId * 10 + 2, nextIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                )
                setOnClickPendingIntent(R.id.widget_btn_next, nextPendingIntent)

                // Quick Reactions
                val hugIntent = Intent(context, LovelingWidgetProvider::class.java).apply {
                    action = ACTION_QUICK_REACTION
                    putExtra("reaction", "hug")
                }
                val hugPendingIntent = PendingIntent.getBroadcast(
                    context, appWidgetId * 10 + 3, hugIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                )
                setOnClickPendingIntent(R.id.widget_action_hug, hugPendingIntent)

                val kissIntent = Intent(context, LovelingWidgetProvider::class.java).apply {
                    action = ACTION_QUICK_REACTION
                    putExtra("reaction", "kiss")
                }
                val kissPendingIntent = PendingIntent.getBroadcast(
                    context, appWidgetId * 10 + 4, kissIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                )
                setOnClickPendingIntent(R.id.widget_action_kiss, kissPendingIntent)

                // Quick Mood Changers
                val moods = listOf(
                    R.id.widget_mood_smile to "Senang 😊",
                    R.id.widget_mood_love to "Manja 🥰",
                    R.id.widget_mood_sad to "Sedih 😢",
                    R.id.widget_mood_angry to "Marah 😡"
                )
                for ((id, moodVal) in moods) {
                    val moodIntent = Intent(context, LovelingWidgetProvider::class.java).apply {
                        action = ACTION_UPDATE_MOOD
                        putExtra("mood", moodVal)
                    }
                    val moodPending = PendingIntent.getBroadcast(
                        context, appWidgetId * 100 + id, moodIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                    )
                    setOnClickPendingIntent(id, moodPending)
                }

                // App deep links (Foto & Tulis)
                val cameraIntent = Intent(context, WidgetInteractionActivity::class.java).apply {
                    action = Intent.ACTION_VIEW
                    data = Uri.parse("loveling://send?action=camera")
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                val cameraPendingIntent = PendingIntent.getActivity(
                    context, 1, cameraIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                )
                setOnClickPendingIntent(R.id.widget_action_camera, cameraPendingIntent)

                val textIntent = Intent(context, WidgetInteractionActivity::class.java).apply {
                    action = Intent.ACTION_VIEW
                    data = Uri.parse("loveling://send?action=text")
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                val textPendingIntent = PendingIntent.getActivity(
                    context, 2, textIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                )
                setOnClickPendingIntent(R.id.widget_action_text, textPendingIntent)

                val vnIntent = Intent(context, WidgetInteractionActivity::class.java).apply {
                    action = Intent.ACTION_VIEW
                    data = Uri.parse("loveling://send?action=vn")
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                val vnPendingIntent = PendingIntent.getActivity(
                    context, 3, vnIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                )
                setOnClickPendingIntent(R.id.widget_action_vn, vnPendingIntent)

            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val currentRole = prefs.getString("currentRole", "ryo")
        val myName = if (currentRole == "ryo") "Ryo" else "Naila"
        val partnerName = if (currentRole == "ryo") "Naila" else "Ryo"
        
        val postsJsonStr = prefs.getString("posts_json", "[]")
        var postsArray = JSONArray(postsJsonStr)
        
        when (intent.action) {
            ACTION_PREV_MSG -> {
                val currentIndex = prefs.getInt("widget_message_index", 0)
                if (postsArray.length() > 0) {
                    val nextIdx = (currentIndex + 1).coerceAtMost(postsArray.length() - 1)
                    prefs.edit().putInt("widget_message_index", nextIdx).apply()
                    triggerUpdate(context)
                }
            }
            ACTION_NEXT_MSG -> {
                val currentIndex = prefs.getInt("widget_message_index", 0)
                if (postsArray.length() > 0) {
                    val prevIdx = (currentIndex - 1).coerceAtLeast(0)
                    prefs.edit().putInt("widget_message_index", prevIdx).apply()
                    triggerUpdate(context)
                }
            }
            ACTION_UPDATE_MOOD -> {
                val clickedMood = intent.getStringExtra("mood") ?: "Senang 😊"
                prefs.edit().apply {
                    putString("myMood", clickedMood.split(" ").first())
                    // Set latest widget update banner message
                    putString("message", "$myName memperbarui mood menjadi $clickedMood")
                    putString("sender", myName)
                    putInt("widget_message_index", 0)
                    apply()
                }
                
                // Add to post list
                addLocalPost(prefs, "$myName memperbarui mood menjadi $clickedMood", myName)
                triggerUpdate(context)
            }
            ACTION_QUICK_REACTION -> {
                val reactionType = intent.getStringExtra("reaction") ?: "hug"
                val reactionMsg = if (reactionType == "hug") {
                    "$myName mengirim Pelukan Hangat! 🫂❤"
                } else {
                    "$myName mengirim Ciuman Manis! 💋😘"
                }
                
                prefs.edit().apply {
                    putString("message", reactionMsg)
                    putString("sender", myName)
                    putString("imagePath", null)
                    putInt("widget_message_index", 0)
                    apply()
                }
                
                addLocalPost(prefs, reactionMsg, myName)
                triggerUpdate(context)
            }
        }
    }

    private fun addLocalPost(prefs: android.content.SharedPreferences, content: String, sender: String) {
        val sdf = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS", Locale.US).apply {
            timeZone = TimeZone.getTimeZone("UTC")
        }
        val isoTimestamp = sdf.format(Date()) + "Z"

        val newPost = JSONObject().apply {
            put("id", System.currentTimeMillis().toString())
            put("content", content)
            put("timestamp", isoTimestamp)
            put("senderName", sender)
            put("isLocked", false)
            put("isVideo", false)
            put("replies", JSONArray())
        }

        try {
            val postsJsonStr = prefs.getString("posts_json", "[]")
            val postsArray = JSONArray(postsJsonStr)
            val newArray = JSONArray()
            newArray.put(newPost)
            for (i in 0 until postsArray.length()) {
                newArray.put(postsArray.get(i))
            }
            prefs.edit().putString("posts_json", newArray.toString()).apply()
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun triggerUpdate(context: Context) {
        val appWidgetManager = AppWidgetManager.getInstance(context)
        val componentName = ComponentName(context, LovelingWidgetProvider::class.java)
        val appWidgetIds = appWidgetManager.getAppWidgetIds(componentName)
        onUpdate(context, appWidgetManager, appWidgetIds)
    }
}

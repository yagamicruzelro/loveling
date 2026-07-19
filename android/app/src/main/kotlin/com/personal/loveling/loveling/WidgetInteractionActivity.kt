package com.personal.loveling.loveling

import android.app.Activity
import android.app.AlertDialog
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.Gravity
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

class WidgetInteractionActivity : Activity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        val uri = intent.data
        val action = uri?.getQueryParameter("action") ?: "text"
        
        when (action) {
            "text" -> showTextInputDialog()
            "camera" -> showCameraOptionsDialog()
            "vn" -> showVoiceNoteDialog()
            else -> finish()
        }
    }

    private fun showTextInputDialog() {
        val prefs = getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val currentRole = prefs.getString("currentRole", "ryo")
        val partnerName = if (currentRole == "ryo") "Naila" else "Ryo"
        val myName = if (currentRole == "ryo") "Ryo" else "Naila"

        val builder = AlertDialog.Builder(this, AlertDialog.THEME_DEVICE_DEFAULT_LIGHT)
        builder.setTitle("Tulis Pesan Instan ✍")
        
        val input = EditText(this).apply {
            hint = "Tulis pesan untuk $partnerName..."
            setPadding(40, 40, 40, 40)
        }
        
        val container = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            val params = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                setMargins(40, 20, 40, 20)
            }
            addView(input, params)
        }
        builder.setView(container)

        builder.setPositiveButton("Kirim Instan") { dialog, _ ->
            val text = input.text.toString().trim()
            if (text.isNotEmpty()) {
                sendInstantPost(text)
            }
            dialog.dismiss()
            finish()
        }
        builder.setNegativeButton("Batal") { dialog, _ ->
            dialog.dismiss()
            finish()
        }
        
        val dialog = builder.create()
        dialog.setOnCancelListener { finish() }
        dialog.show()
    }

    private fun showCameraOptionsDialog() {
        val prefs = getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val currentRole = prefs.getString("currentRole", "ryo")
        val partnerName = if (currentRole == "ryo") "Naila" else "Ryo"

        val builder = AlertDialog.Builder(this, AlertDialog.THEME_DEVICE_DEFAULT_LIGHT)
        builder.setTitle("Snap & Video Note 📸")
        builder.setMessage("Kirim media instan ke $partnerName:")

        builder.setPositiveButton("Snap Foto 📸") { dialog, _ ->
            sendInstantPost("Mengirim Snap Instan! 📸✨", mediaPath = "simulated_card_lovey", isVideo = false)
            dialog.dismiss()
            finish()
        }
        builder.setNeutralButton("Video Note 🎥") { dialog, _ ->
            sendInstantPost("Mengirim Video Note! 🎥🍿", mediaPath = "simulated_video.mp4", isVideo = true)
            dialog.dismiss()
            finish()
        }
        builder.setNegativeButton("Batal") { dialog, _ ->
            dialog.dismiss()
            finish()
        }

        val dialog = builder.create()
        dialog.setOnCancelListener { finish() }
        dialog.show()
    }

    private fun showVoiceNoteDialog() {
        val prefs = getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val currentRole = prefs.getString("currentRole", "ryo")
        val partnerName = if (currentRole == "ryo") "Naila" else "Ryo"

        val builder = AlertDialog.Builder(this, AlertDialog.THEME_DEVICE_DEFAULT_LIGHT)
        builder.setTitle("Kirim Voice Note 🎤")
        builder.setMessage("Ketuk Kirim untuk mengirim rekaman suara instan ke $partnerName.")

        builder.setPositiveButton("Kirim VN 🎤") { dialog, _ ->
            sendInstantPost("Mengirim Voice Note Gemas! 🎤✨", audioPath = "simulated_audio.mp3")
            dialog.dismiss()
            finish()
        }
        builder.setNegativeButton("Batal") { dialog, _ ->
            dialog.dismiss()
            finish()
        }

        val dialog = builder.create()
        dialog.setOnCancelListener { finish() }
        dialog.show()
    }

    private fun sendInstantPost(
        content: String,
        mediaPath: String? = null,
        isVideo: Boolean = false,
        audioPath: String? = null
    ) {
        val prefs = getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val currentRole = prefs.getString("currentRole", "ryo")
        val myName = if (currentRole == "ryo") "Ryo" else "Naila"
        
        // Save latest message info to widget root
        prefs.edit().apply {
            putString("message", content)
            putString("sender", myName)
            putString("imagePath", if (isVideo) null else mediaPath)
            putInt("widget_message_index", 0)
            apply()
        }

        // Add to posts array list
        val sdf = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS", Locale.US).apply {
            timeZone = TimeZone.getTimeZone("UTC")
        }
        val isoTimestamp = sdf.format(Date()) + "Z"

        val newPost = JSONObject().apply {
            put("id", System.currentTimeMillis().toString())
            put("content", content)
            put("timestamp", isoTimestamp)
            put("senderName", myName)
            put("isLocked", false)
            put("isVideo", isVideo)
            put("mediaPath", mediaPath ?: "")
            put("audioPath", audioPath ?: "")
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

        // Trigger widget update
        val appWidgetManager = AppWidgetManager.getInstance(this)
        val componentName = ComponentName(this, LovelingWidgetProvider::class.java)
        val appWidgetIds = appWidgetManager.getAppWidgetIds(componentName)
        
        val updateIntent = Intent(this, LovelingWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, appWidgetIds)
        }
        sendBroadcast(updateIntent)
    }
}

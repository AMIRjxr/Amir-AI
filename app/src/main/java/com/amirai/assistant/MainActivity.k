package com.amirai.assistant

import android.app.Activity
import android.os.Bundle
import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.speech.RecognitionListener
import android.widget.Button
import android.widget.TextView
import android.widget.LinearLayout
import android.view.Gravity
import java.util.Locale

class MainActivity : Activity() {

    private lateinit var resultText: TextView
    private var speechRecognizer: SpeechRecognizer? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(32, 32, 32, 32)
        }

        val title = TextView(this).apply {
            text = "سلام! من Amir AI هستم"
            textSize = 25f
            gravity = Gravity.CENTER
        }

        resultText = TextView(this).apply {
            text = "برای صحبت با من دکمه زیر را بزن"
            textSize = 18f
            gravity = Gravity.CENTER
        }

        val button = Button(this).apply {
            text = "🎙️ صحبت با Amir AI"
            textSize = 20f
            setOnClickListener {
                startVoice()
            }
        }

        layout.addView(title)
        layout.addView(resultText)
        layout.addView(button)

        setContentView(layout)
    }

    private fun startVoice() {
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO)
            != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(
                arrayOf(Manifest.permission.RECORD_AUDIO), 100
            )
            return
        }

        if (!SpeechRecognizer.isRecognitionAvailable(this)) {
            resultText.text = "تشخیص صدا در این گوشی در دسترس نیست"
            return
        }

        speechRecognizer?.destroy()
        speechRecognizer = SpeechRecognizer.createSpeechRecognizer(this)

        speechRecognizer?.setRecognitionListener(object : RecognitionListener {
            override fun onReadyForSpeech(params: Bundle?) {
                resultText.text = "دارم گوش می‌دم..."
            }

            override fun onResults(results: Bundle?) {
                val words = results?.getStringArrayList(
                    SpeechRecognizer.RESULTS_RECOGNITION
                )

                val command = words?.firstOrNull() ?: ""
                resultText.text = "گفتی: $command"

                if (command.contains("گالری")) {
                    openGallery()
                }
            }

            override fun onError(error: Int) {
                resultText.text = "تشخیص صدا انجام نشد. دوباره امتحان کن."
            }

            override fun onBeginningOfSpeech() {}
            override fun onRmsChanged(rmsdB: Float) {}
            override fun onBufferReceived(buffer: ByteArray?) {}
            override fun onEndOfSpeech() {}
            override fun onPartialResults(partialResults: Bundle?) {}
            override fun onEvent(eventType: Int, params: Bundle?) {}
        })

        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(
                RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                RecognizerIntent.LANGUAGE_MODEL_FREE_FORM
            )
            putExtra(
                RecognizerIntent.EXTRA_LANGUAGE,
                "fa-IR"
            )
        }

        speechRecognizer?.startListening(intent)
    }

    private fun openGallery() {
        try {
            val intent = Intent(Intent.ACTION_PICK).apply {
                type = "image/*"
            }
            startActivity(intent)
        } catch (e: Exception) {
            resultText.text = "باز کردن گالری ممکن نشد"
        }
    }

    override fun onDestroy() {
        speechRecognizer?.destroy()
        super.onDestroy()
    }
}

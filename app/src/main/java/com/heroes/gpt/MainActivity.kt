package com.heroes.gpt

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import com.heroes.gpt.ui.chat.ChatRoute
import com.heroes.gpt.ui.theme.HeroesTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge() // transparent bars; Compose insets handle the rest
        setContent {
            HeroesTheme {
                ChatRoute()
            }
        }
    }
}
package com.heroes.gpt

import android.app.Application

class HeroesApp : Application() {
    // No heavy work on the main thread here (ANR fix).
    // Default Coil/OkHttp caches are intentionally not forced at startup.
}
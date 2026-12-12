package com.heroes.gpt.data

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.withContext
import java.io.IOException
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import com.heroes.gpt.BuildConfig

private const val DEFAULT_BASE_URL = "https://api.openai.com/v1"
private const val DEFAULT_MODEL = "gpt-4o-mini"
private val Context.dataStore: DataStore<Preferences> by preferencesDataStore(name = "heroes_settings")

data class ApiSettings(
    val apiKey: String = "",
    val baseUrl: String = DEFAULT_BASE_URL,
    val model: String = DEFAULT_MODEL
)

class SettingsRepository(context: Context) {

    private val appContext = context.applicationContext

    val settings: Flow<ApiSettings> = appContext.dataStore.data
        .catch { error ->
            if (error is IOException) emit(Preferences.emptyPreferences()) else throw error
        }
        .map { prefs ->
            val storedKey = prefs[KEY_API_KEY_ENC]
                ?.let { ApiKeyCipher.decrypt(it) }
                .orEmpty()
            ApiSettings(
                apiKey = storedKey.ifBlank { BuildConfig.DEFAULT_API_KEY },
                baseUrl = prefs[KEY_BASE_URL]?.takeIf { it.isNotBlank() }
                    ?: BuildConfig.DEFAULT_BASE_URL.takeIf { it.isNotBlank() }
                    ?: DEFAULT_BASE_URL,
                model = prefs[KEY_MODEL]?.takeIf { it.isNotBlank() }
                    ?: BuildConfig.DEFAULT_MODEL.takeIf { it.isNotBlank() }
                    ?: DEFAULT_MODEL
            )
        }
        .distinctUntilChanged()

    suspend fun save(newSettings: ApiSettings) {
        val normalizedBaseUrl = newSettings.baseUrl.trim().trimEnd('/')
        if (normalizedBaseUrl.isNotBlank() && !isHttpsOrLocalhost(normalizedBaseUrl)) {
            throw IllegalArgumentException("Invalid base URL")
        }
        withContext(Dispatchers.IO) {
            appContext.dataStore.edit { prefs ->
                val key = newSettings.apiKey.trim()
                if (key.isBlank()) {
                    prefs.remove(KEY_API_KEY_ENC)
                } else {
                    prefs[KEY_API_KEY_ENC] = ApiKeyCipher.encrypt(key)
                }
                if (normalizedBaseUrl.isBlank()) prefs.remove(KEY_BASE_URL)
                else prefs[KEY_BASE_URL] = normalizedBaseUrl

                val model = newSettings.model.trim()
                if (model.isBlank()) prefs.remove(KEY_MODEL) else prefs[KEY_MODEL] = model
            }
        }
    }

    private fun isHttpsOrLocalhost(url: String): Boolean =
        url.startsWith("https://") ||
            url.startsWith("http://localhost") ||
            url.startsWith("http://127.0.0.1")

    private companion object {
        val KEY_API_KEY_ENC = stringPreferencesKey("api_key_enc")
        val KEY_BASE_URL = stringPreferencesKey("base_url")
        val KEY_MODEL = stringPreferencesKey("model")
    }
}

/** AES-GCM with an Android Keystore key. Corrupt/restored data decrypts to "" instead of crashing. */
private object ApiKeyCipher {
    private const val ALIAS = "heroes_api_key_v1"
    private const val IV_SIZE = 12

    fun encrypt(plain: String): String {
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, getOrCreateKey())
        val combined = cipher.iv + cipher.doFinal(plain.toByteArray(Charsets.UTF_8))
        return Base64.encodeToString(combined, Base64.NO_WRAP)
    }

    fun decrypt(encoded: String): String = try {
        val raw = Base64.decode(encoded, Base64.NO_WRAP)
        if (raw.size <= IV_SIZE) {
            ""
        } else {
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(
                Cipher.DECRYPT_MODE,
                getOrCreateKey(),
                GCMParameterSpec(128, raw.copyOfRange(0, IV_SIZE))
            )
            String(cipher.doFinal(raw.copyOfRange(IV_SIZE, raw.size)), Charsets.UTF_8)
        }
    } catch (e: Exception) {
        ""
    }

    private fun getOrCreateKey(): SecretKey {
        val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (keyStore.getEntry(ALIAS, null) as? KeyStore.SecretKeyEntry)?.secretKey?.let { return it }
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        val spec = KeyGenParameterSpec.Builder(
            ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
        )
            .setBlockModes(KeyGenParameterSpec.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyGenParameterSpec.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .build()
        generator.init(spec)
        return generator.generateKey()
    }
}
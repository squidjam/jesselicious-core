package com.jesselicious.app.scale

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import org.json.JSONObject

data class TuyaScaleCredentials(
    val deviceId: String,
    val uuid: String,
    val localKey: String,
    val secKey: String?,
    val securityLevel: Int? = null,
)

internal fun savedScaleAddress(key: String): String? {
    val suffix = key.removePrefix("tuya_")
    if (!key.startsWith("tuya_") || !suffix.matches(Regex("[0-9A-F]{12}"))) return null
    return suffix.chunked(2).joinToString(":")
}

class ScaleCredentialStore(context: Context) {
    private val prefs = context.getSharedPreferences("jesselicious_scale_credentials", Context.MODE_PRIVATE)

    fun contains(address: String): Boolean = prefs.contains(key(address))

    fun savedAddresses(): List<String> = prefs.all.keys.mapNotNull(::savedScaleAddress).sorted()

    fun save(address: String, credentials: TuyaScaleCredentials) {
        require(credentials.deviceId.isNotBlank()) { "device_id is required" }
        require(credentials.uuid.isNotBlank()) { "uuid is required" }
        require(credentials.localKey.length >= 6) { "local_key is too short" }
        require(credentials.secKey.isNullOrEmpty() || credentials.secKey.length == 16) {
            "sec_key must be empty or 16 characters"
        }
        val json = JSONObject()
            .put("deviceId", credentials.deviceId)
            .put("uuid", credentials.uuid)
            .put("localKey", credentials.localKey)
            .put("secKey", credentials.secKey ?: "")
            .put("securityLevel", credentials.securityLevel)
            .toString()
        check(prefs.edit().putString(key(address), encrypt(json.toByteArray(Charsets.UTF_8))).commit()) {
            "Could not write encrypted scale credentials"
        }
    }

    fun load(address: String): TuyaScaleCredentials? {
        val encrypted = prefs.getString(key(address), null) ?: return null
        return try {
            val json = JSONObject(String(decrypt(encrypted), Charsets.UTF_8))
            val sec = json.optString("secKey").ifBlank { null }
            TuyaScaleCredentials(
                deviceId = json.getString("deviceId"),
                uuid = json.getString("uuid"),
                localKey = json.getString("localKey"),
                secKey = sec,
                securityLevel = if (json.has("securityLevel") && !json.isNull("securityLevel")) {
                    json.getInt("securityLevel")
                } else {
                    null
                },
            )
        } catch (_: Exception) {
            prefs.edit().remove(key(address)).apply()
            null
        }
    }

    fun forget(address: String) {
        prefs.edit().remove(key(address)).apply()
    }

    private fun key(address: String) = "tuya_${address.uppercase().replace(":", "")}"

    private fun secretKey(): SecretKey {
        val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        keyStore.getKey(KEY_ALIAS, null)?.let { return it as SecretKey }
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        generator.init(
            KeyGenParameterSpec.Builder(
                KEY_ALIAS,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setRandomizedEncryptionRequired(true)
                .build(),
        )
        return generator.generateKey()
    }

    private fun encrypt(clear: ByteArray): String {
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, secretKey())
        val iv = cipher.iv
        val encrypted = cipher.doFinal(clear)
        return Base64.encodeToString(byteArrayOf(iv.size.toByte()) + iv + encrypted, Base64.NO_WRAP)
    }

    private fun decrypt(value: String): ByteArray {
        val bytes = Base64.decode(value, Base64.NO_WRAP)
        require(bytes.isNotEmpty()) { "empty credential payload" }
        val ivLength = bytes[0].toInt() and 0xFF
        require(ivLength in 1..32 && bytes.size > ivLength + 16) { "invalid credential payload" }
        val iv = bytes.copyOfRange(1, ivLength + 1)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE, secretKey(), GCMParameterSpec(128, iv))
        return cipher.doFinal(bytes.copyOfRange(ivLength + 1, bytes.size))
    }

    companion object {
        private const val KEY_ALIAS = "jesselicious_scale_credentials"
    }
}

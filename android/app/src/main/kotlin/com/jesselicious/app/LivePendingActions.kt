package com.jesselicious.app

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

internal object LivePendingActions {
    fun save(ctx: Context, prefsName: String, content: Map<*, *>) {
        runCatching { prefs(ctx, prefsName).edit().putString("last", JSONObject(content).toString()).apply() }
    }

    fun restore(ctx: Context, prefsName: String): Map<*, *>? {
        val raw = prefs(ctx, prefsName).getString("last", null) ?: return null
        return runCatching { unwrap(JSONObject(raw)) as? Map<*, *> }.getOrNull()
    }

    fun enqueue(ctx: Context, prefsName: String, content: Map<*, *>, id: String, at: Long) {
        val preferences = prefs(ctx, prefsName)
        val existing = preferences.getString("pending", null)?.let { runCatching { JSONObject(it) }.getOrNull() }
        val session = content["session"] as? String ?: ""
        val queued = if (existing != null && existing.optString("session") == session) {
            existing
        } else {
            JSONObject()
                .put("index", (content["index"] as? Number)?.toInt() ?: 0)
                .put("progress", (content["progress"] as? Number)?.toInt() ?: 0)
                .put("session", session)
                .put("ids", JSONArray())
        }
        val ids = queued.optJSONArray("ids") ?: JSONArray().also { queued.put("ids", it) }
        val times = queued.optJSONArray("at") ?: JSONArray().also { queued.put("at", it) }
        if (id == "add" || ids.length() == 0 || ids.optString(ids.length() - 1) != id) {
            ids.put(id)
            times.put(at)
        }
        preferences.edit().putString("pending", queued.toString()).apply()
    }

    fun take(ctx: Context, prefsName: String): Map<String, Any>? {
        val preferences = prefs(ctx, prefsName)
        val raw = preferences.getString("pending", null) ?: return null
        preferences.edit().remove("pending").apply()
        return runCatching {
            val queued = JSONObject(raw)
            val ids = queued.getJSONArray("ids")
            val times = queued.optJSONArray("at") ?: JSONArray()
            mapOf(
                "index" to queued.optInt("index"),
                "progress" to queued.optInt("progress"),
                "session" to queued.optString("session"),
                "ids" to (0 until ids.length()).map { ids.getString(it) },
                "at" to (0 until times.length()).map { times.getLong(it) },
            )
        }.getOrNull()
    }

    fun clear(ctx: Context, prefsName: String) {
        prefs(ctx, prefsName).edit().remove("last").remove("pending").apply()
    }

    private fun prefs(ctx: Context, prefsName: String) =
        ctx.applicationContext.getSharedPreferences(prefsName, Context.MODE_PRIVATE)

    private fun unwrap(value: Any?): Any? = when (value) {
        is JSONObject -> value.keys().asSequence().associateWith { unwrap(value.get(it)) }
        is JSONArray -> (0 until value.length()).map { unwrap(value.get(it)) }
        JSONObject.NULL -> null
        else -> value
    }
}
package com.jesselicious.app

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.content.pm.PackageManager
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.Message
import android.os.Messenger
import android.os.RemoteException
import android.util.Log
import io.flutter.plugin.common.MethodChannel

object LibrePodsBridge {
    const val CHANNEL = "jesselicious/librepods"
    private const val PROTOCOL_VERSION = 1
    private const val PACKAGE = "me.kavishdevar.librepods"
    private const val ACTION = "me.kavishdevar.librepods.action.HEART_RATE_CONTROL"
    private const val REQUEST_START = 1
    private const val RELEASE = 2
    private val main = Handler(Looper.getMainLooper())
    private val replies = Messenger(Handler(Looper.getMainLooper()) { true })
    private var channel: MethodChannel? = null
    private var app: Context? = null
    private var pending: MethodChannel.Result? = null
    private val timeout = Runnable {
        Log.e("LibrePodsBridge", "Connection timed out")
        wanted = false
        complete(false)
        app?.let { unbind(it) }
    }
    private var service: Messenger? = null
    private var bound = false
    private var wanted = false

    private val connection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName, binder: IBinder) {
            service = Messenger(binder)
            if (wanted) {
                val sent = send(REQUEST_START)
                if (pending != null) complete(sent) else if (!sent) channel?.invokeMethod("lost", null)
            }
        }

        override fun onServiceDisconnected(name: ComponentName) {
            service = null
            if (wanted && pending == null) channel?.invokeMethod("lost", null)
        }

        override fun onBindingDied(name: ComponentName) {
            service = null
            app?.let { unbind(it) }
            if (pending != null) complete(false) else if (wanted) channel?.invokeMethod("lost", null)
        }

        override fun onNullBinding(name: ComponentName) {
            service = null
            app?.let { unbind(it) }
            if (pending != null) complete(false) else if (wanted) channel?.invokeMethod("lost", null)
        }
    }

    fun attach(context: Context, channel: MethodChannel) {
        val app = context.applicationContext
        this.app = app
        this.channel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "version" -> result.success(PROTOCOL_VERSION)
                "installed" -> result.success(installed(app))
                "request" -> request(app, result)
                "release" -> result.success(release(app))
                else -> result.notImplemented()
            }
        }
    }

    private fun installed(context: Context): Boolean = try {
        context.packageManager.getPackageInfo(PACKAGE, 0)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    private fun request(context: Context, result: MethodChannel.Result) {
        if (pending != null) return result.error("busy", "LibrePods connection already pending", null)
        wanted = true
        if (service != null) return result.success(send(REQUEST_START))
        pending = result
        if (!bound) {
            bound = try {
                context.bindService(Intent(ACTION).setPackage(PACKAGE), connection, Context.BIND_AUTO_CREATE)
            } catch (e: SecurityException) {
                Log.e("LibrePodsBridge", "Could not bind LibrePods", e)
                false
            }
        }
        if (!bound) return complete(false)
        main.postDelayed(timeout, 10000)
    }

    private fun complete(success: Boolean) {
        main.removeCallbacks(timeout)
        val result = pending ?: return
        pending = null
        result.success(success)
    }

    private fun unbind(context: Context): Boolean {
        if (!bound) return true
        return try {
            context.unbindService(connection)
            bound = false
            service = null
            true
        } catch (e: IllegalArgumentException) {
            Log.e("LibrePodsBridge", "Could not unbind LibrePods", e)
            bound = false
            service = null
            false
        }
    }

    private fun release(context: Context): Boolean {
        wanted = false
        complete(false)
        val sent = service == null || send(RELEASE)
        val unbound = unbind(context)
        return sent && unbound
    }

    private fun send(what: Int): Boolean {
        val target = service ?: return false
        return try {
            target.send(Message.obtain(null, what).also { it.replyTo = replies })
            true
        } catch (e: RemoteException) {
            Log.e("LibrePodsBridge", "LibrePods request failed", e)
            false
        }
    }
}

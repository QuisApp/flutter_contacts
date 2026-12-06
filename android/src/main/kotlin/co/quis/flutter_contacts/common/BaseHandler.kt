package co.quis.flutter_contacts.common

import android.content.Context
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService

abstract class BaseHandler(
    protected val context: Context,
    protected val executor: ExecutorService,
) : Handler {
    protected val mainHandler = android.os.Handler(Looper.getMainLooper())

    /** Error code for a [SecurityException]; blocked-number handlers report `security_error`. */
    protected open val securityErrorCode = "flutter_contacts_error"

    override fun handle(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        executor.execute {
            runCatching { handleImpl(call, result) }
                .onFailure { error ->
                    Log.w("FlutterContacts", "Failed to handle ${call.method}", error)
                    mainHandler.post {
                        result.error(
                            if (error is SecurityException) securityErrorCode else "flutter_contacts_error",
                            "Failed to handle ${call.method}: ${describe(error)}",
                            null,
                        )
                    }
                }
        }
    }

    private fun describe(error: Throwable): String =
        if (generateSequence(error) { it.cause }.any { it is OutOfMemoryError }) {
            "out of memory. Request fewer properties, or fetch the contacts in chunks (ContactFilter.ids)"
        } else {
            error.message ?: error.javaClass.simpleName
        }

    /**
     * Implement this method to handle the actual method call logic. Results should be posted to the
     * main handler using [postResult].
     */
    protected abstract fun handleImpl(
        call: MethodCall,
        result: MethodChannel.Result,
    )

    protected fun postResult(
        result: MethodChannel.Result,
        value: Any?,
    ) {
        mainHandler.post { result.success(value) }
    }

    protected fun postError(
        result: MethodChannel.Result,
        message: String,
        code: String = "flutter_contacts_error",
        details: Any? = null,
    ) {
        mainHandler.post { result.error(code, message, details) }
    }
}

package co.quis.flutter_contacts.common

import java.util.concurrent.atomic.AtomicReference

/**
 * The system screen open for a result. A screen started over another takes its place and the
 * first one's result is lost, so the picker, editor, creator and ringtone picker share one guard.
 */
class ScreenGuard {
    private val open = AtomicReference<String?>()

    /** The open screen, as named by [acquire] (e.g. "An editor"). */
    val openScreen: String
        get() = open.get() ?: "A screen"

    fun acquire(screen: String): Boolean = open.compareAndSet(null, screen)

    fun release() = open.set(null)
}

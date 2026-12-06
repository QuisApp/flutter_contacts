package co.quis.flutter_contacts.common

import android.os.Looper
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.mockk.every
import io.mockk.mockk
import io.mockk.verify
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import java.util.concurrent.ExecutorService

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class BaseHandlerTest {
    @Test
    fun outOfMemoryIsReportedPlainly() {
        val executor = mockk<ExecutorService>()
        every { executor.execute(any()) } answers { firstArg<Runnable>().run() }
        val handler =
            object : BaseHandler(RuntimeEnvironment.getApplication(), executor) {
                override fun handleImpl(
                    call: MethodCall,
                    result: MethodChannel.Result,
                ): Unit = throw RuntimeException(OutOfMemoryError("Failed to allocate 24 bytes"))
            }
        val result = mockk<MethodChannel.Result>(relaxed = true)

        handler.handle(MethodCall("getAll", null), result)
        shadowOf(Looper.getMainLooper()).idle()

        verify { result.error(any(), match { it.startsWith("Failed to handle getAll: out of memory.") }, null) }
    }
}

package co.quis.flutter_contacts.permissions

import android.os.Looper
import co.quis.flutter_contacts.permissions.impl.RequestPermissionImpl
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
class RequestPermissionImplTest {
    @Test
    fun anInterruptedDialogIsNotGranted() {
        val executor = mockk<ExecutorService>()
        every { executor.execute(any()) } answers { firstArg<Runnable>().run() }
        val request = RequestPermissionImpl(RuntimeEnvironment.getApplication(), executor, mockk(relaxed = true))
        val result = mockk<MethodChannel.Result>(relaxed = true)

        request.handle(MethodCall("request", mapOf("type" to "read")), result)
        request.onRequestPermissionsResult(1001, emptyArray(), IntArray(0))
        shadowOf(Looper.getMainLooper()).idle()

        verify { result.success("notDetermined") }
    }
}

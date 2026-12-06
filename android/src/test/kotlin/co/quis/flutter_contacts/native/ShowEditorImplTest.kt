package co.quis.flutter_contacts.native

import android.app.Activity
import android.content.ActivityNotFoundException
import android.os.Looper
import co.quis.flutter_contacts.common.ScreenGuard
import co.quis.flutter_contacts.native.impl.ShowEditorImpl
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.mockk.every
import io.mockk.mockk
import io.mockk.verify
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import java.util.concurrent.ExecutorService

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class ShowEditorImplTest {
    @Test
    fun aScreenThatCannotOpenFailsTheCall() {
        val activity = mockk<Activity>()
        every { activity.startActivityForResult(any(), any()) } throws ActivityNotFoundException()
        val binding = mockk<ActivityPluginBinding>(relaxed = true)
        every { binding.activity } returns activity
        val guard = ScreenGuard()
        val executor = mockk<ExecutorService>()
        every { executor.execute(any()) } answers { firstArg<Runnable>().run() }
        val editor = ShowEditorImpl(RuntimeEnvironment.getApplication(), executor, guard)
        editor.setActivityBinding(binding)
        val result = mockk<MethodChannel.Result>(relaxed = true)

        editor.handle(MethodCall("showEditor", mapOf("contactId" to "1")), result)
        shadowOf(Looper.getMainLooper()).idle()

        verify { result.error("flutter_contacts_error", match { it.startsWith("Failed to open") }, null) }
        assertTrue(guard.acquire("A picker"))
    }

    @Test
    fun aSecondScreenIsRefusedWhileOneIsOpen() {
        val guard = ScreenGuard()
        guard.acquire("A picker")
        val executor = mockk<ExecutorService>()
        every { executor.execute(any()) } answers { firstArg<Runnable>().run() }
        val editor = ShowEditorImpl(RuntimeEnvironment.getApplication(), executor, guard)
        editor.setActivityBinding(mockk(relaxed = true))
        val result = mockk<MethodChannel.Result>(relaxed = true)

        editor.handle(MethodCall("showEditor", mapOf("contactId" to "1")), result)
        shadowOf(Looper.getMainLooper()).idle()

        verify { result.error("flutter_contacts_error", "A picker is already presented", null) }
    }

    @Test
    fun aContactIdBelowOneIsRefused() {
        val executor = mockk<ExecutorService>()
        every { executor.execute(any()) } answers { firstArg<Runnable>().run() }
        val editor = ShowEditorImpl(RuntimeEnvironment.getApplication(), executor, ScreenGuard())
        val result = mockk<MethodChannel.Result>(relaxed = true)

        editor.handle(MethodCall("showEditor", mapOf("contactId" to "0")), result)
        shadowOf(Looper.getMainLooper()).idle()

        verify { result.error("flutter_contacts_error", "Invalid contactId", null) }
    }
}

package co.quis.flutter_contacts.crud.models.properties

import android.content.ContentResolver
import android.database.MatrixCursor
import io.mockk.every
import io.mockk.mockk
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.io.FileNotFoundException

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class PhotoTest {
    @Test
    fun aPhotoWithoutDisplayFileReturnsItsThumbnailAsFullSize() {
        val thumbnail = byteArrayOf(1, 2, 3)
        val contentResolver = mockk<ContentResolver>()
        every { contentResolver.openAssetFileDescriptor(any(), any()) } throws FileNotFoundException()
        every { contentResolver.query(any(), any(), any(), any(), any()) } returns
            MatrixCursor(arrayOf("data15")).apply { addRow(arrayOf(thumbnail)) }

        assertArrayEquals(thumbnail, Photo.loadFullSize(contentResolver, "1")?.fullSize)
    }

    @Test
    fun aPhotoRowWithoutBytesIsNoPhoto() {
        val cursor = MatrixCursor(arrayOf("data15")).apply { addRow(arrayOf<Any?>(null)) }
        cursor.moveToFirst()

        assertNull(Photo.fromCursor(cursor))
    }
}

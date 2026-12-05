package co.quis.flutter_contacts.crud.utils

import android.content.ContentResolver
import android.util.Base64
import io.mockk.every
import io.mockk.mockk
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import co.quis.flutter_contacts.crud.models.properties.Photo as PhotoModel

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class PhotoUtilsTest {
    @Test
    fun manySmallPhotosStayBelowTheOperationLimit() {
        val png = Base64.decode("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAAAAAA6fptVAAAACklEQVR4nGNgAAAAAgABSK+kcQAAAABJRU5ErkJggg==", 0)
        val batchSizes = mutableListOf<Int>()
        val contentResolver = mockk<ContentResolver>()
        every { contentResolver.applyBatch(any(), any()) } answers {
            batchSizes.add(secondArg<ArrayList<*>>().size)
            emptyArray()
        }

        PhotoUtils.savePhotos(contentResolver, (1L..260L).map { it to png })

        assertEquals(listOf(200, 200, 120), batchSizes)
    }

    @Test
    fun unchangedThumbnailIsNotSavedOverTheFullSizePhoto() {
        val stored = PhotoModel(thumbnail = byteArrayOf(1))
        assertTrue(PhotoUtils.isStored(PhotoModel(thumbnail = byteArrayOf(1)), stored))
        assertFalse(PhotoUtils.isStored(PhotoModel(thumbnail = byteArrayOf(2)), stored))
    }
}

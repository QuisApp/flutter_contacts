package co.quis.flutter_contacts.crud.models.properties

import android.provider.ContactsContract.CommonDataKinds.StructuredPostal
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class AddressTest {
    @Test
    fun updateClearsComponentsAndDropsStaleFormatted() {
        val stored =
            Address(
                formatted = "1 Main St\nSpringfield",
                street = "1 Main St",
                city = "Springfield",
                metadata = PropertyMetadata(dataId = "7"),
            )
        val values = stored.copy(city = null).toUpdateOperation(stored).resolveValueBackReferences(arrayOf(), 0)!!

        assertEquals("1 Main St", values.getAsString(StructuredPostal.STREET))
        assertTrue(values.containsKey(StructuredPostal.CITY))
        assertNull(values.get(StructuredPostal.CITY))
        assertNull(values.get(StructuredPostal.FORMATTED_ADDRESS))
    }
}

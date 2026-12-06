package co.quis.flutter_contacts.crud.utils

import co.quis.flutter_contacts.crud.models.contact.Contact
import co.quis.flutter_contacts.crud.models.properties.Phone
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class ContactBuilderTest {
    @Test
    fun onlyAContactLargerThanABatchGetsYieldPoints() {
        fun contact(phones: Int) = Contact(phones = List(phones) { Phone(number = "$it") })
        val small = ContactBuilder.buildCreateOperationsForBatch(contact(150), null)
        val large = ContactBuilder.buildCreateOperationsForBatch(contact(250), null)
        assertFalse(small.any { it.isYieldAllowed })
        assertTrue(large.any { it.isYieldAllowed })
    }
}

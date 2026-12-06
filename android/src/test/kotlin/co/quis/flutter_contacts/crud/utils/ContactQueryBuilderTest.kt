package co.quis.flutter_contacts.crud.utils

import co.quis.flutter_contacts.accounts.models.Account
import org.junit.Assert.assertEquals
import org.junit.Test

class ContactQueryBuilderTest {
    @Test
    fun accountIsMatchedWithTwoArguments() {
        val contactIds = (1..900).map { it.toString() }

        val selection =
            ContactQueryBuilder.buildDataSelection(
                contactId = null,
                contactIds = contactIds,
                rawContactIds = null,
                account = Account("com.example", "me@example.com"),
                mimeTypes = null,
            )

        // SQLite binds at most 999 variables per statement up to Android 11.
        assertEquals(contactIds + listOf("com.example", "me@example.com"), selection.selectionArgs!!.toList())
    }
}

package co.quis.flutter_contacts.crud.utils

import io.mockk.mockk
import org.junit.Assert.assertEquals
import org.junit.Test

class PropertyListUpdaterTest {
    @Test
    fun itemWithAnotherContactsDataIdIsInserted() {
        val inserted = mutableListOf<String>()
        PropertyListUpdater.updateList(
            ops = mutableListOf(),
            oldList = listOf("1" to "own"),
            newList = listOf("1" to "own", "99" to "copied"),
            rawContactId = 1,
            getDataId = { it.first },
            toInsert = { item, _ -> mockk { inserted.add(item.second) } },
            toUpdate = { mockk() },
            toDelete = { mockk() },
        )
        assertEquals(listOf("copied"), inserted)
    }
}

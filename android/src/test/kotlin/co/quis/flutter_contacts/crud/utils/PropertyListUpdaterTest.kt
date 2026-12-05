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

    @Test
    fun hiddenDuplicatesFollowTheVisibleItem() {
        val written = mutableListOf<String>()
        PropertyListUpdater.updateList(
            ops = mutableListOf(),
            oldList = listOf("1" to "old", "3" to "removed"),
            newList = listOf("1" to "edited"),
            rawContactId = 1,
            getDataId = { it.first },
            toInsert = { _, _ -> mockk() },
            toUpdate = { item -> mockk { written.add("update ${item.first}") } },
            toDelete = { item -> mockk { written.add("delete ${item.first}") } },
            duplicatesOf = { stored, item -> listOf("${stored.first}b" to item.second) },
        )
        assertEquals(listOf("update 1", "update 1b", "delete 3", "delete 3b"), written)
    }
}

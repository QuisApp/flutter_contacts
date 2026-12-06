package co.quis.flutter_contacts.crud.utils

import co.quis.flutter_contacts.crud.models.properties.Address
import co.quis.flutter_contacts.crud.models.properties.PropertyMetadata
import org.junit.Assert.assertEquals
import org.junit.Test

class PropertyUtilsTest {
    @Test
    fun sortsByNumericDataId() {
        val addresses = listOf("100144", "25825", "9").map { Address(street = it, metadata = PropertyMetadata(dataId = it)) }

        assertEquals(listOf("9", "25825", "100144"), PropertyUtils.sortAddresses(addresses).map { it.street })
    }
}

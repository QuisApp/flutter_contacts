package co.quis.flutter_contacts.crud.utils

import android.provider.ContactsContract.Contacts
import android.provider.ContactsContract.Data
import android.provider.ContactsContract.RawContacts
import co.quis.flutter_contacts.accounts.models.Account

data class QuerySelection(
    val selection: String?,
    val selectionArgs: Array<String>?,
)

object ContactQueryBuilder {
    fun buildDataSelection(
        contactId: String?,
        contactIds: List<String>?,
        rawContactIds: List<Long>?,
        account: Account?,
        mimeTypes: Set<String>?,
    ): QuerySelection {
        val selectionParts = mutableListOf<String>()
        val selectionArgs = mutableListOf<String>()

        when {
            contactId != null -> {
                selectionParts.add("${Data.CONTACT_ID} = ?")
                selectionArgs.add(contactId)
            }

            !contactIds.isNullOrEmpty() -> {
                selectionParts.add(
                    "${Data.CONTACT_ID} IN (${contactIds.joinToString(",") { "?" }})",
                )
                selectionArgs.addAll(contactIds)
            }
        }

        if (!mimeTypes.isNullOrEmpty()) {
            selectionParts.add("${Data.MIMETYPE} IN (${mimeTypes.joinToString(",") { "?" }})")
            selectionArgs.addAll(mimeTypes)
        }

        // rawContactIds priority: explicit parameter > account > null. The account is matched
        // with two arguments, not a list of its raw contact ids, which can pass SQLite's limit.
        if (!rawContactIds.isNullOrEmpty()) {
            selectionParts.add(
                "${Data.RAW_CONTACT_ID} IN (${rawContactIds.joinToString(",") { "?" }})",
            )
            selectionArgs.addAll(rawContactIds.map { it.toString() })
        } else if (rawContactIds == null && account != null) {
            selectionParts.add("${RawContacts.ACCOUNT_TYPE} = ?")
            selectionParts.add("${RawContacts.ACCOUNT_NAME} = ?")
            selectionArgs.add(account.type)
            selectionArgs.add(account.name)
        }

        return QuerySelection(
            selection = selectionParts.joinToString(" AND "),
            selectionArgs =
                if (selectionArgs.isNotEmpty()) selectionArgs.toTypedArray() else null,
        )
    }

    fun buildContactIdSelection(
        contactIds: List<String>?,
        field: String = Contacts._ID,
    ): QuerySelection =
        if (!contactIds.isNullOrEmpty()) {
            QuerySelection(
                selection = "$field IN (${contactIds.joinToString(",") { "?" }})",
                selectionArgs = contactIds.toTypedArray(),
            )
        } else {
            QuerySelection(selection = null, selectionArgs = null)
        }
}

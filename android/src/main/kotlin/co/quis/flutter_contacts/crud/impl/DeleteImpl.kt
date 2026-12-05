package co.quis.flutter_contacts.crud.impl

import android.content.ContentUris
import android.content.Context
import android.provider.ContactsContract.Contacts
import co.quis.flutter_contacts.common.BaseHandler
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService

class DeleteImpl(
    context: Context,
    executor: ExecutorService,
) : BaseHandler(context, executor) {
    override fun handleImpl(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        val id = call.argument<String>("id")!!
        // A blank id would aim the delete at the whole table.
        val idLong = id.toLongOrNull() ?: return postError(result, "Invalid contact ID format")
        context.contentResolver.delete(ContentUris.withAppendedId(Contacts.CONTENT_URI, idLong), null, null)
        postResult(result, null)
    }
}

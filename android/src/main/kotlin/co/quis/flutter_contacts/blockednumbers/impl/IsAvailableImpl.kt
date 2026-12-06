package co.quis.flutter_contacts.blockednumbers.impl

import android.content.Context
import android.provider.BlockedNumberContract
import android.provider.BlockedNumberContract.BlockedNumbers
import co.quis.flutter_contacts.common.BaseHandler
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService

class IsAvailableImpl(
    context: Context,
    executor: ExecutorService,
) : BaseHandler(context, executor) {
    override fun handleImpl(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        try {
            val canBlock = BlockedNumberContract.canCurrentUserBlockNumbers(context)
            // Only the default dialer, SMS app and system apps may read the list: others throw here.
            if (canBlock) {
                context.contentResolver
                    .query(BlockedNumbers.CONTENT_URI, arrayOf(BlockedNumbers.COLUMN_ID), "${BlockedNumbers.COLUMN_ID} = -1", null, null)
                    ?.close()
            }
            postResult(result, canBlock)
        } catch (e: Exception) {
            // If checking availability throws, return false instead of propagating the error
            postResult(result, false)
        }
    }
}

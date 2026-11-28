package ir.sam.khesht.khesht

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.telephony.TelephonyManager

/** Keeps the current incoming number available while the Flutter activity is closed. */
class IncomingCallReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != TelephonyManager.ACTION_PHONE_STATE_CHANGED) return

        val preferences = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
        when (intent.getStringExtra(TelephonyManager.EXTRA_STATE)) {
            TelephonyManager.EXTRA_STATE_RINGING -> {
                val number = intent.getStringExtra(TelephonyManager.EXTRA_INCOMING_NUMBER)
                    ?.trim()
                if (!number.isNullOrEmpty()) {
                    preferences.edit()
                        .putString(ACTIVE_NUMBER, number)
                        .putString(ACTIVE_STATE, TelephonyManager.EXTRA_STATE_RINGING)
                        .apply()
                }
            }
            TelephonyManager.EXTRA_STATE_OFFHOOK -> {
                if (!preferences.getString(ACTIVE_NUMBER, null).isNullOrEmpty()) {
                    preferences.edit()
                        .putString(ACTIVE_STATE, TelephonyManager.EXTRA_STATE_OFFHOOK)
                        .apply()
                }
            }
            TelephonyManager.EXTRA_STATE_IDLE -> {
                preferences.edit()
                    .remove(ACTIVE_NUMBER)
                    .remove(ACTIVE_STATE)
                    .apply()
            }
        }
    }

    companion object {
        private const val PREFERENCES = "incoming_call_state"
        private const val ACTIVE_NUMBER = "active_incoming_number"
        private const val ACTIVE_STATE = "active_incoming_state"

        fun readActiveNumber(context: Context): String? {
            val preferences = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            val state = preferences.getString(ACTIVE_STATE, null)
            if (state != TelephonyManager.EXTRA_STATE_RINGING &&
                state != TelephonyManager.EXTRA_STATE_OFFHOOK
            ) {
                return null
            }
            return preferences.getString(ACTIVE_NUMBER, null)
        }
    }
}

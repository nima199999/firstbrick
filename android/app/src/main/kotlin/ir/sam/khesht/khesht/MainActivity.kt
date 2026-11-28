package ir.sam.khesht.khesht

import android.database.Cursor
import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.BroadcastReceiver
import android.content.IntentFilter
import android.app.Activity
import android.app.ActivityManager
import android.app.PendingIntent
import android.net.Uri
import android.content.Intent
import android.graphics.BitmapFactory
import android.graphics.Bitmap
import android.graphics.Rect
import android.graphics.pdf.PdfRenderer
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.graphics.pdf.PdfDocument
import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.print.PageRange
import android.print.PrintAttributes
import android.print.PrintDocumentAdapter
import android.print.PrintDocumentInfo
import android.print.PrintManager
import androidx.core.content.FileProvider
import androidx.core.content.ContextCompat
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import android.telephony.SmsManager
import android.telephony.PhoneStateListener
import android.telephony.TelephonyManager
import android.Manifest
import android.provider.CallLog
import android.provider.ContactsContract
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.provider.DocumentsContract
import android.provider.Telephony
import android.content.pm.PackageManager
import androidx.annotation.NonNull
import androidx.core.app.ActivityCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import java.text.SimpleDateFormat
import java.util.*
import kotlin.math.log

class MainActivity : FlutterActivity() {
    private val CHANNEL = "me.sms/send"
    private val READ_SMS_REQUEST = 100
    private val READ_CALL_LOG_REQUEST = 101
    private val START_CALL_MONITOR_REQUEST = 102
    private val PICK_CONTACT_PHONE_REQUEST = 103
    private val PICK_BACKUP_REQUEST = 104
    private val backupNamePattern = Regex(
        "^khesht_backup_(?:\\d{8}_(morning|noon|evening|manual)(?:_\\d{6})?|\\d{14})\\.sqlite$",
    )
    private var pendingContactPhoneResult: MethodChannel.Result? = null
    private var pendingBackupResult: MethodChannel.Result? = null
    private var pendingBackupDestination: String? = null
    private var pendingCallLogResult: MethodChannel.Result? = null
    private var pendingCallLogMethod: String? = null
    private var pendingCallMonitorResult: MethodChannel.Result? = null
    private var pendingSmsResult: MethodChannel.Result? = null
    private var pendingSmsMethod: String? = null
    private var incomingCallEvents: EventChannel.EventSink? = null
    private var incomingSmsReceiver: BroadcastReceiver? = null
    private var telephonyManager: TelephonyManager? = null
    private var callStateListener: PhoneStateListener? = null
    private var activeIncomingNumber: String? = null
    private var bringAppToFrontAfterCall = false

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openSms" -> {
                        val number = call.argument<String>("number")?.trim()
                        if (number.isNullOrEmpty()) {
                            result.error("INVALID_NUMBER", "Phone number is empty", null)
                            return@setMethodCallHandler
                        }

                        try {
                            val intent = Intent(Intent.ACTION_SENDTO).apply {
                                data = Uri.fromParts("smsto", number, null)
                                call.argument<String>("body")?.let { body ->
                                    putExtra("sms_body", body)
                                }
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SMS_APP_UNAVAILABLE", "Could not open messaging app", e.message)
                        }
                    }

                    "openSmsConversation" -> {
                        val number = call.argument<String>("number")?.trim()
                        if (number.isNullOrEmpty()) {
                            result.error("INVALID_NUMBER", "Phone number is empty", null)
                            return@setMethodCallHandler
                        }

                        try {
                            val intent = Intent(Intent.ACTION_VIEW).apply {
                                data = Uri.fromParts("sms", number, null)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SMS_APP_UNAVAILABLE", "Could not open messaging app", e.message)
                        }
                    }

                    "exportFileToDownloads" -> {
                        val sourcePath = call.argument<String>("sourcePath")?.trim()
                        val fileName = call.argument<String>("fileName")?.trim()
                        val mimeType = call.argument<String>("mimeType")?.trim()
                            ?.ifEmpty { "application/octet-stream" }
                        if (sourcePath.isNullOrEmpty() || fileName.isNullOrEmpty()) {
                            result.error("INVALID_FILE", "Source file or name is empty", null)
                            return@setMethodCallHandler
                        }

                        val source = File(sourcePath)
                        if (!source.isFile) {
                            result.error("FILE_NOT_FOUND", "Source file was not found", null)
                            return@setMethodCallHandler
                        }

                        try {
                            val safeName = File(fileName).name
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                                val values = ContentValues().apply {
                                    put(MediaStore.Downloads.DISPLAY_NAME, safeName)
                                    put(MediaStore.Downloads.MIME_TYPE, mimeType)
                                    put(
                                        MediaStore.Downloads.RELATIVE_PATH,
                                        Environment.DIRECTORY_DOWNLOADS + "/Backup",
                                    )
                                    put(MediaStore.Downloads.IS_PENDING, 1)
                                }
                                val uri = contentResolver.insert(
                                    MediaStore.Downloads.EXTERNAL_CONTENT_URI,
                                    values,
                                ) ?: throw IllegalStateException("Could not create Downloads entry")
                                try {
                                    contentResolver.openOutputStream(uri)?.use { output ->
                                        source.inputStream().use { input -> input.copyTo(output) }
                                    } ?: throw IllegalStateException("Could not open Downloads entry")
                                    val published = ContentValues().apply {
                                        put(MediaStore.Downloads.IS_PENDING, 0)
                                    }
                                    contentResolver.update(uri, published, null, null)
                                } catch (e: Exception) {
                                    contentResolver.delete(uri, null, null)
                                    throw e
                                }
                                result.success("Download/Backup/$safeName")
                            } else {
                                if (ContextCompat.checkSelfPermission(
                                        this,
                                        Manifest.permission.WRITE_EXTERNAL_STORAGE,
                                    ) != PackageManager.PERMISSION_GRANTED
                                ) {
                                    result.error(
                                        "STORAGE_PERMISSION_REQUIRED",
                                        "Storage permission is required",
                                        null,
                                    )
                                    return@setMethodCallHandler
                                }
                                val directory = File(
                                    Environment.getExternalStoragePublicDirectory(
                                        Environment.DIRECTORY_DOWNLOADS,
                                    ),
                                    "Backup",
                                )
                                if (!directory.exists() && !directory.mkdirs()) {
                                    throw IllegalStateException("Could not create Downloads folder")
                                }
                                val destination = File(directory, safeName)
                                source.inputStream().use { input ->
                                    destination.outputStream().use { output -> input.copyTo(output) }
                                }
                                result.success(destination.absolutePath)
                            }
                        } catch (e: Exception) {
                            result.error(
                                "DOWNLOAD_EXPORT_FAILED",
                                "Could not save file in Downloads",
                                e.message,
                            )
                        }
                    }

                    "importBackupFilesFromDownloads" -> {
                        val destinationPath = call.argument<String>("destinationPath")?.trim()
                        if (destinationPath.isNullOrEmpty()) {
                            result.error("INVALID_DIRECTORY", "Destination folder is empty", null)
                            return@setMethodCallHandler
                        }

                        try {
                            val destination = File(destinationPath)
                            if (!destination.exists() && !destination.mkdirs()) {
                                throw IllegalStateException("Could not create destination folder")
                            }
                            val imported = mutableListOf<String>()

                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                                val projection = arrayOf(
                                    MediaStore.Downloads._ID,
                                    MediaStore.Downloads.DISPLAY_NAME,
                                    MediaStore.Downloads.RELATIVE_PATH,
                                )
                                contentResolver.query(
                                    MediaStore.Downloads.EXTERNAL_CONTENT_URI,
                                    projection,
                                    null,
                                    null,
                                    null,
                                )?.use { cursor ->
                                    val idIndex = cursor.getColumnIndexOrThrow(
                                        MediaStore.Downloads._ID,
                                    )
                                    val nameIndex = cursor.getColumnIndexOrThrow(
                                        MediaStore.Downloads.DISPLAY_NAME,
                                    )
                                    val pathIndex = cursor.getColumnIndexOrThrow(
                                        MediaStore.Downloads.RELATIVE_PATH,
                                    )
                                    val downloadsRoot = Environment.DIRECTORY_DOWNLOADS
                                    val downloadsFolder = "$downloadsRoot/"
                                    val backupFolder = "$downloadsRoot/Backup/"
                                    while (cursor.moveToNext()) {
                                        val relativePath = cursor.getString(pathIndex)
                                            ?: continue
                                        if (relativePath != downloadsFolder &&
                                            !relativePath.startsWith(backupFolder)
                                        ) continue
                                        val name = cursor.getString(nameIndex)
                                        if (!backupNamePattern.matches(name)) continue
                                        val uri = ContentUris.withAppendedId(
                                            MediaStore.Downloads.EXTERNAL_CONTENT_URI,
                                            cursor.getLong(idIndex),
                                        )
                                        val target = File(destination, name)
                                        contentResolver.openInputStream(uri)?.use { input ->
                                            target.outputStream().use { output -> input.copyTo(output) }
                                        } ?: continue
                                        imported.add(name)
                                    }
                                }
                            } else {
                                if (ContextCompat.checkSelfPermission(
                                        this,
                                        Manifest.permission.READ_EXTERNAL_STORAGE,
                                    ) != PackageManager.PERMISSION_GRANTED
                                ) {
                                    result.error(
                                        "STORAGE_PERMISSION_REQUIRED",
                                        "Storage permission is required",
                                        null,
                                    )
                                    return@setMethodCallHandler
                                }
                                val downloadsDirectory =
                                    Environment.getExternalStoragePublicDirectory(
                                        Environment.DIRECTORY_DOWNLOADS,
                                    )
                                listOf(
                                    downloadsDirectory,
                                    File(downloadsDirectory, "Backup"),
                                ).distinctBy { it.absolutePath }.forEach { directory ->
                                    directory.listFiles()
                                        ?.filter { it.isFile && backupNamePattern.matches(it.name) }
                                        ?.forEach { source ->
                                            source.copyTo(
                                                File(destination, source.name),
                                                overwrite = true,
                                            )
                                            imported.add(source.name)
                                        }
                                }
                            }
                            result.success(imported.distinct())
                        } catch (e: Exception) {
                            result.error(
                                "DOWNLOAD_IMPORT_FAILED",
                                "Could not import backups from Downloads",
                                e.message,
                            )
                        }
                    }

                    "pickBackupFile" -> {
                        val destinationPath = call.argument<String>("destinationPath")?.trim()
                        if (destinationPath.isNullOrEmpty()) {
                            result.error("INVALID_DIRECTORY", "Destination folder is empty", null)
                            return@setMethodCallHandler
                        }
                        if (pendingBackupResult != null) {
                            result.error("BACKUP_PICK_IN_PROGRESS", "A backup file is already being selected", null)
                            return@setMethodCallHandler
                        }

                        pendingBackupResult = result
                        pendingBackupDestination = destinationPath
                        try {
                            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "*/*"
                                // Providers assign different MIME types to SQLite files.
                                // Let the user select any file, then validate its contents.
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                    putExtra(
                                        DocumentsContract.EXTRA_INITIAL_URI,
                                        Uri.parse("content://com.android.externalstorage.documents/document/primary%3ADownload"),
                                    )
                                }
                            }
                            startActivityForResult(intent, PICK_BACKUP_REQUEST)
                        } catch (e: Exception) {
                            pendingBackupResult = null
                            pendingBackupDestination = null
                            result.error("BACKUP_PICK_UNAVAILABLE", "Could not open file picker", e.message)
                        }
                    }

                    "shareInvoice" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank()) {
                            result.error("INVALID_FILE", "Invoice image path is empty", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val file = File(path)
                            val uri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                file,
                            )
                            val intent = Intent(Intent.ACTION_SEND).apply {
                                type = when (file.extension.lowercase()) {
                                    "png" -> "image/png"
                                    "jpg", "jpeg" -> "image/jpeg"
                                    "pdf" -> "application/pdf"
                                    else -> "application/octet-stream"
                                }
                                putExtra(Intent.EXTRA_STREAM, uri)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            }
                            startActivity(Intent.createChooser(intent, "اشتراک‌گذاری فاکتور"))
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("SHARE_ERROR", "Could not share invoice image", e.message)
                        }
                    }

                    "shareFile" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank()) {
                            result.error("INVALID_FILE", "File path is empty", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val file = File(path)
                            if (!file.isFile) {
                                result.error("INVALID_FILE", "File was not found", null)
                                return@setMethodCallHandler
                            }
                            val uri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                file,
                            )
                            val intent = Intent(Intent.ACTION_SEND).apply {
                                type = "application/octet-stream"
                                putExtra(Intent.EXTRA_STREAM, uri)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                clipData = android.content.ClipData.newRawUri(
                                    "Backup",
                                    uri,
                                )
                            }
                            val title = call.argument<String>("title") ?: "اشتراک‌گذاری فایل"
                            startActivity(Intent.createChooser(intent, title))
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("SHARE_ERROR", "Could not share file", e.message)
                        }
                    }

                    "shareFiles" -> {
                        val paths = call.argument<List<String>>("paths")
                        if (paths.isNullOrEmpty()) {
                            result.error("INVALID_FILE", "File paths are empty", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uris = ArrayList<Uri>()
                            for (path in paths) {
                                val file = File(path)
                                if (!file.isFile) {
                                    result.error("INVALID_FILE", "File was not found", null)
                                    return@setMethodCallHandler
                                }
                                uris.add(
                                    FileProvider.getUriForFile(
                                        this,
                                        "$packageName.fileprovider",
                                        file,
                                    )
                                )
                            }
                            val clip = android.content.ClipData.newRawUri(
                                "Backups",
                                uris.first(),
                            )
                            for (uri in uris.drop(1)) {
                                clip.addItem(android.content.ClipData.Item(uri))
                            }
                            val intent = Intent(Intent.ACTION_SEND_MULTIPLE).apply {
                                type = "*/*"
                                putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                clipData = clip
                            }
                            val title = call.argument<String>("title") ?: "اشتراک‌گذاری فایل‌ها"
                            startActivity(Intent.createChooser(intent, title))
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("SHARE_ERROR", "Could not share files", e.message)
                        }
                    }

                    "openPdfPreview" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank() || !File(path).isFile) {
                            result.error("INVALID_FILE", "PDF file was not found", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val file = File(path)
                            val uri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                file,
                            )
                            val intent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(uri, "application/pdf")
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                clipData = android.content.ClipData.newRawUri("PDF", uri)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("PDF_PREVIEW_ERROR", "Could not open PDF preview", e.message)
                        }
                    }

                    "openInvoicePreview" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank() || !File(path).isFile) {
                            result.error("INVALID_FILE", "Invoice preview file was not found", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val file = File(path)
                            val uri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                file,
                            )
                            val mimeType = when (file.extension.lowercase()) {
                                "png" -> "image/png"
                                "jpg", "jpeg" -> "image/jpeg"
                                "pdf" -> "application/pdf"
                                else -> "application/octet-stream"
                            }
                            val intent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(uri, mimeType)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                clipData = android.content.ClipData.newRawUri("Invoice", uri)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error(
                                "PREVIEW_ERROR",
                                "Could not open invoice preview",
                                e.message,
                            )
                        }
                    }

                    "renderPdfPreviews" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank() || !File(path).isFile) {
                            result.error("INVALID_FILE", "PDF file was not found", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val pdfFile = File(path)
                            val descriptor = ParcelFileDescriptor.open(
                                pdfFile,
                                ParcelFileDescriptor.MODE_READ_ONLY,
                            )
                            val renderer = PdfRenderer(descriptor)
                            if (renderer.pageCount == 0) {
                                renderer.close()
                                descriptor.close()
                                result.error("EMPTY_PDF", "PDF has no pages", null)
                                return@setMethodCallHandler
                            }
                            val previewPaths = ArrayList<String>(renderer.pageCount)
                            val previewToken = System.currentTimeMillis()
                            for (pageIndex in 0 until renderer.pageCount) {
                                val page = renderer.openPage(pageIndex)
                                // Render at the page's native size first. Rendering
                                // directly into a scaled bitmap can produce a blank
                                // page with some Android PdfRenderer implementations.
                                val pageBitmap = Bitmap.createBitmap(
                                    page.width,
                                    page.height,
                                    Bitmap.Config.ARGB_8888,
                                )
                                pageBitmap.eraseColor(android.graphics.Color.WHITE)
                                page.render(
                                    pageBitmap,
                                    Rect(0, 0, page.width, page.height),
                                    null,
                                    PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY,
                                )
                                page.close()

                                val previewFile = File(
                                    cacheDir,
                                    "${pdfFile.nameWithoutExtension}-preview-$previewToken-$pageIndex.jpg",
                                )
                                FileOutputStream(previewFile).use { output ->
                                    // The preview is only shown on the phone. A
                                    // standard-size JPEG is much smaller and
                                    // faster to load than a 2x lossless PNG;
                                    // the original PDF remains unchanged for
                                    // printing and server upload.
                                    pageBitmap.compress(
                                        Bitmap.CompressFormat.JPEG,
                                        82,
                                        output,
                                    )
                                }
                                pageBitmap.recycle()
                                previewPaths.add(previewFile.absolutePath)
                            }
                            renderer.close()
                            descriptor.close()
                            result.success(previewPaths)
                        } catch (e: Exception) {
                            result.error("PDF_RENDER_ERROR", "Could not render PDF preview", e.message)
                        }
                    }

                    "printInvoice" -> {
                        val path = call.argument<String>("path")
                        val jobName = call.argument<String>("jobName") ?: "فاکتور"
                        val a4Portrait = call.argument<Boolean>("a4Portrait") ?: false
                        if (path.isNullOrBlank() || !File(path).isFile) {
                            result.error("INVALID_FILE", "Invoice image was not found", null)
                            return@setMethodCallHandler
                        }
                        try {
                            if (File(path).extension.equals("pdf", ignoreCase = true)) {
                                printPdfFile(path, jobName, a4Portrait)
                            } else {
                                printInvoiceFile(path, jobName, a4Portrait)
                            }
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("PRINT_ERROR", "Could not start invoice printing", e.message)
                        }
                    }

                    "send" -> {
                        sendSms(
                            call.argument<String>("number"),
                            call.argument<String>("message"),
                            result,
                            call.argument<Boolean>("waitForSent") ?: false,
                        )
                    }

                    "readBankBalance" -> {
                        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.READ_SMS)
                            != PackageManager.PERMISSION_GRANTED
                        ) {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.READ_SMS),
                                READ_SMS_REQUEST
                            )
                            result.error("PERMISSION_DENIED", "SMS permission not granted", null)
                            return@setMethodCallHandler
                        }
                        val sender = call.argument<String>("sender") ?: ""
                        val balanceKey = call.argument<String>("balance_key") ?: ""
                        val accountNumber = call.argument<String>("account_number") ?: ""
                        val startDate = call.argument<Long>("startDate") ?: System.currentTimeMillis()

                        val messages = readBankBalance(sender,balanceKey,accountNumber,startDate)

                        if (messages != null) {
                            result.success(messages)
                        } else {
                            result.error("NO_MESSAGE", "No matching SMS found", null)
                        }


                    }

                    "readIncomingSmsTimes" -> {
                        val smsPermissions = arrayOf(
                            Manifest.permission.READ_SMS,
                            Manifest.permission.RECEIVE_SMS,
                        )
                        if (smsPermissions.any { permission ->
                                ActivityCompat.checkSelfPermission(this, permission) != PackageManager.PERMISSION_GRANTED
                            }) {
                            pendingSmsResult = result
                            pendingSmsMethod = "readIncomingSmsTimes"
                            ActivityCompat.requestPermissions(
                                this,
                                smsPermissions,
                                READ_SMS_REQUEST,
                            )
                            return@setMethodCallHandler
                        }
                        readOnBackground(result, "SMS_READ_ERROR", "Failed to read incoming SMS history") {
                            readIncomingSmsTimes()
                        }
                    }

                    "readRecentSms" -> {
                        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.READ_SMS)
                            != PackageManager.PERMISSION_GRANTED
                        ) {
                            pendingSmsResult = result
                            pendingSmsMethod = "readRecentSms"
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.READ_SMS),
                                READ_SMS_REQUEST,
                            )
                            return@setMethodCallHandler
                        }
                        readOnBackground(result, "SMS_READ_ERROR", "Failed to read recent SMS history") {
                            readRecentSms()
                        }
                    }

                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "khesht/incoming_calls")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pickContactPhone" -> {
                        try {
                            pendingContactPhoneResult = result
                            val intent = Intent(Intent.ACTION_PICK).apply {
                                type = ContactsContract.CommonDataKinds.Phone.CONTENT_TYPE
                            }
                            startActivityForResult(intent, PICK_CONTACT_PHONE_REQUEST)
                        } catch (e: Exception) {
                            pendingContactPhoneResult = null
                            result.error("CONTACT_PICKER_UNAVAILABLE", "Could not open contacts", e.message)
                        }
                    }
                    "readIncomingCallTimes" -> {
                        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.READ_CALL_LOG)
                            != PackageManager.PERMISSION_GRANTED
                        ) {
                            pendingCallLogResult = result
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.READ_CALL_LOG),
                                READ_CALL_LOG_REQUEST,
                            )
                            return@setMethodCallHandler
                        }
                        readOnBackground(result, "CALL_LOG_READ_ERROR", "Failed to read incoming call history") {
                            readIncomingCallTimes()
                        }
                    }
                    "readRecentCalls" -> {
                        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.READ_CALL_LOG)
                            != PackageManager.PERMISSION_GRANTED
                        ) {
                            pendingCallLogResult = result
                            pendingCallLogMethod = "readRecentCalls"
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.READ_CALL_LOG),
                                READ_CALL_LOG_REQUEST,
                            )
                            return@setMethodCallHandler
                        }
                        readOnBackground(result, "CALL_LOG_READ_ERROR", "Failed to read recent calls") {
                            readRecentCalls()
                        }
                    }
                    "startIncomingCallMonitoring" -> startIncomingCallMonitoring(result)
                    "readActiveIncomingCallNumber" -> {
                        result.success(IncomingCallReceiver.readActiveNumber(this))
                    }
                    "bringAppToFrontForIncomingCall" -> {
                        bringAppToFrontForIncomingCall()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "khesht/incoming_calls/events")
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    incomingCallEvents = events
                    registerIncomingSmsReceiver()
                }

                override fun onCancel(arguments: Any?) {
                    incomingCallEvents = null
                    unregisterIncomingSmsReceiver()
                }
            })
    }

    private fun sendSms(
        number: String?,
        message: String?,
        result: MethodChannel.Result,
        waitForSent: Boolean = false,
    ) {
        if (number.isNullOrBlank() || message.isNullOrBlank()) {
            result.error("INVALID_SMS", "شماره یا متن پیامک خالی است.", null)
            return
        }

        val smsContext = applicationContext
        val handler = Handler(Looper.getMainLooper())
        var receiver: BroadcastReceiver? = null
        var timeout: Runnable? = null
        val sentIntents = ArrayList<PendingIntent>()
        var completed = false
        fun finish(code: String? = null, message: String? = null) {
            if (completed) return
            completed = true
            timeout?.let { handler.removeCallbacks(it) }
            receiver?.let {
                try {
                    smsContext.unregisterReceiver(it)
                } catch (_: Exception) {
                }
            }
            sentIntents.forEach { it.cancel() }
            if (code == null) result.success(true)
            else result.error(code, message, null)
        }
        try {
            val smsManager = SmsManager.getDefault()
            val parts = smsManager.divideMessage(message)
            if (!waitForSent) {
                smsManager.sendMultipartTextMessage(number, null, parts, null, null)
                result.success(true)
                return
            }
            val action = "$packageName.SMS_SENT.${UUID.randomUUID()}"
            var remainingParts = parts.size
            val receivedParts = mutableSetOf<Int>()
            receiver = object : BroadcastReceiver() {
                override fun onReceive(context: Context?, intent: Intent?) {
                    if (completed || !receivedParts.add(intent?.getIntExtra("part", -1) ?: -1)) return
                    if (resultCode != Activity.RESULT_OK) {
                        val reason = when {
                            intent?.getBooleanExtra("noDefault", false) == true ->
                                "سیم‌کارت پیش‌فرض پیامک را در تنظیمات گوشی انتخاب کنید."
                            resultCode == SmsManager.RESULT_ERROR_RADIO_OFF ->
                                "سیم‌کارت خاموش یا گوشی در حالت پرواز است."
                            resultCode == SmsManager.RESULT_ERROR_NO_SERVICE ->
                                "سیم‌کارت آنتن یا سرویس ارسال پیامک ندارد."
                            resultCode == SmsManager.RESULT_ERROR_LIMIT_EXCEEDED ->
                                "محدودیت تعداد پیامک گوشی فعال شده است. کمی بعد دوباره امتحان کنید."
                            else -> "ارسال پیامک توسط شبکه انجام نشد (کد $resultCode)."
                        }
                        finish("SMS_SEND_FAILED", reason)
                        return
                    }
                    remainingParts--
                    if (remainingParts == 0) finish()
                }
            }
            ContextCompat.registerReceiver(
                smsContext,
                receiver,
                IntentFilter(action),
                ContextCompat.RECEIVER_NOT_EXPORTED,
            )

            for (index in parts.indices) {
                val sentIntent = Intent(action).setPackage(packageName).putExtra("part", index)
                sentIntents.add(
                    PendingIntent.getBroadcast(
                        this,
                        index + System.identityHashCode(receiver),
                        sentIntent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    ),
                )
            }
            timeout = Runnable {
                finish(
                    "SMS_SEND_TIMEOUT",
                    "نتیجهٔ ارسال از شبکه دریافت نشد. پیش از تلاش دوباره، پوشهٔ پیام‌های ارسالی گوشی را بررسی کنید.",
                )
            }
            handler.postDelayed(timeout!!, 45000L)
            smsManager.sendMultipartTextMessage(number, null, parts, sentIntents, null)
        } catch (e: Exception) {
            finish("SEND_ERROR", "ارسال پیامک آغاز نشد: ${e.message}")
        }
    }

    @Deprecated("Deprecated in Android, retained for FlutterActivity result callbacks")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == PICK_BACKUP_REQUEST) {
            val result = pendingBackupResult
            val destinationPath = pendingBackupDestination
            pendingBackupResult = null
            pendingBackupDestination = null
            if (result == null) return
            if (resultCode != RESULT_OK || data?.data == null) {
                result.success(null)
                return
            }

            try {
                val sourceUri = data.data!!
                val destination = File(destinationPath!!)
                if (!destination.exists() && !destination.mkdirs()) {
                    throw IllegalStateException("Could not create backup folder")
                }

                val displayName = contentResolver.query(
                    sourceUri,
                    arrayOf(OpenableColumns.DISPLAY_NAME),
                    null,
                    null,
                    null,
                )?.use { cursor ->
                    val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (nameIndex >= 0 && cursor.moveToFirst()) cursor.getString(nameIndex) else null
                }
                val selectedName = File(displayName ?: "").name
                // A new local name prevents an automatic Downloads refresh from
                // replacing the user's selection or overwriting another backup.
                var timestamp = System.currentTimeMillis()
                fun targetFor(time: Long) = File(destination,
                    "khesht_backup_${SimpleDateFormat("yyyyMMddHHmmss", Locale.US).format(Date(time))}.sqlite")
                var target = targetFor(timestamp)
                while (target.exists()) {
                    timestamp += 1000
                    target = targetFor(timestamp)
                }
                val staging = File.createTempFile("backup_import_", ".tmp", destination)
                try {
                    contentResolver.openInputStream(sourceUri)?.use { input ->
                        staging.outputStream().use { output -> input.copyTo(output) }
                    } ?: throw IllegalStateException("خواندن فایل انتخاب‌شده ممکن نیست.")
                    val header = ByteArray(16)
                    val read = staging.inputStream().use { it.read(header) }
                    if (read != 16 || !header.contentEquals("SQLite format 3\u0000".toByteArray(Charsets.US_ASCII))) {
                        throw IllegalArgumentException("فایل $selectedName بکاپ SQLite نیست؛ فایل .sqlite را انتخاب کنید، نه فایل SQL یا متن.")
                    }
                    if (!staging.renameTo(target)) {
                        throw IllegalStateException("ذخیرهٔ فایل پشتیبان انجام نشد.")
                    }
                } finally {
                    if (staging.exists()) staging.delete()
                }
                result.success(target.name)
            } catch (e: Exception) {
                result.error("BACKUP_PICK_FAILED", e.message ?: "خواندن فایل پشتیبان انجام نشد.", null)
            }
            return
        }
        if (requestCode != PICK_CONTACT_PHONE_REQUEST) return
        val result = pendingContactPhoneResult ?: return
        pendingContactPhoneResult = null
        if (resultCode != RESULT_OK || data?.data == null) {
            result.success(null)
            return
        }
        try {
            val cursor = contentResolver.query(
                data.data!!,
                arrayOf(ContactsContract.CommonDataKinds.Phone.NUMBER),
                null,
                null,
                null,
            )
            val number = cursor?.use {
                if (it.moveToFirst()) it.getString(0) else null
            }
            result.success(number)
        } catch (e: Exception) {
            result.error("CONTACT_READ_ERROR", "Could not read selected phone number", e.message)
        }
    }

    private fun printPdfFile(path: String, jobName: String, a4Portrait: Boolean) {
        val printManager = getSystemService(Context.PRINT_SERVICE) as PrintManager
        val pdfFile = File(path)
        val pageCount = ParcelFileDescriptor.open(
            pdfFile,
            ParcelFileDescriptor.MODE_READ_ONLY,
        ).use { descriptor ->
            PdfRenderer(descriptor).use { renderer -> renderer.pageCount }
        }
        val adapter = object : PrintDocumentAdapter() {
            override fun onLayout(
                oldAttributes: PrintAttributes?,
                newAttributes: PrintAttributes,
                cancellationSignal: CancellationSignal,
                callback: LayoutResultCallback,
                extras: android.os.Bundle?,
            ) {
                if (cancellationSignal.isCanceled) {
                    callback.onLayoutCancelled()
                    return
                }
                val info = PrintDocumentInfo.Builder("$jobName.pdf")
                    .setContentType(PrintDocumentInfo.CONTENT_TYPE_DOCUMENT)
                    .setPageCount(pageCount.coerceAtLeast(1))
                    .build()
                callback.onLayoutFinished(info, true)
            }

            override fun onWrite(
                pages: Array<PageRange>,
                destination: ParcelFileDescriptor,
                cancellationSignal: CancellationSignal,
                callback: WriteResultCallback,
            ) {
                if (cancellationSignal.isCanceled) {
                    callback.onWriteCancelled()
                    return
                }
                try {
                    FileInputStream(pdfFile).use { input ->
                        FileOutputStream(destination.fileDescriptor).use { output ->
                            input.copyTo(output)
                        }
                    }
                    callback.onWriteFinished(arrayOf(PageRange.ALL_PAGES))
                } catch (e: Exception) {
                    callback.onWriteFailed(e.message)
                }
            }
        }
        val attributes = PrintAttributes.Builder()
            .setMediaSize(
                if (a4Portrait) PrintAttributes.MediaSize.ISO_A4
                else PrintAttributes.MediaSize.ISO_A4.asLandscape(),
            )
            .setMinMargins(PrintAttributes.Margins.NO_MARGINS)
            .setColorMode(PrintAttributes.COLOR_MODE_COLOR)
            .build()
        printManager.print(jobName, adapter, attributes)
    }

    private fun printInvoiceFile(path: String, jobName: String, a4Portrait: Boolean) {
        val printManager = getSystemService(Context.PRINT_SERVICE) as PrintManager
        var pageWidth = 0
        var pageHeight = 0

        val adapter = object : PrintDocumentAdapter() {
            override fun onLayout(
                oldAttributes: PrintAttributes?,
                newAttributes: PrintAttributes,
                cancellationSignal: CancellationSignal,
                callback: LayoutResultCallback,
                extras: android.os.Bundle?,
            ) {
                if (cancellationSignal.isCanceled) {
                    callback.onLayoutCancelled()
                    return
                }
                val mediaSize = newAttributes.mediaSize
                    ?: if (a4Portrait) PrintAttributes.MediaSize.ISO_A4
                    else PrintAttributes.MediaSize.ISO_A5.asLandscape()
                pageWidth = (mediaSize.widthMils * 72 / 1000f).toInt().coerceAtLeast(1)
                pageHeight = (mediaSize.heightMils * 72 / 1000f).toInt().coerceAtLeast(1)
                val info = PrintDocumentInfo.Builder("$jobName.pdf")
                    .setContentType(PrintDocumentInfo.CONTENT_TYPE_DOCUMENT)
                    .setPageCount(1)
                    .build()
                callback.onLayoutFinished(info, true)
            }

            override fun onWrite(
                pages: Array<PageRange>,
                destination: ParcelFileDescriptor,
                cancellationSignal: CancellationSignal,
                callback: WriteResultCallback,
            ) {
                if (cancellationSignal.isCanceled) {
                    callback.onWriteCancelled()
                    return
                }

                val bitmap = BitmapFactory.decodeFile(path)
                if (bitmap == null) {
                    callback.onWriteFailed("Invoice image could not be opened")
                    return
                }

                val document = PdfDocument()
                try {
                    val pageInfo = PdfDocument.PageInfo.Builder(
                        pageWidth.coerceAtLeast(1),
                        pageHeight.coerceAtLeast(1),
                        1,
                    ).create()
                    val page = document.startPage(pageInfo)
                    page.canvas.drawBitmap(
                        bitmap,
                        null,
                        Rect(0, 0, pageInfo.pageWidth, pageInfo.pageHeight),
                        android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG),
                    )
                    document.finishPage(page)
                    FileOutputStream(destination.fileDescriptor).use { output ->
                        document.writeTo(output)
                    }
                    callback.onWriteFinished(arrayOf(PageRange.ALL_PAGES))
                } catch (e: Exception) {
                    callback.onWriteFailed(e.message)
                } finally {
                    document.close()
                    bitmap.recycle()
                }
            }
        }

        val mediaSize = if (a4Portrait) PrintAttributes.MediaSize.ISO_A4
        else PrintAttributes.MediaSize.ISO_A5.asLandscape()
        val attributes = PrintAttributes.Builder()
            .setMediaSize(mediaSize)
            .setMinMargins(PrintAttributes.Margins.NO_MARGINS)
            .setColorMode(PrintAttributes.COLOR_MODE_MONOCHROME)
            .build()
        printManager.print(jobName, adapter, attributes)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == READ_SMS_REQUEST) {
            val pendingResult = pendingSmsResult ?: return
            pendingSmsResult = null
            val pendingMethod = pendingSmsMethod
            pendingSmsMethod = null
            if (ActivityCompat.checkSelfPermission(this, Manifest.permission.READ_SMS) == PackageManager.PERMISSION_GRANTED) {
                readOnBackground(pendingResult, "SMS_READ_ERROR", "Failed to read incoming SMS history") {
                    if (pendingMethod == "readRecentSms") readRecentSms()
                    else readIncomingSmsTimes()
                }
            } else {
                pendingResult.error("PERMISSION_DENIED", "SMS permission not granted", null)
            }
        } else if (requestCode == READ_CALL_LOG_REQUEST) {
            val pendingResult = pendingCallLogResult ?: return
            pendingCallLogResult = null
            val pendingMethod = pendingCallLogMethod
            pendingCallLogMethod = null
            if (ActivityCompat.checkSelfPermission(this, Manifest.permission.READ_CALL_LOG) == PackageManager.PERMISSION_GRANTED) {
                readOnBackground(pendingResult, "CALL_LOG_READ_ERROR", "Failed to read incoming call history") {
                    if (pendingMethod == "readRecentCalls") readRecentCalls()
                    else readIncomingCallTimes()
                }
            } else {
                pendingResult.error("PERMISSION_DENIED", "Call log permission not granted", null)
            }
        } else if (requestCode == START_CALL_MONITOR_REQUEST) {
            val pendingResult = pendingCallMonitorResult ?: return
            pendingCallMonitorResult = null
            val permissionsGranted = ActivityCompat.checkSelfPermission(
                this, Manifest.permission.READ_CALL_LOG,
            ) == PackageManager.PERMISSION_GRANTED && ActivityCompat.checkSelfPermission(
                this, Manifest.permission.READ_PHONE_STATE,
            ) == PackageManager.PERMISSION_GRANTED
            if (permissionsGranted) {
                startCallStateListener()
                pendingResult.success(null)
            } else {
                pendingResult.error("PERMISSION_DENIED", "Phone and call log permissions are required", null)
            }
        }
    }

    private fun readOnBackground(
        result: MethodChannel.Result,
        errorCode: String,
        errorMessage: String,
        read: () -> Any?,
    ) {
        Thread {
            try {
                val value = read()
                runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                runOnUiThread { result.error(errorCode, errorMessage, e.message) }
            }
        }.start()
    }

    private fun startIncomingCallMonitoring(result: MethodChannel.Result) {
        val requiredPermissions = arrayOf(
            Manifest.permission.READ_CALL_LOG,
            Manifest.permission.READ_PHONE_STATE,
        )
        val missingPermissions = requiredPermissions.filter {
            ActivityCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
        }
        if (missingPermissions.isNotEmpty()) {
            pendingCallMonitorResult = result
            ActivityCompat.requestPermissions(
                this,
                missingPermissions.toTypedArray(),
                START_CALL_MONITOR_REQUEST,
            )
            return
        }
        startCallStateListener()
        result.success(null)
    }

    private fun bringAppToFrontForIncomingCall() {
        // Android keeps the phone app above other activities while the call
        // screen is active. Remember the request and bring our task forward
        // as soon as the call finishes instead of fighting the system UI.
        bringAppToFrontAfterCall = true
        if (telephonyManager == null || activeIncomingNumber.isNullOrBlank()) {
            moveTaskToFrontIfAllowed()
        }
    }

    private fun moveTaskToFrontIfAllowed() {
        try {
            val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            activityManager.moveTaskToFront(taskId, 0)
        } catch (_: Exception) {
            // The priority update is still kept for the next time the user
            // returns to the app if Samsung blocks task reordering.
        }
    }

    private fun openMainActivityAfterIncomingCall() {
        try {
            val intent = Intent(this, MainActivity::class.java).apply {
                addFlags(
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP,
                )
            }
            startActivity(intent)
        } catch (_: Exception) {
            // The task-reorder path remains the fallback on devices that
            // restrict activity launches from the background.
        }
    }

    @Suppress("DEPRECATION")
    private fun startCallStateListener() {
        if (callStateListener != null) return
        telephonyManager = getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
        callStateListener = object : PhoneStateListener() {
            override fun onCallStateChanged(state: Int, incomingNumber: String?) {
                super.onCallStateChanged(state, incomingNumber)
                if (state == TelephonyManager.CALL_STATE_RINGING && !incomingNumber.isNullOrBlank()) {
                    activeIncomingNumber = incomingNumber
                    incomingCallEvents?.success(
                        mapOf(
                            "number" to incomingNumber,
                            "time" to System.currentTimeMillis(),
                            "state" to "ringing",
                        ),
                    )
                } else if (state == TelephonyManager.CALL_STATE_IDLE) {
                    val number = activeIncomingNumber
                    if (!number.isNullOrBlank()) {
                        incomingCallEvents?.success(
                            mapOf(
                                "number" to number,
                                "time" to System.currentTimeMillis(),
                                "state" to "ended",
                            ),
                        )
                    }
                    activeIncomingNumber = null
                    if (bringAppToFrontAfterCall) {
                        bringAppToFrontAfterCall = false
                        Handler(Looper.getMainLooper()).postDelayed(
                            {
                                moveTaskToFrontIfAllowed()
                                openMainActivityAfterIncomingCall()
                            },
                            350L,
                        )
                        Handler(Looper.getMainLooper()).postDelayed(
                            {
                                moveTaskToFrontIfAllowed()
                                openMainActivityAfterIncomingCall()
                            },
                            1200L,
                        )
                    }
                }
            }
        }
        telephonyManager?.listen(
            callStateListener,
            PhoneStateListener.LISTEN_CALL_STATE,
        )
    }

    @Suppress("DEPRECATION")
    override fun onDestroy() {
        callStateListener?.let { listener ->
            telephonyManager?.listen(listener, PhoneStateListener.LISTEN_NONE)
        }
        callStateListener = null
        super.onDestroy()
    }

    private fun readIncomingCallTimes(): Map<String, Long> {
        val result = linkedMapOf<String, Long>()
        val projection = arrayOf(CallLog.Calls.NUMBER, CallLog.Calls.DATE)
        val cursor = contentResolver.query(
            CallLog.Calls.CONTENT_URI,
            projection,
            "${CallLog.Calls.TYPE} IN (?, ?)",
            arrayOf(
                CallLog.Calls.INCOMING_TYPE.toString(),
                CallLog.Calls.MISSED_TYPE.toString(),
            ),
            "${CallLog.Calls.DATE} DESC",
        )
        cursor?.use {
            val numberIndex = it.getColumnIndex(CallLog.Calls.NUMBER)
            val dateIndex = it.getColumnIndex(CallLog.Calls.DATE)
            while (it.moveToNext()) {
                val number = it.getString(numberIndex)?.trim().orEmpty()
                if (number.isNotEmpty() && !result.containsKey(number)) {
                    result[number] = it.getLong(dateIndex)
                }
            }
        }
        return result
    }

    private fun readRecentCalls(): List<Map<String, Any>> {
        val result = mutableListOf<Map<String, Any>>()
        val projection = arrayOf(
            CallLog.Calls.NUMBER,
            CallLog.Calls.DATE,
            CallLog.Calls.TYPE,
            CallLog.Calls.CACHED_NAME,
        )
        val cursor = contentResolver.query(
            CallLog.Calls.CONTENT_URI,
            projection,
            null,
            null,
            "${CallLog.Calls.DATE} DESC",
        )
        cursor?.use {
            val numberIndex = it.getColumnIndex(CallLog.Calls.NUMBER)
            val dateIndex = it.getColumnIndex(CallLog.Calls.DATE)
            val typeIndex = it.getColumnIndex(CallLog.Calls.TYPE)
            val nameIndex = it.getColumnIndex(CallLog.Calls.CACHED_NAME)
            while (it.moveToNext() && result.size < 100) {
                val number = it.getString(numberIndex)?.trim().orEmpty()
                if (number.isNotEmpty()) {
                    val contactName = if (nameIndex >= 0) {
                        it.getString(nameIndex)?.trim().orEmpty()
                    } else {
                        ""
                    }
                    result.add(
                        mapOf(
                            "number" to number,
                            "contactName" to contactName,
                            "timestamp" to it.getLong(dateIndex),
                            "type" to it.getInt(typeIndex),
                        ),
                    )
                }
            }
        }
        return result
    }

    private fun readIncomingSmsTimes(): Map<String, Long> {
        val result = linkedMapOf<String, Long>()
        val uri = Uri.parse("content://sms/inbox")
        val cursor = contentResolver.query(
            uri,
            arrayOf("address", "date"),
            null,
            null,
            "date DESC",
        )
        cursor?.use {
            val addressIndex = it.getColumnIndex("address")
            val dateIndex = it.getColumnIndex("date")
            while (it.moveToNext()) {
                val address = it.getString(addressIndex)?.trim().orEmpty()
                if (address.isNotEmpty() && !result.containsKey(address)) {
                    result[address] = it.getLong(dateIndex)
                }
            }
        }
        return result
    }

    private fun readRecentSms(): List<Map<String, Any>> {
        val result = mutableListOf<Map<String, Any>>()
        val uri = Uri.parse("content://sms/inbox")
        val cursor = contentResolver.query(
            uri,
            arrayOf("address", "date", "body"),
            null,
            null,
            "date DESC",
        )
        cursor?.use {
            val addressIndex = it.getColumnIndex("address")
            val dateIndex = it.getColumnIndex("date")
            val bodyIndex = it.getColumnIndex("body")
            while (it.moveToNext() && result.size < 100) {
                val number = it.getString(addressIndex)?.trim().orEmpty()
                if (number.isNotEmpty()) {
                    result.add(
                        mapOf(
                            "number" to number,
                            "timestamp" to it.getLong(dateIndex),
                            "body" to it.getString(bodyIndex).orEmpty(),
                        ),
                    )
                }
            }
        }
        return result
    }

    private fun registerIncomingSmsReceiver() {
        if (incomingSmsReceiver != null ||
            ActivityCompat.checkSelfPermission(this, Manifest.permission.RECEIVE_SMS) != PackageManager.PERMISSION_GRANTED
        ) return

        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                if (intent?.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return
                val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
                val latestByNumber = messages
                    .filter { !it.originatingAddress.isNullOrBlank() }
                    .groupBy { it.originatingAddress!!.trim() }
                    .mapValues { (_, parts) ->
                        parts.maxByOrNull { it.timestampMillis }!!
                    }
                for ((number, message) in latestByNumber) {
                    incomingCallEvents?.success(
                        mapOf(
                            "number" to number,
                            "time" to message.timestampMillis,
                            "body" to message.messageBody.orEmpty(),
                            "kind" to "sms",
                        ),
                    )
                }
            }
        }
        incomingSmsReceiver = receiver
        try {
            ContextCompat.registerReceiver(
                this,
                receiver,
                IntentFilter(Telephony.Sms.Intents.SMS_RECEIVED_ACTION),
                ContextCompat.RECEIVER_EXPORTED,
            )
        } catch (_: Exception) {
            incomingSmsReceiver = null
        }
    }

    private fun unregisterIncomingSmsReceiver() {
        val receiver = incomingSmsReceiver ?: return
        try {
            unregisterReceiver(receiver)
        } catch (_: Exception) {
        }
        incomingSmsReceiver = null
    }

    private fun readBankBalance(sender : String,balanceKey : String, accountNumber : String, startDate : Long): Map<String, String>? {
        val uriSms = Uri.parse("content://sms/inbox")
        // فقط ستون‌های لازم را بخوان و فیلتر تاریخ را به ContentProvider
        // بسپار؛ خواندن کل جدول پیامک برای هر بانک، باز شدن گزارش را کند می‌کرد.
        val cursor: Cursor? = contentResolver.query(
            uriSms,
            arrayOf("body", "address", "date"),
            "date <= ?",
            arrayOf(startDate.toString()),
            "date DESC",
        )

        var newestBalance: String? = null
        var newestDate: Long = Long.MIN_VALUE

        cursor?.use {
            val indexBody = it.getColumnIndex("body")
            val indexAddress = it.getColumnIndex("address")
            val indexDate = it.getColumnIndex("date")

            while (it.moveToNext()) {
                val body = it.getString(indexBody)
                val address = it.getString(indexAddress)
                val date = it.getString(indexDate)
                val timestamp = date.toLongOrNull() ?: continue

                // بررسی اینکه پیامک از بانک خاصه
                val senderMatches = sender.isNotBlank() &&
                    address.contains(sender.trim(), ignoreCase = true)
                val legacyMelliMatches = sender.isBlank() &&
                    address.contains("BankMelli", ignoreCase = true)
                val accountDigits = normalizeDigits(accountNumber).filter { it.isDigit() }
                val messageDigits = normalizeDigits(body).filter { it.isDigit() }
                val accountMatches = accountDigits.isBlank() || messageDigits.contains(accountDigits)
                if ((senderMatches || legacyMelliMatches) && accountMatches) {
                    // استخراج مانده از متن پیامک
                    val balance = extractBalanceFromSms(body, balanceKey)
                    if (balance != null && timestamp > newestDate) {
                        newestBalance = balance
                        newestDate = timestamp
                    }
                }
            }
        }

        return newestBalance?.let {
            mapOf(
                "balance" to it,
                "date" to newestDate.toString(),
            )
        }
    }

    private fun normalizeDigits(value: String): String {
        return value.map { character ->
            when (character) {
                in '۰'..'۹' -> ('0'.code + (character.code - '۰'.code)).toChar()
                in '٠'..'٩' -> ('0'.code + (character.code - '٠'.code)).toChar()
                else -> character
            }
        }.joinToString("")
    }

    private fun extractBalanceFromSms(body: String,balanceKey : String): String? {
        val keyPattern = if (balanceKey.isBlank()) {
            "(?!x)x"
        } else {
            Regex.escape(balanceKey.trim())
        }
        val regex = Regex(
            "(?i)(?:$keyPattern|موجود[یي]|مانده)\\s*[:：]?\\s*([0-9۰-۹٠-٩٬,،.]+)",
        )
        val match = regex.find(body)
        return match?.groups?.get(1)?.value
    }


}


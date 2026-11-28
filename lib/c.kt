

@RequiresApi(Build.VERSION_CODES.KITKAT)
fun drawCheque(context: Context, cheques: ArrayList<Cheque>): String {

    //region آماده سازی سند
    val document = PdfDocument()
    var paint = Paint()
    paint.color = Color.BLACK
    paint.strokeWidth = strokeWidth
    paint.textSize = 50f
    paint.typeface = ResourcesCompat.getFont(context, R.font.yekan)
    paint.textAlign = Paint.Align.RIGHT

    var pageCount = 0
    cheques.forEach { cheque ->

        pageCount++
        var pageInfo = PageInfo.Builder(
            AppConstants.PAPER_A4_WIDTH.toInt(),
            AppConstants.PAPER_A4_HEIGHT.toInt(),
            pageCount
        ).create()
        var page = document.startPage(pageInfo)
        var canvas = page.canvas

        /*
        drawCurrencySpite(PersianCalendar(rawPay.cheque_date).persianShortDate.replace("/", ""),700f, x - 250,canvas,paint)
        canvas.drawText(PersianCalendar(rawPay.cheque_date).persianLongDate, x - 250, 800f, paint)

         */


        canvas.save()
        canvas.rotate(-90f, canvas.width / 2f, canvas.height / 2f)

        var x = canvas.width
        var y = 20f

        var date = PersianCalendar(cheque.date)
        var d = date.persianShortDate.replace("/", "")

        var lx = 0f

        drawCurrencySpite(d, y + 1170f, x + 205f, canvas, paint)
        paint.textSize = 35f
        paint.typeface = ResourcesCompat.getFont(context, R.font.titr)
        canvas.drawText("${AppConstants.numberToText(date.persianDay.toLong())} ${date.persianMonthName} ${AppConstants.numberToText(date.persianYear.toLong())} ", x + 145f, y + 1240f, paint)
        paint.textSize = 50f
        canvas.drawText(AppConstants.numberToText(cheque.amount) + " ***", x + 60f, y + 1350f, paint)
        canvas.drawText(cheque.receiver, x + 290f, y + 1480f, paint)
        canvas.drawText(cheque.receiver_code, x - 520f, y + 1480f, paint)
        paint.typeface = ResourcesCompat.getFont(context, R.font.yekan)
        drawCurrencySpite(cheque.amount.toString(), y + 1650f, x - 550f, canvas, paint)
        paint.typeface = ResourcesCompat.getFont(context, R.font.rockeb)
        paint.textSize = 40f
        canvas.drawText(CNF.toString(cheque.amount.toString()), x - 720f, y + 1580f, paint)
        canvas.restore()

        document.finishPage(page)
    }

    //endregion


    //region ذخیره فایل
    val reportDate = PersianCalendar(System.currentTimeMillis())
    val dateForFileName = reportDate.persianShortDate.replace("/", "")
    val subDir = context.getString(R.string.cheques_dir)
    val filePath = FileUtility.savePdf(
        context,
        document,
        subDir,
        dateForFileName
    )
    if (filePath.isNotEmpty())
        FileUtility.share(context, arrayListOf(filePath))

    document.close()
    return filePath
    //endregion


}
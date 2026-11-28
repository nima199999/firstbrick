import 'package:khesht/utils/theme.dart';

class AppStrings {
  static const String appTitle = "دنیای آجر";
  static const String ownerName = "نیما مرادی";
  static const String cartNumber = "5047061113416206\nنیما مرادی";
  static const String customerWelcome =
      "✨🏛️ به دنیای آجر خوش آمدید 🏛️✨\n"
      "🧱❤️ آجر به آجر، همراه شماییم ❤️🧱\n"
      "📋 فاکتور شما با دقت و احترام در حال آماده‌سازی است...\n"
      "🙏 از اعتماد و انتخاب شما سپاسگزاریم.\n"
      "🌟 دنیای آجر تهران\n"
      "🏡 زیبایی و استحکام، از انتخابی درست آغاز می‌شود.";

  //وضعیت های بروزرسانی
  static const String fetching = "دریافت اطلاعات جدید از سرور";
  static const String syncing = "ارسال تغییرات به سرور";

  //عمومی
  static const String home = "خانه";
  static const String name = "نام";
  static const String rial = "ریال";
  static const String centimeter = "سانتیمتر";
  static const String kg = "کیلوگرم";
  static const String meter = "متر";
  static const String pack = "بسته";
  static const String noColor = "بیرنگ";
  static const String qty = "تعداد";
  static const String weight = "وزن";
  static const String packQty = "تعداد بسته";
  static const String price = "قیمت";
  static const String amount = "مبلغ";
  static const String add = "افزودن";
  static const String modification = "اصلاح";
  static const String submit = "ارسال";
  static const String continueT = "ادامه";
  static const String ok = "باشه";
  static const String cancel = "انصراف";
  static const String close = "بستن";
  static const String confirm = "تایید";
  static const String save = "ذخیره";
  static const String delete = "حذف";
  static const String finish = "پایان";
  static const String edit = "ویرایش";
  static const String yes = "بله";
  static const String no = "خیر";
  static const String all = "انتخاب همه";
  static const String cancelAll = "لغو انتخاب";
  static const String date = "تاریخ";
  static const String forCustomer = "برای";

  static const String enterPrice = "مبلغ را وارد کنید";
  static const String enterBank = "بانک را انتخاب کنید";
  static const String enterField = "را وارد کنید";
  static const String enterCustomerName = "نام مشتری را وارد کنید";
  static const String enterAddress = "آدرس را وارد کنید";
  static const String enterFactoryName = "نام کارخانه را وارد کنید";
  static const String enterCategoryName = "نام دسته بندی را وارد کنید";
  static const String enterWareName = "نام کالا را وارد کنید";
  static const String enterWareUnit = "واحد شمارش کالا را وارد کنید";

  static const String errorDeletePay =
      "به دلیل وجود چک پاس شده یا خرج شده امکان حذف این تراکنش وجود ندارد.";

  static String confirmDeleteMessage(String name) =>
      "آیا از حذف $name اطمینان دارید؟";

  static const List<String> organizations = [
    'دنیای آجر تهران',
    'گروه فرآورده های نسوز صنعتی مرادی',
    'دنیای سنگ و آجر تهران',
  ];

  static const List<String> unitTypes = ['قالب', 'بسته', 'متر'];

  static const List<String> days = [
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سه شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
  ];
  static const List<String> months = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  static const List<String> carTypes = [
    '-',
    'ایسوزو',
    'تریلی',
    'خاور',
    'سایر',
    'سواری',
    'نیسان',
    'وانت پیکان',
    'پراید وانت',
    'کامیون',
    'کامیون تک',
    'کامیون ده چرخ',
  ];

  static const List<String> banks = [
    'آینده',
    'اقتصاد نوین',
    'انصار',
    'تجارت',
    'دی',
    'رفاه',
    'سامان',
    'سرمایه',
    'سپه',
    'سینا',
    'شهر',
    'صادرات',
    'مسکن',
    'ملت',
    'ملی',
    'پارسیان',
    'پاسارگاد',
    'کارآفرین',
    'کشاورزی',
    'گردشگری',
    'مهر ایران',
    'سایر',
  ];
  static const List<String> persianLetters = [
    'الف',
    'ب',
    'ج',
    'د',
    'س',
    'ص',
    'ط',
    'ق',
    'ل',
    'م',
    'ن',
    'و',
    'ه',
    'ی',
  ];

  //دیالوگ وضعیت همگام سازی
  static const String reSync = "همگام سازی";

  // صفحه لیست مشتریان
  static var searchCustomerHint = "جستجوی مشتری...";
  static String customerNotFound = 'مشتری‌ یافت نشد';
  static const String invoiceCount = "فاکتورها";
  static const String totalBuy = "جمع خرید";
  static const String totalSell = "جمع فروش";
  static const String sellCount = "تعداد فاکتور";
  static const String totalReceive = "جمع دریافتی";
  static const String totalPay = "جمع پرداختی";
  static const String remain = "باقیمانده";
  static const String remainStatus = "وضعیت حساب";
  static const String remainPlus = "بدهکار";
  static const String remainMinus = "بستانکار";
  static const String allRemainPlus = "بدهکاری ها";
  static const String allRemainMinus = "بستانکاری ها";
  static const String remainZero = "تسویه";
  static const String lastBuy = "آخرین خرید";
  static const String lastSell = "آخرین فروش";
  static const String lastPay = "آخرین پرداخت";
  static const String remainWeight = "مانده بار";
  static const String sendRemainSms = "ارسال پیامک مانده حساب";
  static const String sendReport = "لینک صورتحساب نیز ارسال شود.";
  static const String seeReportLink =
      'برای دیدن صورتحساب بر روی لینک زیر کلیک کنید :';

  // صفحه لیست تامین کنندگان
  static var searchSupplierHint = "جستجوی تامین کننده...";

  //صفحه مشتری جدید
  static const String customer = "مشتری";
  static const String customers = "مشتریان";
  static const String addCustomer = "مشتری جدید";
  static const String customerName = "نام مشتری";
  static const String customerAddress = "آدرس مشتری";
  static const String address = "آدرس";
  static const String referrer = "معرف";
  static const String phone = "شماره تماس";
  static const String phones = "شماره تماس ها";
  static const String addresses = "آدرس ها";
  static const String addPhone = "افزودن شماره تماس";
  static const String addAddress = "افزودن آدرس";
  static const String editAddress = "ویرایش آدرس";
  static const String pickFromContact = "انتخاب از مخاطبین";
  static const String carDetail = "مشخصات خودرو";
  static const String carName = "نام خودرو";
  static const String car = "خودرو";
  static const String carPlate = "شماره پلاک";

  //صفحه مشتری
  static const String invoices = "فاکتورها";
  static const String invoice = "فاکتور";
  static const String pay = "پرداختی";
  static const String receive = "دریافتی";
  static const String pays = "پرداختی ها";
  static const String receives = "دریافتی ها";
  static const String phoneDuplicate = "شماره تماس تکراریست";
  static const String nullAddress = "بدون آدرس";
  static const String more = "بیشتر";
  static const String less = "کمتر";
  static const String totalWeight = "وزن کل";
  static const String submitWait = "منتظر تحویل";
  static const String invoiceIsSelected = "فاکتور انتخاب شده است";
  static const String deleteSelectedInvoice = "حذف فاکتورهای انتخاب شده";
  static const String deleteSelectedInvoiceMessage =
      "آیا از حذف تمامی فاکتورهای انتخاب شده اطمینان دارید؟";
  static const String payMethod = "روش پرداخت";
  static const String discount = "تخفیف";
  static const String chequesFilter = "فیلتر چک ها";
  static const String cheques = "چک ها";
  static const String addCheque = "چک جدید";
  static const String selectCheque = "انتخاب چک";
  static const String chequeStatus = "وضعیت چک";
  static const String editChequeDetails = "ویرایش جزئیات";
  static const String bank = "بانک";
  static const String bankCode = "کد شعبه";
  static const String chequeCode = "شماره چک";
  static const String chequeSeries = "سری";
  static const String chequeDate = "تاریخ سررسید";
  static const String sayad = "کد صیاد";
  static const String chequeOwner = "صادرکننده";
  static const String chequeReceiver = "دریافت کننده";
  static const String chequeReceiverCode = "کد ملی دریافت کننده";
  static const String sentBank = "نزد بانک";
  static const String sayadRegistered = "ثبت صیاد شده است";
  static const String printCheque = "چاپ چک";

  //صفحه فاکتور
  static const String isTempInvoice = "پیش فاکتور";
  static const String sendSms = "ارسال پیامک";
  static const String dontSendSms = "عدم ارسال پیامک";
  static const String smsMessage = "متن پیامک";
  static const String desc = "توضیحات";
  static const String nullDesc = "بدون توضیحات";
  static const String addDesc = "افزودن توضیحات";
  static const String selectAnAddress = "آدرس مشتری را انتخاب کنید";
  static const String askForSendSms =
      "آیا میخواهید پیامک ثبت فاکتور برای مشتری ارسال شود؟";
  static const String returnSubmittedWare = "مرجوعی کالای ارسال شده به مشتری";
  static const String saveReturnSubmittedWare = "ثبت مرجوعی";
  static const String returnType = "نوع مرجوعی";
  static const String returnReason = "علت مرجوعی";

  // صفحه لیست کالاها
  static const String searchWareHint = "جستجوی کالا...";
  static const String numberPerPack = "تعداد در بسته";
  static const String numberPerMeter = "تعداد در هر متر";
  static const String buyPrice = "قیمت خرید";
  static const String salePrice = "قیمت فروش";
  static const String totalPrice = "جمع مبلغ";
  static const String totalBuyPrice = "جمع مبلغ خرید";
  static const String addFactory = "افزودن کارخانه";
  static const String factoryName = "نام کارخانه";
  static const String factoryAddress = "آدرس کارخانه";
  static const String addCategory = "افزودن دسته بندی";
  static const String categoryName = "نام دسته بندی";
  static const String addColor = "افزودن رنگ";
  static const String factoryDiscount = "تخفیف کارخانه";
  static const String selectWare = "انتخاب کالا";
  static const String selectableColors = "رنگ‌های کالا";
  static const String searchColors = "جستجوی رنگ";
  static const String selectAnColor = "یکی از رنگ ها را انتخاب کنید";
  static const String selectAnUnit = "یکی از واحد های شمارش را انتخاب کنید";
  static const String yesDeleteAll = "بله، همه حذف شوند";
  static const String wareHouseWares = "کالاهای انبار";
  static const String buyHistory = "سابقه خرید";
  static const String qtyNotAvailable = "تعداد بیشتر از حداکثر مجاز است";

  // صفحه ویرایش کالاها
  static const String wareName = "نام کالا";
  static const String unit = "واحد شمارش";
  static const String width = "عرض";
  static const String length = "طول";
  static const String thickness = "ضخامت";
  static const String unitWeight = "وزن کالا";

  //  ارسال بار
  static const String submitOverFlow =
      "تعداد انتخابی نمی تواند بیشتر از مقدار فاکتور شده باشد.";
  static const String returnOverFlow =
      "تعداد مرجوعی نمی تواند بیشتر از مقدار ارسال شده باشد.";
  static const String suppliers = "تامین کنندگان";
  static const String supplier = "تامین کننده";
  static const String fromLending = "از محل بارهای امانت نزد مشتریان";
  static const String driver = "راننده";
  static const String submitByCustomer = "حمل توسط مشتری";
  static const String selectDriver = "انتخاب راننده";
  static const String searchDriverHint = "جستجوی راننده...";
  static const String riverDetails = "مشخصات راننده";
  static const String fare = "کرایه حمل";
  static const String submitedList = "بارهای ارسال شده";
  static const String delivered = "تحویل داده شد";
  static const String notDelivered = "در انتظار تحویل";
  static const String deliveryChangeStatusTitle = "تغییر وضعیت تحویل بار";
  static const String deliveredMessage = "آیا بار به مشتری تحویل داده شد؟";
  static const String notDeliveredMessage =
      "آیا میخواهید وضعیت تحویل بار را به در انتظار تحویل تغییر دهید؟";
  static const String driverSmsMessage =
      "راننده محترم اقلام زیر را بادقت شمارش کرده و تحویل بگیرید : ";
  static const String supplierSmsMessage = "حواله بارگیری شماره";
  static String customerSmsMessage(String number) =>
      "مشتری گرامی حواله شماره $number شامل اقلام زیر برای بارگیری صادر شد.";
  static String customerRemain(int remain) =>
      'باقیمانده حساب شما ${remain.toFormattedString()} ریال می باشد.';
  static const String dearCustomer = 'مشتری گرامی';
  static String invoiceInfoSms(String date, String id, String amount) =>
      'در تاریخ $date فاکتور شماره $id برای شما به مبلغ $amount ریال صادر گردید.';
  static const String seeInvoiceLink =
      'برای دیدن تصویر فاکتور خود بر روی لینک زیر کلیک کنید :';

  //انبارها
  static const String wareHouse = "انبار";
  static const String addWareHouse = "افزودن انبار";
  static const String wareHouseCosts = "هزینه های ماهیانه انبار";
  static const String inventoryModification = "اصلاح موجودی انبار";
  static const String enterInventory = "موجودی صحیح را وارد کنید";
  static const String inventory = "موجودی";
  static const String addInventory = "افزایش موجودی";
  static const String sentForCustomer = "ارسال بار برای";
  static const String buyFrom = "خرید از";
  static const String increase = "افزایش";
  static const String decrease = "کاهش";
  static const String input = "ورودی";
  static const String output = "خروجی";
  static const String justNoneZero = "فقط کالاهای موجود";

  //گزارش
  static const String year = "سال";
  static const String report = "گزارش";
  static const String monthlyReport = "گزارش ماهانه";
  static const String bankBalance = "موجودی بانک";
  static const String sumDebts = "بدهی مشتریان";
  static const String receivedCheques = "چک های دریافتی";
  static const String notDeliveredAmount = "بارهای ارسال نشده";
  static const String sumCredit = "مانده تامین کنندگان";
  static const String paiedCheques = "چک های صادره";
  static const String totalSellAmount = "متراژ فروش";
  static const String benefit = "سود";
  static const String yearBenefit = "سود سالانه";
  static const String yearSell = "مجموع فروش سالانه";
  static const String monthlyAvg = "میانگین ماهانه ";
  static const String currentYearDiscount = "تخفیف سال جاری";
  static const String reCalculate = "محاسبه مجدد";
  static const String bankBalanceDate = "موجودی حساب";
  static const String bankBalanceNotFound = "پیامک بانکی یافت نشد!";
  static const String monthlyLevel = "تراز پایان ماه";

  //تنظیمات
  static const String generalSettings = "تنظیمات عمومی";
  static const String onlyNonZeroWareHouseWares = "فقط کالاهای موجود";
  static const String onlyNonZeroWareHouseWaresHint =
      "موجودی‌های صفر در فهرست انبار پنهان شوند.";
  static const String bankMessages = "پیامک های بانکی";
  static const String bankMessagesHint =
      "بانک‌ها، سرشماره پیامک و عبارت تشخیص موجودی را مدیریت کنید.";
  static const String noBankMessages = "هنوز بانکی ثبت نشده است.";
  static const String addBankMessages = "افزودن بانک";
  static const String sender = "سرشماره پیامک بانک";
  static const String accountNumber = "شماره حساب";
  static const String balanceKey = "کلمه کلید مانده حساب در پیامک";
  static const String balanceKeyHint = "مانند مانده یا موجودی";
  static const String balance = "موجودی";
}

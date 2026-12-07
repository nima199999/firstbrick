class AppConstants {
  //static const String baseUrl = "https://185.3.215.229/tt/api";
  //static const String imageUrl = "https://185.3.215.229/tt/image";
  static const String baseUrl = "https://stone365.ir/khesht/api";
  // Public files are served directly by the hosting document root.
  static const String imageUrl = "https://stone365.ir/khesht/api/image";
  static const String statementBankUuid =
      '00000000-0000-0000-0000-00000000b001';
  //static const String baseUrl = "http://127.0.0.1:8000/api";
}

class TableNames {
  static const String fetchTable = "Fetch";
  static const String fetchName = "همگام سازی";

  static const String personTable = "Person";
  static const String personName = "فرد";

  static const String personRoleTable = "PersonRole";
  static const String personRoleName = "نقش افراد";

  static const String invoiceTable = "Invoice";
  static const String invoiceName = "فاکتور";

  static const String invoiceDetailTable = "InvoiceDetail";
  static const String invoiceDetailName = "جزئیات فاکتور";

  static const String submitTable = "Submit";
  static const String submitName = "ارسال";

  static const String submitDetailTable = "SubmitDetail";
  static const String submitDetailName = "جزئیات ارسال";

  static const String returnedTable = "Returned";
  static const String returnedName = "مرجوعی";

  static const String phoneTable = "Phone";
  static const String phoneName = "شماره تماس";

  static const String messageTable = "Message";
  static const String messageName = "پیامک";

  static const String wareHouseTable = "WareHouse";
  static const String wareHouseName = "انبار";

  static const String addressTable = "Address";
  static const String addressName = "آدرس";

  static const String factoryTable = "Factory";
  static const String factoryName = "کارخانه";

  static const String categoryTable = "Category";
  static const String categoryName = "دسته بندی";

  static const String colorTable = "Color";
  static const String colorName = "رنگ";

  static const String categoryColorTable = "CategoryColor";
  static const String categoryColorName = "رنگ دسته بندی";

  static const String wareTable = "Ware";
  static const String wareName = "کالا";

  static const String payTable = "Pay";
  static const String payName = "دریافت / پرداخت";

  static const String chequeTable = "Cheque";
  static const String chequeName = "چک";

  static const String bankTable = "Bank";
  static const String bankName = "حساب‌های بانکی";
}

class ScreenNames {
  static const String marketers = 'بازاریابان';
  static const String customers = "مشتریان";
  static const String suppliers = "تامین کنندگان";
  static const String drivers = "رانندگان";
  static const String customer = "مشتری";
  static const String supplier = "تامین کننده";
  static const String personEdit = "ویرایش شخص";
  static const String invoice = "فاکتور";
  static const String factories = "کارخانه ها";
  static const String categories = "دسته بندی ها";
  static const String wares = "کالاها";
  static const String waresSearch = "جستجوی کالا";
  static const String wareStored = "کالاهای انبار";
  static const String buyHistory = "سابقه خرید";
  static const String waresEdit = "ویرایش کالا";
  static const String submitDetailSelect = "انتخاب جزئیات فاکتور برای ارسال";
  static const String confirmSubmit = "تایید ارسال";
  static const String cheques = "چک ها";
  static const String wareHouses = "انبارها";
  static const String wareHouse = "انبار";
  static const String report = "گزارش";
  static const String monthlyReport = "گزارش ماهانه";
  static const String setting = "تنظیمات";
  static const String saveDbBackup = "پشتیبان اطلاعات";
}

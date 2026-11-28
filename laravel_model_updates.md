# تغییرات مدل‌های Laravel

مبنای دیتابیس این بازبینی: test1_backup_2026-11-15_06-00-01.sql.gz، سرور MySQL 8.0.46. سورس مدل‌ها همان ZIP قبلی است؛ SQL شامل سورس جدید PHP نیست. ستون‌های جدید شرح‌داده‌شده در این فایل در بک‌آپ جدید هم غایب‌اند و جدول banks وجود ندارد.

در مدل Invoice نیز تنظیمات کلید را مطابق PRIMARY KEY واقعی جدول اضافه کنید:

```php
protected $primaryKey = 'uuid';
protected $keyType = 'string';
public $incrementing = false;
```

ستون عددی id شماره فاکتور است و باقی می‌ماند. جدول people همچنان کلید اصلی عددی دارد؛ تنظیمات Person را تغییر ندهید.

محدودیت payload فعلی: SubmitDetail.toJson مقدار warehouse_cost_final را ارسال نمی‌کند؛ افزودن ستون و fillable به‌تنهایی آن را sync نمی‌کند. buy_price_snapshot در payload جزئیات ارسال alias همان price است و ستون مستقل لازم ندارد.

SQL همراه روی MySQL زنده تست نشده است. DDL ممکن است قفل موقت بگیرد و implicit commit دارد؛ ابتدا روی نسخه بازیابی‌شده آزمایش شود. snapshotهای قدیمی عمداً NULL می‌مانند، زیرا کاتالوگ امروز مدرک مقدار تاریخی نیست.

این فایل بر اساس مدل‌های داخل `khesht api.zip`، بک‌آپ MySQL همان فایل و جدول‌های Drift فعلی اپ نوشته شده است. تغییرات زیر فقط مربوط به `app/Models` هستند؛ فایل‌های موجود پروژه Flutter یا آخرین تغییرات آن‌ها نباید دست‌کاری شوند.

## تغییرات لازم

### `app/Models/Category.php`

در آرایه‌ی `$fillable`، فاصله‌ی انتهای نام ستون را حذف کنید:

```php
// غلط
'updated_by ',

// درست
'updated_by',
```

### `app/Models/Factory.php`

همان اصلاح را انجام دهید:

```php
// غلط
'updated_by ',

// درست
'updated_by',
```

### `app/Models/Invoice.php`

`marketer_uuid` را اضافه و فاصله‌ی انتهایی `updated_by` را حذف کنید:

```php
protected $fillable = [
    'id',
    'uuid',
    'date',
    'customer_uuid',
    'marketer_uuid',       // جدید
    'address_uuid',
    'order_by',
    'desc',
    'total',
    'discount',
    'remain',
    'total_weight',
    'remain_weight',
    'is_archive',
    'is_mark',
    'is_temp',
    'sms_allow',
    'sms_sent',
    'file',
    'created_by',
    'updated_by',          // اصلاح نام فعلی
];
```

### `app/Models/InvoiceDetail.php`

این ستون‌ها را به `$fillable` اضافه کنید تا snapshotهای تاریخچه‌ی فاکتور از payload اپ حذف نشوند:

```php
'buy_price_snapshot',
'sale_price_snapshot',
'ware_name_snapshot',
'ware_unit_snapshot',
'ware_unit_weight_snapshot',
'ware_number_per_pack_snapshot',
'ware_number_per_meter_snapshot',
'ware_length_snapshot',
'ware_width_snapshot',
'ware_thickness_snapshot',
```

### `app/Models/Pay.php`

ستون موجود `desc` در جدول سرور در مدل فعلی قابل mass-assignment نیست؛ آن را اضافه کنید:

```php
protected $fillable = [
    'uuid',
    'person_uuid',
    'cheque_uuid',
    'date',
    'pay_method',
    'amount',
    'type',
    'desc', // جدید
];
```

### `app/Models/Person.php`

سه فیلد جدید بازاریاب را به `$fillable` اضافه کنید:

```php
'marketer_uuid',
'marketer_document_mode',
'marketer_sms_copy_phone',
```

### `app/Models/PersonRoles.php`

این فایل نسخه‌ی قدیمی/تکراری مدل `PersonRole` است و جدول `person_roles` ستون `id` ندارد. در صورت باقی‌ماندن فایل، declaration کلاس را از این:

```php
class PersonRoles extends Model
```

به این تغییر دهید:

```php
class PersonRoles extends UuidModel
```

در غیر این صورت، این فایل را از استفاده‌ی برنامه خارج کنید و فقط `PersonRole.php` را نگه دارید. `PersonRole.php` فعلی چون از `UuidModel` استفاده می‌کند، درست است.

### `app/Models/Submit.php`

`driver_phone` را اضافه کنید. همچنین نام `purchase_uuid` با جدول فعلی سرور هم‌خوان نیست؛ ستون موجود جدول `purchase_id` است:

```php
protected $fillable = [
    'uuid',
    'date',
    'invoice_uuid',
    'driver_uuid',
    'driver_phone', // جدید
    'purchase_id',  // جایگزین purchase_uuid بر اساس جدول فعلی
    'address_uuid',
    'weight',
    'desc',
    'is_by_customer',
    'is_temp',
    'fare',
];
```

نکته: چون `StoreSubmitRequest.php` هنوز `purchase_uuid` را validate می‌کند، برای پشتیبانی واقعی از آن ورودی باید در Request/Service نیز UUID به `purchase_id` تبدیل شود؛ این مورد تغییر مدل نیست و در این فایل فقط mismatch مدل ثبت شده است.

### `app/Models/SubmitDetail.php`

نام `ware_color` در مدل فعلی با نام واقعی ستون دیتابیس (`wareColor`) مطابقت ندارد. آن را اصلاح کنید و فیلدهای جدید اپ را اضافه کنید:

```php
protected $fillable = [
    'uuid',
    'wareName',
    'wareColor',          // جایگزین ware_color
    'color_uuid',         // جدید برای sync فعلی اپ
    'submit_uuid',
    'ware_uuid',
    'supplier_uuid',
    'ware_house_uuid',
    'ware_house_type',
    'qty',
    'price',
    'warehouse_cost_final', // جدید
    'ware_name_snapshot',   // جدید
    'ware_unit_snapshot',   // جدید
    'ware_unit_weight_snapshot',
    'ware_number_per_pack_snapshot',
    'ware_number_per_meter_snapshot',
    'ware_length_snapshot',
    'ware_width_snapshot',
    'ware_thickness_snapshot',
    'weight',
    'costs',
    'from_lending',
];
```

### `app/Models/Ware.php`

این فیلد را به `$fillable` اضافه کنید:

```php
'sale_price_updated_at',
```

### `app/Models/WareHouse.php`

جدول فعلی `ware_houses` فقط `uuid`, `name`, `description`, `costs`, `created_at`, `updated_at` دارد. چون `created_by` و `updated_by` در آن جدول وجود ندارند، آرایه‌ی `$fillable` را به شکل زیر اصلاح کنید:

```php
protected $fillable = [
    'uuid',
    'name',
    'description',
    'costs',
];
```

### `app/Models/User.php`

مدل فعلی فیلدهای `email`, `active` و `role` را قابل mass-assignment کرده، درحالی‌که جدول `users` بک‌آپ این ستون‌ها را ندارد و به‌جای آن `username`, `is_active`, `is_admin` و permissionهای متعدد دارد. حداقل آرایه‌ی مدل باید با ستون واقعی جدول هماهنگ شود:

```php
protected $fillable = [
    'uuid',
    'name',
    'phone',
    'username',
    'password',
    'is_active',
    'is_admin',
    'last_login',
    'image_number',
    'device_id',
    'add_partner_pay',
    'main_calculation',
    'partners_menu',
    'just_own_created',
    'add_pay',
    'add_invoice',
    'send_sms',
    'supplier_menu',
    'report_menu',
    'firebase_token',
    'verify_code',
    'verify_code_expired_at',
];
```

اما این اصلاح به‌تنهایی کافی نیست: `AuthService.php` و `StoreUserRequest.php` نیز هنوز از `email`, `phone_number`, `active` و `role` استفاده می‌کنند، درحالی‌که این ستون‌ها در بک‌آپ فعلی وجود ندارند. قبل از deploy باید این mismatch احراز هویت نیز جداگانه تصمیم‌گیری و اصلاح شود.

### `app/Models/Bank.php` — فایل جدید

در ZIP مدل `Bank` وجود ندارد، درحالی‌که اپ Flutter به endpoint `bank` sync می‌کند و اسکریپت SQL نیز جدول `banks` را ایجاد می‌کند. فایل زیر را اضافه کنید:

```php
<?php

namespace App\Models;

class Bank extends UuidModel
{
    protected $fillable = [
        'uuid',
        'name',
        'sender',
        'balance_key',
        'account_number',
        'balance',
        'balance_date',
    ];
}
```

## ستون‌هایی که عمداً به سرور اضافه نشده‌اند

- `sync_status` در جدول‌های local: این ستون وضعیت صف sync روی دستگاه است، نه داده‌ی مرجع سرور. اضافه‌کردن آن به همه‌ی جدول‌های سرور لازم نیست.
- جدول‌های `summary`, `monthly_report`, `fetch`, `app_log` و cacheها: در اپ local/محاسباتی هستند و در مدل‌های API فعلی endpoint متناظر ندارند.
- ستون‌های قدیمی سرور مانند `id`, `customer_id`, `invoice_id`, `ware_id`, `file` و فیلدهای پیامک حذف نمی‌شوند؛ وجود داده‌ی قبلی و سازگاری نسخه‌های قدیمی ایجاب می‌کند باقی بمانند.

## موارد خارج از تغییر مدل که قبل از deploy باید بررسی شوند

1. برای `Bank` علاوه بر مدل، route/controller/service و اضافه‌شدن `Bank::class` به لیست مدل‌های `BaseService` لازم است؛ ZIP فعلی هیچ‌کدام را ندارد.
2. برای `purchase_uuid` باید mapping به `purchase_id` در Request/Service انجام شود؛ تغییر `$fillable` به‌تنهایی مقدار UUID را به ID تبدیل نمی‌کند.
3. در `BaseService::destroy()` و resourceهای قدیمی، بعضی مدل‌های UUID هنوز با منطق `id` کار می‌کنند. این موضوع با SQL این فایل تغییری نمی‌کند و باید در لایه‌ی سرویس جداگانه تست شود.

import 'package:get/get.dart' as getx;
import 'package:khesht/local/dao/category_color_dao.dart';
import 'package:khesht/local/dao/category_dao.dart';
import 'package:khesht/local/dao/color_dao.dart';
import 'package:khesht/local/dao/factory_dao.dart';
import 'package:khesht/local/dao/ware_dao.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/services/basic_api_service.dart';
import 'package:khesht/utils/sync_status.dart';

class WareRepository {
  late BasicApiService<Ware> _wareService;
  late BasicApiService<Factory> _factoryService;
  late BasicApiService<Category> _categoryService;
  late BasicApiService<CategoryColor> _categoryColorService;
  late BasicApiService<Color> _colorService;
  final WareDao _wareDao;
  final FactoryDao _factoryDao;
  final CategoryDao _categoryDao;
  final CategoryColorDao _categoryColorDao;
  final ColorDao _colorDao;

  WareRepository(
    this._wareDao,
    this._factoryDao,
    this._categoryDao,
    this._categoryColorDao,
    this._colorDao,
  ) {
    _wareService = BasicApiService<Ware>("ware", Ware.fromJson);
    _factoryService = BasicApiService<Factory>("factory", Factory.fromJson);
    _categoryService = BasicApiService<Category>("category", Category.fromJson);
    _categoryColorService = BasicApiService<CategoryColor>(
      "category_color",
      CategoryColor.fromJson,
    );
    _colorService = BasicApiService<Color>("color", Color.fromJson);
  }

  ///*******************            توابع دیتابیس               *******************///
  //<editor-fold desc=" ware">

  // دریافت لیست wares
  Future<List<Ware>> allWares() async {
    await _wareDao.normalizeDeletedWares();
    final allWares = await _wareDao.getAllWare();
    return allWares.toList().map((record) => Ware.fromData(record)).toList();
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestWareUpdatedAt() async {
    return await _wareDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Ware>> getWarePendingRecords() async {
    await _wareDao.normalizeDeletedWares();
    final pendingRecords = await _wareDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => Ware.fromData(record))
        .toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getWareDeletedRecords() async {
    // برای کالا هیچ درخواست حذف به سرور ارسال نمی‌شود؛ کالا فقط پنهان است.
    await _wareDao.normalizeDeletedWares();
    return [];
  }

  // دریافت کالاهای یک دسته بندی
  Future<List<Ware>> getCategoryWares(String categoryUuid) async {
    await _wareDao.normalizeDeletedWares();
    final pendingRecords = await _wareDao.getCategoryWares(categoryUuid);
    return pendingRecords
        .toList()
        .map((record) => Ware.fromData(record))
        .toList();
  }

  Future<bool> hasWareNameInCategory(
    String categoryUuid,
    String name, {
    String? excludingUuid,
  }) async {
    final normalizedName = _normalizeWareName(name);
    if (normalizedName.isEmpty) return false;
    final wares = await getCategoryWares(categoryUuid);
    return wares.any(
      (item) =>
          item.uuid != excludingUuid &&
          _normalizeWareName(item.name) == normalizedName,
    );
  }

  String _normalizeWareName(String value) {
    return value
        .replaceAll('ي', 'ی')
        .replaceAll('ى', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll('\u200c', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .toLowerCase();
  }

  Future<bool> markWareDeleted(String uuid, DateTime updatedAt) {
    return _wareDao.markWareDeleted(uuid, updatedAt);
  }

  Future<int> removeWareFromWarehouses(String uuid, DateTime updatedAt) {
    return _wareDao.removeWareFromWarehouses(uuid, updatedAt);
  }

  // دریافت کالاهای یک دسته بندی
  Future<List<Ware>> searchWares(String name) async {
    await _wareDao.normalizeDeletedWares();
    final pendingRecords = await _wareDao.searchWares(name);
    List<Ware> wares = pendingRecords
        .toList()
        .map((record) => Ware.fromData(record))
        .toList();
    wares.forEach((element) async {
      element.category = await getCategory(element.categoryUuid);
    });
    return wares;
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getWarePendingCount() async {
    var r = await _wareDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchWarePendingCount() {
    return _wareDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<Ware>> insertWares(List<dynamic> wareList) async {
    List<WareCompanion> insertWare = [];
    final ids = wareList
        .map((ware) => (ware as Ware).uuid)
        .whereType<String>()
        .toList();
    final previous = <String, WareData>{};
    for (var offset = 0; offset < ids.length; offset += 400) {
      final rows = await _wareDao.getWaresForUuids(
        ids.sublist(offset, (offset + 400).clamp(0, ids.length)),
      );
      previous.addAll({for (final row in rows) row.uuid: row});
    }
    for (var ware in wareList) {
      final old = previous[ware.uuid];
      if (old != null && old.salePrice == ware.salePrice) {
        ware.salePriceUpdatedAt ??= old.salePriceUpdatedAt;
      } else if (ware.syncStatus == SyncStatus.pending &&
          ware.salePrice != null) {
        ware.salePriceUpdatedAt = DateTime.now();
      }
      insertWare.add(Ware.toCompanion(ware));
    }
    if (insertWare.isNotEmpty) {
      try {
        await _wareDao.insertWares(insertWare);
      } catch (e) {
        return [];
      }
    }

    return insertWare.map((p) => Ware.fromCompanion(p)).toList();
  }

  Future<bool> updatePurchasePrice(
    String uuid,
    int price,
    DateTime updatedAt,
  ) => _wareDao.updatePurchasePrice(uuid, price, updatedAt);

  //</editor-fold>

  //<editor-fold desc=" Factory">

  // دریافت یک  کارخانه
  Future<Factory?> getFactory(String uuid) async {
    final factory = await _factoryDao.getFactory(uuid);
    if (factory == null) {
      return null;
    }
    return Factory.fromData(factory);
  }

  // دریافت لیست Factories
  Future<List<Factory>> allFactories() async {
    final allFactorys = await _factoryDao.getAllFactory();
    return allFactorys
        .toList()
        .map((record) => Factory.fromData(record))
        .toList();
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestFactoryUpdatedAt() async {
    return await _factoryDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Factory>> getFactoryPendingRecords() async {
    final pendingRecords = await _factoryDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => Factory.fromData(record))
        .toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getFactoryDeletedRecords() async {
    final pendingRecords = await _factoryDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getFactoryPendingCount() async {
    var r = await _factoryDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchFactoryPendingCount() {
    return _factoryDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<Factory>> insertFactories(List<dynamic> factoryList) async {
    List<FactoryCompanion> insertFactory = [];

    for (var factory in factoryList) {
      insertFactory.add(Factory.toCompanion(factory));
    }

    if (insertFactory.isNotEmpty) {
      try {
        await _factoryDao.insertFactories(insertFactory);
      } catch (e) {
        return [];
      }
    }

    return insertFactory.map((p) => Factory.fromCompanion(p)).toList();
  }

  //</editor-fold>

  //<editor-fold desc=" Category">

  // دریافت یک  دسته بندی
  Future<Category?> getCategory(String uuid) async {
    final categoryData = await _categoryDao.getCategory(uuid);
    if (categoryData == null) {
      return null;
    }
    Category category = Category.fromData(categoryData);
    category.factory = await getFactory(category.factoryUuid);
    return category;
  }

  /// Persists the hidden catalog records required by a miscellaneous invoice
  /// line as one operation.  The normal sync insert helpers intentionally
  /// swallow some remote-data errors; that is unsafe for this interactive
  /// flow because the invoice detail has a real FK to ware/category.
  Future<Ware> insertMiscellaneousWare({
    required Factory factory,
    required Category category,
    required Ware ware,
  }) async {
    final factoryUuid = factory.uuid;
    final categoryUuid = category.uuid;
    final wareUuid = ware.uuid;
    if (factoryUuid == null || categoryUuid == null || wareUuid == null) {
      throw StateError('شناسه کالای متفرقه کامل نیست');
    }

    await _wareDao.db.transaction(() async {
      await _factoryDao.insertFactories([Factory.toCompanion(factory)]);
      if (await _factoryDao.getFactory(factoryUuid) == null) {
        throw StateError('ثبت کارخانهٔ داخلی کالای متفرقه انجام نشد');
      }

      await _categoryDao.insertCategories([Category.toCompanion(category)]);
      if (await _categoryDao.getCategory(categoryUuid) == null) {
        throw StateError('ثبت دستهٔ داخلی کالای متفرقه انجام نشد');
      }

      await _wareDao.insertWares([Ware.toCompanion(ware)]);
      final savedWares = await _wareDao.getWaresForUuids([wareUuid]);
      if (savedWares.isEmpty) {
        throw StateError('ثبت کالای متفرقه در پایگاه داده انجام نشد');
      }
    });

    final saved = await _wareDao.getWaresForUuids([wareUuid]);
    if (saved.isEmpty) {
      throw StateError('کالای متفرقه پس از ثبت قابل بازیابی نیست');
    }
    return Ware.fromData(saved.first);
  }

  Future<Category?> getCategoryWithColors(String uuid) async {
    final categoryData = await _categoryDao.getCategoryComplete(uuid);
    if (categoryData == null) {
      // دسته‌بندی بدون رنگ هم باید قابل انتخاب و دارای کالاهایش باشد.
      // getCategoryComplete به‌دلیل join داخلی رنگ‌ها در این حالت رکوردی
      // برنمی‌گرداند.
      final baseCategory = await _categoryDao.getCategory(uuid);
      if (baseCategory == null) return null;

      final category = Category.fromData(baseCategory);
      category.factory = await getFactory(category.factoryUuid);
      final wares = await _wareDao.getCategoryWares(uuid);
      category.wares.addAll(wares.map(Ware.fromData));
      return category;
    }
    Category category = Category.fromData(categoryData.category);
    categoryData.categoryColors.forEach((element) {
      var cc = CategoryColor.fromData(element.categoryColorData);
      cc.color = Color.fromData(element.color);
      category.colors.add(cc);
    });
    categoryData.wares.forEach((element) {
      category.wares.add(Ware.fromData(element));
    });
    return category;
  }

  // دریافت لیست Categories
  Future<List<Category>> allCategories() async {
    final allCategories = await _categoryDao.getAllCategory();
    return allCategories
        .toList()
        .map((record) => Category.fromData(record))
        .toList();
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestCategoryUpdatedAt() async {
    return await _categoryDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Category>> getCategoryPendingRecords() async {
    final pendingRecords = await _categoryDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => Category.fromData(record))
        .toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getCategoryDeletedRecords() async {
    final pendingRecords = await _categoryDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // دریافت دسته بندی های یک کارخانه
  Future<List<Category>> getFactoryCategories(String factoryUuid) async {
    final pendingRecords = await _categoryDao.getFactoryCategories(factoryUuid);
    return pendingRecords
        .toList()
        .map((record) => Category.fromData(record))
        .toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getCategoryPendingCount() async {
    var r = await _categoryDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchCategoryPendingCount() {
    return _categoryDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<Category>> insertCategories(List<dynamic> categoryList) async {
    List<CategoryCompanion> insertCategory = [];

    for (var category in categoryList) {
      insertCategory.add(Category.toCompanion(category));
    }

    if (insertCategory.isNotEmpty) {
      try {
        await _categoryDao.insertCategories(insertCategory);
      } catch (e) {
        return [];
      }
    }

    return insertCategory.map((p) => Category.fromCompanion(p)).toList();
  }

  //</editor-fold>

  //<editor-fold desc=" CategoryColor">

  // دریافت لیست Categories
  Future<List<CategoryColor>> allCategoryColors() async {
    final allCategories = await _categoryColorDao.getAllCategoryColor();
    return allCategories
        .toList()
        .map((record) => CategoryColor.fromData(record))
        .toList();
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestCategoryColorUpdatedAt() async {
    return await _categoryColorDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<CategoryColor>> getCategoryColorPendingRecords() async {
    final pendingRecords = await _categoryColorDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => CategoryColor.fromData(record))
        .toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getCategoryColorDeletedRecords() async {
    final pendingRecords = await _categoryColorDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getCategoryColorPendingCount() async {
    var r = await _categoryColorDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchCategoryColorPendingCount() {
    return _categoryColorDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<CategoryColor>> insertCategoryColors(
    List<dynamic> categoryColorList,
  ) async {
    List<CategoryColorCompanion> insertCategoryColor = [];

    for (var categoryColor in categoryColorList) {
      insertCategoryColor.add(CategoryColor.toCompanion(categoryColor));
    }

    if (insertCategoryColor.isNotEmpty) {
      try {
        await _categoryColorDao.insertCategoryColors(insertCategoryColor);
      } catch (e) {
        return [];
      }
    }

    return insertCategoryColor
        .map((p) => CategoryColor.fromCompanion(p))
        .toList();
  }

  //</editor-fold>

  //<editor-fold desc=" color">

  // دریافت یک  رنگ
  Future<Color?> getColor(String uuid) async {
    final colorData = await _colorDao.getColor(uuid);
    if (colorData == null) {
      return null;
    }
    return Color.fromData(colorData);
  }

  // دریافت لیست colors
  Future<List<Color>> allColors() async {
    final allColors = await _colorDao.getAllColor();
    return allColors.toList().map((record) => Color.fromData(record)).toList();
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestColorUpdatedAt() async {
    return await _colorDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Color>> getColorPendingRecords() async {
    final pendingRecords = await _colorDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => Color.fromData(record))
        .toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getColorDeletedRecords() async {
    final pendingRecords = await _colorDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getColorPendingCount() async {
    var r = await _colorDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchColorPendingCount() {
    return _colorDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<Color>> insertColors(List<dynamic> colorList) async {
    List<ColorCompanion> insertColor = [];

    for (var color in colorList) {
      insertColor.add(Color.toCompanion(color));
    }
    if (insertColor.isNotEmpty) {
      try {
        await _colorDao.insertColors(insertColor);
      } catch (e) {
        return [];
      }
    }

    return insertColor.map((p) => Color.fromCompanion(p)).toList();
  }

  //</editor-fold>

  ///*******************            توابع سرور               *******************///
  //<editor-fold desc=" ware">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Ware>> fetchWareObjects(DateTime? latestUpdatedAt) async {
    final remoteWare = await _wareService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertWares(remoteWare);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Ware>> syncWareChanges(List<Ware> pendingRecords) async {
    try {
      // ارسال تغییرات به سرور
      List<Ware> synced = await _wareService.syncWithServer(
        pendingRecords,
        (p) => p.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        await _wareDao.updateSyncStatus(
          record.uuid ?? "",
          SyncStatus.synced,
          record.updatedAt ?? DateTime.now(),
        );
      }
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncWareDeleted(List<String> deletedRecords) async {
    // کالاها حذف نمی‌شوند. این متد برای سازگاری با کدهای قدیمی باقی مانده
    // ولی عمداً هیچ درخواست حذف به سرور ارسال نمی‌کند.
    await _wareDao.normalizeDeletedWares();
    return [];
  }

  //</editor-fold>

  //<editor-fold desc=" Factory">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Factory>> fetchFactoryObjects(DateTime? latestUpdatedAt) async {
    final remoteFactory = await _factoryService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertFactories(remoteFactory);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Factory>> syncFactoryChanges(List<Factory> pendingRecords) async {
    try {
      // ارسال تغییرات به سرور
      List<Factory> synced = await _factoryService.syncWithServer(
        pendingRecords,
        (p) => p.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        await _factoryDao.updateSyncStatus(
          record.uuid ?? "",
          SyncStatus.synced,
          record.updatedAt ?? DateTime.now(),
        );
      }
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncFactoryDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _factoryService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _factoryDao.deleteFactory(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }
  //</editor-fold>

  //<editor-fold desc=" Category">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Category>> fetchCategoryObjects(DateTime? latestUpdatedAt) async {
    final remoteCategory = await _categoryService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertCategories(remoteCategory);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Category>> syncCategoryChanges(
    List<Category> pendingRecords,
  ) async {
    try {
      // ارسال تغییرات به سرور
      List<Category> synced = await _categoryService.syncWithServer(
        pendingRecords,
        (p) => p.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        await _categoryDao.updateSyncStatus(
          record.uuid ?? "",
          SyncStatus.synced,
          record.updatedAt ?? DateTime.now(),
        );
      }
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncCategoryDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _categoryService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _categoryDao.deleteCategory(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }
  //</editor-fold>

  //<editor-fold desc=" CategoryColor">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<CategoryColor>> fetchCategoryColorObjects(
    DateTime? latestUpdatedAt,
  ) async {
    final remoteCategoryColor = await _categoryColorService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertCategoryColors(remoteCategoryColor);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<CategoryColor>> syncCategoryColorChanges(
    List<CategoryColor> pendingRecords,
  ) async {
    try {
      // ارسال تغییرات به سرور
      List<CategoryColor> synced = await _categoryColorService.syncWithServer(
        pendingRecords,
        (p) => p.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        await _categoryColorDao.updateSyncStatus(
          record.uuid ?? "",
          SyncStatus.synced,
          record.updatedAt ?? DateTime.now(),
        );
      }
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncCategoryColorDeleted(
    List<String> deletedRecords,
  ) async {
    try {
      List<String> synced = await _categoryColorService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _categoryColorDao.deleteCategoryColor(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }
  //</editor-fold>

  //<editor-fold desc=" color">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Color>> fetchColorObjects(DateTime? latestUpdatedAt) async {
    final remoteColor = await _colorService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertColors(remoteColor);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Color>> syncColorChanges(List<Color> pendingRecords) async {
    try {
      // ارسال تغییرات به سرور
      List<Color> synced = await _colorService.syncWithServer(
        pendingRecords,
        (p) => p.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        await _colorDao.updateSyncStatus(
          record.uuid ?? "",
          SyncStatus.synced,
          record.updatedAt ?? DateTime.now(),
        );
      }
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncColorDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _colorService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _colorDao.deleteColor(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }

  //</editor-fold>
}

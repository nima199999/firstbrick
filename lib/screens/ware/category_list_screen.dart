import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/build_mode.dart';
import 'package:khesht/ui/items/ware_list_item.dart';

class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({Key? key}) : super(key: key);

  @override
  _CategoryListScreenState createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen>
    with TickerProviderStateMixin {
  final _wareController = Get.find<WareController>();
  final _mainController = Get.find<MainController>();
  late ScrollController _scrollController;
  late List<AnimationController> _animationControllers;
  bool _animationsInitialized = false;
  final Set<String> _expandedCategories = {};
  final Set<String> _loadingCategories = {};
  String? _focusedCategoryKey;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _scrollController = ScrollController();
    _animationControllers = [];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // بعد از build شدن
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.jumpTo(
        _wareController.getScrollOffset(_mainController.selectedScreen.value),
      );
      _initializeAnimations();
    });
  }

  void _initializeAnimations() {
    if (_animationsInitialized) return;
    final factories = _wareController.factories.value;
    _animationControllers = List.generate(
      factories.length,
      (index) => AnimationController(
        vsync: this,
        duration: Duration(
          milliseconds:
              (AppDimensions.baseAnimation +
                      (log(index + 1) * AppDimensions.animationStepAdd).round())
                  .toInt(),
        ),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (var controller in _animationControllers) {
        controller.forward();
      }
    });

    _animationsInitialized = true;
  }

  Future<void> _loadCategoryWares(Category category, String categoryKey) async {
    try {
      await _wareController.selectCategory(category);
      if (!mounted || _focusedCategoryKey != categoryKey) return;

      final loadedCategory = _wareController.selectedCategory;
      category.wares = loadedCategory.wares;
      category.colors = loadedCategory.colors;
      category.factory = _wareController.selectedFactory;
      for (final ware in category.wares) {
        ware.category = category;
      }
    } catch (_) {
      if (mounted) {
        Get.snackbar('گروه کالا', 'دریافت فهرست کالاها انجام نشد.');
      }
    } finally {
      if (mounted) {
        setState(() => _loadingCategories.remove(categoryKey));
      }
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _scrollController.dispose();
    for (var controller in _animationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WareController>(
      id: AppGetxId.categoryList,
      builder: (cont) {
        return Obx(
          () => _categoriesList(_wareController.selectedFactory.categories),
        );
      },
    );
  }

  Widget _categoriesList(List<Category> categories) {
    // اگر تعداد آیتم‌ها تغییر کرد، انیمیشن‌ها را آپدیت کن
    if (categories.length != _animationControllers.length) {
      _updateAnimationControllers(categories.length);
    }

    final activeCategories = _wareController.activeOnly.value
        ? categories.where((category) => category.isActive).toList()
        : categories;
    final shownCategories = _moveCategoryToTop(
      activeCategories,
      _focusedCategoryKey,
    );
    return ReorderableListView.builder(
      scrollController: _scrollController,
      buildDefaultDragHandles: false,
      itemCount: shownCategories.length,
      onReorder: (oldIndex, newIndex) {
        _wareController.reorderFactoryCategories(
          _wareController.selectedFactory.uuid ?? '',
          shownCategories,
          oldIndex,
          newIndex,
        );
      },
      itemBuilder: (context, index) {
        final itemIndex = index;
        if (itemIndex >= _animationControllers.length) return const SizedBox();

        final category = shownCategories[itemIndex];
        final categoryKey = category.uuid ?? category.name;
        final isExpanded = _expandedCategories.contains(categoryKey);
        final animation = Tween<double>(begin: 100, end: 0).animate(
          CurvedAnimation(
            parent: _animationControllers[itemIndex],
            curve: Curves.easeInQuart,
          ),
        );

        return ReorderableDelayedDragStartListener(
          enabled: !isMarketerBuild,
          key: ValueKey(category.uuid ?? categoryKey),
          index: index,
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, animation.value),
                child: Opacity(
                  opacity: animation.value == 100 ? 0 : 1,
                  child: child,
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Material(
                color: Colors.white,
                elevation: 2,
                borderRadius: BorderRadius.circular(22),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () async {
                        if (isExpanded && _focusedCategoryKey == categoryKey) {
                          setState(() {
                            _focusedCategoryKey = null;
                            _expandedCategories.clear();
                          });
                          return;
                        }
                        setState(() {
                          _focusedCategoryKey = categoryKey;
                          _expandedCategories
                            ..clear()
                            ..add(categoryKey);
                          _loadingCategories
                            ..clear()
                            ..add(categoryKey);
                        });
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!mounted || !_scrollController.hasClients) return;
                          _scrollController.animateTo(
                            0,
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                          );
                        });
                        unawaited(_loadCategoryWares(category, categoryKey));
                      },
                      onDoubleTap: isMarketerBuild
                          ? null
                          : () async {
                              await _wareController.selectCategory(category);
                              WareDialogs.addCategory(
                                context,
                                category: _wareController.selectedCategory,
                                then: _wareController.saveCategory,
                              );
                            },
                      child: SizedBox(
                        height: 76,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Row(
                            children: [
                              Expanded(
                                child: Center(
                                  child: Text(
                                    category.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
                                    style: const TextStyle(fontSize: 23),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      child: isExpanded
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_loadingCategories.contains(categoryKey))
                                  const Padding(
                                    padding: EdgeInsets.all(18),
                                    child: SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                      ),
                                    ),
                                  )
                                else if (category.wares.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(18),
                                    child: Text(
                                      'برای این زیرگروه کالایی ثبت نشده است.',
                                    ),
                                  )
                                else
                                  _categoryWaresList(category),
                              ],
                            )
                          : const SizedBox(width: double.infinity, height: 0),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _categoryWaresList(Category category) {
    final wares = category.wares
        .where((ware) => !_wareController.activeOnly.value || ware.isActive)
        .toList();

    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: wares.length,
      onReorder: (oldIndex, newIndex) {
        _wareController.reorderCategoryWares(
          category.uuid ?? '',
          wares,
          oldIndex,
          newIndex,
        );
      },
      itemBuilder: (context, index) {
        final ware = wares[index];
        return ReorderableDelayedDragStartListener(
          key: ValueKey(ware.uuid ?? 'category-ware-$index'),
          enabled: !isMarketerBuild,
          index: index,
          child: WareListItem(ware: ware, reorderable: true),
        );
      },
    );
  }

  void _updateAnimationControllers(int newLength) {
    // کنترلرهای اضافی را dispose کن
    if (newLength < _animationControllers.length) {
      for (var i = newLength; i < _animationControllers.length; i++) {
        _animationControllers[i].dispose();
      }
      _animationControllers = _animationControllers.sublist(0, newLength);
    }
    // کنترلرهای جدید اضافه کن
    else {
      final additionalCount = newLength - _animationControllers.length;
      for (var i = 0; i < additionalCount; i++) {
        final index = _animationControllers.length + i;
        _animationControllers.add(
          AnimationController(
            vsync: this,
            duration: Duration(
              milliseconds:
                  (AppDimensions.baseAnimation +
                          (log(index + 1) * AppDimensions.animationStepAdd)
                              .round())
                      .toInt(),
            ),
          )..forward(),
        );
      }
    }
  }

  List<Category> _moveCategoryToTop(
    List<Category> categories,
    String? categoryKey,
  ) {
    if (categoryKey == null) return categories;
    final index = categories.indexWhere(
      (category) => (category.uuid ?? category.name) == categoryKey,
    );
    if (index <= 0) return categories;
    return [
      categories[index],
      ...categories.take(index),
      ...categories.skip(index + 1),
    ];
  }
}

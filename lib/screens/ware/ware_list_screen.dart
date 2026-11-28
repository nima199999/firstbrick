import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/items/ware_list_item.dart';
import 'package:khesht/ui/widgets/ware_catalog_header.dart';
import 'package:khesht/utils/build_mode.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';

class WareListScreen extends StatefulWidget {
  const WareListScreen({Key? key}) : super(key: key);

  @override
  State<WareListScreen> createState() => _WareListScreenState();
}

class _WareListScreenState extends State<WareListScreen> {
  final _wareController = Get.find<WareController>();
  final _mainController = Get.find<MainController>();
  late final ScrollController _scrollController;
  bool _showCategoryMenu = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final offset = _wareController.getScrollOffset(
        _mainController.selectedScreen.value,
      );
      _scrollController.jumpTo(
        offset.clamp(0.0, _scrollController.position.maxScrollExtent),
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_wareController.selectMode) return _buildSelectMode();
    return _buildModernList();
  }

  Widget _buildModernList() {
    return Container(
      color: const Color(0xFFF2F6FB),
      child: GetBuilder<WareController>(
        id: AppGetxId.wareList,
        builder: (cont) {
          final allWares = cont.selectedCategory.wares.toList();
          final visibleWares = allWares
              .where(
                (ware) => !_wareController.activeOnly.value || ware.isActive,
              )
              .toList();

          return Stack(
            children: [
              CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _PinnedCatalogSelectionDelegate(
                      extent: _catalogSelectionExtent,
                      child: _buildFactoryCategoryButton(),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        child: _showCategoryMenu
                            ? _buildCategoryMenu()
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  if (visibleWares.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text('کالایی یافت نشد')),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 94),
                      sliver: SliverReorderableList(
                        itemCount: visibleWares.length,
                        onReorder: (oldIndex, newIndex) {
                          _wareController.reorderCategoryWares(
                            cont.selectedCategory.uuid ?? '',
                            visibleWares,
                            oldIndex,
                            newIndex,
                          );
                        },
                        itemBuilder: (context, index) {
                          final ware = visibleWares[index];
                          return ReorderableDelayedDragStartListener(
                            key: ValueKey(ware.uuid ?? 'modern-ware-$index'),
                            enabled: !isMarketerBuild,
                            index: index,
                            child: _ModernWareCard(
                              ware: ware,
                              categoryName: cont.selectedCategory.name,
                              onDoubleTap: isMarketerBuild
                                  ? null
                                  : () {
                                      _wareController.selectWare(ware);
                                      _wareController.setEditSelectionMode(
                                        false,
                                      );
                                      _mainController.to(ScreenNames.waresEdit);
                                    },
                              onTap: _wareController.editSelectionMode.value
                                  ? () {
                                      _wareController.selectWare(ware);
                                      _wareController.setEditSelectionMode(
                                        false,
                                      );
                                      _mainController.to(ScreenNames.waresEdit);
                                    }
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
              Positioned(
                left: 18,
                bottom: 18,
                child: FloatingActionButton(
                  heroTag: 'add-ware',
                  onPressed:
                      _wareController.selectedCategory.uuid?.isNotEmpty == true
                      ? _addWare
                      : null,
                  tooltip: 'افزودن کالا',
                  child: const Icon(Icons.add_rounded, size: 30),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _warehouseNavigationCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Material(
        color: const Color(0xFFF7FAFF),
        elevation: 5,
        shadowColor: const Color(0x3A0A2342),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFF2F6FB0), width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            _mainController.to(ScreenNames.wareStored);
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 122),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 53,
                        height: 53,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD5E7FA),
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: const Icon(
                          Icons.warehouse_outlined,
                          color: Color(0xFF123A73),
                          size: 31,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Expanded(
                        child: Text(
                          'انبارها',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: Color(0xFF0C1B35),
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'مشاهده و مدیریت موجودی انبار',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 190,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
                child: CustomPaint(
                  painter: _WareArchPainter(),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: IconButton(
                tooltip: 'بازگشت',
                onPressed: _mainController.goBack,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Color(0xFF0C1B35),
                  size: 30,
                ),
              ),
            ),
            Positioned(
              top: 18,
              right: 20,
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  const Icon(
                    Icons.view_in_ar_rounded,
                    color: Color(0xFFF08B1D),
                    size: 43,
                  ),
                  const SizedBox(width: 7),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'دنیای آجر',
                        style: TextStyle(
                          color: Color(0xFF0C1B35),
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                      Text(
                        'مدیریت خرید و فروش',
                        style: TextStyle(
                          color: const Color(0xFF0C1B35).withOpacity(.58),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              right: 20,
              bottom: 18,
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  Container(
                    width: 53,
                    height: 53,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4ECF7),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: Color(0xFF123A73),
                      size: 31,
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Text(
                    'فهرست کالاها',
                    style: TextStyle(
                      color: Color(0xFF0C1B35),
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFactoryCategoryButton() {
    final category = _wareController.selectedCategory;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 2),
      child: Column(
        children: [
          _selectedFactoryCard(),
          if (category.name.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            _categoryCard(
              category,
              selected: true,
              onPressed: _toggleCategoryMenu,
            ),
          ],
        ],
      ),
    );
  }

  double get _catalogSelectionExtent =>
      _wareController.selectedCategory.name.trim().isEmpty ? 140 : 244;

  void _addWare() {
    final category = _wareController.selectedCategory;
    if (category.uuid?.isNotEmpty != true) {
      Get.snackbar('افزودن کالا', 'ابتدا یک گروه را انتخاب کنید.');
      return;
    }

    final ware = Ware(categoryUuid: category.uuid!);
    ware.category = category;
    category.factory ??= _wareController.selectedFactory;
    _wareController.selectWare(ware);
    _wareController.setEditSelectionMode(false);
    _mainController.to(ScreenNames.waresEdit);
  }

  void _toggleCategoryMenu() {
    final showMenu = !_showCategoryMenu;
    setState(() => _showCategoryMenu = showMenu);
    if (showMenu && _scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  Widget _selectedFactoryCard() {
    final factory = _wareController.selectedFactory;
    final address = factory.address?.trim();
    return Material(
      color: factory.isActive
          ? const Color(0xFFF7FAFF)
          : const Color(0xFFF0F0F0),
      elevation: 5,
      shadowColor: const Color(0x4A0A2342),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFF203E73), width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () =>
            _mainController.to(ScreenNames.factories, rememberScreen: false),
        child: Container(
          constraints: const BoxConstraints(minHeight: 122),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.factory_outlined,
                      color: Color(0xFF203E73),
                      size: 28,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        factory.name,
                        textAlign: TextAlign.right,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF0C1B35),
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF64748B),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    address?.isNotEmpty == true
                        ? address!
                        : 'دسته‌بندی‌های کالا',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryMenu() {
    final selectedCategory = _wareController.selectedCategory;
    final categories = _wareController.selectedFactory.categories.where((
      category,
    ) {
      if (category.uuid?.isNotEmpty == true) {
        return category.uuid != selectedCategory.uuid;
      }
      return !identical(category, selectedCategory);
    }).toList();
    return _buildDropdownPanel(
      children: categories
          .map(
            (category) => _categoryCard(
              category,
              onPressed: () => _selectCategory(category),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDropdownPanel({required List<Widget> children}) {
    if (children.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text('موردی برای نمایش وجود ندارد.'),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _categoryCard(
    Category category, {
    bool selected = false,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? const Color(0xFFEAF7EE) : Colors.white,
        elevation: 2,
        shadowColor: const Color(0x300A2342),
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onPressed,
          child: SizedBox(
            height: 76,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Center(
                child: Text(
                  category.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: const TextStyle(fontSize: 23),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectCategory(Category category) async {
    await _wareController.selectCategory(category);
    if (!mounted) return;
    setState(() => _showCategoryMenu = false);
  }

  Widget _buildStats(List<Ware> wares) {
    final activeCount = wares.where((ware) => ware.isActive).length;
    final colorCount = _wareController.selectedCategory.colors
        .where((color) => color.syncStatus != SyncStatus.deleted)
        .length;
    final priced = wares.where((ware) => (ware.buyPrice ?? 0) > 0).toList();
    final averageBuy = priced.isEmpty
        ? 0
        : (priced.fold<int>(0, (sum, ware) => sum + (ware.buyPrice ?? 0)) /
                  priced.length)
              .round();

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 13),
      child: Row(
        children: [
          _WareStatCard(
            title: 'تعداد کالا',
            value: _digits(wares.length.toString()),
            icon: Icons.inventory_2_outlined,
            color: const Color(0xFF142B4A),
            background: const Color(0xFFEAF0F8),
          ),
          const SizedBox(width: 7),
          _WareStatCard(
            title: 'فعال',
            value: _digits(activeCount.toString()),
            icon: Icons.check_circle_outline,
            color: const Color(0xFF27834C),
            background: const Color(0xFFEAF7EE),
          ),
          const SizedBox(width: 7),
          _WareStatCard(
            title: 'رنگ‌ها',
            value: _digits(colorCount.toString()),
            icon: Icons.palette_outlined,
            color: const Color(0xFF203E73),
            background: const Color(0xFFEAF0FB),
          ),
          const SizedBox(width: 7),
          _WareStatCard(
            title: 'میانگین خرید',
            value: _formatMoney(averageBuy),
            suffix: 'میلیون تومان',
            icon: Icons.sell_outlined,
            color: const Color(0xFFB26A13),
            background: const Color(0xFFFFF3DE),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectMode() {
    return GetBuilder<WareController>(
      id: AppGetxId.wareList,
      builder: (cont) {
        return Obx(() {
          final wares = _wareController.activeOnly.value
              ? cont.selectedCategory.wares
                    .where((ware) => ware.isActive)
                    .toList()
              : cont.selectedCategory.wares;
          final showCatalogHeader =
              !_wareController.warehouseInventorySelectionMode;
          final itemOffset = showCatalogHeader ? 1 : 0;
          return Stack(
            children: [
              ReorderableListView.builder(
                scrollController: _scrollController,
                padding: EdgeInsets.only(bottom: showCatalogHeader ? 94 : 0),
                buildDefaultDragHandles: false,
                itemCount: wares.length + itemOffset,
                onReorder: (oldIndex, newIndex) {
                  if (!showCatalogHeader || oldIndex == 0 || newIndex == 0) {
                    if (!showCatalogHeader) {
                      _wareController.reorderCategoryWares(
                        cont.selectedCategory.uuid ?? '',
                        wares,
                        oldIndex,
                        newIndex,
                      );
                    }
                    return;
                  }
                  _wareController.reorderCategoryWares(
                    cont.selectedCategory.uuid ?? '',
                    wares,
                    oldIndex - 1,
                    newIndex - 1,
                  );
                },
                itemBuilder: (context, index) {
                  if (showCatalogHeader && index == 0) {
                    return KeyedSubtree(
                      key: ValueKey('ware-catalog-header'),
                      child: WareCatalogHeader(
                        showCategory: true,
                        showWarehouseNavigation:
                            !_wareController.warehouseInventorySelectionMode,
                      ),
                    );
                  }
                  final ware = wares[index - itemOffset];
                  return ReorderableDelayedDragStartListener(
                    enabled:
                        !isMarketerBuild &&
                        !_wareController.warehouseInventorySelectionMode,
                    key: ValueKey(ware.uuid ?? 'ware-${index - itemOffset}'),
                    index: index,
                    child: WareListItem(ware: ware, reorderable: true),
                  );
                },
              ),
              if (!_wareController.warehouseInventorySelectionMode)
                Positioned(
                  left: 18,
                  bottom: 18,
                  child: FloatingActionButton(
                    heroTag: 'add-ware-select-mode',
                    onPressed: cont.selectedCategory.uuid?.isNotEmpty == true
                        ? _addWare
                        : null,
                    tooltip: 'افزودن کالا',
                    child: const Icon(Icons.add_rounded, size: 30),
                  ),
                ),
            ],
          );
        });
      },
    );
  }
}

class _PinnedCatalogSelectionDelegate extends SliverPersistentHeaderDelegate {
  final double extent;
  final Widget child;

  const _PinnedCatalogSelectionDelegate({
    required this.extent,
    required this.child,
  });

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F6FB),
        boxShadow: overlapsContent
            ? const [
                BoxShadow(
                  color: Color(0x240A2342),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ]
            : const [],
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedCatalogSelectionDelegate oldDelegate) =>
      oldDelegate.extent != extent || oldDelegate.child != child;
}

class _ModernWareCard extends StatelessWidget {
  final Ware ware;
  final String categoryName;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;

  const _ModernWareCard({
    required this.ware,
    required this.categoryName,
    this.onTap,
    this.onDoubleTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = [
      categoryName.trim(),
      ware.name.trim(),
    ].where((part) => part.isNotEmpty).join(' ، ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          elevation: 2,
          shadowColor: const Color(0x300A2342),
          child: Container(
            constraints: const BoxConstraints(minHeight: 132),
            padding: const EdgeInsets.fromLTRB(18, 15, 18, 15),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF0C1B35),
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (!isMarketerBuild)
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Icon(
                            Icons.drag_indicator_rounded,
                            color: Color(0xFF9AA7B8),
                          ),
                        ),
                    ],
                  ),
                  if ((ware.buyPrice ?? 0) > 0 ||
                      (ware.salePrice ?? 0) > 0 ||
                      (ware.numberPerPack ?? 0) > 0) ...[
                    const SizedBox(height: 12),
                    _buildMetricTable(ware),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricTable(Ware ware) {
    final titles = <String>[];
    final values = <String>[];

    if ((ware.buyPrice ?? 0) > 0) {
      titles.add('خرید');
      values.add('${_formatRial(ware.buyPrice!)} ${AppStrings.rial}');
    }
    if ((ware.numberPerPack ?? 0) > 0) {
      titles.add('تعداد در بسته');
      values.add(_digits(ware.numberPerPack!.toString()));
    }
    if ((ware.salePrice ?? 0) > 0) {
      titles.add('فروش');
      values.add('${_formatRial(ware.salePrice!)} ${AppStrings.rial}');
    }

    return Row(
      children: List.generate(titles.length, (index) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: index == titles.length - 1 ? 0 : 6),
            child: Container(
              constraints: const BoxConstraints(minHeight: 62),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    titles[index],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      values[index],
                      maxLines: 1,
                      style: const TextStyle(
                        color: Color(0xFF0C1B35),
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _WareStatCard extends StatelessWidget {
  final String title;
  final String value;
  final String? suffix;
  final IconData icon;
  final Color color;
  final Color background;

  const _WareStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 119,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(21),
          boxShadow: const [
            BoxShadow(
              color: Color(0x170A2342),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 25, color: color),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (suffix != null)
              Text(
                suffix!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WareArchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE6EEF8), Color(0xFFF9FBFE)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, background);
    final brick = Paint()..color = const Color(0xFFD7A16E).withOpacity(.38);
    final darkBrick = Paint()..color = const Color(0xFFA96337).withOpacity(.25);
    final archWidth = size.width * .62;
    final base = size.height * .82;
    for (var i = 0; i < 4; i++) {
      final left = -archWidth * .3 + i * archWidth * .26;
      final rect = Rect.fromLTWH(
        left,
        size.height * .18,
        archWidth * .22,
        base,
      );
      canvas.drawRect(rect, brick);
      canvas.drawArc(
        Rect.fromLTWH(
          left,
          size.height * .02,
          archWidth * .22,
          archWidth * .36,
        ),
        3.14,
        3.14,
        false,
        brick,
      );
      canvas.drawLine(
        Offset(rect.left + 8, rect.top),
        Offset(rect.left + 8, base),
        darkBrick,
      );
    }
    final wash = Paint()
      ..shader = LinearGradient(
        colors: [Colors.transparent, const Color(0xFFF8FBFF).withOpacity(.9)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, wash);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

String _digits(String value) {
  const latin = '0123456789';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  return value.split('').map((char) {
    final index = latin.indexOf(char);
    return index < 0 ? char : persian[index];
  }).join();
}

String _formatMoney(int rial) {
  final value = (rial / 10000000).round().toString();
  final grouped = value.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '٬',
  );
  return _digits(grouped);
}

String _formatRial(int rial) {
  final grouped = rial.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '٬',
  );
  return _digits(grouped);
}

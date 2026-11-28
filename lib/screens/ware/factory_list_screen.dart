import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/ui/widgets/search_history_button.dart';
import 'package:khesht/utils/build_mode.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/search_history.dart';
import 'package:khesht/utils/search_utils.dart';

class FactoryListScreen extends StatefulWidget {
  const FactoryListScreen({Key? key}) : super(key: key);

  @override
  State<FactoryListScreen> createState() => _FactoryListScreenState();
}

class _FactoryListScreenState extends State<FactoryListScreen> {
  final _wareController = Get.find<WareController>();
  final _mainController = Get.find<MainController>();
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final List<String> _searchHistory = [];
  late final ScrollController _scrollController;
  String? _focusedFactoryKey;
  String? _loadingFactoryKey;
  String? _movingFactoryKey;
  String? _isolatedFactoryKey;
  String? _closingFactoryKey;
  String? _pinnedFactoryKey;

  @override
  void initState() {
    super.initState();
    _wareController.isFactoryMenuOpen = false;
    _scrollController = ScrollController();
    _scrollController.addListener(_handleSearchScroll);
    _wareController.loadFactories();
    _wareController.loadCatalogSummary();
    _searchController.addListener(() => setState(() {}));
    _searchFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
    _loadSearchHistory();
  }

  double get _searchHistoryExtent =>
      _searchFocusNode.hasFocus && _searchHistory.isNotEmpty
      ? (_searchHistory.length > 3 ? 3 : _searchHistory.length) * 42.0 + 7
      : 0;

  Future<void> _loadSearchHistory() async {
    final history = await SearchHistoryStore.load('factories');
    if (mounted) {
      setState(() {
        _searchHistory
          ..clear()
          ..addAll(history.take(3));
      });
    }
  }

  void _finishSearch() {
    SearchHistoryStore.add('factories', _searchController.text).then((_) {
      if (mounted) _loadSearchHistory();
    });
    _searchFocusNode.unfocus();
  }

  void _handleSearchScroll() {
    if (_searchFocusNode.hasFocus) _finishSearch();
  }

  void _selectSearchHistory(String value) {
    _searchController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    _searchFocusNode.requestFocus();
    _searchFocusNode.unfocus();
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
    _wareController.isFactoryMenuOpen = false;
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final showActiveOnly = _wareController.activeOnly.value;
      return Container(
        color: const Color(0xFFF2F6FB),
        child: GetBuilder<WareController>(
          id: AppGetxId.factoryList,
          builder: (cont) {
            final matchingFactories = AppSearch.exactMatchesFirst(
              cont.factories.where((factory) {
                final active = !showActiveOnly || factory.isActive;
                return active &&
                    AppSearch.matches(factory.name, _searchController.text);
              }),
              _searchController.text,
              (factory) => factory.name,
            );
            final orderedFactories = _moveFactoryToTop(
              matchingFactories,
              _closingFactoryKey ?? _pinnedFactoryKey,
            );
            final factories = _isolatedFactoryKey == null
                ? orderedFactories
                : cont.factories
                      .where(
                        (factory) =>
                            _factoryKey(factory) == _isolatedFactoryKey,
                      )
                      .toList();

            if (_isolatedFactoryKey != null && factories.isNotEmpty) {
              return _buildFocusedFactoryView(factories.first);
            }

            return NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollStartNotification) {
                  _handleSearchScroll();
                }
                return false;
              },
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  if (!_wareController.warehouseInventorySelectionMode)
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _PinnedCatalogControlsDelegate(
                        extraExtent: _searchHistoryExtent,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildSearchBox(),
                            if (_searchHistoryExtent > 0)
                              SearchHistoryList(
                                history: _searchHistory,
                                onSelected: _selectSearchHistory,
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (!_wareController.warehouseInventorySelectionMode &&
                      _focusedFactoryKey == null)
                    SliverToBoxAdapter(child: _warehouseNavigationCard()),
                  if (factories.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text('کالایی یافت نشد')),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 22),
                      sliver: SliverReorderableList(
                        itemCount: factories.length,
                        onReorder: (oldIndex, newIndex) {
                          if (_isolatedFactoryKey != null ||
                              _movingFactoryKey != null) {
                            return;
                          }
                          _wareController.reorderFactories(
                            factories,
                            oldIndex,
                            newIndex,
                          );
                        },
                        itemBuilder: (context, index) {
                          final factory = factories[index];
                          final factoryKey = _factoryKey(factory);
                          return ReorderableDelayedDragStartListener(
                            key: ValueKey(factoryKey),
                            enabled:
                                !isMarketerBuild &&
                                _isolatedFactoryKey == null &&
                                _movingFactoryKey == null,
                            index: index,
                            child: _FactoryCard(
                              factory: factory,
                              expanded: _focusedFactoryKey == factoryKey,
                              loading: _loadingFactoryKey == factoryKey,
                              highlighted: _closingFactoryKey == factoryKey,
                              onReorderCategories: (oldIndex, newIndex) {
                                _wareController.reorderFactoryCategories(
                                  factory.uuid ?? '',
                                  factory.categories,
                                  oldIndex,
                                  newIndex,
                                );
                              },
                              onOpen: (cardContext) {
                                _toggleFactory(
                                  factory,
                                  factoryKey,
                                  cardContext,
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      );
    });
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

  Widget _buildFocusedFactoryView(Factory factory) {
    final factoryKey = _factoryKey(factory);
    final expanded = _focusedFactoryKey == factoryKey;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: _FactoryCard(
            factory: factory,
            expanded: false,
            loading: false,
            highlighted: true,
            onOpen: (cardContext) {
              _toggleFactory(factory, factoryKey, cardContext);
            },
          ),
        ),
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollStartNotification) {
                _handleSearchScroll();
              }
              return false;
            },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 650),
              switchInCurve: Curves.easeInOutCubic,
              switchOutCurve: Curves.easeInOutCubic,
              transitionBuilder: (child, animation) {
                return ClipRect(
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, -0.12),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                );
              },
              child: expanded
                  ? SingleChildScrollView(
                      key: const ValueKey('factory-categories-open'),
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 22),
                      child: _FactoryCategories(
                        categories: factory.categories,
                        loading: _loadingFactoryKey == factoryKey,
                        onReorder: (oldIndex, newIndex) {
                          _wareController.reorderFactoryCategories(
                            factory.uuid ?? '',
                            factory.categories,
                            oldIndex,
                            newIndex,
                          );
                        },
                      ),
                    )
                  : const SizedBox.expand(
                      key: ValueKey('factory-categories-closed'),
                    ),
            ),
          ),
        ),
      ],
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
                  painter: _CatalogArchPainter(),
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

  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 9),
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.92),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xFFD3DDEB)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x180A2342),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          textDirection: TextDirection.rtl,
          onSubmitted: (_) => _finishSearch(),
          decoration: InputDecoration(
            hintStyle: TextStyle(
              color: Color(0xFF8995A6),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    _searchController.text.trim().isEmpty
                        ? Icons.search_rounded
                        : Icons.close,
                    color: Color(0xFF0C1B35),
                    size: 25,
                  ),
                  tooltip: _searchController.text.trim().isEmpty
                      ? 'جست‌وجو'
                      : 'پاک‌کردن جست‌وجو',
                  onPressed: () {
                    if (_searchController.text.trim().isNotEmpty) {
                      _searchController.clear();
                    }
                    _searchFocusNode.requestFocus();
                  },
                ),
              ],
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStats(List<Factory> factories) {
    final activeFactories = factories
        .where((factory) => factory.isActive)
        .length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 13),
      child: Row(
        children: [
          _CatalogStatCard(
            title: 'کالاها',
            value: _digits(_wareController.catalogWareCount.toString()),
            icon: Icons.inventory_2_outlined,
            color: const Color(0xFF142B4A),
            background: const Color(0xFFEAF0F8),
          ),
          const SizedBox(width: 7),
          _CatalogStatCard(
            title: 'دسته‌ها',
            value: _digits(_wareController.catalogCategoryCount.toString()),
            icon: Icons.category_outlined,
            color: const Color(0xFF27834C),
            background: const Color(0xFFEAF7EE),
          ),
          const SizedBox(width: 7),
          _CatalogStatCard(
            title: 'فعال',
            value: _digits(activeFactories.toString()),
            icon: Icons.check_circle_outline,
            color: const Color(0xFF203E73),
            background: const Color(0xFFEAF0FB),
          ),
          const SizedBox(width: 7),
          _CatalogStatCard(
            title: 'کارخانه‌ها',
            value: _digits(factories.length.toString()),
            icon: Icons.factory_outlined,
            color: const Color(0xFFB26A13),
            background: const Color(0xFFFFF3DE),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleFactory(
    Factory factory,
    String factoryKey,
    BuildContext cardContext,
  ) async {
    if (_movingFactoryKey != null) return;

    if (_focusedFactoryKey == factoryKey) {
      _wareController.isFactoryMenuOpen = false;
      setState(() {
        _isolatedFactoryKey = null;
        _closingFactoryKey = factoryKey;
        _pinnedFactoryKey = factoryKey;
        _loadingFactoryKey = null;
        _movingFactoryKey = factoryKey;
      });
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _movingFactoryKey != factoryKey) return;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      setState(() => _focusedFactoryKey = null);
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted || _movingFactoryKey != factoryKey) return;
      setState(() {
        _closingFactoryKey = null;
        _movingFactoryKey = null;
      });
      return;
    }

    setState(() {
      _movingFactoryKey = factoryKey;
      _loadingFactoryKey = factoryKey;
    });

    final loadFuture = _wareController.selectFactory(factory);
    await Scrollable.ensureVisible(
      cardContext,
      alignment: 0.12,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOutCubic,
    );
    if (!mounted || _movingFactoryKey != factoryKey) return;

    setState(() {
      _isolatedFactoryKey = factoryKey;
    });
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || _movingFactoryKey != factoryKey) return;
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
    if (!mounted || _movingFactoryKey != factoryKey) return;

    setState(() {
      _focusedFactoryKey = factoryKey;
      _movingFactoryKey = null;
    });
    _wareController.isFactoryMenuOpen = true;

    await loadFuture;
    if (!mounted || _focusedFactoryKey != factoryKey) return;

    setState(() => _loadingFactoryKey = null);
  }

  String _factoryKey(Factory factory) => factory.uuid ?? factory.name;

  List<Factory> _moveFactoryToTop(List<Factory> factories, String? factoryKey) {
    if (factoryKey == null) return factories;
    final index = factories.indexWhere(
      (factory) => _factoryKey(factory) == factoryKey,
    );
    if (index <= 0) return factories;
    return [
      factories[index],
      ...factories.take(index),
      ...factories.skip(index + 1),
    ];
  }
}

class _FactoryCard extends StatelessWidget {
  final Factory factory;
  final bool expanded;
  final bool loading;
  final bool highlighted;
  final void Function(int oldIndex, int newIndex)? onReorderCategories;
  final ValueChanged<BuildContext> onOpen;

  const _FactoryCard({
    required this.factory,
    required this.expanded,
    required this.loading,
    this.highlighted = false,
    this.onReorderCategories,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final address = factory.address?.trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: highlighted
            ? const Color(0xFFFFFCF7)
            : factory.isActive
            ? Colors.white
            : const Color(0xFFF0F0F0),
        elevation: highlighted ? 9 : 2,
        shadowColor: highlighted
            ? const Color(0x660A2342)
            : const Color(0x300A2342),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: highlighted
              ? const BorderSide(color: Color(0xFFF08B1D), width: 1.8)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => onOpen(context),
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
                      Icon(
                        Icons.factory_outlined,
                        color: highlighted
                            ? const Color(0xFFF08B1D)
                            : const Color(0xFF203E73),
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
                  AnimatedSize(
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeInOutCubic,
                    child: expanded
                        ? _FactoryCategories(
                            categories: factory.categories,
                            loading: loading,
                            onReorder: onReorderCategories,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FactoryCategories extends StatelessWidget {
  final List<Category> categories;
  final bool loading;
  final void Function(int oldIndex, int newIndex)? onReorder;

  const _FactoryCategories({
    required this.categories,
    required this.loading,
    this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.only(top: 18),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    if (categories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 16),
        child: Text('برای این شرکت زیرگروهی ثبت نشده است.'),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF2F6FB),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: categories.length,
          onReorder: onReorder ?? (_, __) {},
          itemBuilder: (context, index) {
            final category = categories[index];
            return ReorderableDelayedDragStartListener(
              key: ValueKey(category.uuid ?? 'factory-category-$index'),
              index: index,
              enabled: !isMarketerBuild && onReorder != null,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _categoryButton(context, category),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _categoryButton(BuildContext context, Category category) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: const Color(0x300A2342),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () async {
          final wareController = Get.find<WareController>();
          final mainController = Get.find<MainController>();
          await wareController.selectCategory(category);
          if (!context.mounted) return;
          mainController.to(ScreenNames.wares);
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
                      textAlign: TextAlign.center,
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
    );
  }
}

class _CatalogStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color background;

  const _CatalogStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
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
          ],
        ),
      ),
    );
  }
}

class _PinnedCatalogControlsDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double extraExtent;

  _PinnedCatalogControlsDelegate({required this.child, this.extraExtent = 0});

  @override
  double get minExtent => 76 + extraExtent;

  @override
  double get maxExtent => 76 + extraExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(
      color: const Color(0xFFF2F6FB),
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: overlapsContent
              ? const [
                  BoxShadow(
                    color: Color(0x180A2342),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ]
              : const [],
        ),
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedCatalogControlsDelegate oldDelegate) =>
      true;
}

class _CatalogArchPainter extends CustomPainter {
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

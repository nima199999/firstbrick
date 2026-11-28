import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/models/daily_sales_summary.dart';
import 'package:khesht/models/person_model.dart';
import 'package:intl/intl.dart';
import 'package:khesht/ui/widgets/app_bar_actions.dart';
import 'package:khesht/ui/dialogs/backup_dialog.dart';
import 'package:khesht/ui/items/customer_list_item.dart';
import 'package:khesht/ui/widgets/search_history_button.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/syncing_progress_status.dart';
import 'package:khesht/utils/search_history.dart';
import 'package:khesht/utils/theme.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({Key? key}) : super(key: key);

  @override
  _CustomerListScreenState createState() => _CustomerListScreenState();
}

enum _InitialDataSource { server, local }

class _CustomerListScreenState extends State<CustomerListScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final List<String> _searchHistory = [];
  final _personController = Get.find<PersonController>();
  final _mainController = Get.find<MainController>();
  final _syncController = Get.find<SyncController>();
  final _reportController = Get.find<ReportController>();
  late ScrollController _scrollController;
  final Map<String, GlobalKey> _customerCardKeys = <String, GlobalKey>{};
  final GlobalKey _weeklySalesResultCardKey = GlobalKey();
  Worker? _incomingCallRevealWorker;
  late final AnimationController _unknownCustomerPulse;

  late Future<DailySalesSummary> _dailySalesSnapshot;
  late Future<DailySalesComparison> _dailySalesComparison;
  bool _showDailyInvoiceCustomers = false;
  Timer? _customerSearchDebounce;
  Future<List<DailySalesCustomer>>? _dailyInvoiceCustomers;
  Future<List<DailySalesDay>>? _weeklySalesDays;
  bool _restoredScrollOffset = false;
  // Search focus is tracked in a notifier so that focusing/unfocusing the
  // search box only rebuilds the small guard widgets, not the whole screen.
  final ValueNotifier<bool> _searchFocused = ValueNotifier<bool>(false);
  String _lastRequestedQuery = '';
  static final NumberFormat _number = NumberFormat('#,###', 'en_US');

  @override
  void initState() {
    super.initState();
    _unknownCustomerPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addObserver(this);
    _dailySalesSnapshot = _reportController.dailySalesSummary();
    _dailySalesComparison = _reportController.dailySalesComparisonToDate();
    if (!_mainController.initialHomeSyncStarted) {
      _mainController.initialHomeSyncStarted = true;
      unawaited(_prepareInitialDataSource());
    }
    _scrollController = ScrollController();
    _scrollController.addListener(_handleSearchScroll);
    _incomingCallRevealWorker = ever<int>(
      _personController.incomingCallRevealVersion,
      (_) => _revealIncomingCallCustomer(),
    );
    _searchController.text = _personController.searchQuery.value;
    _lastRequestedQuery = _searchController.text;
    _searchController.addListener(() {
      final query = _searchController.text;
      // The controller also notifies on cursor/selection changes; only react
      // when the text really changed.
      if (query == _lastRequestedQuery) return;
      _lastRequestedQuery = query;
      _customerSearchDebounce?.cancel();
      _customerSearchDebounce = Timer(
        const Duration(milliseconds: 200),
        () => _personController.filterPersons(query),
      );
    });
    _searchFocusNode.addListener(() {
      _searchFocused.value = _searchFocusNode.hasFocus;
    });
    _loadSearchHistory();
  }

  Future<void> _prepareInitialDataSource() async {
    await _personController.loadCustomers(force: true);
    if (!mounted) return;

    final hasLocalCustomers = _personController.person.isNotEmpty;
    final source = hasLocalCustomers
        ? _InitialDataSource.server
        : await _askInitialDataSource();
    if (!mounted || source == null) return;

    if (source == _InitialDataSource.local) {
      await Get.dialog<void>(
        const BackupDialog(selectFromStorage: true),
        barrierDismissible: false,
      );
      return;
    }

    await _syncController.startSyncing(
      showError: false,
      afterSynced: () {
        _personController.loadCustomers(force: true);
        _refreshDailySalesData();
      },
    );
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _revealIncomingCallCustomer();
    });
  }

  Future<_InitialDataSource?> _askInitialDataSource() {
    return Get.dialog<_InitialDataSource>(
      AlertDialog(
        title: const Text('انتخاب منبع اطلاعات'),
        content: const Text(
          'اطلاعاتی در دیتابیس فعلی وجود ندارد. اطلاعات از سرور دریافت شود یا از دیتابیس محلی/بک‌آپ استفاده شود؟',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: _InitialDataSource.local),
            child: const Text('دیتابیس محلی'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: _InitialDataSource.server),
            child: const Text('دریافت از سرور'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<void> _openLocalDatabase() async {
    await Get.dialog<void>(
      const BackupDialog(selectFromStorage: true),
      barrierDismissible: false,
    );
  }

  Future<void> _loadSearchHistory() async {
    final history = await SearchHistoryStore.load('customers');
    if (mounted) {
      setState(() {
        _searchHistory
          ..clear()
          ..addAll(history.take(3));
      });
    }
  }

  double get _searchHistoryExtent =>
      _searchFocusNode.hasFocus && _searchHistory.isNotEmpty
      ? (_searchHistory.length > 3 ? 3 : _searchHistory.length) * 42.0 + 7
      : 0;

  void _finishSearch() {
    SearchHistoryStore.add('customers', _searchController.text).then((_) {
      if (mounted) _loadSearchHistory();
    });
    _searchFocusNode.unfocus();
  }

  void _handleSearchScroll() {
    if (_searchFocusNode.hasFocus) _finishSearch();
    if (_scrollController.hasClients &&
        _scrollController.position.userScrollDirection ==
            ScrollDirection.reverse &&
        !_personController.hasPendingUnknownIncomingCallNumber) {
      _personController.cancelIncomingCallOperations();
    }
    _dismissOffscreenIncomingCallCards();
    if (!_showDailyInvoiceCustomers || !_scrollController.hasClients) return;
    if (_scrollController.position.userScrollDirection !=
        ScrollDirection.reverse) {
      return;
    }

    final resultCardContext = _weeklySalesResultCardKey.currentContext;
    final renderObject = resultCardContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final resultCardBottom = renderObject.localToGlobal(
      Offset(0, renderObject.size.height),
    );
    final pinnedHeaderBottom = MediaQuery.paddingOf(context).top + 58 + 76;
    if (resultCardBottom.dy <= pinnedHeaderBottom && mounted) {
      setState(() {
        _showDailyInvoiceCustomers = false;
        _dailyInvoiceCustomers = null;
        _weeklySalesDays = null;
      });
    }
  }

  void _dismissOffscreenIncomingCallCards() {
    if (!_scrollController.hasClients ||
        !mounted ||
        !_personController.hasLiveIncomingCallCustomers) {
      return;
    }
    final screenHeight = MediaQuery.sizeOf(context).height;
    final topInset = MediaQuery.paddingOf(context).top;
    final activeCustomers = _personController.filteredPersons
        .where(_personController.isLiveIncomingCallCustomer)
        .toList();
    if (activeCustomers.isEmpty) return;

    var everyActiveCardIsOffscreen = true;
    for (final person in activeCustomers) {
      final uuid = person.uuid;
      if (uuid == null || uuid.isEmpty) continue;
      final renderObject = _customerCardKeys[uuid]?.currentContext
          ?.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.hasSize) continue;
      final top = renderObject.localToGlobal(Offset.zero).dy;
      final bottom = top + renderObject.size.height;
      if (bottom > topInset && top < screenHeight) {
        everyActiveCardIsOffscreen = false;
        break;
      }
    }
    if (everyActiveCardIsOffscreen) {
      _personController.dismissIncomingCallCustomersAfterScroll(
        activeCustomers,
      );
    }
  }

  void _selectSearchHistory(String value) {
    _searchController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    _searchFocusNode.requestFocus();
    _searchFocusNode.unfocus();
  }

  void _revealIncomingCallCustomer() {
    final uuid = _personController.latestIncomingCallCustomerUuid;
    if (uuid == null || uuid.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_scrollController.hasClients) return;
      final cardContext = _customerCardKeys[uuid]?.currentContext;
      if (cardContext == null) {
        final cardIsInList = _personController.filteredPersons.any(
          (person) => person.uuid == uuid,
        );
        if (!cardIsInList) return;
        await _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
        return;
      }
      final renderObject = cardContext.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.hasSize) return;
      final top = renderObject.localToGlobal(Offset.zero).dy;
      final bottom = top + renderObject.size.height;
      final screenHeight = MediaQuery.sizeOf(context).height;
      final topInset = MediaQuery.paddingOf(context).top;
      if (bottom > topInset && top < screenHeight) return;
      await Scrollable.ensureVisible(
        cardContext,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: 0.12,
      );
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_syncController.startSyncing());
      // CustomerListScreen is recreated during in-app navigation. Its initial
      // load already refreshes call/SMS priority, so do not force another full
      // read of the phone logs here. Refresh only when the app actually resumes.
      _personController.refreshIncomingCallPriority(
        showPermissionMessage: false,
        forcePermissionRequest: false,
        forceRefresh: false,
      );
      _refreshDailySalesData();
    }
  }

  void _refreshDailySalesData() {
    if (!mounted) return;
    final salesSnapshot = _reportController.dailySalesSummary();
    final salesComparison = _reportController.dailySalesComparisonToDate();
    setState(() {
      _dailySalesSnapshot = salesSnapshot;
      _dailySalesComparison = salesComparison;
      _dailyInvoiceCustomers = _showDailyInvoiceCustomers
          ? _reportController.dailyInvoiceCustomers()
          : null;
      _weeklySalesDays = _showDailyInvoiceCustomers
          ? _reportController.dailySalesByCurrentMonth()
          : null;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_restoredScrollOffset) return;
    // بعد از build شدن
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        if (!_scrollController.hasClients) return;
        _restoredScrollOffset = true;
        _scrollController.jumpTo(_personController.customersScrollOffset);
      } catch (e) {
        print(e);
      }
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _unknownCustomerPulse.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _customerSearchDebounce?.cancel();
    _incomingCallRevealWorker?.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _searchFocused.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _syncController.firstFetch.value
          ? _firstFetch()
          : Container(
              color: const Color(0xFFEAF0FF),
              child: RefreshIndicator(
                onRefresh: () => _personController.loadCustomers(force: true),
                child: CustomScrollView(
                  controller: _scrollController,
                  cacheExtent: 220,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _CustomerPinnedHeaderDelegate(
                        extent: MediaQuery.paddingOf(context).top + 58 + 76,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [_modernHeader(context), _buildSearchBox()],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: ValueListenableBuilder<bool>(
                        valueListenable: _searchFocused,
                        builder: (context, _, __) => _searchHistoryExtent > 0
                            ? SearchHistoryList(
                                history: _searchHistory,
                                onSelected: _selectSearchHistory,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                    SliverToBoxAdapter(child: _buildBackupBanner()),
                    SliverToBoxAdapter(child: _dailySalesCard()),
                    if (_showDailyInvoiceCustomers)
                      SliverToBoxAdapter(child: _dailySalesCustomersPanel()),
                    // Only the customer list listens to list updates; the
                    // app bar, search box and sales card are no longer rebuilt
                    // on every filter / priority change.
                    GetBuilder<PersonController>(
                      id: AppGetxId.peopleList,
                      builder: (cont) =>
                          _buildCustomerSliver(cont.filteredPersons),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _modernHeader(BuildContext context) {
    return Builder(
      builder: (context) => Container(
        color: const Color(0xFF063A8D),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 58,
            child: Row(
              textDirection: ui.TextDirection.rtl,
              children: [
                IconButton(
                  tooltip: 'باز کردن منو',
                  onPressed: () {
                    if (_searchFocusNode.hasFocus) {
                      _finishSearch();
                      return;
                    }
                    Scaffold.of(context).openDrawer();
                  },
                  icon: const Icon(Icons.menu, color: Colors.white, size: 32),
                ),
                const Spacer(),
                const Text(
                  'دنیای آجر',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Obx(
                      () {
                        final hasUnknownCall = _personController
                            .unknownIncomingCallPending
                            .value;
                        return AnimatedBuilder(
                          animation: _unknownCustomerPulse,
                          builder: (context, child) => Transform.scale(
                            scale: hasUnknownCall
                                ? 1 + (_unknownCustomerPulse.value * 0.12)
                                : 1,
                            child: Container(
                              decoration: BoxDecoration(
                                color: hasUnknownCall
                                    ? const Color(0xFFFFB300)
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                tooltip: 'مشتری جدید',
                                onPressed: _createCustomer,
                                icon: Icon(
                                  Icons.person_add_alt_1_outlined,
                                  color: hasUnknownCall
                                      ? const Color(0xFF4E2600)
                                      : Colors.white,
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                      ),
                    IconTheme(
                      data: const IconThemeData(color: Colors.white, size: 28),
                      child: _customerListActions().first,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createCustomer() async {
    await _personController.openNewCustomerFromToolbar();
  }

  Future<bool> _handleCustomerCardTap(Person customer) async {
    if (!_personController.hasPendingUnknownIncomingCallNumber) return false;
    await _personController.attachPendingUnknownNumberToCustomer(customer);
    return true;
  }

  Widget _buildCustomerSliver(List<Person> customers) {
    if (customers.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Text(AppStrings.customerNotFound)),
      );
    }
    Map<Object?, int>? indexByUuid;
    return SliverPadding(
      padding: const EdgeInsets.only(bottom: 22),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final person = customers[index];
            final customerKey = person.uuid == null
                ? null
                : (_customerCardKeys[person.uuid!] ??= GlobalKey());
            return _SearchTapGuard(
              key: ValueKey(person.uuid),
              focused: _searchFocused,
              onTapWhileSearching: _finishSearch,
              child: CustomerListItem(
                key: customerKey,
                person: person,
                onBeforeTap: () => _handleCustomerCardTap(person),
                onTap: () => _personController.setCustomersScrollOffset(
                  _scrollController.offset,
                ),
              ),
            );
          },
          childCount: customers.length,
          addAutomaticKeepAlives: false,
          // Keeps element/state reuse when the order changes (call/SMS
          // priority) instead of rebuilding rows from scratch.
          findChildIndexCallback: (key) {
            if (key is! ValueKey) return null;
            indexByUuid ??= {
              for (var i = 0; i < customers.length; i++) customers[i].uuid: i,
            };
            return indexByUuid![key.value];
          },
        ),
      ),
    );
  }

  List<Widget> _customerListActions() {
    final actions = CustomersActions.listActions;
    if (actions.isEmpty) return const [];
    return [
      _SearchTapGuard(
        focused: _searchFocused,
        onTapWhileSearching: _finishSearch,
        child: actions.first,
      ),
      ...actions.skip(1),
    ];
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
                  painter: _CustomerArchPainter(),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            Positioned(
              top: 18,
              right: 20,
              child: Row(
                textDirection: ui.TextDirection.rtl,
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
                textDirection: ui.TextDirection.rtl,
                children: [
                  Container(
                    width: 53,
                    height: 53,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4ECF7),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(
                      Icons.people_alt_outlined,
                      color: Color(0xFF123A73),
                      size: 31,
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Text(
                    'مشتریان',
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
          textDirection: ui.TextDirection.rtl,
          onSubmitted: (_) => _finishSearch(),
          decoration: InputDecoration(
            hintStyle: const TextStyle(
              color: Color(0xFF8995A6),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (value.text.isNotEmpty)
                    IconButton(
                      onPressed: () {
                        _searchController.clear();
                        FocusScope.of(context).unfocus();
                      },
                      icon: const Icon(Icons.close),
                    )
                  else
                    const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF0C1B35),
                      size: 28,
                    ),
                ],
              ),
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

  Widget _buildBackupBanner() {
    return Obx(
      () => _personController.waitDbBackup.value
          ? const Padding(
              padding: EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(width: 20),
                  Text('در حال آماده‌سازی نسخه پشتیبان برای اشتراک‌گذاری'),
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildStats(List<Person> customers) {
    final totalSell = customers.fold<int>(
      0,
      (sum, person) => sum + person.summary.totalSell,
    );
    final totalReceive = customers.fold<int>(
      0,
      (sum, person) => sum + person.summary.totalReceive,
    );
    final totalRemain = customers.fold<int>(
      0,
      (sum, person) => sum + person.summary.remain,
    );
    final remainColor = totalRemain < 0
        ? const Color(0xFFB92F36)
        : const Color(0xFF27834C);
    final remainBackground = totalRemain < 0
        ? const Color(0xFFFFEDEF)
        : const Color(0xFFEAF7EE);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 13),
      child: Row(
        children: [
          _CustomerStatCard(
            title: 'تعداد',
            value: _customerDigits(customers.length.toString()),
            icon: Icons.people_alt_outlined,
            color: const Color(0xFF142B4A),
            background: const Color(0xFFEAF0F8),
          ),
          const SizedBox(width: 7),
          _CustomerStatCard(
            title: 'فروش',
            value: _customerMoney(totalSell),
            suffix: 'میلیون تومان',
            icon: Icons.shopping_bag_outlined,
            color: const Color(0xFF27834C),
            background: const Color(0xFFEAF7EE),
          ),
          const SizedBox(width: 7),
          _CustomerStatCard(
            title: 'دریافتی',
            value: _customerMoney(totalReceive),
            suffix: 'میلیون تومان',
            icon: Icons.credit_card_outlined,
            color: const Color(0xFF203E73),
            background: const Color(0xFFEAF0FB),
          ),
          const SizedBox(width: 7),
          _CustomerStatCard(
            title: 'مانده حساب',
            value: _customerMoney(totalRemain.abs()),
            suffix: 'میلیون تومان',
            icon: Icons.account_balance_wallet_outlined,
            color: remainColor,
            background: remainBackground,
          ),
        ],
      ),
    );
  }

  Widget _dailySalesCard() {
    return FutureBuilder<DailySalesSummary>(
      future: _dailySalesSnapshot,
      builder: (context, snapshot) {
        final summary = snapshot.data;
        return Container(
          margin: const EdgeInsets.fromLTRB(17, 2, 17, 9),
          padding: const EdgeInsets.fromLTRB(10, 9, 10, 7),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF4),
            borderRadius: BorderRadius.circular(23),
            boxShadow: const [
              BoxShadow(
                color: Color(0x280A2342),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: snapshot.connectionState == ConnectionState.waiting
              ? const SizedBox(
                  height: 88,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : snapshot.hasError || summary == null
              ? const SizedBox(
                  height: 88,
                  child: Center(child: Text('محاسبه فروش امروز انجام نشد')),
                )
              : FutureBuilder<DailySalesComparison>(
                  future: _dailySalesComparison,
                  builder: (context, comparisonSnapshot) {
                    final comparison = comparisonSnapshot.data;
                    return Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              AppDate.longDate(
                                DateTime.now(),
                                showDayName: true,
                              ),
                              style: const TextStyle(
                                color: Color(0xFF121B2C),
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 1,
                          decoration: BoxDecoration(
                            color: Color(0xFFD4D9E3),
                            borderRadius: BorderRadius.all(Radius.circular(2)),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 132,
                          child: Row(
                            textDirection: ui.TextDirection.rtl,
                            children: [
                              Expanded(
                                child: _dailySummaryMetric(
                                  title: 'فروش',
                                  value: summary.sales ~/ 10000000,
                                  color: const Color(0xFF245DCE),
                                  suffix: '',
                                  showTitleDivider: true,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 124,
                                color: const Color(0xFFDDA56C),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    if (_searchFocusNode.hasFocus) {
                                      _finishSearch();
                                      return;
                                    }
                                    setState(() {
                                      final showInvoiceCustomers =
                                          !_showDailyInvoiceCustomers;
                                      _showDailyInvoiceCustomers =
                                          showInvoiceCustomers;
                                      if (showInvoiceCustomers) {
                                        _dailyInvoiceCustomers =
                                            _reportController
                                                .dailyInvoiceCustomers();
                                        _weeklySalesDays = _reportController
                                            .dailySalesByCurrentMonth();
                                      }
                                    });
                                  },
                                  child: _dailySummaryMetric(
                                    title: 'فاکتور',
                                    value: summary.invoiceCount,
                                    color: const Color(0xFF245DCE),
                                    suffix: '',
                                    showArrow: true,
                                  ),
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 124,
                                color: const Color(0xFFDDA56C),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    if (_searchFocusNode.hasFocus) {
                                      _finishSearch();
                                      return;
                                    }
                                    _editDailyPurchasePrices(summary);
                                  },
                                  child: _dailySummaryMetric(
                                    title: 'سود',
                                    value: summary.profit.abs() ~/ 10000000,
                                    color: const Color(0xFF16A64A),
                                    suffix: summary.profit < 0 ? '−' : '',
                                    showTitleDivider: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_showDailyInvoiceCustomers)
                          _dailyComparisonPanel(comparison: comparison),
                      ],
                    );
                  },
                ),
        );
      },
    );
  }

  String _signedMillionText(int? amount) {
    if (amount == null) return '—';
    return _customerDigits(_number.format(amount.abs() ~/ 10000000));
  }

  String _differenceMillionText(int? amount) {
    if (amount == null) return '—';
    final sign = amount > 0
        ? '+'
        : amount < 0
        ? '−'
        : '';
    return '$sign${_customerDigits(_number.format(amount.abs() ~/ 10000000))}';
  }

  Color _differenceColor(int? amount) {
    if (amount == null || amount == 0) return const Color(0xFF7A7A7A);
    return amount > 0 ? const Color(0xFF16A64A) : const Color(0xFFD52727);
  }

  Widget _dailySummaryMetric({
    required String title,
    required int value,
    required Color color,
    required String suffix,
    bool showArrow = false,
    bool showTitleDivider = false,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              maxLines: 1,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        if (showTitleDivider) ...[
          const SizedBox(height: 3),
          Container(width: 34, height: 1, color: const Color(0xFFC7D0DF)),
          const SizedBox(height: 1),
        ],
        Text(
          '$suffix${_customerDigits(_number.format(value))}',
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        if (showArrow)
          Icon(
            _showDailyInvoiceCustomers
                ? Icons.keyboard_arrow_up
                : Icons.keyboard_arrow_down,
            size: 18,
          ),
      ],
    );
  }

  Widget _dailyComparisonPanel({required DailySalesComparison? comparison}) {
    final salesDifference = comparison?.salesDifference;
    final profitDifference = comparison?.profitDifference;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDDA56C).withOpacity(0.55)),
      ),
      child: Column(
        children: [
          Row(
            textDirection: ui.TextDirection.rtl,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDA56C).withOpacity(0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  size: 20,
                  color: Color(0xFF9A5B22),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اختلاف تجمیعی با ماه قبل',
                      style: TextStyle(
                        color: Color(0xFF6C3E18),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _dailyComparisonRow(
            'فروش',
            previous: comparison?.previousSales,
            current: comparison?.currentSales,
            difference: salesDifference,
          ),
          const Divider(height: 12),
          _dailyComparisonRow(
            'سود',
            previous: comparison?.previousProfit,
            current: comparison?.currentProfit,
            difference: profitDifference,
          ),
        ],
      ),
    );
  }

  Widget _dailyComparisonRow(
    String title, {
    required int? previous,
    required int? current,
    required int? difference,
  }) {
    return Row(
      textDirection: ui.TextDirection.rtl,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        ),
        _dailyComparisonValue('ماه قبل', previous),
        const SizedBox(width: 12),
        _dailyComparisonValue('این ماه', current),
        const SizedBox(width: 12),
        _dailyComparisonValue('اختلاف', difference, showSign: true),
      ],
    );
  }

  Widget _dailyComparisonValue(
    String label,
    int? value, {
    bool showSign = false,
  }) {
    final color = value == null
        ? const Color(0xFF7A7A7A)
        : showSign
        ? _differenceColor(value)
        : value < 0
        ? const Color(0xFFD52727)
        : const Color(0xFF16A64A);
    return SizedBox(
      width: 68,
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 9, color: Color(0xFF6D6D6D)),
          ),
          Text(
            showSign
                ? _differenceMillionText(value)
                : _signedMillionText(value),
            textAlign: TextAlign.center,
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  Widget _dailySalesCustomersPanel() {
    final number = _number;
    return FutureBuilder<List<DailySalesCustomer>>(
      future: _dailyInvoiceCustomers,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LinearProgressIndicator(minHeight: 2);
        }
        if (snapshot.hasError) {
          return const Text('فهرست خرید امروز بارگذاری نشد');
        }
        final customers = snapshot.data ?? const <DailySalesCustomer>[];
        return Column(
          children: [
            const Divider(),
            _dailyInvoicesHeader(),
            _customerSalesHeader(),
            if (customers.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('امروز فاکتوری ثبت نشده است'),
              )
            else
              for (final customer in customers)
                _customerSalesTile(customer, number),
            const Divider(),
            FutureBuilder<List<DailySalesDay>>(
              future: _weeklySalesDays,
              builder: (context, weeklySnapshot) {
                if (weeklySnapshot.connectionState == ConnectionState.waiting) {
                  return const LinearProgressIndicator(minHeight: 2);
                }
                if (weeklySnapshot.hasError) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('فهرست فاکتورهای هفته بارگذاری نشد'),
                  );
                }
                final allDays = weeklySnapshot.data ?? const <DailySalesDay>[];
                final daysWithInvoices = allDays
                    .where(
                      (day) =>
                          day.customers.isNotEmpty ||
                          day.sales != 0 ||
                          day.profit != 0,
                    )
                    .toList();
                final days = daysWithInvoices.isNotEmpty
                    ? daysWithInvoices.take(7).toList()
                    : allDays
                          .where((day) {
                            final now = DateTime.now();
                            return day.date.year == now.year &&
                                day.date.month == now.month &&
                                day.date.day == now.day;
                          })
                          .take(1)
                          .toList();
                final totalSales = allDays.fold<int>(
                  0,
                  (total, day) => total + day.sales,
                );
                final totalProfit = allDays.fold<int>(
                  0,
                  (total, day) => total + day.profit,
                );
                return Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'فروش و سود هفته جاری (شنبه تا جمعه)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    for (final day in days) _weeklySalesDayTile(day, number),
                    _weeklySalesResultCard(
                      totalSales: totalSales,
                      totalProfit: totalProfit,
                      number: number,
                    ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _dailyDateCard() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Center(
        child: Text(
          AppDate.longDate(DateTime.now()),
          textAlign: TextAlign.center,
          style: AppTheme.titleMedium(context)
              .copyWith(color: AppColors.navyText, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _dailyInvoicesHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 6, 8, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF245DCE),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF245DCE).withOpacity(0.16),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        textDirection: ui.TextDirection.rtl,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: Colors.white,
              size: 19,
            ),
          ),
          const SizedBox(width: 9),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'فاکتورهای امروز',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'گزارش فروش و سود مشتریان',
                  style: TextStyle(
                    color: Color(0xFFDCE8FF),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _customerSalesHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0F8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        textDirection: ui.TextDirection.rtl,
        children: [
          const Expanded(
            child: Text(
              'روز / مشتری',
              textAlign: TextAlign.right,
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(
            width: 78,
            child: Text(
              'فروش',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF245DCE),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(
            width: 78,
            child: Text(
              'سود',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF16A64A),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _customerSalesTile(DailySalesCustomer customer, NumberFormat number) {
    final sales = _scaledCustomerAmount(customer.sales, number);
    final profit = _scaledCustomerAmount(customer.profit, number);
    final profitPrefix = customer.profit < 0 ? '−' : '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Row(
        textDirection: ui.TextDirection.rtl,
        children: [
          Expanded(
            child: Text(
              customer.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          SizedBox(
            width: 78,
            child: Text(
              sales,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF245DCE),
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(
            width: 78,
            child: Text(
              '$profitPrefix$profit',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: customer.profit < 0
                    ? const Color(0xFFD52727)
                    : const Color(0xFF16A64A),
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _scaledCustomerAmount(int amount, NumberFormat number) {
    final scaled = amount.abs() / 10000000;
    if (scaled < 1) {
      return _customerDigits(scaled.toStringAsFixed(2).replaceAll('.', '٫'));
    }
    return _customerDigits(number.format(amount.abs() ~/ 10000000));
  }

  Widget _weeklySalesDayTile(DailySalesDay day, NumberFormat number) {
    final sales = _scaledCustomerAmount(day.sales, number);
    final profit = _scaledCustomerAmount(day.profit, number);
    final profitPrefix = day.profit < 0 ? '−' : '';
    final profitColor = day.profit < 0
        ? const Color(0xFFD52727)
        : const Color(0xFF16A64A);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 0,
      color: const Color(0xFFFFFBF4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          textDirection: ui.TextDirection.rtl,
          children: [
            Expanded(
              child: Text(
                '${AppDate.weekdayName(day.date)} ${AppDate.shortDate(day.date)}',
                textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            SizedBox(
              width: 78,
              child: Text(
                sales,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF245DCE),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(
              width: 78,
              child: Text(
                '$profitPrefix$profit',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: profitColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weeklySalesResultCard({
    required int totalSales,
    required int totalProfit,
    required NumberFormat number,
  }) {
    final profitPrefix = totalProfit < 0 ? '−' : '';
    return Container(
      key: _weeklySalesResultCardKey,
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F6FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB9CDEF)),
      ),
      child: Column(
        children: [
          Row(
            textDirection: ui.TextDirection.rtl,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF245DCE).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.summarize_rounded,
                  size: 19,
                  color: Color(0xFF245DCE),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'نتیجه هفته جاری',
                      style: TextStyle(
                        color: Color(0xFF182B52),
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'جمع از ابتدای هفته تا امروز',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            textDirection: ui.TextDirection.rtl,
            children: [
              Expanded(
                child: _weeklyResultMetric(
                  title: 'جمع فروش',
                  value: _scaledCustomerAmount(totalSales, number),
                  color: const Color(0xFF245DCE),
                ),
              ),
              Container(width: 1, height: 42, color: const Color(0xFFB9CDEF)),
              Expanded(
                child: _weeklyResultMetric(
                  title: 'جمع سود',
                  value:
                      '$profitPrefix${_scaledCustomerAmount(totalProfit, number)}',
                  color: totalProfit < 0
                      ? const Color(0xFFD52727)
                      : const Color(0xFF16A64A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weeklyResultMetric({
    required String title,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF52627A),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _dailyMetric(
    String title,
    int amount,
    NumberFormat number,
    Color valueColor, {
    bool scaleDown = false,
  }) => Column(
    children: [
      Text(title, style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
      const SizedBox(height: 3),
      Text(
        number.format(scaleDown ? amount ~/ 10000000 : amount),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: valueColor,
        ),
      ),
    ],
  );

  Widget _dailySalesComparisonValue({
    required bool sales,
    required NumberFormat number,
  }) => FutureBuilder<DailySalesComparison>(
    future: _dailySalesComparison,
    builder: (context, snapshot) {
      if (snapshot.data == null) return const SizedBox(height: 28);
      final difference = sales
          ? snapshot.data!.salesDifference
          : snapshot.data!.profitDifference;
      final differenceColor = difference >= 0 ? Colors.green : Colors.red;
      return Column(
        children: [
          const Text(
            'اختلاف تجمیعی با ماه قبل',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 8, color: Colors.black54),
          ),
          Text(
            number.format(difference.abs() ~/ 10000000),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: differenceColor,
            ),
          ),
        ],
      );
    },
  );

  Future<void> _editDailyPurchasePrices(DailySalesSummary summary) async {
    final lines = summary.purchaseLines;
    if (lines.isEmpty) return;
    final values = await showDialog<List<String>>(
      context: context,
      builder: (_) => _DailyPurchasePriceDialog(lines: lines),
    );
    if (values != null) {
      for (var i = 0; i < lines.length; i++) {
        final normalized = values[i]
            .replaceAll(',', '')
            .replaceAll('٬', '')
            .replaceAllMapped(
              RegExp(r'[۰-۹]'),
              (digit) => '${'۰۱۲۳۴۵۶۷۸۹'.indexOf(digit.group(0)!)}',
            )
            .trim();
        final price = int.tryParse(normalized);
        if (price != null && price >= 0 && price != lines[i].purchasePrice) {
          await _reportController.updateDailyPurchasePrice(lines[i], price);
        }
      }
      if (mounted) {
        setState(() {
          _dailySalesSnapshot = _reportController.dailySalesSummary();
          _dailySalesComparison = _reportController
              .dailySalesComparisonToDate();
        });
      }
    }
  }

  _firstFetch() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.extraLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            const Icon(Icons.cloud_download, size: AppDimensions.extraLarge),
            Obx(() {
              final summary = _syncController.phoneSyncSummary.value;
              final canRetry =
                  _syncController.syncingStatus.value ==
                      SyncProgressStatus.finished &&
                  _syncController.syncingIssues.isNotEmpty;
              return Column(
                children: [
                  Text(
                    summary.isEmpty ? 'در انتظار دریافت اطلاعات...' : summary,
                    textAlign: TextAlign.center,
                    style: AppTheme.bodySmall(context),
                  ),
                  if (canRetry)
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () => _syncController.startSyncing(
                            force: true,
                            manual: true,
                          ),
                          child: const Text('تلاش دوباره'),
                        ),
                        TextButton(
                          onPressed: _openLocalDatabase,
                          child: const Text('استفاده از دیتابیس محلی'),
                        ),
                      ],
                    ),
                ],
              );
            }),
            const SizedBox(height: AppDimensions.large),
            GetBuilder<SyncController>(
              id: AppGetxId.firstFetch,
              builder: (cont) {
                return Column(
                  children: [
                    if (cont.updatePeopleSummaryPercent != null)
                      Text(
                        'محاسبات اولیه اشخاص ${(cont.updatePeopleSummaryPercent! * 100).toFormattedString()} %',
                        style: AppTheme.bodySmall(context),
                      ),
                    if (cont.updatePeopleSummaryPercent != null)
                      const SizedBox(height: AppDimensions.small),

                    LinearProgressIndicator(
                      value: cont.updatePeopleSummaryPercent,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerPinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _CustomerPinnedHeaderDelegate({
    required this.extent,
    required this.child,
  });

  final double extent;
  final Widget child;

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
    return Material(
      color: const Color(0xFFEAF0FF),
      elevation: overlapsContent ? 4 : 0,
      shadowColor: const Color(0x400A2342),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _CustomerPinnedHeaderDelegate oldDelegate) {
    return oldDelegate.extent != extent;
  }
}

/// Absorbs touches and turns a tap into "finish search" while the search box
/// is focused. Listens to the focus notifier itself, so the wrapped [child]
/// (a list row, an app-bar action) is not rebuilt when focus changes.
class _SearchTapGuard extends StatelessWidget {
  const _SearchTapGuard({
    super.key,
    required this.focused,
    required this.onTapWhileSearching,
    required this.child,
  });

  final ValueListenable<bool> focused;
  final VoidCallback onTapWhileSearching;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: focused,
      child: child,
      builder: (context, searching, child) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: searching ? onTapWhileSearching : null,
        child: AbsorbPointer(absorbing: searching, child: child),
      ),
    );
  }
}

class _DailyPurchasePriceDialog extends StatefulWidget {
  const _DailyPurchasePriceDialog({required this.lines});

  final List<DailyPurchasePriceLine> lines;

  @override
  State<_DailyPurchasePriceDialog> createState() =>
      _DailyPurchasePriceDialogState();
}

class _DailyPurchasePriceDialogState extends State<_DailyPurchasePriceDialog> {
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = widget.lines
        .map(
          (line) => TextEditingController(text: line.purchasePrice.toString()),
        )
        .toList();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('ویرایش قیمت خرید امروز'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: widget.lines.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextField(
              controller: _controllers[index],
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText:
                    '${widget.lines[index].ware.name} · ${widget.lines[index].ware.category?.name ?? 'بدون گروه'}',
                suffixText: 'ریال',
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: () async {
            FocusScope.of(context).unfocus();
            await Future<void>.delayed(const Duration(milliseconds: 250));
            if (!context.mounted) return;
            Navigator.of(
              context,
            ).pop(_controllers.map((controller) => controller.text).toList());
          },
          child: const Text('ذخیره'),
        ),
      ],
    );
  }
}

class _CustomerStatCard extends StatelessWidget {
  final String title;
  final String value;
  final String? suffix;
  final IconData icon;
  final Color color;
  final Color background;

  const _CustomerStatCard({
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

class _CustomerArchPainter extends CustomPainter {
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

String _customerDigits(String value) {
  const latin = '0123456789';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  return value.split('').map((char) {
    final index = latin.indexOf(char);
    return index < 0 ? char : persian[index];
  }).join();
}

String _customerMoney(int rial) {
  final value = (rial / 10000000).round().toString();
  final grouped = value.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '٬',
  );
  return _customerDigits(grouped);
}

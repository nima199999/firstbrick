import 'dart:async';
import 'dart:convert';

import 'package:khesht/utils/platform_io.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/phone_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/services/report_drawer.dart';
import 'package:khesht/services/incoming_calls_service.dart';
import 'package:khesht/services/android_service.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/search_utils.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/platform_io.dart';
import 'package:path/path.dart' as p;

import '../models/person_model.dart';
import '../repositories/person_repository.dart';

enum CustomerListFilter { all, debtors, creditors, undelivered }

/// Per-customer call/SMS activity computed once per prioritisation pass.
class _CustomerActivity {
  _CustomerActivity(this.customer, this.eligibleCall, this.anyCall, this.sms);

  final Person customer;
  final int? eligibleCall;
  final int? anyCall;
  final int? sms;
  int? activity;

  int? get latestIncoming {
    final call = anyCall;
    final message = sms;
    if (call == null) return message;
    if (message == null) return call;
    return call > message ? call : message;
  }
}

class _IncomingSmsBody {
  const _IncomingSmsBody({required this.timestamp, required this.body});

  final int timestamp;
  final String body;
}

/// Immutable snapshot of the phone table with a normalized-number index.
class _PhoneSnapshot {
  _PhoneSnapshot(this.phones, this.byNumber);

  final List<Phone> phones;
  final Map<String, List<Phone>> byNumber;
}

class PersonController extends GetxController {
  bool _hasShownCustomerLoadError = false;
  DateTime? _customersLoadedAt;
  Future<void>? _customersLoad;
  final PersonRepository _personRepository;
  final PhoneRepository _phoneRepository;
  final PayRepository _payRepository;
  final SubmitRepository _submitRepository;
  final InvoiceRepository _invoiceRepository;
  final RxList<Person> _allPerson = <Person>[].obs;
  Map<String, DateTime> _latestInvoiceDatesByCustomer = {};
  final _customerAddressLoads = Expando<Future<void>>();
  final _loadedCustomerAddresses = Expando<bool>();
  List<Person> filteredPersons = [];
  List<InvoiceDetail> buyHistory = [];
  static const int _customerPageSize = 50;
  static final RegExp _customerHonorificPrefix = RegExp(
    r'^(?:آقای|اقای)(?:\s|\u200c)+',
    caseSensitive: false,
  );
  int _customerPageOffset = 0;
  bool _customerPageHasMore = true;
  bool _customerPageMode = false;
  Future<void>? _customerPageLoad;
  int _customerPageRequestId = 0;

  bool get hasMoreCustomerPages => _customerPageHasMore;
  bool get isCustomerPageLoading => _customerPageLoad != null;

  int unifiedRemainForCustomer(Person customer) {
    if (!Get.isRegistered<SupplierController>()) {
      return customer.summary.remain;
    }
    return Get.find<SupplierController>().unifiedRemainForCustomer(customer);
  }

  final Rx<Person> _selectedPerson = Person().obs;
  final RxInt _selectedTab = 0.obs;
  final Rx<PersonRole> selectedRole = PersonRole(role: PersonRole.customer).obs;
  RxBool phoneDuplicate = false.obs;
  int _phoneDuplicateRequest = 0;
  RxString searchQuery = ''.obs;
  RxBool waitDbBackup = false.obs;
  double customersScrollOffset = 0;
  double invoicesScrollOffset = 0;
  double paysScrollOffset = 0;
  bool buyHistoryChecked = false;
  CustomerListFilter activeCustomerFilter = CustomerListFilter.all;
  Map<String, int> _incomingCallTimes = {};
  Map<String, int> _incomingSmsTimes = {};
  Map<String, _IncomingSmsBody> _incomingSmsBodies = {};
  bool _incomingSmsBodiesLoaded = false;
  Set<String> _incomingCallCustomerUuids = {};
  Set<String> _incomingSmsCustomerUuids = {};
  final Set<String> _dismissedCallPriorityPhoneNumbers = {};
  final Map<String, int> _temporarilyDismissedCallPriorityAt = {};
  final Map<String, int> _temporarilyDismissedSmsPriorityAt = {};
  final Map<String, int> _newInvoicePriorityAt = {};
  Future<void>? _dismissedCallPriorityLoad;
  Future<void>? _activityTimesCacheLoad;
  bool _activityTimesCacheLoaded = false;
  String _sharedFreightPhone = '';
  Future<String>? _sharedFreightPhoneLoad;
  static const Duration _activityPriorityWindow = Duration(days: 30);
  static const int _activityCustomerLimit = 5;
  DateTime? _incomingCallTimesLoadedAt;
  DateTime? _incomingSmsTimesLoadedAt;
  bool _callLogPermissionDenied = false;
  Future<bool> _priorityRefreshTail = Future<bool>.value(true);
  bool _peopleListUpdateQueued = false;
  String? _lastFilterQuery;
  Timer? _activityCacheSaveTimer;
  bool _callCacheDirty = false;
  bool _smsCacheDirty = false;
  final Map<String, String> _normalizedPhoneCache = {};
  _PhoneSnapshot? _phoneSnapshot;
  DateTime? _phoneSnapshotAt;
  Future<_PhoneSnapshot>? _phoneSnapshotLoad;
  int _phoneSnapshotGeneration = 0;
  static const Duration _phoneSnapshotTtl = Duration(seconds: 15);
  static const Duration _phoneSearchDebounce = Duration(milliseconds: 180);
  static const int _noInvoiceDateKey = -9007199254740991;
  static final RegExp _digitPattern = RegExp(
    r'[0-9\u06F0-\u06F9\u0660-\u0669]',
  );
  int _filterRequestId = 0;
  int _personSelectionRequestId = 0;
  bool _welcomeAlreadySentForSelectedCustomer = false;
  final RxInt incomingCallPriorityVersion = 0.obs;
  final RxInt incomingCallRevealVersion = 0.obs;
  final RxBool unknownIncomingCallPending = false.obs;
  String? _latestIncomingCallCustomerUuid;
  final Set<String> _activeIncomingCallNumbers = <String>{};
  final Set<String> _unknownIncomingCallOffers = <String>{};
  final Map<String, Future<List<Person>>> _incomingCallCustomerLookups = {};
  String? _pendingUnknownIncomingCallNumber;
  int _incomingCallOperationVersion = 0;
  Set<String> _liveIncomingCallCustomerUuids = <String>{};
  final Set<String> _dismissedActiveIncomingCallCustomerUuids = <String>{};
  final Map<String, Timer> _incomingCallEndTimers = <String, Timer>{};
  Map<String, double> _pendingLoadWeights = {};
  Map<String, double> _assignedPendingLoadWeights = {};
  Map<String, double> _confirmablePendingLoadWeights = {};
  Map<String, Set<String>> _pendingLoadDriverPhonesByCustomer = {};
  StreamSubscription<Map<String, dynamic>>? _incomingCallSubscription;

  /// Coalesces bursts of list refreshes (filter, priority, address and load
  /// updates) into a single rebuild per event-loop turn.
  void _notifyPeopleList() {
    if (_peopleListUpdateQueued || isClosed) return;
    _peopleListUpdateQueued = true;
    scheduleMicrotask(() {
      _peopleListUpdateQueued = false;
      if (!isClosed) update([AppGetxId.peopleList]);
    });
  }

  static Map<K, List<T>> _groupBy<T, K>(Iterable<T> items, K Function(T) key) {
    final result = <K, List<T>>{};
    for (final item in items) {
      (result[key(item)] ??= <T>[]).add(item);
    }
    return result;
  }

  static Iterable<T> _itemsFor<K, T>(Map<K, List<T>> map, Object? key) =>
      map[key] ?? <T>[];

  void _scheduleActivityCacheSave({bool calls = false, bool sms = false}) {
    _callCacheDirty = _callCacheDirty || calls;
    _smsCacheDirty = _smsCacheDirty || sms;
    _activityCacheSaveTimer?.cancel();
    _activityCacheSaveTimer = Timer(
      const Duration(seconds: 2),
      _flushActivityCacheSave,
    );
  }

  void _flushActivityCacheSave() {
    _activityCacheSaveTimer?.cancel();
    _activityCacheSaveTimer = null;
    if (_callCacheDirty) {
      _callCacheDirty = false;
      unawaited(
        _saveActivityCache('call', Map<String, int>.of(_incomingCallTimes)),
      );
    }
    if (_smsCacheDirty) {
      _smsCacheDirty = false;
      unawaited(
        _saveActivityCache('sms', Map<String, int>.of(_incomingSmsTimes)),
      );
    }
  }

  Future<void> _saveActivityCache(String kind, Map<String, int> times) async {
    try {
      await _personRepository.saveIncomingActivityCache(kind, times);
    } catch (_) {
      // The activity cache is only an optimisation.
    }
  }

  void _invalidatePhonesCache() {
    _phoneSnapshotGeneration++;
    _phoneSnapshot = null;
    _phoneSnapshotAt = null;
    _phoneSnapshotLoad = null;
  }

  Future<List<Phone>> _insertPhones(List<Phone> phones) async {
    try {
      return await _phoneRepository.insertPhones(phones);
    } finally {
      _invalidatePhonesCache();
    }
  }

  /// The phone table is read at most once per [_phoneSnapshotTtl] (and again
  /// after any local phone write) instead of on every keystroke / call row.
  Future<_PhoneSnapshot> _cachedPhoneSnapshot() async {
    final cache = _phoneSnapshot;
    final cachedAt = _phoneSnapshotAt;
    if (cache != null &&
        cachedAt != null &&
        DateTime.now().difference(cachedAt) < _phoneSnapshotTtl) {
      return cache;
    }
    final running = _phoneSnapshotLoad;
    if (running != null) return running;

    final generation = _phoneSnapshotGeneration;
    final load = () async {
      final phones = await _phoneRepository.allPhones();
      final index = <String, List<Phone>>{};
      for (final saved in phones) {
        if (saved.syncStatus == SyncStatus.deleted) continue;
        final normalized = _normalizePhone(saved.phone);
        if (normalized.isEmpty) continue;
        (index[normalized] ??= <Phone>[]).add(saved);
      }
      final snapshot = _PhoneSnapshot(phones, index);
      if (generation == _phoneSnapshotGeneration) {
        _phoneSnapshot = snapshot;
        _phoneSnapshotAt = DateTime.now();
      }
      return snapshot;
    }();
    _phoneSnapshotLoad = load;
    try {
      return await load;
    } finally {
      if (identical(_phoneSnapshotLoad, load)) _phoneSnapshotLoad = null;
    }
  }

  Future<void> _loadDismissedCallPriorityNumbers() async {
    final currentLoad = _dismissedCallPriorityLoad;
    if (currentLoad != null) return currentLoad;
    final load = () async {
      try {
        final directory = await getApplicationDocumentsDirectory();
        final file = File(
          p.join(directory.path, 'dismissed_call_numbers.json'),
        );
        if (!await file.exists()) return;
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is List) {
          _dismissedCallPriorityPhoneNumbers
            ..clear()
            ..addAll(
              decoded
                  .whereType<String>()
                  .map(_normalizePhone)
                  .where((number) => number.isNotEmpty),
            );
        }
      } catch (_) {
        // Keep call sorting available if the local preference file is invalid.
      }
    }();
    _dismissedCallPriorityLoad = load;
    return load;
  }

  Future<void> _saveDismissedCallPriorityNumbers() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File(p.join(directory.path, 'dismissed_call_numbers.json'));
      await file.writeAsString(
        jsonEncode(_dismissedCallPriorityPhoneNumbers.toList()),
        flush: true,
      );
    } catch (_) {
      // The dismissal remains active for this app session if disk storage fails.
    }
  }

  PersonController(
    this._personRepository,
    this._phoneRepository,
    this._payRepository,
    this._invoiceRepository,
    this._submitRepository,
  );

  Future<String> loadSharedFreightPhone() {
    final currentLoad = _sharedFreightPhoneLoad;
    if (currentLoad != null) return currentLoad;
    final load = () async {
      try {
        final directory = await getApplicationDocumentsDirectory();
        final file = File(p.join(directory.path, 'shared_freight_phone.txt'));
        if (await file.exists()) {
          _sharedFreightPhone = (await file.readAsString()).trim();
        }
      } catch (_) {
        _sharedFreightPhone = '';
      }
      return _sharedFreightPhone;
    }();
    _sharedFreightPhoneLoad = load;
    return load;
  }

  String get sharedFreightPhone => _sharedFreightPhone;

  Future<void> saveSharedFreightPhone(String phone) async {
    final value = phone.trim();
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'shared_freight_phone.txt'));
    if (value.isEmpty) {
      if (await file.exists()) await file.delete();
    } else {
      await file.writeAsString(value, flush: true);
    }
    _sharedFreightPhone = value;
    _sharedFreightPhoneLoad = Future.value(value);
    update([AppGetxId.peopleList]);
  }

  List<Person> get person => _allPerson;
  List<Cheque> get waitCheque => selectedPerson.pays
      .where(
        (element) =>
            element.cheque != null && element.cheque!.status == Cheque.wait,
      )
      .map((e) => e.cheque!)
      .toList();

  String get selectedPersonName => _selectedPerson.value.name;
  String get selectedPersonOrganizations =>
      AppStrings.organizations[_selectedPerson.value.organization];

  Person get selectedPerson => _selectedPerson.value;

  bool get isPaysTab => _selectedTab.value == 1;

  Future<void> toggleCustomerStar([Person? target]) async {
    final person = target ?? _selectedPerson.value;
    final uuid = person.uuid;
    if (uuid == null || uuid.isEmpty) {
      return;
    }

    final previousStarred = person.isSelected;
    final previousStatus = person.syncStatus;
    final previousUpdatedAt = person.updatedAt;
    person.isSelected = !previousStarred;
    person.updatedAt = DateTime.now();
    person.syncStatus = SyncStatus.pending;
    if (_selectedPerson.value.uuid == uuid) {
      _selectedPerson.refresh();
    }
    _notifyPeopleList();

    try {
      final saved = await _personRepository.insertPersons([person]);
      if (saved.isEmpty) throw StateError('customer star save failed');

      for (final customer in _allPerson) {
        if (customer.uuid == uuid) customer.isSelected = person.isSelected;
      }
      if (_selectedPerson.value.uuid == uuid) {
        _selectedPerson.value.isSelected = person.isSelected;
        _selectedPerson.refresh();
      }
      _prioritizeRecentCallCustomers();
      await filterPersons(searchQuery.value);
      update([uuid, AppGetxId.peopleList]);
    } catch (_) {
      person.isSelected = previousStarred;
      person.syncStatus = previousStatus;
      person.updatedAt = previousUpdatedAt;
      if (_selectedPerson.value.uuid == uuid) {
        _selectedPerson.refresh();
      }
      _notifyPeopleList();
      Get.snackbar('مشتری ویژه', 'ذخیره وضعیت ستاره انجام نشد.');
    }
  }

  selectTab(int index) {
    _selectedTab.value = index;
  }

  Future<void> loadCustomers({
    bool force = false,
    bool includeActivityPriorities = true,
    String? marketerUuid,
  }) async {
    _customerPageMode = false;
    final loadedAt = _customersLoadedAt;
    if (!force &&
        _allPerson.isNotEmpty &&
        loadedAt != null &&
        DateTime.now().difference(loadedAt) < const Duration(seconds: 2)) {
      return;
    }
    final currentLoad = _customersLoad;
    if (currentLoad != null) return currentLoad;
    final load = _loadCustomers(
      includeActivityPriorities: includeActivityPriorities,
      marketerUuid: marketerUuid,
    );
    _customersLoad = load;
    try {
      await load;
    } finally {
      _customersLoad = null;
    }
  }

  Future<void> loadCustomersPage({
    bool reset = false,
    String? queryText,
    CustomerListFilter? filter,
    bool includeActivityPriorities = true,
  }) async {
    _customerPageMode = true;
    if (queryText != null) searchQuery.value = queryText;
    if (filter != null) activeCustomerFilter = filter;
    if (reset) {
      _customerPageRequestId++;
      _customerPageOffset = 0;
      _customerPageHasMore = true;
      _allPerson.clear();
      filteredPersons = [];
      update([AppGetxId.peopleList]);
    }
    if (!_customerPageHasMore) return;
    final currentLoad = _customerPageLoad;
    if (currentLoad != null) {
      await currentLoad;
      if (reset) {
        await loadCustomersPage(
          includeActivityPriorities: includeActivityPriorities,
        );
      }
      return;
    }

    final requestId = _customerPageRequestId;
    final future = _loadCustomersPage(
      includeActivityPriorities: includeActivityPriorities,
      requestId: requestId,
    );
    _customerPageLoad = future;
    try {
      await future;
    } finally {
      _customerPageLoad = null;
    }
  }

  Future<void> _loadCustomersPage({
    required bool includeActivityPriorities,
    required int requestId,
  }) async {
    try {
      final page = await _personRepository.getPeopleByRolePage(
        PersonRole.customer,
        limit: _customerPageSize,
        offset: _customerPageOffset,
        includeLatestInvoiceType: true,
        queryText: searchQuery.value,
        remainSign: activeCustomerFilter == CustomerListFilter.debtors
            ? 1
            : activeCustomerFilter == CustomerListFilter.creditors
            ? -1
            : null,
        undeliveredOnly: activeCustomerFilter == CustomerListFilter.undelivered,
      );
      if (requestId != _customerPageRequestId) return;
      if (page.isEmpty) {
        _customerPageHasMore = false;
      } else {
        final existingUuids = _allPerson
            .map((person) => person.uuid)
            .whereType<String>()
            .toSet();
        _allPerson.addAll(
          page.where(
            (person) =>
                person.uuid == null || !existingUuids.contains(person.uuid),
          ),
        );
        _customerPageOffset += page.length;
        _customerPageHasMore = page.length == _customerPageSize;
      }
      unawaited(filterPersons(searchQuery.value));
      if (_customerPageOffset == page.length) {
        unawaited(refreshPendingLoadCustomers());
      }
      if (includeActivityPriorities && _customerPageOffset == page.length) {
        unawaited(
          refreshIncomingCallPriority(
            showPermissionMessage: true,
            forcePermissionRequest: false,
            forceRefresh: false,
          ),
        );
      }
    } catch (e) {
      if (!_hasShownCustomerLoadError) {
        _hasShownCustomerLoadError = true;
        Get.snackbar('Error', 'Failed to load customer page: $e');
      }
    }
  }

  Future<void> _loadCustomers({
    required bool includeActivityPriorities,
    String? marketerUuid,
  }) async {
    try {
      final person = await _personRepository.getAllPeopleByRole(
        PersonRole.customer,
        includePhones: false,
        includeAddresses: false,
        includeLatestAddresses: false,
        includeLatestInvoiceType: true,
      );
      // Summary.lastSell already contains the latest invoice date. Avoid a
      // second full invoice-table scan just to sort the customer list.
      _latestInvoiceDatesByCustomer = {};
      _allPerson.assignAll(
        person.where(
          (customer) =>
              marketerUuid == null || customer.marketerUuid == marketerUuid,
        ),
      );
      _sortByLatestInvoiceDesc(_allPerson.value);

      // Show the list before the load-status queries finish; the statuses are
      // refreshed right afterwards.
      unawaited(filterPersons(searchQuery.value));
      unawaited(refreshPendingLoadCustomers());
      _customersLoadedAt = DateTime.now();
      if (includeActivityPriorities) {
        unawaited(
          refreshIncomingCallPriority(
            showPermissionMessage: true,
            // Use the five-minute activity cache when it is still valid. A
            // full call/SMS history read on every page entry makes the list
            // compete with the first frames of the customer screen.
            forcePermissionRequest: false,
            forceRefresh: false,
          ),
        );
      }
    } catch (e) {
      if (!_hasShownCustomerLoadError) {
        _hasShownCustomerLoadError = true;
        Get.snackbar('Error', 'Failed to load person: $e');
      }
    }
  }

  bool hasLoadedCustomerAddress(Person person) =>
      _loadedCustomerAddresses[person] == true;

  Future<void> loadCustomerAddress(Person person) async {
    final uuid = person.uuid;
    if (uuid == null || uuid.isEmpty) return;
    if (hasLoadedCustomerAddress(person)) return;
    final cached = _customerAddressLoads[person];
    if (cached != null) return cached;

    final load = () async {
      final results = await Future.wait([
        _personRepository.getAddressesForCustomer(uuid),
        _personRepository.latestCustomerAddresses(customerUuids: [uuid]),
      ]);
      person.addresses = results[0] as List<Address>;
      final latestAddresses = results[1] as Map<String, String>;
      person.latestInvoiceAddress = latestAddresses[uuid];
      _loadedCustomerAddresses[person] = true;
    }();
    _customerAddressLoads[person] = load;
    try {
      await load;
    } finally {
      _customerAddressLoads[person] = null;
    }
  }

  Future<void> _loadIncomingActivityCache() async {
    if (_activityTimesCacheLoaded) return;
    final currentLoad = _activityTimesCacheLoad;
    if (currentLoad != null) return currentLoad;
    final load = () async {
      try {
        final caches = await Future.wait([
          _personRepository.incomingActivityCache('call'),
          _personRepository.incomingActivityCache('sms'),
        ]);
        final callCache = caches[0];
        final smsCache = caches[1];
        _incomingCallTimes = callCache.times;
        _incomingSmsTimes = smsCache.times;
        if (callCache.fetchedAt != null) {
          _incomingCallTimesLoadedAt = DateTime.fromMillisecondsSinceEpoch(
            callCache.fetchedAt!,
          );
        }
        if (smsCache.fetchedAt != null) {
          _incomingSmsTimesLoadedAt = DateTime.fromMillisecondsSinceEpoch(
            smsCache.fetchedAt!,
          );
        }
        _activityTimesCacheLoaded = true;
      } catch (_) {
        // The phone reports remain available if the local cache is unavailable.
      }
    }();
    _activityTimesCacheLoad = load;
    try {
      await load;
    } finally {
      _activityTimesCacheLoad = null;
    }
  }

  String _withoutCustomerHonorific(String value) {
    final trimmed = value.trimLeft();
    final match = _customerHonorificPrefix.firstMatch(trimmed);
    return match == null ? trimmed : trimmed.substring(match.end).trimLeft();
  }

  List<Person> _sortCustomerSearchResults(
    Iterable<Person> items,
    String query,
  ) {
    final values = items.toList();
    final normalizedQuery = AppSearch.normalize(
      _withoutCustomerHonorific(query),
    );
    if (normalizedQuery.isEmpty) return values;

    final exactWord = <Person>[];
    final startsWithQuery = <Person>[];
    final similar = <Person>[];
    for (final customer in values) {
      final cleanName = _withoutCustomerHonorific(customer.name);
      final normalizedName = AppSearch.normalize(cleanName);
      final nameWords = AppSearch.words(cleanName);
      if (normalizedName == normalizedQuery ||
          nameWords.contains(normalizedQuery)) {
        exactWord.add(customer);
      } else if (normalizedName.startsWith(normalizedQuery)) {
        startsWithQuery.add(customer);
      } else {
        similar.add(customer);
      }
    }
    return [...exactWord, ...startsWithQuery, ...similar];
  }

  Future<void> filterPersons(String query) async {
    final requestId = ++_filterRequestId;
    final queryChanged = query != _lastFilterQuery;
    _lastFilterQuery = query;
    searchQuery.value = query;
    final trimmed = query.trim();
    final cleanQuery = _withoutCustomerHonorific(query);
    var result = trimmed.isEmpty
        ? List<Person>.from(person)
        : person
              .where(
                (p) => AppSearch.matches(
                  _withoutCustomerHonorific(p.name),
                  cleanQuery,
                ),
              )
              .toList();
    result = _sortCustomerSearchResults(result, query);
    filteredPersons = _applyCustomerListFilter(result);
    _notifyPeopleList();

    // Name matches are shown immediately. Phone-number matching is debounced
    // while the user types so both the primary phone on the customer row and
    // every registered secondary phone can be searched together.
    if (trimmed.isEmpty || !_digitPattern.hasMatch(trimmed)) return;
    try {
      if (queryChanged) {
        await Future<void>.delayed(_phoneSearchDebounce);
        if (requestId != _filterRequestId) return;
      }
      final normalizedQueryPhone = _normalizePhone(query);
      final queryPhoneDigits = _phoneDigitsOnly(query);
      if (normalizedQueryPhone.isEmpty) return;

      final phoneSnapshot = await _cachedPhoneSnapshot();
      if (requestId != _filterRequestId) return;
      final personUuidFromPhone = phoneSnapshot.phones
          .where(
            (savedPhone) =>
                savedPhone.syncStatus != SyncStatus.deleted &&
                _phoneMatchesSearch(
                  savedPhone.phone,
                  queryPhoneDigits,
                  normalizedQueryPhone,
                ),
          )
          .map((savedPhone) => savedPhone.personUuid)
          .whereType<String>()
          .toSet();
      for (final candidate in person) {
        if (_phoneMatchesSearch(
          candidate.phone,
          queryPhoneDigits,
          normalizedQueryPhone,
        )) {
          personUuidFromPhone.add(candidate.uuid ?? '');
        }
      }
      personUuidFromPhone.remove('');
      if (personUuidFromPhone.isEmpty) return;
      final knownUuids = result.map((item) => item.uuid).toSet();
      var added = false;
      for (final candidate in person) {
        if (personUuidFromPhone.contains(candidate.uuid) &&
            knownUuids.add(candidate.uuid)) {
          result.add(candidate);
          added = true;
        }
      }
      if (!added) return;
      result = _sortCustomerSearchResults(result, query);
      filteredPersons = _applyCustomerListFilter(result);
      _notifyPeopleList();
    } catch (_) {
      // Phone matches are an optional enhancement; keep the name results.
    }
  }

  List<Person> _applyCustomerListFilter(List<Person> source) {
    var result = source;
    switch (activeCustomerFilter) {
      case CustomerListFilter.all:
        break;
      case CustomerListFilter.debtors:
        result = source.where((p) => p.summary.remain > 0).toList();
        break;
      case CustomerListFilter.creditors:
        result = source.where((p) => p.summary.remain < 0).toList();
        break;
      case CustomerListFilter.undelivered:
        result = source
            .where(
              (p) =>
                  p.summary.notDeliveredAmount > 0 ||
                  p.summary.notDeliveredWeight > 0,
            )
            .toList();
        break;
    }
    return result;
  }

  Future<void> setCustomerListFilter(CustomerListFilter filter) async {
    activeCustomerFilter = filter;
    await filterPersons(searchQuery.value);
  }

  Future<bool> refreshIncomingCallPriority({
    bool showPermissionMessage = false,
    bool forcePermissionRequest = false,
    bool forceRefresh = false,
  }) {
    // Requests run one after another (no polling) so a later request never
    // returns before an earlier one has applied its ordering.
    final previous = _priorityRefreshTail;
    final completer = Completer<bool>();
    _priorityRefreshTail = completer.future.catchError((_) => false);
    unawaited(
      previous.whenComplete(() async {
        try {
          completer.complete(
            await _refreshIncomingCallPriority(
              showPermissionMessage: showPermissionMessage,
              forcePermissionRequest: forcePermissionRequest,
              forceRefresh: forceRefresh,
            ),
          );
        } catch (error, stackTrace) {
          completer.completeError(error, stackTrace);
        }
      }),
    );
    return completer.future;
  }

  Future<bool> _refreshIncomingCallPriority({
    required bool showPermissionMessage,
    required bool forcePermissionRequest,
    required bool forceRefresh,
  }) async {
    await Future.wait([
      _loadDismissedCallPriorityNumbers(),
      _loadIncomingActivityCache(),
    ]);
    if (_callLogPermissionDenied && !forcePermissionRequest) return false;

    final now = DateTime.now();
    final callCacheStale =
        _incomingCallTimesLoadedAt == null ||
        now.difference(_incomingCallTimesLoadedAt!) >
            const Duration(minutes: 5);
    final smsCacheStale =
        _incomingSmsTimesLoadedAt == null ||
        now.difference(_incomingSmsTimesLoadedAt!) > const Duration(minutes: 5);
    final needCalls = forceRefresh || callCacheStale;
    final needSms =
        forceRefresh || smsCacheStale || !_incomingSmsBodiesLoaded;
    // Customer pages intentionally omit secondary phones for faster loading.
    // Load the cached phone snapshot before matching incoming calls so a
    // customer whose number exists only in the phone table can still be
    // prioritized.
    if (needCalls || _phoneSnapshot == null) {
      await _cachedPhoneSnapshot();
    }

    Future<Map<String, int>?> readCalls() async {
      try {
        final times = await IncomingCallsService.readIncomingCallTimes();
        _callLogPermissionDenied = false;
        return times;
      } on PlatformException catch (error) {
        if (error.code == 'PERMISSION_DENIED') {
          _callLogPermissionDenied = true;
        }
        if (showPermissionMessage) {
          _showActivityPermissionMessage(
            'برای مرتب‌سازی بر اساس تماس، دسترسی گزارش تماس را فعال کنید.',
          );
        }
      } catch (_) {
        // The saved call history still determines the ordering.
      }
      return null;
    }

    Future<Map<String, int>?> readSms() async {
      try {
        final messages = await IncomingCallsService.readRecentSms();
        final times = <String, int>{};
        final bodies = <String, _IncomingSmsBody>{};
        for (final message in messages) {
          final number = _normalizePhone(message.number);
          if (number.isEmpty) continue;
          if (message.timestamp > (times[number] ?? 0)) {
            times[number] = message.timestamp;
          }
          final body = message.body.trim();
          final previous = bodies[number];
          if (body.isNotEmpty &&
              (previous == null || message.timestamp > previous.timestamp)) {
            bodies[number] = _IncomingSmsBody(
              timestamp: message.timestamp,
              body: body,
            );
          }
        }
        // Keep the full timestamp set used by prioritisation. The platform
        // body reader is intentionally capped to the most recent messages.
        final allTimes = await IncomingCallsService.readIncomingSmsTimes();
        for (final entry in allTimes.entries) {
          final number = _normalizePhone(entry.key);
          if (number.isNotEmpty && entry.value > (times[number] ?? 0)) {
            times[number] = entry.value;
          }
        }
        _incomingSmsBodies = bodies;
        _incomingSmsBodiesLoaded = true;
        return times;
      } on PlatformException catch (error) {
        if (showPermissionMessage && error.code == 'PERMISSION_DENIED') {
          _showActivityPermissionMessage(
            'برای مرتب‌سازی پیامک‌ها، دسترسی پیامک‌ها را فعال کنید.',
          );
        }
      } catch (_) {
        // SMS history is optional; keep the customer list usable if the
        // platform channel is unavailable or returns an unexpected value.
      }
      return null;
    }

    // The call log and SMS inbox are independent platform reads: run them
    // concurrently instead of one after the other.
    final reads = await Future.wait([
      needCalls ? readCalls() : Future<Map<String, int>?>.value(null),
      needSms ? readSms() : Future<Map<String, int>?>.value(null),
    ]);
    final callTimes = reads[0];
    final smsTimes = reads[1];

    // Keep call and SMS activity separate: the fixed top five and their
    // visible timestamps must always come from the call log.
    if (callTimes != null) {
      final normalizedCallTimes = <String, int>{};
      _mergeActivityTimes(normalizedCallTimes, callTimes);
      _incomingCallTimes = normalizedCallTimes;
      _incomingCallTimesLoadedAt = DateTime.now();
      unawaited(_saveActivityCache('call', normalizedCallTimes));
    }
    if (smsTimes != null) {
      final normalizedSmsTimes = <String, int>{};
      _mergeActivityTimes(normalizedSmsTimes, smsTimes);
      _incomingSmsTimes = normalizedSmsTimes;
      _incomingSmsTimesLoadedAt = DateTime.now();
      unawaited(_saveActivityCache('sms', normalizedSmsTimes));
    }

    // A single prioritisation + filter pass (the old code ran up to three).
    _prioritizeRecentCallCustomers();
    unawaited(filterPersons(searchQuery.value));

    if (callTimes != null || _incomingCallSubscription == null) {
      try {
        await _startIncomingCallMonitoring();
      } on PlatformException {
        // Monitoring is optional; the cached reports still determine order.
      } catch (error, stackTrace) {
        // Some devices expose the call state bridge but fail while attaching
        // the listener. Keep the customer page usable in that case.
        debugPrint('Incoming call monitoring failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
    await _restoreActiveIncomingCall();
    return true;
  }

  Future<void> _restoreActiveIncomingCall() async {
    try {
      final number = await IncomingCallsService.readActiveIncomingCallNumber();
      if (number == null || number.trim().isEmpty) return;
      _onIncomingCall({
        'number': number,
        'time': DateTime.now().millisecondsSinceEpoch,
        'state': 'ringing',
      });
    } on PlatformException {
      // The active-call bridge is optional on devices that restrict phone
      // state access; normal call-log prioritisation remains available.
    } catch (_) {
      // Keep opening the customer list usable if the bridge is unavailable.
    }
  }

  void _mergeActivityTimes(Map<String, int> target, Map<String, int> source) {
    for (final entry in source.entries) {
      final number = _normalizePhone(entry.key);
      if (number.isNotEmpty && entry.value > (target[number] ?? 0)) {
        target[number] = entry.value;
      }
    }
  }

  void _showActivityPermissionMessage(String message) {
    Get.snackbar(
      'دسترسی گزارش تماس و پیامک',
      message,
      duration: const Duration(seconds: 5),
      mainButton: TextButton(
        onPressed: () async {
          await IncomingCallsService.openAppSettings();
          Get.closeCurrentSnackbar();
        },
        child: const Text('تنظیمات'),
      ),
    );
  }

  Future<void> _startIncomingCallMonitoring() async {
    if (_incomingCallSubscription == null) {
      _incomingCallSubscription = IncomingCallsService.incomingCallEvents
          .listen(_onIncomingCall);
    }
    try {
      await IncomingCallsService.startMonitoring();
    } catch (_) {
      final subscription = _incomingCallSubscription;
      _incomingCallSubscription = null;
      await subscription?.cancel();
      rethrow;
    }
  }

  void _onIncomingCall(Map<String, dynamic> event) {
    final normalizedNumber = _normalizePhone(event['number']?.toString());
    if (normalizedNumber.isEmpty) return;

    final isSms = event['kind'] == 'sms';
    final callState = event['state']?.toString();
    final isNewRingingCall =
        !isSms &&
        callState == 'ringing' &&
        !_activeIncomingCallNumbers.contains(normalizedNumber);
    if (!isSms && callState == 'ringing') {
      _incomingCallEndTimers.remove(normalizedNumber)?.cancel();
      _activeIncomingCallNumbers.add(normalizedNumber);
    } else if (!isSms && callState == 'ended') {
      _incomingCallEndTimers.remove(normalizedNumber)?.cancel();
      _incomingCallEndTimers[normalizedNumber] = Timer(
        const Duration(seconds: 2),
        () {
          _incomingCallEndTimers.remove(normalizedNumber);
          _activeIncomingCallNumbers.remove(normalizedNumber);
          _unknownIncomingCallOffers.remove(normalizedNumber);
          // The toolbar offer belongs to this call. Clear it when the call
          // really ends so the add-customer icon stops pulsing automatically.
          if (_normalizePhone(_pendingUnknownIncomingCallNumber) ==
              normalizedNumber) {
            _pendingUnknownIncomingCallNumber = null;
            unknownIncomingCallPending.value = false;
          }
          _rebuildLiveIncomingCallCustomerUuids();
          incomingCallPriorityVersion.value++;
          _notifyPeopleList();
        },
      );
    }

    final rawTimestamp = event['time'];
    final timestamp = rawTimestamp is num
        ? rawTimestamp.toInt()
        : int.tryParse(rawTimestamp?.toString() ?? '') ??
              DateTime.now().millisecondsSinceEpoch;
    if (isSms) {
      _incomingSmsTimes[normalizedNumber] = timestamp;
      _incomingSmsTimesLoadedAt = DateTime.now();
      final body = event['body']?.toString().trim() ?? '';
      if (body.isNotEmpty) {
        _incomingSmsBodies[normalizedNumber] = _IncomingSmsBody(
          timestamp: timestamp,
          body: body,
        );
      }
      _scheduleActivityCacheSave(sms: true);
    } else {
      _incomingCallTimes[normalizedNumber] = timestamp;
      _incomingCallTimesLoadedAt = DateTime.now();
      _scheduleActivityCacheSave(calls: true);
    }

    final matchedCustomers = _allPerson
        .where(
          (customer) =>
              _normalizedPersonPhones(customer).contains(normalizedNumber),
        )
        .toList();
    if (matchedCustomers.isEmpty) {
      if (!isSms && isNewRingingCall) {
        // The visible list can be paginated or still loading. Do not offer a
        // registered customer as new until the complete local customer set
        // has been checked.
        unawaited(_resolveIncomingCallCustomer(normalizedNumber));
      }
      return;
    }

    if (!isSms && callState == 'ringing') {
      if (isNewRingingCall) {
        for (final customer in matchedCustomers) {
          final uuid = customer.uuid;
          if (uuid != null) {
            _dismissedActiveIncomingCallCustomerUuids.remove(uuid);
          }
        }
        _latestIncomingCallCustomerUuid = matchedCustomers.first.uuid;
        _rebuildLiveIncomingCallCustomerUuids();
        incomingCallRevealVersion.value++;
        _openCustomerListForIncomingCall();
      }
    }

    // Do not reorder or refilter the customer list while a call event is
    // active. Rebuilding the sliver during a user's drag makes the scroll
    // feel locked. The live-card state is enough to update the animation;
    // activity ordering can be refreshed after the call ends or on reload.
    if (!isSms && !isNewRingingCall) {
      _notifyPeopleList();
      return;
    }

    _prioritizeRecentCallCustomers();
    incomingCallPriorityVersion.value++;
    unawaited(filterPersons(searchQuery.value));
  }

  Future<void> _resolveIncomingCallCustomer(String normalizedNumber) async {
    final operationVersion = _incomingCallOperationVersion;
    final currentLookup = _incomingCallCustomerLookups[normalizedNumber];
    final lookup = currentLookup ?? _loadIncomingCallCustomers();
    if (currentLookup == null) {
      _incomingCallCustomerLookups[normalizedNumber] = lookup;
    }

    List<Person> customers;
    try {
      customers = await lookup;
    } catch (error, stackTrace) {
      // A failed local read is not proof that the number is unknown. Keep the
      // current call usable and avoid opening a false registration prompt.
      debugPrint('Incoming customer lookup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return;
    } finally {
      if (identical(_incomingCallCustomerLookups[normalizedNumber], lookup)) {
        _incomingCallCustomerLookups.remove(normalizedNumber);
      }
    }

    if (operationVersion != _incomingCallOperationVersion) return;
    if (!_activeIncomingCallNumbers.contains(normalizedNumber)) return;
    final matchedCustomers = customers
        .where(
          (customer) =>
              customer.syncStatus != SyncStatus.deleted &&
              _normalizedPersonPhones(customer).contains(normalizedNumber),
        )
        .toList();
    if (matchedCustomers.isEmpty) {
      if (_unknownIncomingCallOffers.add(normalizedNumber)) {
        _pendingUnknownIncomingCallNumber = normalizedNumber;
        unknownIncomingCallPending.value = true;
        _openCustomerListForIncomingCall();
      }
      return;
    }

    _unknownIncomingCallOffers.remove(normalizedNumber);
    if (_pendingUnknownIncomingCallNumber == normalizedNumber) {
      _pendingUnknownIncomingCallNumber = null;
      unknownIncomingCallPending.value = false;
    }
    _latestIncomingCallCustomerUuid = matchedCustomers.first.uuid;
    _rebuildLiveIncomingCallCustomerUuids();
    incomingCallRevealVersion.value++;
    _openCustomerListForIncomingCall();
    _prioritizeRecentCallCustomers();
    incomingCallPriorityVersion.value++;
    unawaited(filterPersons(searchQuery.value));
  }

  Future<List<Person>> _loadIncomingCallCustomers() {
    return _personRepository.getAllPeopleByRoleStrict(
      PersonRole.customer,
      includePhones: true,
      includeAddresses: false,
      includeLatestAddresses: false,
    );
  }

  void _openCustomerListForIncomingCall() {
    try {
      if (Get.isRegistered<MainController>()) {
        final mainController = Get.find<MainController>();
        if (mainController.selectedScreen.value != ScreenNames.customers) {
          mainController.to(ScreenNames.customers, rememberScreen: false);
        }
      }
    } catch (error, stackTrace) {
      // Calls can arrive while the activity is being recreated or another
      // route transition is still running. The event must not crash the app.
      debugPrint('Could not open customer list for incoming call: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
    unawaited(
      IncomingCallsService.bringAppToFrontForIncomingCall().catchError((_) {}),
    );
  }

  Future<void> _offerUnknownIncomingCallCustomer(String rawNumber) async {
    final operationVersion = _incomingCallOperationVersion;
    final number = _phoneNumberForRegistration(rawNumber);
    if (number.isEmpty) return;

    final shouldRegister = await Get.dialog<bool>(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('مشتری جدید'),
          content: Text(
            'شمارهٔ $number در میان مشتریان ثبت نشده است.\n'
            'آیا این شماره به عنوان مشتری جدید ثبت شود؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('خیر'),
            ),
            FilledButton(
              onPressed: () => Get.back(result: true),
              child: const Text('بلی'),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
    if (operationVersion != _incomingCallOperationVersion) return;
    if (shouldRegister != true) {
      _clearPendingUnknownIncomingCall(number);
      return;
    }
    if (operationVersion != _incomingCallOperationVersion) return;

    _clearPendingUnknownIncomingCall(number);

    final sent = await SmsHelper.sendSms(
      number: number,
      message: AppStrings.customerWelcome,
      title: 'مشتری',
    );
    if (operationVersion != _incomingCallOperationVersion) return;
    if (!sent) {
      Get.snackbar(
        'پیام خوش‌آمدگویی',
        SmsHelper.lastError ?? 'ارسال پیامک انجام نشد؛ ثبت مشتری ادامه دارد.',
      );
    }

    await selectPerson(
      person: Person(phone: number),
      personRole: PersonRole(role: PersonRole.customer),
      welcomeAlreadySent: true,
    );
    if (operationVersion != _incomingCallOperationVersion) return;
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().to(ScreenNames.personEdit);
    }
  }

  void _clearPendingUnknownIncomingCall(String number) {
    final normalizedNumber = _normalizePhone(number);
    if (_normalizePhone(_pendingUnknownIncomingCallNumber) == normalizedNumber) {
      _pendingUnknownIncomingCallNumber = null;
      unknownIncomingCallPending.value = false;
    }
    _unknownIncomingCallOffers.remove(normalizedNumber);
  }

  String? get pendingUnknownIncomingCallNumber =>
      _pendingUnknownIncomingCallNumber;

  bool get hasPendingUnknownIncomingCallNumber =>
      _pendingUnknownIncomingCallNumber?.trim().isNotEmpty == true;

  Future<void> openNewCustomerFromToolbar() async {
    final pendingNumber = _pendingUnknownIncomingCallNumber?.trim();
    if (pendingNumber?.isNotEmpty == true) {
      await _offerUnknownIncomingCallCustomer(pendingNumber!);
      return;
    }

    await selectPerson(
      person: Person(),
      personRole: PersonRole(role: PersonRole.customer),
    );
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().to(ScreenNames.personEdit);
    }
  }

  Future<void> attachPendingUnknownNumberToCustomer(Person customer) async {
    try {
      final operationVersion = _incomingCallOperationVersion;
      final number = _pendingUnknownIncomingCallNumber?.trim();
      if (number == null || number.isEmpty) return;

      final titleController = TextEditingController();
      String? title;
      try {
        title = await Get.dialog<String>(
          Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Text('عنوان شمارهٔ فرعی'),
              content: TextField(
                controller: titleController,
                autofocus: true,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'عنوان شماره',
                  hintText: 'اختیاری؛ مثلاً راننده یا حسابدار',
                ),
                onSubmitted: (value) {
                  Get.back(result: value.trim());
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('انصراف'),
                ),
                FilledButton(
                  onPressed: () {
                    final value = titleController.text.trim();
                    Get.back(result: value);
                  },
                  child: const Text('ثبت'),
                ),
              ],
            ),
          ),
          barrierDismissible: false,
        );
      } finally {
        titleController.dispose();
      }
      if (operationVersion != _incomingCallOperationVersion) return;
      if (title == null) return;
      if (operationVersion != _incomingCallOperationVersion) return;

      final saved = await _saveUnknownNumberAsSecondary(
        customer,
        number,
        title.trim(),
      );
      if (saved) {
        _clearPendingUnknownIncomingCall(_normalizePhone(number));
        try {
          acknowledgeIncomingCallCustomer(customer);
        } catch (error, stackTrace) {
          debugPrint(
            'Unknown incoming number was saved, but call cleanup failed: $error',
          );
          debugPrintStack(stackTrace: stackTrace);
        }
      }
      Get.snackbar(
        'ثبت شمارهٔ مشتری',
        saved
            ? 'شمارهٔ ناشناس برای ${customer.name.trim()} ثبت شد.'
            : 'ثبت شمارهٔ مشتری انجام نشد.',
      );
    } catch (error, stackTrace) {
      debugPrint('Unknown incoming customer attachment failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      Get.snackbar(
        'ثبت شمارهٔ مشتری',
        'ثبت شماره انجام نشد؛ لطفاً دوباره تلاش کنید.',
      );
    }
  }

  Future<bool> _saveUnknownNumberAsSecondary(
    Person customer,
    String number,
    String title,
  ) async {
    final personUuid = customer.uuid;
    if (personUuid == null || personUuid.isEmpty) return false;

    try {
      await replaceDuplicateContactPhone(number, keepPersonUuid: personUuid);
      final saved = await _insertPhones([
        Phone(
          personUuid: personUuid,
          phone: number,
          tag: title.trim().isEmpty ? null : title.trim(),
          syncStatus: SyncStatus.pending,
        ),
      ]);
      if (saved.isEmpty) return false;

      customer.phones = [...customer.phones, saved.first];
      if (_selectedPerson.value.uuid == personUuid &&
          !identical(_selectedPerson.value, customer)) {
        _selectedPerson.value.phones = [
          ..._selectedPerson.value.phones,
          saved.first,
        ];
      }
      update([personUuid, AppGetxId.phoneList, AppGetxId.peopleList]);
      return true;
    } catch (error, stackTrace) {
      debugPrint('Failed to save unknown incoming number: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  /// Cancels the active incoming-call card and every pending unknown-number
  /// registration suggestion. Call history remains intact for prioritisation.
  void cancelIncomingCallOperations() {
    if (_unknownIncomingCallOffers.isEmpty &&
        _liveIncomingCallCustomerUuids.isEmpty &&
        _latestIncomingCallCustomerUuid == null) {
      return;
    }
    _incomingCallOperationVersion++;
    _unknownIncomingCallOffers.clear();
    _pendingUnknownIncomingCallNumber = null;
    unknownIncomingCallPending.value = false;
    _latestIncomingCallCustomerUuid = null;
    _liveIncomingCallCustomerUuids = <String>{};
    incomingCallPriorityVersion.value++;
    _notifyPeopleList();
  }

  bool isLiveIncomingCallCustomer(Person customer) {
    final uuid = customer.uuid;
    return uuid != null && _liveIncomingCallCustomerUuids.contains(uuid);
  }

  bool get hasLiveIncomingCallCustomers =>
      _liveIncomingCallCustomerUuids.isNotEmpty;

  void _rebuildLiveIncomingCallCustomerUuids() {
    if (_activeIncomingCallNumbers.isEmpty) {
      _liveIncomingCallCustomerUuids = <String>{};
      return;
    }
    _liveIncomingCallCustomerUuids = {
      for (final customer in _allPerson)
        if (customer.uuid != null &&
            !_dismissedActiveIncomingCallCustomerUuids.contains(
              customer.uuid,
            ) &&
            _normalizedPersonPhones(customer)
                .any(_activeIncomingCallNumbers.contains))
          customer.uuid!,
    };
  }

  void dismissIncomingCallCustomersAfterScroll(Iterable<Person> customers) {
    var changed = false;
    for (final customer in customers) {
      final uuid = customer.uuid;
      if (uuid != null && _dismissedActiveIncomingCallCustomerUuids.add(uuid)) {
        _liveIncomingCallCustomerUuids.remove(uuid);
        changed = true;
      }
    }
    if (!changed) return;
    incomingCallPriorityVersion.value++;
    _notifyPeopleList();
  }

  void acknowledgeIncomingCallCustomer(Person customer) {
    var changed = false;
    for (final number in _normalizedPersonPhones(customer)) {
      changed = _activeIncomingCallNumbers.remove(number) || changed;
      _incomingCallEndTimers.remove(number)?.cancel();
    }
    if (!changed) return;
    _rebuildLiveIncomingCallCustomerUuids();
    incomingCallPriorityVersion.value++;
    _notifyPeopleList();
  }

  String? get latestIncomingCallCustomerUuid => _latestIncomingCallCustomerUuid;

  @override
  void onClose() {
    _flushActivityCacheSave();
    _incomingCallSubscription?.cancel();
    for (final timer in _incomingCallEndTimers.values) {
      timer.cancel();
    }
    _incomingCallEndTimers.clear();
    super.onClose();
  }

  void _prioritizeRecentCallCustomers() {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final hasActivityData =
        _incomingCallTimes.isNotEmpty || _incomingSmsTimes.isNotEmpty;

    // One pass: normalise every customer's phones once and derive the latest
    // call/SMS from it. Everything below reuses these snapshots instead of
    // re-normalising phones inside sort comparators.
    final snapshots = <_CustomerActivity>[];
    final byUuid = <String, _CustomerActivity>{};
    for (final customer in _allPerson) {
      int? eligibleCall;
      int? anyCall;
      int? sms;
      if (hasActivityData) {
        for (final number in _normalizedPersonPhones(customer)) {
          final callTime = _incomingCallTimes[number];
          if (callTime != null && _isRecentAt(callTime, nowMs)) {
            if (anyCall == null || callTime > anyCall) anyCall = callTime;
            if (!_dismissedCallPriorityPhoneNumbers.contains(number) &&
                (eligibleCall == null || callTime > eligibleCall)) {
              eligibleCall = callTime;
            }
          }
          final smsTime = _incomingSmsTimes[number];
          if (smsTime != null &&
              _isRecentAt(smsTime, nowMs) &&
              (sms == null || smsTime > sms)) {
            sms = smsTime;
          }
        }
      }
      final snapshot = _CustomerActivity(customer, eligibleCall, anyCall, sms);
      snapshots.add(snapshot);
      final uuid = customer.uuid;
      if (uuid != null) byUuid.putIfAbsent(uuid, () => snapshot);
    }

    _temporarilyDismissedCallPriorityAt.removeWhere((uuid, dismissedAt) {
      final latest = byUuid[uuid]?.eligibleCall;
      return latest != null && latest > dismissedAt;
    });
    _temporarilyDismissedSmsPriorityAt.removeWhere((uuid, dismissedAt) {
      final latest = byUuid[uuid]?.sms;
      return latest != null && latest > dismissedAt;
    });
    // A newer incoming call or SMS supersedes a temporary new-invoice event.
    // This prevents an old invoice event from resurfacing after the call/SMS
    // activity window expires. Invoice activity uses the same recency window.
    _newInvoicePriorityAt.removeWhere((uuid, invoiceAt) {
      if (nowMs - invoiceAt > _activityPriorityWindow.inMilliseconds) {
        return true;
      }
      final latest = byUuid[uuid]?.latestIncoming;
      return latest != null && latest >= invoiceAt;
    });

    // A currently ringing call is the strongest priority. Keep these
    // customers in a separate first section so pending-load ordering cannot
    // place them below another customer.
    final liveIncomingCustomers = <Person>[];
    for (final snapshot in snapshots) {
      final uuid = snapshot.customer.uuid;
      if (_activeIncomingCallNumbers.isNotEmpty &&
          (uuid == null ||
              !_dismissedActiveIncomingCallCustomerUuids.contains(uuid)) &&
          _normalizedPersonPhones(snapshot.customer)
              .any(_activeIncomingCallNumbers.contains)) {
        liveIncomingCustomers.add(snapshot.customer);
      }
    }
    final liveIncomingSet = Set<Person>.identity()
      ..addAll(liveIncomingCustomers);
    final starredCustomers = <Person>[];
    for (final snapshot in snapshots) {
      if (snapshot.customer.isSelected) {
        starredCustomers.add(snapshot.customer);
      }
    }
    final starredSet = Set<Person>.identity()..addAll(starredCustomers);
    _liveIncomingCallCustomerUuids = {
      for (final customer in liveIncomingCustomers)
        if (customer.uuid != null) customer.uuid!,
    };

    final activeCustomers = <_CustomerActivity>[];
    for (final snapshot in snapshots) {
      final uuid = snapshot.customer.uuid;
      int? latest = uuid == null ? null : _newInvoicePriorityAt[uuid];

      final callAt = snapshot.eligibleCall;
      final callDismissedAt = uuid == null
          ? null
          : _temporarilyDismissedCallPriorityAt[uuid];
      if (callAt != null &&
          (callDismissedAt == null || callAt > callDismissedAt) &&
          (latest == null || callAt > latest)) {
        latest = callAt;
      }

      final smsAt = snapshot.sms;
      final smsDismissedAt = uuid == null
          ? null
          : _temporarilyDismissedSmsPriorityAt[uuid];
      if (smsAt != null &&
          (smsDismissedAt == null || smsAt > smsDismissedAt) &&
          (latest == null || smsAt > latest)) {
        latest = smsAt;
      }

      if (latest != null) {
        snapshot.activity = latest;
        activeCustomers.add(snapshot);
      }
    }
    activeCustomers.sort((a, b) => b.activity!.compareTo(a.activity!));
    final prioritized = activeCustomers
        .where(
          (snapshot) =>
              !starredSet.contains(snapshot.customer) &&
              !liveIncomingSet.contains(snapshot.customer),
        )
        .take(_activityCustomerLimit)
        .toList(growable: false);
    final prioritizedCustomers = <Person>[
      for (final snapshot in prioritized)
        if ((_assignedPendingLoadWeights[snapshot.customer.uuid] ?? 0) <= 0)
          snapshot.customer,
    ];
    final prioritizedSet = Set<Person>.identity()..addAll(prioritizedCustomers);

    final callUuids = <String>{};
    final smsUuids = <String>{};
    for (final snapshot in prioritized) {
      final uuid = snapshot.customer.uuid;
      if (uuid == null) continue;
      if (snapshot.eligibleCall != null) callUuids.add(uuid);
      if (snapshot.sms != null) smsUuids.add(uuid);
    }
    for (final customer in liveIncomingCustomers) {
      final uuid = customer.uuid;
      if (uuid != null) callUuids.add(uuid);
    }
    _incomingCallCustomerUuids = callUuids;
    _incomingSmsCustomerUuids = smsUuids;

    final assignedPendingLoadCustomers = <Person>[];
    final assignedPendingLoadSet = Set<Person>.identity();
    for (final snapshot in snapshots) {
      final customer = snapshot.customer;
      final uuid = customer.uuid;
      if (!starredSet.contains(customer) &&
          !liveIncomingSet.contains(customer) &&
          uuid != null &&
          (_assignedPendingLoadWeights[uuid] ?? 0) > 0) {
        assignedPendingLoadCustomers.add(customer);
        assignedPendingLoadSet.add(customer);
      }
    }
    assignedPendingLoadCustomers.sort(
      (a, b) => (_assignedPendingLoadWeights[b.uuid] ?? 0).compareTo(
        _assignedPendingLoadWeights[a.uuid] ?? 0,
      ),
    );

    final pendingLoadCustomers = <Person>[];
    final others = <Person>[];
    for (final snapshot in snapshots) {
      final customer = snapshot.customer;
      if (starredSet.contains(customer) ||
          liveIncomingSet.contains(customer) ||
          assignedPendingLoadSet.contains(customer) ||
          prioritizedSet.contains(customer)) {
        continue;
      }
      final uuid = customer.uuid;
      if (uuid != null && (_pendingLoadWeights[uuid] ?? 0) > 0) {
        pendingLoadCustomers.add(customer);
      } else {
        others.add(customer);
      }
    }
    pendingLoadCustomers.sort(
      (a, b) => (_pendingLoadWeights[b.uuid] ?? 0).compareTo(
        _pendingLoadWeights[a.uuid] ?? 0,
      ),
    );
    _sortByLatestInvoiceDesc(others);

    final ordered = <Person>[
      ...starredCustomers,
      ...liveIncomingCustomers.where(
        (customer) => !starredSet.contains(customer),
      ),
      ...assignedPendingLoadCustomers,
      ...prioritizedCustomers,
      ...pendingLoadCustomers,
      ...others,
    ];
    // Skip the reactive reassignment (and the rebuild it triggers) when the
    // order did not change.
    var unchanged = ordered.length == _allPerson.length;
    if (unchanged) {
      for (var i = 0; i < ordered.length; i++) {
        if (!identical(ordered[i], _allPerson[i])) {
          unchanged = false;
          break;
        }
      }
    }
    if (!unchanged) _allPerson.assignAll(ordered);
  }

  /// Adds a newly registered invoice to the same activity ordering as calls
  /// and SMS. The most recent activity, regardless of its type, is first.
  Future<void> prioritizeNewInvoiceCustomer(String customerUuid) async {
    final uuid = customerUuid.trim();
    if (uuid.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final latestKnownPriority = _newInvoicePriorityAt.values.fold<int>(
      0,
      (latest, value) => value > latest ? value : latest,
    );
    // DateTime.now() can have millisecond precision. Ensure two invoices
    // saved in the same millisecond still keep their newest-first order.
    _newInvoicePriorityAt[uuid] = now > latestKnownPriority
        ? now
        : latestKnownPriority + 1;
    _latestInvoiceDatesByCustomer[uuid] = DateTime.now();
    _prioritizeRecentCallCustomers();
    incomingCallPriorityVersion.value++;
    await filterPersons(searchQuery.value);
  }

  DateTime? _latestInvoiceDateFor(Person customer) {
    final uuid = customer.uuid;
    return (uuid == null ? null : _latestInvoiceDatesByCustomer[uuid]) ??
        customer.summary.lastSell;
  }

  /// Sorts newest invoice first (customers without an invoice last). Keys are
  /// computed once per customer instead of inside every comparison.
  void _sortByLatestInvoiceDesc(List<Person> customers) {
    if (customers.length < 2) return;
    final keys = Map<Person, int>.identity();
    for (final customer in customers) {
      keys[customer] =
          _latestInvoiceDateFor(customer)?.millisecondsSinceEpoch ??
          _noInvoiceDateKey;
    }
    customers.sort((a, b) {
      if (a.isSelected != b.isSelected) return a.isSelected ? -1 : 1;
      return keys[b]!.compareTo(keys[a]!);
    });
  }

  bool isCallPriorityCustomer(Person customer) =>
      customer.uuid != null &&
      _incomingCallCustomerUuids.contains(customer.uuid);

  bool isActivityPriorityCustomer(Person customer) =>
      customer.uuid != null &&
      (_incomingCallCustomerUuids.contains(customer.uuid) ||
          _incomingSmsCustomerUuids.contains(customer.uuid));

  bool isSmsPriorityCustomer(Person customer) =>
      customer.uuid != null &&
      _incomingSmsCustomerUuids.contains(customer.uuid);

  String? latestIncomingSmsFor(Person customer) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    int? latestTimestamp;
    String? latestBody;
    for (final number in _normalizedPersonPhones(customer)) {
      final sms = _incomingSmsBodies[number];
      if (sms == null || !_isRecentAt(sms.timestamp, nowMs)) continue;
      if (latestTimestamp == null || sms.timestamp > latestTimestamp) {
        latestTimestamp = sms.timestamp;
        final oneLineBody = sms.body.replaceAll(RegExp(r'\s+'), ' ').trim();
        latestBody = oneLineBody.isEmpty ? null : oneLineBody;
      }
    }
    return latestBody;
  }

  String? callPriorityPhoneFor(Person customer) {
    String? selectedPhone;
    int? latestCall;
    final candidatePhones = <String?>[
      customer.phone,
      ...customer.phones
          .where(
            (phone) =>
                phone.syncStatus != SyncStatus.deleted &&
                _isCustomerActivityPhone(phone),
          )
          .map((phone) => phone.phone),
    ];
    for (final phone in candidatePhones) {
      final normalized = _normalizePhone(phone);
      if (normalized.isEmpty ||
          _dismissedCallPriorityPhoneNumbers.contains(normalized)) {
        continue;
      }
      final timestamp = _incomingCallTimes[normalized];
      if (timestamp != null &&
          _isRecentActivity(timestamp) &&
          (latestCall == null || timestamp > latestCall)) {
        selectedPhone = phone;
        latestCall = timestamp;
      }
    }
    if (selectedPhone != null) return selectedPhone;
    if (customer.phone?.trim().isNotEmpty == true) return customer.phone;
    return null;
  }

  Future<void> dismissCallPriorityCustomer(Person customer) async {
    final numbers = _normalizedPersonPhones(customer)
        .where(
          (number) =>
              _incomingCallTimes.containsKey(number) &&
              !_dismissedCallPriorityPhoneNumbers.contains(number),
        )
        .toList();
    if (numbers.isEmpty) return;
    _dismissedCallPriorityPhoneNumbers.addAll(numbers);
    await _saveDismissedCallPriorityNumbers();
    _prioritizeRecentCallCustomers();
    await filterPersons(searchQuery.value);
  }

  Future<void> confirmDismissCallPriorityCustomer(Person customer) async {
    final shouldDismiss = await Get.dialog<bool>(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('نادیده‌گرفتن تماس‌های مشتری'),
          content: Text(
            'تماس‌های ${customer.name.trim().isEmpty ? 'این مشتری' : '«${customer.name.trim()}»'} '
            'برای همیشه از فهرست اولویت تماس کنار گذاشته شود؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('خیر'),
            ),
            FilledButton(
              onPressed: () => Get.back(result: true),
              child: const Text('بله، برای همیشه'),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
    if (shouldDismiss == true) {
      await dismissCallPriorityCustomer(customer);
    }
  }

  Future<void> temporarilyDismissCallPriorityCustomer(Person customer) async {
    final uuid = customer.uuid;
    final latestActivity = _latestEligibleIncomingCall(customer);
    if (uuid == null || latestActivity == null) return;
    _temporarilyDismissedCallPriorityAt[uuid] = latestActivity;
    _prioritizeRecentCallCustomers();
    await filterPersons(searchQuery.value);
  }

  Future<void> temporarilyDismissSmsPriorityCustomer(Person customer) async {
    final uuid = customer.uuid;
    final latestActivity = _latestIncomingSms(customer);
    if (uuid == null || latestActivity == null) return;
    _temporarilyDismissedSmsPriorityAt[uuid] = latestActivity;
    _prioritizeRecentCallCustomers();
    await filterPersons(searchQuery.value);
  }

  int? _latestEligibleIncomingCall(Person person) {
    int? latest;
    for (final number in _normalizedPersonPhones(person)) {
      if (_dismissedCallPriorityPhoneNumbers.contains(number)) continue;
      final timestamp = _incomingCallTimes[number];
      if (timestamp != null &&
          _isRecentActivity(timestamp) &&
          (latest == null || timestamp > latest)) {
        latest = timestamp;
      }
    }
    return latest;
  }

  int? _latestIncomingCall(Person person) {
    int? latest;
    for (final normalized in _normalizedPersonPhones(person)) {
      final callTime = _incomingCallTimes[normalized];
      if (callTime != null &&
          _isRecentActivity(callTime) &&
          (latest == null || callTime > latest)) {
        latest = callTime;
      }
    }
    return latest;
  }

  int? _latestIncomingSms(Person person) {
    int? latest;
    for (final normalized in _normalizedPersonPhones(person)) {
      final smsTime = _incomingSmsTimes[normalized];
      if (smsTime != null &&
          _isRecentActivity(smsTime) &&
          (latest == null || smsTime > latest)) {
        latest = smsTime;
      }
    }
    return latest;
  }

  Set<String> _normalizedPersonPhones(Person person) {
    final numbers = <String?>[
      person.phone,
      ...person.phones
          .where(
            (phone) =>
                phone.syncStatus != SyncStatus.deleted &&
                _isCustomerActivityPhone(phone),
          )
          .map((phone) => phone.phone),
    ];
    final personUuid = person.uuid;
    final snapshot = _phoneSnapshot;
    if (personUuid != null && snapshot != null) {
      numbers.addAll(
        snapshot.phones
            .where(
              (phone) =>
                  phone.personUuid == personUuid &&
                  phone.syncStatus != SyncStatus.deleted &&
                  _isCustomerActivityPhone(phone),
            )
            .map((phone) => phone.phone),
      );
    }
    if (personUuid != null) {
      numbers.addAll(
        _pendingLoadDriverPhonesByCustomer[personUuid] ?? const <String>{},
      );
    }
    return numbers
        .map(_normalizePhone)
        .where((phone) => phone.isNotEmpty)
        .toSet();
  }

  bool _isCustomerActivityPhone(Phone phone) {
    // Every phone saved from the customer's phone-registration section is a
    // valid incoming-call identity, including accountant and driver numbers.
    return phone.syncStatus != SyncStatus.deleted;
  }

  bool _isRecentActivity(int timestamp) =>
      _isRecentAt(timestamp, DateTime.now().millisecondsSinceEpoch);

  bool _isRecentAt(int timestamp, int nowMs) {
    final age = nowMs - timestamp;
    return age >= 0 && age <= _activityPriorityWindow.inMilliseconds;
  }

  DateTime? incomingCallTimeFor(Person person) {
    if (person.uuid == null ||
        !_incomingCallCustomerUuids.contains(person.uuid)) {
      return null;
    }
    final timestamp = _latestEligibleIncomingCall(person);
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  DateTime? incomingActivityTimeFor(Person person) {
    final callTime = _latestIncomingCall(person);
    final smsTime = _latestIncomingSms(person);
    final timestamp = callTime == null
        ? smsTime
        : smsTime == null
        ? callTime
        : callTime > smsTime
        ? callTime
        : smsTime;
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  bool isSmsActivityLatestFor(Person person) {
    final callTime = _latestIncomingCall(person);
    final smsTime = _latestIncomingSms(person);
    return smsTime != null && (callTime == null || smsTime >= callTime);
  }

  String _normalizePhone(String? phone) {
    if (phone == null || phone.isEmpty) return '';
    final cached = _normalizedPhoneCache[phone];
    if (cached != null) return cached;
    var digits = _phoneDigitsOnly(phone);
    if (digits.startsWith('0098')) {
      digits = digits.substring(4);
    } else if (digits.startsWith('98') && digits.length == 12) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0') && digits.length == 11) {
      digits = digits.substring(1);
    }
    if (_normalizedPhoneCache.length > 20000) _normalizedPhoneCache.clear();
    _normalizedPhoneCache[phone] = digits;
    return digits;
  }

  String _phoneNumberForRegistration(String? phone) {
    final digits = _phoneDigitsOnly(phone);
    if (digits.startsWith('0098') && digits.length == 14) {
      return '0${digits.substring(4)}';
    }
    if (digits.startsWith('98') && digits.length == 12) {
      return '0${digits.substring(2)}';
    }
    if (digits.startsWith('9') && digits.length == 10) {
      return '0$digits';
    }
    if (digits.startsWith('0') && digits.length == 11) return digits;
    return SmsHelper.normalizeNumber(phone ?? '');
  }

  String _phoneDigitsOnly(String? phone) {
    if (phone == null || phone.isEmpty) return '';
    // Keep only digits and convert Persian/Arabic-Indic digits to ASCII, so
    // searches and saved phone numbers match regardless of how they were
    // entered or formatted.
    final buffer = StringBuffer();
    for (final unit in phone.codeUnits) {
      if (unit >= 0x30 && unit <= 0x39) {
        buffer.writeCharCode(unit);
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        buffer.writeCharCode(unit - 0x06F0 + 0x30);
      } else if (unit >= 0x0660 && unit <= 0x0669) {
        buffer.writeCharCode(unit - 0x0660 + 0x30);
      }
    }
    return buffer.toString();
  }

  bool _phoneMatchesSearch(
    String? phone,
    String queryDigits,
    String normalizedQueryPhone,
  ) {
    if (queryDigits.isEmpty) return false;
    final rawDigits = _phoneDigitsOnly(phone);
    if (rawDigits.contains(queryDigits)) return true;
    return _normalizePhone(phone).contains(normalizedQueryPhone);
  }

  Future<void> selectPerson({
    Person? person,
    PersonRole? personRole,
    bool welcomeAlreadySent = false,
  }) async {
    final requestId = ++_personSelectionRequestId;
    final selected = person ?? Person();
    _selectedPerson.value = selected;
    _welcomeAlreadySentForSelectedCustomer = welcomeAlreadySent;
    if (personRole != null) {
      selectedRole.value = personRole;
    }
    final uuid = selected.uuid;
    update([uuid ?? "", AppGetxId.payList]);
    if (uuid == null || uuid.isEmpty) return;

    final results = await Future.wait([
      _personRepository.personProfile(uuid),
      _phoneRepository.getPhonesForCustomer(uuid),
      _personRepository.getAddressesForCustomer(uuid),
      _payRepository.allPersonPays(uuid),
    ]);
    if (requestId != _personSelectionRequestId) return;

    final profile = results[0] as Person?;
    if (profile != null) {
      selected.isSelected = profile.isSelected;
      selected.phone = profile.phone;
      selected.summary = profile.summary;
      selected.latestInvoiceAddress = profile.latestInvoiceAddress;
    }
    selected.phones = results[1] as List<Phone>;
    selected.addresses = results[2] as List<Address>;
    selected.pays = results[3] as List<Pay>;
    _selectedPerson.refresh();
    update([uuid, AppGetxId.payList]);
  }

  Future<List<Phone>> phonesForPerson(String personUuid) =>
      _phoneRepository.getPhonesForCustomer(personUuid);

  Future<void> loadCustomerInvoicesWithSubmits(Person person) async {
    final customerUuid = person.uuid;
    if (customerUuid == null || customerUuid.isEmpty) return;
    // selectCustomer قبلاً فاکتورها را خوانده است؛ از همان لیست استفاده کن
    // تا فرم پیامک دوباره فاکتورها را از ابتدا واکشی نکند.
    final invoices = person.invoices.isNotEmpty
        ? person.invoices
        : await _invoiceRepository.allCustomerInvoices(customerUuid);
    await Future.wait(
      invoices.map((invoice) async {
        invoice.submits = await _submitRepository.invoiceSubmits(
          invoice.uuid ?? '',
        );
      }),
    );
    person.invoices = invoices;
  }

  Future<Phone?> addPhoneToPerson(Person person, Phone phone) async {
    final personUuid = person.uuid;
    if (personUuid == null || personUuid.isEmpty) return null;

    final number = phone.phone?.trim() ?? '';
    if (number.isEmpty) return null;
    final hasActivePhone = person.phones.any(
      (savedPhone) =>
          savedPhone.syncStatus != SyncStatus.deleted &&
          savedPhone.phone?.trim().isNotEmpty == true,
    );
    if (person.phone?.trim().isEmpty != false && !hasActivePhone) {
      await replaceDuplicateContactPhone(number, keepPersonUuid: personUuid);
      final previousPhone = person.phone;
      final previousSyncStatus = person.syncStatus;
      person.phone = number;
      person.syncStatus = SyncStatus.pending;
      final savedPerson = await _personRepository.insertPersons([person]);
      if (savedPerson.isEmpty) {
        person.phone = previousPhone;
        person.syncStatus = previousSyncStatus;
        return null;
      }
      person.phone = savedPerson.first.phone;
      if (_selectedPerson.value.uuid == personUuid) {
        _selectedPerson.value.phone = person.phone;
      }
      update([personUuid, AppGetxId.peopleList]);
      return null;
    }

    await replaceDuplicateContactPhone(phone.phone, keepPersonUuid: personUuid);
    phone.personUuid = personUuid;
    phone.syncStatus = SyncStatus.pending;
    final saved = await _insertPhones([phone]);
    if (saved.isEmpty) return null;
    person.phones = [...person.phones, ...saved];
    if (_selectedPerson.value.uuid == personUuid &&
        !identical(_selectedPerson.value, person)) {
      _selectedPerson.value.phones = [
        ..._selectedPerson.value.phones,
        ...saved,
      ];
    }
    update([personUuid, AppGetxId.phoneList, AppGetxId.peopleList]);
    return saved.first;
  }

  /// Removes active secondary-phone rows matching [phone].
  ///
  /// Numbers selected from the customer-list menu are often already saved
  /// under another contact. Mark those old rows as deleted before inserting
  /// the new row so the number can be reused without a duplicate error.
  Future<void> removeDuplicatePhoneRecords(String? phone) async {
    final normalized = _normalizePhone(phone);
    if (normalized.isEmpty) return;

    final duplicates = (await _phoneRepository.allPhones())
        .where(
          (savedPhone) =>
              savedPhone.syncStatus != SyncStatus.deleted &&
              _normalizePhone(savedPhone.phone) == normalized,
        )
        .toList();

    if (duplicates.isEmpty) return;

    for (final duplicate in duplicates) {
      duplicate.syncStatus = SyncStatus.deleted;
    }
    await _insertPhones(duplicates);

    for (final cachedPerson in _allPerson) {
      cachedPerson.phones.removeWhere(
        (savedPhone) =>
            duplicates.any((duplicate) => duplicate.uuid == savedPhone.uuid),
      );
    }
    if (_selectedPerson.value.uuid != null) {
      _selectedPerson.value.phones.removeWhere(
        (savedPhone) =>
            duplicates.any((duplicate) => duplicate.uuid == savedPhone.uuid),
      );
    }
    update([AppGetxId.phoneList, AppGetxId.peopleList]);
  }

  /// Makes [phone] reusable by removing it from every other contact.
  ///
  /// A contact can store its main number on the person row or an additional
  /// number in the phone table. Both records must be handled; otherwise the
  /// duplicate check keeps finding the old contact after an edit.
  Future<void> replaceDuplicateContactPhone(
    String? phone, {
    String? keepPersonUuid,
  }) async {
    final normalized = _normalizePhone(phone);
    if (normalized.isEmpty) return;

    final peopleByUuid = <String, Person>{};
    // The three role queries are independent: run them concurrently.
    final peopleByRole = await Future.wait([
      for (final role in const [
        PersonRole.customer,
        PersonRole.supplier,
        PersonRole.driver,
      ])
        _personRepository.getAllPeopleByRole(
          role,
          includeLatestAddresses: false,
        ),
    ]);
    for (final people in peopleByRole) {
      for (final person in people) {
        final uuid = person.uuid;
        if (uuid != null && uuid.isNotEmpty) peopleByUuid[uuid] = person;
      }
    }

    for (final person in peopleByUuid.values) {
      if (person.uuid == keepPersonUuid ||
          _normalizePhone(person.phone) != normalized) {
        continue;
      }
      person.phone = null;
      person.syncStatus = SyncStatus.pending;
      final saved = await _personRepository.insertPersons([person]);
      if (saved.isEmpty) continue;

      final uuid = person.uuid;
      final cachedIndex = _allPerson.indexWhere((item) => item.uuid == uuid);
      if (cachedIndex >= 0) {
        _allPerson[cachedIndex].phone = null;
        _allPerson[cachedIndex].syncStatus = saved.first.syncStatus;
      }
      if (_selectedPerson.value.uuid == uuid) {
        _selectedPerson.value.phone = null;
        _selectedPerson.value.syncStatus = saved.first.syncStatus;
      }
    }

    await removeDuplicatePhoneRecords(phone);
    update([AppGetxId.peopleList]);
  }

  Future<Phone?> replaceDuplicatePhoneAndAdd(Person person, Phone phone) async {
    final personUuid = person.uuid;
    final normalized = _normalizePhone(phone.phone);
    if (personUuid == null || personUuid.isEmpty || normalized.isEmpty) {
      return null;
    }

    await replaceDuplicateContactPhone(phone.phone, keepPersonUuid: personUuid);
    person.phones.removeWhere(
      (savedPhone) => _normalizePhone(savedPhone.phone) == normalized,
    );
    return addPhoneToPerson(person, phone);
  }

  Future<Phone?> movePhoneToPerson({
    required Phone phone,
    required Person from,
    required Person to,
    required String tag,
  }) async {
    final destinationUuid = to.uuid;
    if (destinationUuid == null || destinationUuid.isEmpty) return null;
    final originalUuid = phone.uuid;
    phone.personUuid = destinationUuid;
    phone.tag = tag;
    phone.syncStatus = SyncStatus.pending;
    final saved = await _insertPhones([phone]);
    if (saved.isEmpty) return null;
    from.phones.removeWhere((item) => item.uuid == originalUuid);
    to.phones.removeWhere((item) => item.uuid == originalUuid);
    to.phones.add(saved.first);
    if (_selectedPerson.value.uuid == from.uuid) {
      _selectedPerson.value.phones.removeWhere(
        (item) => item.uuid == originalUuid,
      );
    }
    return saved.first;
  }

  Future<bool> updatePhoneLabel(
    Person person,
    Phone phone,
    String label,
  ) async {
    final personUuid = person.uuid;
    final cleanLabel = label.trim();
    if (personUuid == null || personUuid.isEmpty || cleanLabel.isEmpty) {
      return false;
    }
    phone.tag = cleanLabel;
    phone.syncStatus = SyncStatus.pending;
    final saved = await _insertPhones([phone]);
    if (saved.isEmpty) return false;
    final index = person.phones.indexWhere((item) => item.uuid == phone.uuid);
    if (index >= 0) person.phones[index] = saved.first;
    if (_selectedPerson.value.uuid == personUuid) {
      final selectedIndex = _selectedPerson.value.phones.indexWhere(
        (item) => item.uuid == phone.uuid,
      );
      if (selectedIndex >= 0) {
        _selectedPerson.value.phones[selectedIndex] = saved.first;
      }
    }
    return true;
  }

  Future<bool> updatePhoneNumber(
    Person person,
    Phone? savedPhone,
    Phone replacement,
  ) async {
    final personUuid = person.uuid;
    final number = replacement.phone?.trim() ?? '';
    if (personUuid == null || personUuid.isEmpty || number.isEmpty) {
      return false;
    }
    if (savedPhone != null) {
      await replaceDuplicateContactPhone(number, keepPersonUuid: personUuid);
      savedPhone.phone = number;
      if (replacement.tag?.trim().isNotEmpty == true) {
        savedPhone.tag = replacement.tag!.trim();
      }
      savedPhone.syncStatus = SyncStatus.pending;
      final saved = await _insertPhones([savedPhone]);
      if (saved.isEmpty) return false;
      final index = person.phones.indexWhere(
        (item) => item.uuid == savedPhone.uuid,
      );
      if (index >= 0) person.phones[index] = saved.first;
    } else {
      await replaceDuplicateContactPhone(number, keepPersonUuid: personUuid);
      person.phone = number;
      person.syncStatus = SyncStatus.pending;
      final saved = await _personRepository.insertPersons([person]);
      if (saved.isEmpty) return false;
      person.phone = saved.first.phone;
    }
    if (_selectedPerson.value.uuid == personUuid) {
      _selectedPerson.value.phone = person.phone;
    }
    update([personUuid, AppGetxId.peopleList]);
    return true;
  }

  Future<bool> updateAddressForPerson(
    Person person,
    Address? savedAddress,
    Address replacement,
  ) async {
    final personUuid = person.uuid;
    if (personUuid == null || personUuid.isEmpty) return false;

    if (savedAddress?.uuid != null && replacement.uuid == null) {
      replacement.uuid = savedAddress!.uuid;
    }
    replacement.personUuid = personUuid;
    final saved = await saveAnAddressForPerson(person, replacement);
    if (saved == null) return false;

    person.address = saved.address;
    person.updatedAt = DateTime.now();
    person.syncStatus = SyncStatus.pending;
    final savedPerson = await _personRepository.insertPersons([person]);
    if (savedPerson.isEmpty) return false;

    final addressIndex = person.addresses.indexWhere(
      (item) => item.uuid == saved.uuid,
    );
    if (addressIndex >= 0) {
      person.addresses[addressIndex] = saved;
    } else {
      person.addresses.add(saved);
    }

    final customerIndex = _allPerson.indexWhere(
      (item) => item.uuid == personUuid,
    );
    if (customerIndex >= 0) {
      _allPerson[customerIndex].address = saved.address;
      _allPerson[customerIndex].syncStatus = savedPerson.first.syncStatus;
      final listAddressIndex = _allPerson[customerIndex].addresses.indexWhere(
        (item) => item.uuid == saved.uuid,
      );
      if (listAddressIndex >= 0) {
        _allPerson[customerIndex].addresses[listAddressIndex] = saved;
      } else {
        _allPerson[customerIndex].addresses.add(saved);
      }
    }

    update([personUuid, AppGetxId.peopleList]);
    return true;
  }

  Future<bool> deletePhoneFromPerson(Person person, Phone? phone) async {
    final personUuid = person.uuid;
    if (personUuid == null || personUuid.isEmpty) return false;

    if (phone != null && phone.uuid?.isNotEmpty == true) {
      phone.syncStatus = SyncStatus.deleted;
      final saved = await _insertPhones([phone]);
      if (saved.isEmpty) return false;
      person.phones.removeWhere((item) => item.uuid == phone.uuid);
      if (_selectedPerson.value.uuid == personUuid) {
        _selectedPerson.value.phones.removeWhere(
          (item) => item.uuid == phone.uuid,
        );
      }
    } else {
      person.phone = null;
      person.syncStatus = SyncStatus.pending;
      final saved = await _personRepository.insertPersons([person]);
      if (saved.isEmpty) return false;
      person.phone = saved.first.phone;
      if (_selectedPerson.value.uuid == personUuid) {
        _selectedPerson.value.phone = person.phone;
      }
    }

    update([personUuid, AppGetxId.peopleList]);
    return true;
  }

  Future<bool> deleteAddressFromPerson(Person person, Address address) async {
    final personUuid = person.uuid;
    if (personUuid == null || personUuid.isEmpty) return false;

    final addressUuid = address.uuid;
    if (addressUuid?.isNotEmpty == true) {
      address.syncStatus = SyncStatus.deleted;
      final saved = await _personRepository.insertAddresss([address]);
      if (saved.isEmpty) return false;
    }

    person.addresses.removeWhere(
      (item) => addressUuid?.isNotEmpty == true
          ? item.uuid == addressUuid
          : identical(item, address),
    );

    final deletedText = address.address?.trim();
    if (person.address?.trim() == deletedText) {
      final replacement = person.addresses.where(isCustomerOwnedAddress);
      person.address = replacement.isEmpty
          ? null
          : replacement.first.address?.trim();
      person.updatedAt = DateTime.now();
      person.syncStatus = SyncStatus.pending;
      final savedPerson = await _personRepository.insertPersons([person]);
      if (savedPerson.isEmpty) return false;
      person.address = savedPerson.first.address;
      person.syncStatus = savedPerson.first.syncStatus;
    }

    final customerIndex = _allPerson.indexWhere(
      (item) => item.uuid == personUuid,
    );
    if (customerIndex >= 0 && !identical(_allPerson[customerIndex], person)) {
      final cached = _allPerson[customerIndex];
      cached.addresses.removeWhere(
        (item) => addressUuid?.isNotEmpty == true
            ? item.uuid == addressUuid
            : identical(item, address),
      );
      if (cached.address?.trim() == deletedText) {
        final replacement = cached.addresses.where(isCustomerOwnedAddress);
        cached.address = replacement.isEmpty
            ? null
            : replacement.first.address?.trim();
        cached.syncStatus = person.syncStatus;
      }
    }

    update([personUuid, AppGetxId.peopleList]);
    return true;
  }

  updateGetPerson(String uuid) {
    update([uuid]);
  }

  void refreshCustomerList() {
    update([AppGetxId.peopleList]);
  }

  Future<bool> setCustomerSmsAllow(Person customer, bool value) async {
    final uuid = customer.uuid;
    if (uuid == null || uuid.isEmpty) return false;

    final previousValue = customer.smsAllow;
    customer.smsAllow = value;
    customer.syncStatus = SyncStatus.pending;
    final saved = await _personRepository.insertPersons([customer]);
    if (saved.isEmpty) {
      customer.smsAllow = previousValue;
      return false;
    }

    final savedCustomer = saved.first;
    customer.smsAllow = savedCustomer.smsAllow;
    final index = _allPerson.indexWhere((person) => person.uuid == uuid);
    if (index >= 0) {
      _allPerson[index].smsAllow = savedCustomer.smsAllow;
      _allPerson[index].syncStatus = savedCustomer.syncStatus;
    }
    if (_selectedPerson.value.uuid == uuid) {
      _selectedPerson.value.smsAllow = savedCustomer.smsAllow;
      _selectedPerson.value.syncStatus = savedCustomer.syncStatus;
    }
    update([uuid, AppGetxId.peopleList]);
    return true;
  }

  Future<void> refreshPendingLoadCustomers() async {
    try {
      final pendingLoadResults = await Future.wait([
        _submitRepository.pendingLoadWeightsByCustomer(),
        _submitRepository.pendingLoadWeightsByCustomer(confirmableOnly: true),
        _submitRepository.pendingLoadWeightsByCustomer(
          assignedDriverOnly: true,
        ),
      ]);
      final pendingChanged =
          !_sameDoubleMap(_pendingLoadWeights, pendingLoadResults[0]) ||
          !_sameDoubleMap(
            _confirmablePendingLoadWeights,
            pendingLoadResults[1],
          ) ||
          !_sameDoubleMap(_assignedPendingLoadWeights, pendingLoadResults[2]);
      _pendingLoadWeights = pendingLoadResults[0];
      _confirmablePendingLoadWeights = pendingLoadResults[1];
      _assignedPendingLoadWeights = pendingLoadResults[2];
      final previousDriverPhones = _pendingLoadDriverPhonesByCustomer;
      await _refreshPendingLoadDriverPhones();
      final driverPhonesChanged = !_samePhoneMap(
        previousDriverPhones,
        _pendingLoadDriverPhonesByCustomer,
      );
      if (!pendingChanged && !driverPhonesChanged) return;
      _prioritizeRecentCallCustomers();
      await filterPersons(searchQuery.value);
    } catch (_) {
      // Keep the customer list usable if the local status refresh fails.
    }
  }

  bool _sameDoubleMap(Map<String, double> first, Map<String, double> second) {
    if (first.length != second.length) return false;
    for (final entry in first.entries) {
      if (second[entry.key] != entry.value) return false;
    }
    return true;
  }

  Future<void> _refreshPendingLoadDriverPhones() async {
    final customerUuids = _assignedPendingLoadWeights.keys
        .where((uuid) => uuid.trim().isNotEmpty)
        .toList();
    if (customerUuids.isEmpty) {
      _pendingLoadDriverPhonesByCustomer = {};
      return;
    }

    final contacts = await Future.wait(
      customerUuids.map(_submitRepository.pendingLoadCallContacts),
    );
    final next = <String, Set<String>>{};
    for (var index = 0; index < customerUuids.length; index++) {
      final driverPhones = <String>{};
      for (final contact in contacts[index]) {
        if (contact.role != 'راننده') continue;
        final numbers = <String?>[
          contact.person.phone,
          ...contact.person.phones.map((phone) => phone.phone),
        ];
        for (final number in numbers) {
          final normalized = _normalizePhone(number);
          if (normalized.isNotEmpty) driverPhones.add(normalized);
        }
      }
      if (driverPhones.isNotEmpty) {
        next[customerUuids[index]] = driverPhones;
      }
    }
    _pendingLoadDriverPhonesByCustomer = next;
  }

  bool _samePhoneMap(
    Map<String, Set<String>> first,
    Map<String, Set<String>> second,
  ) {
    if (first.length != second.length) return false;
    for (final entry in first.entries) {
      final other = second[entry.key];
      if (other == null || other.length != entry.value.length) return false;
      if (!other.containsAll(entry.value)) return false;
    }
    return true;
  }

  Future<Person?> refreshCustomerSummary(String customerUuid) async {
    final refreshed = await _personRepository.personProfile(customerUuid);
    if (refreshed != null) {
      final index = _allPerson.indexWhere(
        (person) => person.uuid == customerUuid,
      );
      if (index >= 0) _allPerson[index].summary = refreshed.summary;
      if (_selectedPerson.value.uuid == customerUuid) {
        _selectedPerson.value.summary = refreshed.summary;
      }
    }
    await refreshPendingLoadCustomers();
    update([customerUuid, AppGetxId.peopleList]);
    return refreshed;
  }

  bool hasPendingLoadForCustomer(String? customerUuid) =>
      pendingLoadWeightForCustomer(customerUuid) > 0;

  bool hasAssignedPendingLoadForCustomer(String? customerUuid) =>
      customerUuid != null &&
      (_assignedPendingLoadWeights[customerUuid] ?? 0) > 0;

  bool hasConfirmablePendingLoadForCustomer(String? customerUuid) =>
      customerUuid != null &&
      (_confirmablePendingLoadWeights[customerUuid] ?? 0) > 0;

  double pendingLoadWeightForCustomer(String? customerUuid) =>
      customerUuid == null ? 0 : _pendingLoadWeights[customerUuid] ?? 0;

  reloadPerson() {
    selectPerson(person: selectedPerson);
  }

  Future<void> refreshSelectedCustomerInvoices() async {
    if (!Get.isRegistered<InvoiceController>()) return;
    await Get.find<InvoiceController>().refreshSelectedCustomerInvoices();
  }

  addPhone(String phone, {String? tag}) {
    _selectedPerson.value.phones.add(Phone(phone: phone, tag: tag));
    update([AppGetxId.phoneList]);
  }

  removePhone(int index) {
    if (_selectedPerson.value.phones[index].uuid?.isNotEmpty == true) {
      _selectedPerson.value.phones[index].syncStatus = SyncStatus.deleted;
    } else {
      _selectedPerson.value.phones.removeAt(index);
    }
    update([AppGetxId.phoneList]);
  }

  addAddress(Address address) {
    _selectedPerson.value.addresses.add(address);
    update([AppGetxId.addressList]);
  }

  removeAddress(int index) {
    if (_selectedPerson.value.addresses[index].uuid?.isNotEmpty == true) {
      _selectedPerson.value.addresses[index].syncStatus = SyncStatus.deleted;
    } else {
      _selectedPerson.value.addresses.removeAt(index);
    }
    update([AppGetxId.addressList]);
  }

  checkPhoneDuplicate(
    String phone, {
    String? excludeUuid,
    String? excludePersonUuid,
  }) async {
    final request = ++_phoneDuplicateRequest;
    final normalized = _normalizePhone(phone);
    if (normalized.length < 7 || normalized.length > 15) {
      if (request == _phoneDuplicateRequest) phoneDuplicate.value = false;
      return;
    }
    // Cached snapshot + normalized index: O(1) per keystroke instead of
    // reading and scanning the whole phone table every time.
    final snapshot = await _cachedPhoneSnapshot();
    if (request != _phoneDuplicateRequest) return;
    final matches = snapshot.byNumber[normalized];
    phoneDuplicate.value =
        matches != null &&
        matches.any(
          (savedPhone) =>
              savedPhone.uuid != excludeUuid &&
              savedPhone.personUuid != excludePersonUuid,
        );
  }

  Future<Person?> findCustomerByPhone(
    String phone, {
    String? marketerUuid,
  }) async {
    final normalized = _normalizePhone(phone);
    if (normalized.length < 7 || normalized.length > 15) return null;

    bool matches(Person customer) {
      if (marketerUuid != null && customer.marketerUuid != marketerUuid)
        return false;
      final numbers = <String?>[
        customer.phone,
        ...customer.phones.map((savedPhone) => savedPhone.phone),
      ];
      return numbers.any((number) => _normalizePhone(number) == normalized);
    }

    for (final customer in _allPerson) {
      if (matches(customer)) return customer;
    }

    // Keep this path reliable if the customer list has not loaded yet.
    final customers = await _personRepository.getAllPeopleByRole(
      PersonRole.customer,
    );
    for (final customer in customers) {
      if (matches(customer)) return customer;
    }
    return null;
  }

  Future<bool> savePerson(String name, {String? smsMessage}) async {
    if (selectedRole.value.role == PersonRole.customer &&
        _selectedPerson.value.phone?.trim().isEmpty != false) {
      final hasSavedPhone = _selectedPerson.value.phones.any(
        (phone) =>
            phone.uuid?.isNotEmpty == true &&
            phone.syncStatus != SyncStatus.deleted &&
            phone.phone?.trim().isNotEmpty == true,
      );
      if (!hasSavedPhone) {
        final firstPhoneIndex = _selectedPerson.value.phones.indexWhere(
          (phone) =>
              phone.syncStatus != SyncStatus.deleted &&
              phone.phone?.trim().isNotEmpty == true,
        );
        if (firstPhoneIndex >= 0) {
          final firstPhone = _selectedPerson.value.phones.removeAt(
            firstPhoneIndex,
          );
          final firstPhoneNumber = firstPhone.phone!.trim();
          await replaceDuplicateContactPhone(
            firstPhoneNumber,
            keepPersonUuid: _selectedPerson.value.uuid,
          );
          _selectedPerson.value.phone = firstPhoneNumber;
        }
      }
    }
    _selectedPerson.value.name = name;
    _selectedPerson.value.syncStatus = SyncStatus.pending;
    var isNew = _selectedPerson.value.uuid == null;
    var result = await _personRepository.insertPersons([_selectedPerson.value]);
    //ثبت شماره تماس و آدرس
    if (result.isNotEmpty) {
      _selectedPerson.value.uuid = result.first.uuid;
      if (isNew) {
        selectedRole.value.personUuid = _selectedPerson.value.uuid;
        await _personRepository.insertPersonRoles([selectedRole.value]);
      }
      await saveAddress();
      final welcomeAlreadySent = _welcomeAlreadySentForSelectedCustomer;
      _welcomeAlreadySentForSelectedCustomer = false;
      await savePhone(
        smsMessage:
            isNew &&
                selectedRole.value.role == PersonRole.customer &&
                !welcomeAlreadySent
            ? (smsMessage ?? AppStrings.customerWelcome)
            : null,
      );

      if (selectedRole.value.role == PersonRole.customer) {
        final customerUuid = _selectedPerson.value.uuid;
        final cachedIndex = _allPerson.indexWhere(
          (customer) => customer.uuid == customerUuid,
        );
        if (cachedIndex < 0) {
          _allPerson.add(_selectedPerson.value);
        } else if (!identical(
          _allPerson[cachedIndex],
          _selectedPerson.value,
        )) {
          _allPerson[cachedIndex] = _selectedPerson.value;
        }
        _sortByLatestInvoiceDesc(_allPerson.value);
        _prioritizeRecentCallCustomers();
        await filterPersons(searchQuery.value);
        _notifyPeopleList();
      }

      //اعلام ثبت بدون مشکل
      return true;
    } else {
      return false;
    }
  }

  Future<void> deleteSelectedCustomerIfEmpty() async {
    if (selectedRole.value.role != PersonRole.customer) return;

    final person = _selectedPerson.value;
    final uuid = person.uuid?.trim();
    if (uuid == null || uuid.isEmpty) return;

    final invoices = (await _invoiceRepository.allCustomerInvoices(uuid))
        .where((invoice) => invoice.syncStatus != SyncStatus.deleted)
        .toList(growable: false);
    if (invoices.isNotEmpty) {
      Get.snackbar(
        'حذف مشتری',
        'این مشتری فاکتور یا پیش‌فاکتور ثبت‌شده دارد و قابل حذف نیست.',
      );
      return;
    }

    final confirmed = await Get.dialog<bool>(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف مشتری'),
          content: Text('مشتری «${person.name.trim()}» حذف شود؟'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('خیر'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Get.back(result: true),
              child: const Text('بلی، حذف شود'),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
    if (confirmed != true) return;

    final deleted = await _personRepository.deletePerson(uuid);
    if (deleted == 0) {
      Get.snackbar('حذف مشتری', 'حذف مشتری انجام نشد.');
      return;
    }

    _allPerson.removeWhere((item) => item.uuid == uuid);
    filteredPersons.removeWhere((item) => item.uuid == uuid);
    _selectedPerson.value = Person();
    _notifyPeopleList();
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().to(
        ScreenNames.customers,
        forgetList: [ScreenNames.personEdit],
      );
    }
    Get.snackbar('حذف مشتری', 'مشتری با موفقیت حذف شد.');
  }

  Future<Person?> findDriverByPhone(String phoneNumber) async {
    final normalizedNumber = _normalizePhone(phoneNumber);
    if (normalizedNumber.isEmpty) return null;
    final drivers = await _personRepository.getAllPeopleByRole(
      PersonRole.driver,
    );
    for (final driver in drivers) {
      final numbers = <String?>[
        driver.phone,
        ...driver.phones
            .where((phone) => phone.syncStatus != SyncStatus.deleted)
            .map((phone) => phone.phone),
      ];
      if (numbers.any(
        (number) => _normalizePhone(number) == normalizedNumber,
      )) {
        return driver;
      }
    }
    return null;
  }

  /// Returns the title saved in the app for a phone number. Driver names are
  /// used as a fallback when the number belongs to a registered driver.
  Future<String?> savedPhoneTitle(String phoneNumber) async {
    final normalized = _normalizePhone(phoneNumber);
    if (normalized.isEmpty) return null;

    final snapshot = await _cachedPhoneSnapshot();
    final matches = snapshot.byNumber[normalized];
    if (matches != null) {
      for (final savedPhone in matches) {
        final title = savedPhone.tag?.trim();
        if (title?.isNotEmpty == true) return title;
      }
    }

    final driver = await findDriverByPhone(phoneNumber);
    final driverName = driver?.name.trim();
    return driverName?.isNotEmpty == true ? driverName : null;
  }

  /// Finds already registered drivers for a group of call-log numbers in one
  /// database read. The returned keys are the original numbers passed in.
  Future<Map<String, Person>> findDriversByPhones(
    Iterable<String> phoneNumbers,
  ) async {
    final numbers = phoneNumbers.toList(growable: false);
    final normalizedNumbers = <String, String>{};
    for (final number in numbers) {
      final normalized = _normalizePhone(number);
      if (normalized.isNotEmpty) normalizedNumbers[normalized] = number;
    }
    if (normalizedNumbers.isEmpty) return <String, Person>{};

    final drivers = await _personRepository.getAllPeopleByRole(
      PersonRole.driver,
    );
    final result = <String, Person>{};
    for (final driver in drivers) {
      final driverNumbers = <String?>[
        driver.phone,
        ...driver.phones.map((phone) => phone.phone),
      ];
      for (final number in driverNumbers) {
        final normalized = _normalizePhone(number);
        final originalNumber = normalizedNumbers[normalized];
        if (originalNumber != null) {
          result[originalNumber] = driver;
          break;
        }
      }
    }
    return result;
  }

  Future<Person?> driverByUuid(String uuid) async {
    final drivers = await _personRepository.getAllPeopleByRole(
      PersonRole.driver,
      includeLatestAddresses: false,
    );
    for (final driver in drivers) {
      if (driver.uuid == uuid) return driver;
    }
    return null;
  }

  Future<Person> registerDriverForPhone({
    required String phoneNumber,
    required String name,
    String? car,
  }) async {
    final existingDriver = await findDriverByPhone(phoneNumber);
    if (existingDriver != null) {
      existingDriver.name = name.trim();
      existingDriver.phone = phoneNumber;
      if (car != null) existingDriver.car = car;
      existingDriver.syncStatus = SyncStatus.pending;
      final updated = await _personRepository.insertPersons([existingDriver]);
      if (updated.isEmpty) {
        throw StateError('به‌روزرسانی مشخصات راننده ناموفق بود.');
      }
      final hasPhone = existingDriver.phones.any(
        (savedPhone) =>
            savedPhone.syncStatus != SyncStatus.deleted &&
            _normalizePhone(savedPhone.phone) == _normalizePhone(phoneNumber),
      );
      if (!hasPhone) {
        existingDriver.phones = [
          ...existingDriver.phones,
          ...await _insertPhones([
            Phone(personUuid: existingDriver.uuid, phone: phoneNumber),
          ]),
        ];
      }
      return existingDriver;
    }

    final driver = Person(
      name: name.trim(),
      phone: phoneNumber,
      car: car,
      syncStatus: SyncStatus.pending,
    );
    final savedDrivers = await _personRepository.insertPersons([driver]);
    if (savedDrivers.isEmpty) {
      throw StateError('ثبت پروفایل راننده ناموفق بود.');
    }
    final savedDriver = savedDrivers.first;
    await _personRepository.insertPersonRoles([
      PersonRole(personUuid: savedDriver.uuid, role: PersonRole.driver),
    ]);
    final phones = await _insertPhones([
      Phone(personUuid: savedDriver.uuid, phone: phoneNumber),
    ]);
    savedDriver.phones = phones;
    return savedDriver;
  }

  Future<Person> ensureDriverForCallNumber(String phoneNumber) async {
    final existingDriver = await findDriverByPhone(phoneNumber);
    if (existingDriver != null) return existingDriver;
    return registerDriverForPhone(phoneNumber: phoneNumber, name: phoneNumber);
  }

  Future<Person?> saveAddress() async {
    var list = _selectedPerson.value.addresses
        .where(
          (element) =>
              element.uuid == null ||
              element.syncStatus == SyncStatus.deleted ||
              element.syncStatus == SyncStatus.pending,
        )
        .toList();

    for (var a in list) {
      a.personUuid = _selectedPerson.value.uuid;
      if (a.syncStatus == SyncStatus.synced) {
        a.syncStatus = SyncStatus.pending;
      }
    }
    var addressResult = await _personRepository.insertAddresss(list);
    if (addressResult.isNotEmpty) {
      _selectedPerson.value.addresses.removeWhere(
        (element) =>
            element.uuid == null || element.syncStatus == SyncStatus.deleted,
      );
      _selectedPerson.value.addresses.addAll(addressResult);
      return _selectedPerson.value;
    } else {
      return null;
    }
  }

  Future<Address?> saveAnAddressForPerson(
    Person person,
    Address address,
  ) async {
    //در صورتی که شخص قبلا ذخیره نشده باشد خطا برمی گردد
    if (person.uuid == null) {
      return null;
    }
    address.personUuid = person.uuid;

    if (address.uuid != null) {
      address.syncStatus = SyncStatus.pending;
    }

    var addressResult = await _personRepository.insertAddresss([address]);
    if (addressResult.isNotEmpty) {
      return addressResult.first;
    } else {
      return null;
    }
  }

  Future<Person?> savePhone({String? smsMessage}) async {
    var list = _selectedPerson.value.phones
        .where(
          (element) =>
              element.uuid == null || element.syncStatus == SyncStatus.deleted,
        )
        .toList();

    for (var a in list) {
      a.personUuid = _selectedPerson.value.uuid;
      if (a.syncStatus == SyncStatus.synced) {
        a.syncStatus = SyncStatus.pending;
      }
    }

    var phoneResult = await _insertPhones(list);
    if (phoneResult.isNotEmpty) {
      _selectedPerson.value.phones.removeWhere(
        (element) =>
            element.uuid == null || element.syncStatus == SyncStatus.deleted,
      );
      _selectedPerson.value.phones.addAll(phoneResult);
    }

    final welcomePhone = _selectedPerson.value.selectedPhone?.trim() ?? '';
    if (smsMessage?.trim().isNotEmpty == true &&
        _selectedPerson.value.name.trim().isNotEmpty &&
        welcomePhone.isNotEmpty) {
      final sent = await SmsHelper.sendSms(
        number: welcomePhone,
        message: smsMessage!,
        title: 'مشتری',
      );
      if (!sent) {
        Get.snackbar(
          'پیام خوش‌آمدگویی',
          SmsHelper.lastError ?? 'ارسال پیامک انجام نشد.',
        );
      }
    }
    return _selectedPerson.value;
  }

  setPlate(String plate) {
    if (plate.length == 13) {
      _selectedPerson.value.plate = plate;
    }
  }

  setCar(String? car) {
    _selectedPerson.value.car = car;
  }

  setOrgan(int index) {
    _selectedPerson.value.organization = index;
  }

  Future<List<Report>> createReport(
    Person person, {
    bool refresh = false,
  }) async {
    List<Report> result = [];
    if (refresh || person.pays.isEmpty) {
      person.pays = await _payRepository.allPersonPays(person.uuid ?? "");
    }
    // CustomerScreen already loads the complete invoice list before opening
    // this action. Reuse it instead of querying and rebuilding every invoice
    // again while the user is waiting for the statement.
    if (refresh || person.invoices.isEmpty) {
      person.invoices = await _invoiceRepository.allCustomerInvoices(
        person.uuid ?? "",
      );
    }

    final validPays = person.pays.where(
      (pay) => pay.syncStatus != SyncStatus.deleted,
    );

    for (var element in validPays) {
      final returnedCheque =
          element.cheque?.status == Cheque.returned ||
          element.cheque?.status == Cheque.emptyAccount;
      if (element.cheque?.avoid == true && !returnedCheque) continue;
      // Pay.date is the transaction date. Some old cheque rows stored the
      // future due date there instead; when the creation timestamp is
      // available, use it for settlement detection so a cheque that clears
      // the balance is not left out merely because its due date is future.
      final paymentDate = _statementPaymentDate(element);
      final payKey =
          'pay:${element.uuid ?? '${element.date.millisecondsSinceEpoch}:${element.amount}:${element.payMethod}'}';
      final receive = element.isDiscount
          ? element.type != Pay.pay
          : element.isReceive;
      result.add(
        Report(
          date: paymentDate,
          number: '',
          groupKey: payKey,
          subject: element.isDiscount
              ? AppStrings.discount
              : '${element.isReceive ? AppStrings.pay : AppStrings.receive} - ${element.payMethod}',
          debt: receive ? 0 : element.amount,
          credit: receive ? element.amount : 0,
        ),
      );
      if (returnedCheque) {
        result.add(
          Report(
            date: paymentDate,
            number: '',
            groupKey: payKey,
            subject: 'عودت چک - ${element.payMethod}',
            debt: element.isReceive ? element.amount : 0,
            credit: element.isReceive ? 0 : element.amount,
          ),
        );
      }
    }

    // این لیست برای همهٔ فاکتورهای مشتری یکسان است؛ آن را فقط یک‌بار از
    // دیتابیس بخوان تا صورتحساب مشتریان با فاکتورهای زیاد کند نشود.
    final directReturnsByInvoice = _groupBy(
      (await _submitRepository.allReturneds()).where(
        (r) =>
            r.syncStatus != SyncStatus.deleted && r.customerUuid == person.uuid,
      ),
      (r) => r.invoiceUuid,
    );
    // Load the missing submits of all invoices concurrently instead of one
    // sequential query per invoice inside the loop below.
    await Future.wait(
      person.invoices
          .where((invoice) => invoice.voidInvoice && invoice.submits.isEmpty)
          .map((invoice) async {
            invoice.submits = await _submitRepository.invoiceSubmits(
              invoice.uuid ?? '',
            );
          }),
    );

    for (var element in person.invoices) {
      // Proformas and deleted invoices never affect the customer's account.
      if (!element.voidInvoice) continue;
      final invoiceKey =
          'invoice:${element.uuid ?? '${element.date.millisecondsSinceEpoch}:${element.id ?? ''}'}';
      for (var d in element.details) {
        if (d.syncStatus == SyncStatus.deleted) continue;
        result.add(
          Report(
            date: element.date,
            number: element.id?.toString() ?? '',
            groupKey: invoiceKey,
            subject: d.ware?.nameWithCategoryWithColor(d.color).trim() ?? '',
            qty: d.qty,
            unitPrice: d.price,
            debt: (d.qty * d.price).toInt(),
          ),
        );
      }

      List<SubmitDetail> allSubmitDetails = [];
      final reportedReturnUuids = <String>{};
      for (var s in element.submits) {
        allSubmitDetails.addAll(s.details);
      }
      for (var d in allSubmitDetails) {
        for (var r in d.returneds) {
          if (r.syncStatus == SyncStatus.deleted) continue;
          final invoiceDetail = element.details.firstWhereOrNull(
            (detail) =>
                detail.wareUuid == r.wareUuid &&
                detail.colorUuid == r.colorUuid,
          );
          if (invoiceDetail == null) continue;
          if (r.uuid != null) reportedReturnUuids.add(r.uuid!);
          result.add(
            Report(
              date: r.date,
              number: element.id?.toString() ?? '',
              groupKey: invoiceKey,
              subject:
                  'مرجوعی ${invoiceDetail.ware?.nameWithCategoryWithColor(invoiceDetail.color).trim() ?? ''}${r.desc?.isNotEmpty == true ? ' - ${r.desc}' : ''}',
              qty: r.qty,
              unitPrice: invoiceDetail.price,
              credit: (r.qty * invoiceDetail.price).toInt(),
              isReturn: true,
            ),
          );
        }
      }

      // مرجوعی‌هایی که مستقیماً از فاکتور مشتری ثبت شده‌اند ممکن است
      // submitDetailsUuid نداشته باشند؛ آن‌ها را هم در حساب مشتری بیاور.
      for (final r in _itemsFor(directReturnsByInvoice, element.uuid)) {
        if (r.syncStatus == SyncStatus.deleted ||
            r.customerUuid != person.uuid ||
            r.invoiceUuid != element.uuid ||
            (r.uuid != null && reportedReturnUuids.contains(r.uuid))) {
          continue;
        }
        final invoiceDetail = element.details.firstWhereOrNull(
          (detail) =>
              detail.wareUuid == r.wareUuid && detail.colorUuid == r.colorUuid,
        );
        if (invoiceDetail == null) continue;
        result.add(
          Report(
            date: r.date,
            number: element.id?.toString() ?? '',
            groupKey: invoiceKey,
            subject:
                'مرجوعی ${invoiceDetail.ware?.nameWithCategoryWithColor(invoiceDetail.color).trim() ?? ''}${r.desc?.isNotEmpty == true ? ' - ${r.desc}' : ''}',
            qty: r.qty,
            unitPrice: invoiceDetail.price,
            credit: (r.qty * invoiceDetail.price).toInt(),
            isReturn: true,
          ),
        );
      }

      if (element.discount != 0) {
        result.add(
          Report(
            date: element.date,
            number: element.id?.toString() ?? '',
            groupKey: invoiceKey,
            subject: AppStrings.discount,
            debt: element.discount.toInt(),
          ),
        );
      }
    }

    return result;
  }

  DateTime _statementPaymentDate(Pay payment) {
    final recordedAt =
        payment.createdAt ??
        payment.cheque?.createdAt ??
        payment.updatedAt ??
        payment.cheque?.updatedAt;
    if (!payment.isCheque) return payment.date;
    if (recordedAt != null && payment.date.isAfter(recordedAt)) {
      return recordedAt;
    }
    // A legacy cheque may contain only its future due date.  Do not replace
    // that date with DateTime.now(): doing so fabricates a settlement today.
    // With no reliable recorded-at timestamp, the due date must remain the
    // source date and will naturally be excluded from a report ending today.
    return payment.date;
  }

  Future<bool> uploadReport(String uuid, String path) async {
    return await _personRepository.uploadReportFile(uuid, path);
  }

  loadWaresHistory() {
    buyHistory.clear();
    final String? invoiceUuid =
        Get.find<InvoiceController>().selectedInvoice.uuid;
    final seen = <String>{};
    for (final invoice in selectedPerson.invoices) {
      if (invoice.uuid == invoiceUuid) continue;
      for (final d in invoice.details) {
        if (d.ware == null || d.color == null) continue;
        // O(1) duplicate check instead of scanning buyHistory every time.
        if (seen.add('${d.wareUuid}|${d.colorUuid}')) buyHistory.add(d);
      }
    }
    // Newest first; entries without a date go last.
    buyHistory.sort((a, b) {
      final aDate = a.createdAt;
      final bDate = b.createdAt;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });
  }

  setCustomersScrollOffset(double offset) {
    customersScrollOffset = offset;
  }

  setInvoicesScrollOffset(double offset) {
    invoicesScrollOffset = offset;
  }

  setPaysScrollOffset(double offset) {
    paysScrollOffset = offset;
  }

  Future<void> shareLocalDbBackup() async {
    waitDbBackup.value = true;
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final source = File(p.join(dbFolder.path, 'db.sqlite'));
      if (!await source.exists()) {
        throw StateError('فایل دیتابیس پیدا نشد.');
      }

      final temporaryFolder = await getTemporaryDirectory();
      final timestamp = DateTime.now()
          .toIso8601String()
          .replaceAll(RegExp(r'[^0-9]'), '')
          .substring(0, 14);
      final backup = File(
        p.join(temporaryFolder.path, 'khesht_backup_$timestamp.sqlite'),
      );
      await source.copy(backup.path);

      await AndroidService.shareFile(
        backup.path,
        title: 'اشتراک‌گذاری نسخه پشتیبان دیتابیس',
      );
    } catch (error) {
      Get.snackbar(
        'خطا',
        'ساخت یا اشتراک‌گذاری نسخه پشتیبان انجام نشد: $error',
      );
    } finally {
      waitDbBackup.value = false;
    }
  }

  buyHistoryIsChecked(bool value) {
    buyHistoryChecked = value;
  }
}

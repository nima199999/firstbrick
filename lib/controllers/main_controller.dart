import 'package:get/get.dart';
import 'package:khesht/utils/constants.dart';

class MainController extends GetxController {
  var selectedScreen = ScreenNames.customers.obs;
  var syncBox = false.obs;
  List<String> navHistory = [];
  bool initialHomeSyncStarted = false;
  Object? _nestedBackOwner;
  bool Function()? _nestedBackHandler;

  String get homeScreen => ScreenNames.customers;
  get showBottomAppBar => hasBottomAppBar.contains(selectedScreen.value);
  get indexBottomAppBar =>
      hasBottomAppBar.indexWhere((s) => s == selectedScreen.value);

  //صفحاتی که دارای نوار پایین هستند
  List<String> hasBottomAppBar = [
    ScreenNames.report,
    ScreenNames.factories,
    ScreenNames.customers,
    ScreenNames.cheques,
    ScreenNames.suppliers,
  ];

  //صفحاتی که دارای دکمه شناور هستند
  List<String> hasFloatingButton = [
    ScreenNames.customers,
    ScreenNames.suppliers,
    ScreenNames.drivers,
    ScreenNames.customer,
    ScreenNames.supplier,
    ScreenNames.factories,
    ScreenNames.categories,
    ScreenNames.wareHouses,
  ];

  bool get showFloatingButton =>
      hasFloatingButton.contains(selectedScreen.value);

  void changePage(String screen) {
    selectedScreen.value = screen;
  }

  void showSyncBox() {
    syncBox.value = !syncBox.value;
  }

  void hideSyncBox() {
    // بستن پنجره فقط ظاهر آن را مخفی می‌کند و نباید همگام‌سازی را متوقف کند.
    syncBox.value = false;
  }

  void setNestedBackHandler(Object owner, bool Function() handler) {
    _nestedBackOwner = owner;
    _nestedBackHandler = handler;
  }

  void clearNestedBackHandler(Object owner) {
    if (!identical(_nestedBackOwner, owner)) return;
    _nestedBackOwner = null;
    _nestedBackHandler = null;
  }

  bool handleNestedBack() => _nestedBackHandler?.call() ?? false;

  bool goBack({int? level}) {
    var steps = level ?? 1;
    var changed = false;
    while (steps > 0 && navHistory.isNotEmpty) {
      final previousScreen = navHistory.removeLast();
      if (previousScreen == selectedScreen.value) continue;
      selectedScreen.value = previousScreen;
      steps--;
      changed = true;
    }
    return changed;
  }

  to(
    String screen, {
    bool rememberScreen = true,
    List<String> forgetList = const [],
    List<String> addToRemember = const [],
  }) {
    if (rememberScreen && selectedScreen.value != screen) {
      navHistory.add(selectedScreen.value);
    }
    if (addToRemember.isNotEmpty) {
      navHistory.addAll(addToRemember);
    }
    selectedScreen.value = screen;
    if (forgetList.isNotEmpty) {
      navHistory.removeWhere((element) => forgetList.contains(element));
    }
    if (screen == homeScreen) {
      navHistory.clear();
    }
  }
}

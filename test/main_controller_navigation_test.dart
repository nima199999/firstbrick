import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/utils/constants.dart';

void main() {
  test(
    'goBack skips stale duplicate routes and reports whether it changed page',
    () {
      final controller = MainController();
      controller.selectedScreen.value = ScreenNames.invoice;
      controller.navHistory.addAll([
        ScreenNames.customers,
        ScreenNames.invoice,
      ]);

      expect(controller.goBack(), isTrue);
      expect(controller.selectedScreen.value, ScreenNames.customers);
      expect(controller.navHistory, isEmpty);
      expect(controller.goBack(), isFalse);
    },
  );

  test('returning from product edit clears the catalog route history', () {
    final controller = MainController();
    controller.selectedScreen.value = ScreenNames.waresEdit;
    controller.navHistory.addAll([
      ScreenNames.customers,
      ScreenNames.factories,
      ScreenNames.categories,
      ScreenNames.wares,
    ]);

    controller.to(
      ScreenNames.wares,
      rememberScreen: false,
      forgetList: [
        ScreenNames.factories,
        ScreenNames.categories,
        ScreenNames.wares,
        ScreenNames.waresSearch,
        ScreenNames.wareStored,
        ScreenNames.buyHistory,
        ScreenNames.waresEdit,
      ],
    );

    expect(controller.selectedScreen.value, ScreenNames.wares);
    expect(controller.navHistory, [ScreenNames.customers]);
    expect(controller.goBack(), isTrue);
    expect(controller.selectedScreen.value, ScreenNames.customers);
  });
}

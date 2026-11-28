import 'package:get/get.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/search_utils.dart';

import '../models/person_model.dart';
import '../repositories/person_repository.dart';

class DriverController extends GetxController {
  final PersonRepository _personRepository;
  final RxList<Person> _allDrivers = <Person>[].obs;
  List<Person> filteredDrivers = [];
  final Rx<Person> _selectedDriver = Person().obs;

  DriverController(this._personRepository);

  List<Person> get person => _allDrivers;

  String get selectedPersonName => _selectedDriver.value.name;

  Person get selectedDriver => _selectedDriver.value;

  Future<void> loadDrivers() async {
    try {
      final person = await _personRepository.getAllPeopleByRole(
        PersonRole.driver,
      );
      _allDrivers.assignAll(person);
      filteredDrivers = List.from(_allDrivers);
      filteredDrivers.sort((a, b) => (b.car ?? "").compareTo(a.car ?? ""));
      update([AppGetxId.driversList]);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load person: $e');
    }
  }

  void filterDrivers(String query) {
    if (query.isEmpty) {
      filteredDrivers = List.from(person);
    } else {
      filteredDrivers = person
          .where((p) => AppSearch.matches(p.name, query))
          .toList();
    }
    update([AppGetxId.driversList]);
  }

  selectDriver(Person driver) {
    _selectedDriver.value = driver;
  }
}

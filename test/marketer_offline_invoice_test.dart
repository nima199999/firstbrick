import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/repositories/phone_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/repositories/ware_repository.dart';
import 'package:khesht/services/marketer_catalog_seed.dart';
import 'package:khesht/utils/build_mode.dart';
import 'package:khesht/utils/sync_status.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'marketer creates a customer and saves a complete invoice offline',
    () async {
      expect(
        isMarketerBuild,
        isTrue,
        reason: 'Run with --dart-define=MARKETER_BUILD=true',
      );
      Get.testMode = true;
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async {
        await database.close();
        Get.reset();
      });
      final people = PersonRepository(
        database.personDao,
        database.personRoleDao,
        database.addressDao,
      );
      final phones = PhoneRepository(database.phoneDao);
      final invoices = InvoiceRepository(
        database.invoiceDao,
        database.invoiceDetailDao,
        database.personDao,
      );
      final submits = SubmitRepository(
        database.submitDao,
        database.submitDetailDao,
        database.returnedDao,
        database.messageDao,
        database.wareHouseDao,
      );
      final wares = WareRepository(
        database.wareDao,
        database.factoryDao,
        database.categoryDao,
        database.categoryColorDao,
        database.colorDao,
      );
      final personController = PersonController(
        people,
        phones,
        PayRepository(database.payDao, database.chequeDao),
        invoices,
        submits,
      );
      final invoiceController = InvoiceController(invoices, submits);

      await seedMarketerCatalog(database);
      final catalog = await wares.allWares();
      expect(catalog, isNotEmpty);
      expect(catalog.every((ware) => ware.buyPrice == null), isTrue);
      final categoryColors = await database.categoryColorDao
          .getAllCategoryColor();
      final ware = catalog.firstWhere(
        (ware) => categoryColors.any(
          (color) => color.categoryUuid == ware.categoryUuid,
        ),
      );
      final categoryColor = categoryColors.firstWhere(
        (color) => color.categoryUuid == ware.categoryUuid,
      );
      final colorData = (await database.colorDao.getAllColor()).firstWhere(
        (color) => color.uuid == categoryColor.colorUuid,
      );
      final color = Color.fromData(colorData);

      await personController.selectPerson(
        person: Person(name: 'Offline customer', phone: '09123456789'),
        personRole: PersonRole(role: PersonRole.customer),
      );
      personController.addPhone('09123456789');
      expect(await personController.savePerson('Offline customer'), isTrue);
      final customer = personController.selectedPerson;
      expect(
        (await people.getAllPeopleByRole(PersonRole.customer)).single.uuid,
        customer.uuid,
      );
      expect(
        (await personController.findCustomerByPhone('+989123456789'))?.uuid,
        customer.uuid,
      );

      await invoiceController.selectCustomer(customer);
      await invoiceController.goToInvoice(Invoice());
      final address = await personController.saveAnAddressForPerson(
        customer,
        Address(address: 'Customer invoice address'),
      );
      invoiceController.changeInvoiceAddress(address!);
      invoiceController.selectedInvoice.details.add(
        InvoiceDetail(
          ware: ware,
          wareUuid: ware.uuid!,
          color: color,
          colorUuid: color.uuid,
          qty: 2,
          price: 150000,
          row: 0,
        ),
      );
      var saved = false;
      await invoiceController.saveInvoice(() => saved = true);
      expect(saved, isTrue);
      final stored = (await invoices.allCustomerInvoices(customer.uuid!))
          .single;
      expect(stored.id, 1);
      expect(stored.addressUuid, address.uuid);
      expect(
        (await people.getAddressesForCustomer(customer.uuid!)).single.address,
        'Customer invoice address',
      );
      expect(stored.total, 300000);
      expect(stored.details.single.qty, 2);
      expect(stored.details.single.price, 150000);
      expect(stored.details.single.wareUuid, ware.uuid);
      expect(stored.syncStatus, SyncStatus.pending);
      expect(await invoices.getInvoiceDetailPendingCount(), 1);

      // A later restart must not overwrite a server/local catalog update.
      ware.salePrice = 987654;
      await wares.insertWares([ware]);
      await seedMarketerCatalog(database);
      expect(
        (await wares.allWares())
            .firstWhere((item) => item.uuid == ware.uuid)
            .salePrice,
        987654,
      );
      expect(
        (await invoices.allCustomerInvoices(customer.uuid!))
            .single
            .details
            .single
            .price,
        150000,
      );
    },
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/invoice_purchase_cost.dart';

void main() {
  test('sent invoice cost uses the supplier-page price', () {
    final detail = InvoiceDetail(
      wareUuid: 'ware',
      qty: 168,
      price: 201000,
      ware: Ware(uuid: 'ware', buyPrice: 338400),
    );
    final submit = Submit(isTemp: false)
      ..details = [
        SubmitDetail(
          submitUuid: 'submit',
          wareUuid: 'ware',
          qty: 168,
          price: 139500,
        ),
      ];

    expect(InvoicePurchaseCost.forDetail(detail, [submit]), 23436000);
  });

  test('only the undelivered part uses the current catalog purchase price', () {
    final detail = InvoiceDetail(
      wareUuid: 'ware',
      qty: 200,
      price: 201000,
      buyPriceSnapshot: 120000,
      ware: Ware(uuid: 'ware', buyPrice: 338400),
    );
    final submit = Submit(isTemp: false)
      ..details = [
        SubmitDetail(
          submitUuid: 'submit',
          wareUuid: 'ware',
          qty: 168,
          price: 139500,
        ),
      ];

    expect(
      InvoicePurchaseCost.forDetail(detail, [submit]),
      23436000 + (32 * 338400),
    );
  });

  test('an invoice with no delivered quantity uses the current catalog price', () {
    final detail = InvoiceDetail(
      wareUuid: 'ware',
      qty: 3690,
      price: 145000,
      buyPriceSnapshot: 25000,
      ware: Ware(uuid: 'ware', buyPrice: 90000),
    );

    expect(InvoicePurchaseCost.forDetail(detail, const []), 3690 * 90000);
    expect(
      InvoicePurchaseCost.unitPriceForDetail(detail),
      90000,
    );
  });

  test('temporary supplier rows can be included when editing purchase prices', () {
    final detail = InvoiceDetail(wareUuid: 'ware', qty: 10);
    final submit = Submit(isTemp: true)
      ..details = [
        SubmitDetail(wareUuid: 'ware', qty: 10, price: 25000),
      ];

    expect(
      InvoicePurchaseCost.submittedDetailsFor(detail, [submit]),
      isEmpty,
    );
    expect(
      InvoicePurchaseCost.submittedDetailsFor(
        detail,
        [submit],
        includeTemporary: true,
      ),
      hasLength(1),
    );
  });
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/utils/dimensions.dart';

class AddressWidget extends StatelessWidget {
  final Address? address;
  final ValueChanged<Address>? onChangeAddress;
  final PersonController _personController = Get.find();

  AddressWidget({this.address, this.onChangeAddress, Key? key})
    : super(key: key);

  String _flattenAddress(String value) => value
      .replaceAll(RegExp(r'[\r\n]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  Address? _newestAddress(List<Address> addresses) {
    if (addresses.isEmpty) return null;
    return addresses.reduce((current, candidate) {
      final currentDate = current.updatedAt ?? current.createdAt;
      final candidateDate = candidate.updatedAt ?? candidate.createdAt;
      if (currentDate == null) return current;
      if (candidateDate == null) return current;
      return candidateDate.isAfter(currentDate) ? candidate : current;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceController>(
      builder: (cont) {
        final customerAddresses = cont.selectedCustomer.addresses
            .where(isCustomerOwnedAddress)
            .toList();
        final legacyAddressText =
            cont.selectedCustomer.address?.trim() ?? '';
        final legacyAddress = legacyAddressText.isEmpty
            ? null
            : Address(
                personUuid: cont.selectedCustomer.uuid,
                address: legacyAddressText,
              );
        final displayAddress = customerAddresses.length == 1
            ? customerAddresses.single
            : address ?? _newestAddress(customerAddresses) ?? legacyAddress;
        final hasMultipleAddresses = customerAddresses.length > 1;
        final isContactOnlyAddress =
            displayAddress?.tag?.trim() == contactOnlyAddressTag;
        final addressText = isContactOnlyAddress
            ? ''
            : displayAddress?.address?.trim() ?? '';
        final singleLineAddress = _flattenAddress(addressText);
        final addressTag = isContactOnlyAddress
            ? ''
            : displayAddress?.tag?.trim() ?? '';
        final customerName = cont.selectedCustomer.name.trim();
        final customerPhone = cont.selectedCustomer.selectedPhone?.trim() ?? '';
        final customerContact = [customerName, customerPhone]
            .where((value) => value.isNotEmpty)
            .join(' - ');
        final addressDisplayText = addressText.isNotEmpty
            ? [singleLineAddress, customerContact]
                .where((value) => value.isNotEmpty)
                .join(' - ')
            : customerContact;

        void selectAddress() {
          if (customerAddresses.isEmpty) return;
          CustomerDialogs.selectAddress(
            context,
            addresses: customerAddresses,
            selectedAddress: displayAddress,
            then: onChangeAddress,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'افزودن آدرس',
                  onPressed: () => CustomerDialogs.addAddress(
                    context,
                    then: (newAddress) async {
                      final saved = await _personController
                          .saveAnAddressForPerson(
                            cont.selectedCustomer,
                            newAddress,
                          );
                      if (saved != null && onChangeAddress != null) {
                        onChangeAddress!(saved);
                      }
                    },
                  ),
                  icon: const Icon(Icons.add_location_alt_outlined),
                ),
                if (addressText.isNotEmpty) ...[
                  IconButton(
                    tooltip: 'ویرایش آدرس',
                    onPressed: () => CustomerDialogs.addAddress(
                      context,
                      address: displayAddress,
                      onDelete: () async {
                        cont.clearInvoiceAddress();
                      },
                      then: (edited) async {
                        final saved = await _personController
                            .saveAnAddressForPerson(
                              cont.selectedCustomer,
                              edited,
                            );
                        if (saved != null && onChangeAddress != null) {
                          onChangeAddress!(saved);
                        }
                      },
                    ),
                    icon: const Icon(
                      Icons.edit_location_alt_outlined,
                      size: AppDimensions.large,
                    ),
                  ),
                  IconButton(
                    tooltip: 'کپی آدرس',
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: singleLineAddress),
                      );
                      Get.snackbar('آدرس', 'آدرس کپی شد.');
                    },
                    icon: const Icon(Icons.copy_outlined),
                  ),
                ],
              ],
            ),
            InkWell(
              onTap: hasMultipleAddresses ? selectAddress : null,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.small,
                  vertical: AppDimensions.verySmall,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (addressTag.isNotEmpty)
                      SizedBox(
                        width: double.infinity,
                        child: Text(
                          addressTag,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: Text(
                        addressDisplayText,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (hasMultipleAddresses)
                      const Padding(
                        padding: EdgeInsets.only(top: AppDimensions.verySmall),
                        child: Icon(Icons.keyboard_arrow_down),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

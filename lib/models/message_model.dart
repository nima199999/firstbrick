
import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:uuid/uuid.dart';
class Message {
  String? uuid;
  String personUuid;
  String? submitUuid;
  String? invoiceUuid;
  String? phone;
  MessageType type;
  String message;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  // فیلدهای کمکی در حافظه
  String? personName;
  String? submitName;

  Message({
    this.uuid,
    this.personUuid='',
    this.submitUuid,
    this.invoiceUuid,
    this.phone,
    this.type=MessageType.customerForDriver,
    this.message='',
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      uuid: json['uuid'],
      personUuid: json['person_uuid'],
      submitUuid: json['submit_uuid'],
      invoiceUuid: json['invoice_uuid'],
      phone: json['phone'],
      type: const MessageTypeConverter().mapToDart(json['type'])!,
      message: json['message'],
      createdAt: parseServerDate(json['created_at']),
      updatedAt: parseServerDate(json['updated_at']),
      syncStatus: SyncStatus.synced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'person_uuid': personUuid,
      'submit_uuid': submitUuid,
      'invoice_uuid': invoiceUuid,
      'phone': phone,
      'type': const MessageTypeConverter().mapToSql(type),
      'message': message,
      'sync_status': syncStatus,
    };
  }

  static Message fromData(MessageData data) {
    return Message(
      uuid: data.uuid,
      personUuid: data.personUuid,
      submitUuid: data.submitUuid,
      invoiceUuid: data.invoiceUuid,
      phone: data.phone,
      type:  const MessageTypeConverter().mapToDart(data.type)!,
      message: data.message,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      syncStatus: data.syncStatus,
    );
  }

  static Message fromCompanion(MessageCompanion data) {
    return Message(
      uuid: data.uuid.value,
      personUuid: data.personUuid.value,
      submitUuid: data.submitUuid.value,
      invoiceUuid: data.invoiceUuid.value,
      phone: data.phone.value,
      type:  const MessageTypeConverter().mapToDart(data.type.value)!,
      message: data.message.value,
      createdAt: data.createdAt.value,
      updatedAt: data.updatedAt.value,
      syncStatus: data.syncStatus.value,
    );
  }

  static MessageCompanion toCompanion(Message model) {
    return MessageCompanion.insert(
      uuid: model.uuid ?? const Uuid().v4(),
      personUuid: model.personUuid,
      submitUuid: Value(model.submitUuid),
      invoiceUuid: Value(model.invoiceUuid),
      phone: Value(model.phone),
      type: const MessageTypeConverter().mapToSql(model.type)!,
      message: model.message,
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      syncStatus: Value(model.syncStatus),
    );
  }
}

enum MessageType {
  factoryForDriver,
  customerForDriver,
  cancelDriverForSupplier,
  driverForCustomer,
  driverForSupplier,
  supplierPhoneForDriver,
  customerAddressForSupplier,
  factoryForCustomer,
  listForSupplier,
  listForDriver,
  listForCustomer,
  customerWelcome,
  customerAlert,
  invoiceSave,
  fareForDriver,
}

extension MessageTypeExtension on MessageType {
  String get label {
    switch (this) {
      case MessageType.factoryForDriver:
        return "آدرس کارخانه برای راننده";
      case MessageType.customerForDriver:
        return "آدرس و اطلاعات مشتری برای راننده";
      case MessageType.cancelDriverForSupplier:
        return "لغو راننده";
      case MessageType.driverForCustomer:
        return "اطلاعات راننده برای مشتری";
      case MessageType.driverForSupplier:
        return "اطلاعات راننده برای تامین کننده";
      case MessageType.supplierPhoneForDriver:
        return "ارسال شماره تأمین‌کننده به راننده";
      case MessageType.customerAddressForSupplier:
        return "ارسال توسط تأمین‌کننده";
      case MessageType.factoryForCustomer:
        return "آدرس کارخانه برای مشتری";
      case MessageType.listForSupplier:
        return "حواله";
      case MessageType.listForDriver:
        return "اقلام فاکتور برای راننده";
      case MessageType.listForCustomer:
        return "حواله";
      case MessageType.customerWelcome:
        return "خوش آمد گویی";
      case MessageType.customerAlert:
        return "متن هشدار به مشتری";
      case MessageType.invoiceSave:
        return "ذخیره فاکتور";
      case MessageType.fareForDriver:
        return 'اعلام کرایه به راننده';
    }
  }
}

class MessageTypeConverter extends TypeConverter<MessageType, String> {
  const MessageTypeConverter();

  @override
  MessageType? mapToDart(String? fromDb) {
    switch (fromDb) {
      case 'FACTORY_FOR_DRIVER':
        return MessageType.factoryForDriver;
      case 'CUSTOMER_FOR_DRIVER':
        return MessageType.customerForDriver;
      case 'CANCEL_DRIVER_FOR_SUPPLIER':
        return MessageType.cancelDriverForSupplier;
      case 'DRIVER_FOR_CUSTOMER':
        return MessageType.driverForCustomer;
      case 'DRIVER_FOR_SUPPLIER':
        return MessageType.driverForSupplier;
      case 'SUPPLIER_PHONE_FOR_DRIVER':
        return MessageType.supplierPhoneForDriver;
      case 'CUSTOMER_ADDRESS_FOR_SUPPLIER':
        return MessageType.customerAddressForSupplier;
      case 'FACTORY_FOR_CUSTOMER':
        return MessageType.factoryForCustomer;
      case 'LIST_FOR_SUPPLIER':
        return MessageType.listForSupplier;
      case 'LIST_FOR_DRIVER':
        return MessageType.listForDriver;
      case 'LIST_FOR_CUSTOMER':
        return MessageType.listForCustomer;
      case 'CUSTOMER_WELCOME':
        return MessageType.customerWelcome;
      case 'CUSTOMER_ALERT':
        return MessageType.customerAlert;
      case 'FARE_FOR_DRIVER':
        return MessageType.fareForDriver;
      case 'INVOICE_SAVE':
        return MessageType.invoiceSave;
      default:
        return null;
    }
  }

  @override
  String? mapToSql(MessageType? value) {
    switch (value) {
      case MessageType.factoryForDriver:
        return 'FACTORY_FOR_DRIVER';
      case MessageType.customerForDriver:
        return 'CUSTOMER_FOR_DRIVER';
      case MessageType.cancelDriverForSupplier:
        return 'CANCEL_DRIVER_FOR_SUPPLIER';
      case MessageType.driverForCustomer:
        return 'DRIVER_FOR_CUSTOMER';
      case MessageType.driverForSupplier:
        return 'DRIVER_FOR_SUPPLIER';
      case MessageType.supplierPhoneForDriver:
        return 'SUPPLIER_PHONE_FOR_DRIVER';
      case MessageType.customerAddressForSupplier:
        return 'CUSTOMER_ADDRESS_FOR_SUPPLIER';
      case MessageType.factoryForCustomer:
        return 'FACTORY_FOR_CUSTOMER';
      case MessageType.listForSupplier:
        return 'LIST_FOR_SUPPLIER';
      case MessageType.listForDriver:
        return 'LIST_FOR_DRIVER';
      case MessageType.listForCustomer:
        return 'LIST_FOR_CUSTOMER';
      case MessageType.customerWelcome:
        return 'CUSTOMER_WELCOME';
      case MessageType.customerAlert:
        return 'CUSTOMER_ALERT';
      case MessageType.fareForDriver:
        return 'FARE_FOR_DRIVER';
      case MessageType.invoiceSave:
        return 'INVOICE_SAVE';
      default:
        return null;
    }
  }

  @override
  MessageType fromSql(String fromDb) {
    // TODO: implement fromSql
    throw UnimplementedError();
  }

  @override
  String toSql(MessageType value) {
    // TODO: implement toSql
    throw UnimplementedError();
  }
}




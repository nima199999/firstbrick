
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

class PendingCount {
  String name;
  int total;
  int currentCount;

  PendingCount({
    required this.name,
    this.total=0,
    this.currentCount=0,
  });

  get percent => ((currentCount/total)*100).toInt();

}
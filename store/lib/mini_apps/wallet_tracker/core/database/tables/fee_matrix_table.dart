import 'package:drift/drift.dart';

class FeeMatrix extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get minAmount => real()();
  RealColumn get maxAmount => real()();
  RealColumn get fee => real()();
  TextColumn get transactionType => text().withDefault(const Constant('Cash In-Out'))();
}

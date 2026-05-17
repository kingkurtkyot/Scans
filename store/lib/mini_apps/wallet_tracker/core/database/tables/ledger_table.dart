import 'package:drift/drift.dart';

class WalletLedger extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  TextColumn get refNo => text().nullable()();
  TextColumn get mobileNo => text().nullable()();
  TextColumn get senderRecipient => text()();
  TextColumn get type => text()(); // Cash In, Cash Out, Load, Bills, Bank Transfer, Expense, Replenish
  RealColumn get amount => real()();
  RealColumn get fee => real()();
  TextColumn get mop => text()(); // Cash, GCash, Bank
  TextColumn get status => text().withDefault(const Constant('completed'))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}

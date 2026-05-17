import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';

class CustomerRepository {
  final AppDatabase _db;
  CustomerRepository(this._db);

  Stream<List<Customer>> watchActiveCustomers() =>
      (_db.select(_db.customers)..where((c) => c.isArchived.equals(false))..orderBy([(c) => OrderingTerm.asc(c.name)])).watch();

  Future<List<Customer>> getActiveCustomers() =>
      (_db.select(_db.customers)..where((c) => c.isArchived.equals(false))).get();

  Future<int> insertCustomer(CustomersCompanion customer) =>
      _db.into(_db.customers).insert(customer);

  Future<void> updateCustomer(int id, CustomersCompanion customer) =>
      (_db.update(_db.customers)..where((c) => c.id.equals(id))).write(customer);

  Future<void> archiveCustomer(int id) =>
      (_db.update(_db.customers)..where((c) => c.id.equals(id))).write(const CustomersCompanion(isArchived: Value(true)));
}

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(ref.watch(databaseProvider));
});

final customersListProvider = StreamProvider<List<Customer>>((ref) {
  return ref.watch(customerRepositoryProvider).watchActiveCustomers();
});

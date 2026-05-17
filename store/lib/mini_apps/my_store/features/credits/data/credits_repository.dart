import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_store/mini_apps/my_store/core/providers/core_providers.dart';
import 'package:my_store/mini_apps/my_store/core/database/app_database.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/data/ledger_repository.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/database/wallet_database.dart' as wallet;
import 'package:my_store/mini_apps/my_store/core/services/activity_logger.dart';

class CreditWithCustomer {
  final CreditEntry credit;
  final Customer customer;
  CreditWithCustomer({required this.credit, required this.customer});
}

class CreditsRepository {
  final AppDatabase _db;
  final Ref _ref;
  final ActivityLogger _logger;

  CreditsRepository(this._db, this._ref) : _logger = ActivityLogger(_db);

  Stream<List<CreditWithCustomer>> watchOpenCredits() {
    final query = _db.select(_db.creditEntries).join([
      innerJoin(_db.customers, _db.customers.id.equalsExp(_db.creditEntries.customerId)),
    ])..where(_db.creditEntries.status.isIn(['open', 'partial']) & _db.creditEntries.isArchived.equals(false))
      ..orderBy([OrderingTerm.desc(_db.creditEntries.createdAt)]);
    return query.watch().map((rows) => rows.map((row) => CreditWithCustomer(
      credit: row.readTable(_db.creditEntries),
      customer: row.readTable(_db.customers),
    )).toList());
  }

  Future<List<CreditPayment>> getPaymentsForCredit(int creditId) =>
      (_db.select(_db.creditPayments)..where((p) => p.creditEntryId.equals(creditId) & p.isArchived.equals(false))..orderBy([(p) => OrderingTerm.desc(p.createdAt)])).get();

  Future<void> makePayment({required int creditEntryId, required double amount, required int paymentMethodId, String? note}) async {
    await _db.transaction(() async {
      final paymentId = await _db.into(_db.creditPayments).insert(CreditPaymentsCompanion.insert(
        creditEntryId: creditEntryId, amount: amount, paymentMethodId: paymentMethodId, note: Value(note),
      ));
      
      final entry = await (_db.select(_db.creditEntries)..where((c) => c.id.equals(creditEntryId))).getSingle();
      final newPaid = entry.amountPaid + amount;
      final newStatus = newPaid >= entry.totalAmount ? 'settled' : 'partial';
      
      await (_db.update(_db.creditEntries)..where((c) => c.id.equals(creditEntryId))).write(CreditEntriesCompanion(
        amountPaid: Value(newPaid), status: Value(newStatus), updatedAt: Value(DateTime.now()),
      ));

      // ─── Update Centralized Wallet ───
      final method = await (_db.select(_db.paymentMethods)..where((p) => p.id.equals(paymentMethodId))).getSingle();
      final walletRepo = _ref.read(ledgerRepositoryProvider);
      
      // A payment is a "Cash In" to the wallet (customer pays back)
      await walletRepo.adjustBalances('Cash In', method.name, amount, 0, walletId: method.walletAccountId);
      
      // Log in wallet ledger
      await walletRepo.addEntry(wallet.WalletLedgerCompanion.insert(
        type: 'Cash In',
        amount: amount,
        fee: 0,
        senderRecipient: 'Credit Pmt #$paymentId (Cust #${entry.customerId})',
        mop: method.name,
        notes: Value(note ?? 'Credit Payment for Entry #$creditEntryId'),
      ));

      await _logger.logCredits('payment', 'Payment of ${amount.toString()} for Credit #$creditEntryId', creditId: creditEntryId);
    });
  }

  Future<void> voidPayment(int paymentId) async {
    await _db.transaction(() async {
      final payment = await (_db.select(_db.creditPayments)..where((p) => p.id.equals(paymentId))).getSingle();
      if (payment.isArchived) return;

      // 1. Archive payment
      await (_db.update(_db.creditPayments)..where((p) => p.id.equals(paymentId)))
          .write(CreditPaymentsCompanion(isArchived: const Value(true), updatedAt: Value(DateTime.now())));

      // 2. Revert credit entry balance
      final entry = await (_db.select(_db.creditEntries)..where((c) => c.id.equals(payment.creditEntryId))).getSingle();
      final newPaid = entry.amountPaid - payment.amount;
      final newStatus = newPaid <= 0 ? 'open' : 'partial';
      
      await (_db.update(_db.creditEntries)..where((c) => c.id.equals(payment.creditEntryId))).write(CreditEntriesCompanion(
        amountPaid: Value(newPaid), status: Value(newStatus), updatedAt: Value(DateTime.now()),
      ));

      // 3. Revert wallet balance
      final method = await (_db.select(_db.paymentMethods)..where((p) => p.id.equals(payment.paymentMethodId))).getSingle();
      final walletRepo = _ref.read(ledgerRepositoryProvider);
      await walletRepo.adjustBalances('Cash In', method.name, -payment.amount, 0, walletId: method.walletAccountId);
      
      // Log voiding in ledger
      await walletRepo.addEntry(wallet.WalletLedgerCompanion.insert(
        type: 'Cash In',
        amount: -payment.amount,
        fee: 0,
        senderRecipient: 'VOID: Credit Pmt #$paymentId',
        mop: method.name,
        notes: const Value('Transaction Voided'),
      ));

      await _logger.logCredits('void', 'Voided Payment #$paymentId', creditId: payment.creditEntryId);
    });
  }

  Future<void> archiveCreditEntry(int id) async {
    await (_db.update(_db.creditEntries)..where((c) => c.id.equals(id)))
        .write(CreditEntriesCompanion(isArchived: const Value(true), updatedAt: Value(DateTime.now())));
    await _logger.logCredits('archived', 'Archived Credit Entry #$id', creditId: id);
  }

  Future<void> updateCreditEntry(int id, CreditEntriesCompanion entry) async {
    await (_db.update(_db.creditEntries)..where((c) => c.id.equals(id))).write(entry);
  }
}

final creditsRepositoryProvider = Provider<CreditsRepository>((ref) => CreditsRepository(ref.watch(databaseProvider), ref));
final openCreditsProvider = StreamProvider<List<CreditWithCustomer>>((ref) => ref.watch(creditsRepositoryProvider).watchOpenCredits());

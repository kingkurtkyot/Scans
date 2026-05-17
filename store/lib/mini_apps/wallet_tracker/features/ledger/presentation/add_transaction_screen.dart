import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:image_picker/image_picker.dart';
import 'package:my_store/shared/extensions/context_extensions.dart';
import 'package:my_store/shared/extensions/date_extensions.dart';
import 'package:my_store/mini_apps/wallet_tracker/features/ledger/data/ledger_repository.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/database/wallet_database.dart';
import 'package:my_store/mini_apps/wallet_tracker/core/providers/wallet_providers.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final WalletLedgerData? entry;
  const AddTransactionScreen({super.key, this.entry});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  late final TextEditingController _feeCtrl;
  late final TextEditingController _senderCtrl;
  late final TextEditingController _refCtrl;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _notesCtrl;
  
  late String _selectedType;
  late String _selectedMop;
  late DateTime _selectedDate;
  late String _selectedStatus;

  final List<String> _types = ['Cash In', 'Cash Out', 'Load', 'Bills', 'Bank Transfer', 'Expense', 'Replenish'];
  final List<String> _statuses = ['completed', 'pending', 'debt'];
  
  bool get isEdit => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _amountCtrl = TextEditingController(text: e?.amount.toString() ?? '');
    _feeCtrl = TextEditingController(text: e?.fee.toString() ?? '');
    _senderCtrl = TextEditingController(text: e?.senderRecipient ?? '');
    _refCtrl = TextEditingController(text: e?.refNo ?? '');
    _mobileCtrl = TextEditingController(text: e?.mobileNo ?? '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    
    _selectedType = e?.type ?? 'Cash In';
    _selectedMop = e?.mop ?? 'GCash';
    _selectedDate = e?.date ?? DateTime.now();
    _selectedStatus = e?.status ?? 'completed';

    _amountCtrl.addListener(_updateFee);
  }

  void _updateFee() async {
    if (isEdit) return; // Don't auto-update fee on edit unless user wants to
    final amount = double.tryParse(_amountCtrl.text) ?? 0.0;
    if (amount > 0) {
      String category = 'Cash In-Out';
      if (_selectedType == 'Load') category = 'Load';
      if (_selectedType == 'Bills') category = 'Bills';
      if (_selectedType == 'Bank Transfer') category = 'Bank Transfer';

      final fee = await ref.read(ledgerRepositoryProvider).getFeeForAmount(amount, category);
      if (mounted) _feeCtrl.text = fee.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final debtEnabled = ref.watch(walletSettingProvider('debt_enabled')).value == 'true';
    final accountsAsync = ref.watch(walletAccountsProvider);
    final mops = accountsAsync.valueOrNull?.map((a) => a.name).toList() ?? ['GCash', 'Maya', 'Cash'];
    
    if (!mops.contains(_selectedMop) && mops.isNotEmpty) {
      _selectedMop = mops.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Transaction' : 'New Transaction'),
        actions: [
          if (!isEdit)
            IconButton(
              icon: const Icon(Icons.auto_awesome),
              onPressed: () => _handleAIScan(),
              tooltip: 'AI Smart Fill',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Transaction Type
            DropdownButtonFormField<String>(
              initialValue: _selectedType,
              decoration: const InputDecoration(labelText: 'Transaction Type', prefixIcon: Icon(Icons.category_outlined)),
              items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) {
                setState(() => _selectedType = v!);
                _updateFee();
              },
            ),
            const SizedBox(height: 16),

            // Amount
            TextFormField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount (₱)', prefixIcon: Icon(Icons.payments_outlined)),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Fee
            TextFormField(
              controller: _feeCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Service Fee (₱)', prefixIcon: Icon(Icons.add_moderator_outlined)),
            ),
            const SizedBox(height: 16),

            // Sender/Recipient
            TextFormField(
              controller: _senderCtrl,
              decoration: const InputDecoration(labelText: 'Sender / Recipient', prefixIcon: Icon(Icons.person_outline)),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Mobile + Ref No
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _mobileCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Mobile Number', prefixIcon: Icon(Icons.phone_android_outlined)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _refCtrl,
                    decoration: const InputDecoration(labelText: 'Ref No.', prefixIcon: Icon(Icons.numbers_outlined)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              key: ValueKey(_selectedMop),
              initialValue: _selectedMop,
              decoration: const InputDecoration(labelText: 'Mode of Payment', prefixIcon: Icon(Icons.account_balance_wallet_outlined)),
              items: mops.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _selectedMop = v!),
            ),
            if (debtEnabled) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey(_selectedStatus),
                initialValue: _selectedStatus,
                decoration: const InputDecoration(labelText: 'Status', prefixIcon: Icon(Icons.info_outline)),
                items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
                onChanged: (v) => setState(() => _selectedStatus = v!),
              ),
            ],
            const SizedBox(height: 16),

            // Date Picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.calendar_today_rounded, color: c.primary),
              title: const Text('Transaction Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              subtitle: Text(_selectedDate.toReadableWithTime(), style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: TextButton(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    if (!context.mounted) return;
                    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_selectedDate));
                    setState(() {
                      _selectedDate = DateTime(date.year, date.month, date.day, time?.hour ?? date.hour, time?.minute ?? date.minute);
                    });
                  }
                },
                child: const Text('Change'),
              ),
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.note_alt_outlined),
                alignLabelWithHint: true,
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: _save,
                icon: Icon(isEdit ? Icons.save : Icons.check_circle),
                label: Text(isEdit ? 'Save Changes' : 'Save Transaction', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAIScan() async {
    final ai = ref.read(walletAIServiceProvider);
    if (ai == null) {
      context.showSnack('AI Key not set. Configure it in Super App Settings!', isError: true);
      return;
    }

    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Pick from Gallery'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: const Text('Take Photo'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
        ],
      ),
    );

    if (source == null) return;

    try {
      final image = await picker.pickImage(source: source);
      if (image == null) return;

      if (!mounted) return;
      context.showSnack('Analyzing receipt... 🤖');

      final data = await ai.analyzeReceipt(image);

      final accounts = await ref.read(ledgerRepositoryProvider).getAllAccounts();
      final dynamicMops = accounts.map((a) => a.name).toList();

      setState(() {
        if (data.refNo != null) _refCtrl.text = data.refNo!;
        if (data.mobileNo != null) _mobileCtrl.text = data.mobileNo!;
        _senderCtrl.text = data.senderRecipient;
        _amountCtrl.text = data.amount.toString();
        _feeCtrl.text = data.fee.toString();
        if (_types.contains(data.type)) _selectedType = data.type;
        // AI might return an unknown MOP. We don't want to crash.
        if (dynamicMops.contains(data.mop)) _selectedMop = data.mop;
      });

      if (!mounted) return;
      context.showSnack('Smart-Fill Complete! ✨');
    } catch (e) {
      if (mounted) context.showSnack('AI analysis failed: $e', isError: true);
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final entry = WalletLedgerCompanion(
      id: isEdit ? Value(widget.entry!.id) : const Value.absent(),
      date: Value(_selectedDate),
      type: Value(_selectedType),
      amount: Value(double.parse(_amountCtrl.text)),
      fee: Value(double.tryParse(_feeCtrl.text) ?? 0.0),
      senderRecipient: Value(_senderCtrl.text),
      refNo: Value(_refCtrl.text.isNotEmpty ? _refCtrl.text : null),
      mobileNo: Value(_mobileCtrl.text.isNotEmpty ? _mobileCtrl.text : null),
      mop: Value(_selectedMop),
      status: Value(_selectedStatus),
      notes: Value(_notesCtrl.text.isNotEmpty ? _notesCtrl.text : null),
    );

    if (isEdit) {
      await ref.read(ledgerRepositoryProvider).updateEntry(entry);
    } else {
      await ref.read(ledgerRepositoryProvider).addEntry(entry);
    }

    if (mounted) {
      context.showSnack(isEdit ? 'Transaction updated!' : 'Transaction recorded!');
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _feeCtrl.dispose();
    _senderCtrl.dispose();
    _refCtrl.dispose();
    _mobileCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }
}

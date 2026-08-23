import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/app_data_provider.dart';
import '../models/worker.dart';
import '../models/work_entry.dart';
import '../models/payment.dart';
import '../models/material_item.dart';
import '../utils/formatters.dart';
import '../utils/thousands_input_formatter.dart';
import '../localization/app_text.dart';

/// Ishchilar sahifasi - avval "Pul berish" deb atalgan, endi ishchilar
/// ro'yxati + yangi ishchi qo'shish shu yerdan qilinadi. Har bir ishchiga
/// bosilsa to'liq profil sahifasi ochiladi (balansi, ish/to'lov tarixi,
/// material narxlari).
class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppText.t(context, 'navWorkers'),
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => openWorkerFormSheet(context, null),
        icon: const Icon(Icons.person_add_alt_rounded),
        label: Text(
          AppText.t(context, 'addWorkerButton'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
      ),
      body: appData.workers.isEmpty
          ? Center(
              child: Text(
                AppText.t(context, 'noWorkersYet'),
                style: GoogleFonts.plusJakartaSans(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              itemCount: appData.workers.length,
              itemBuilder: (context, i) {
                final worker = appData.workers[i];
                final balance = appData.workerBalance(worker.id);

                final Color balanceColor = balance > 0
                    ? const Color(0xFF10B981)
                    : (balance < 0
                        ? const Color(0xFFEF4444)
                        : (isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B)));

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.2 : 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        worker.name.isNotEmpty
                            ? worker.name.substring(0, 1).toUpperCase()
                            : '?',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2563EB),
                          fontSize: 16,
                        ),
                      ),
                    ),
                    title: Text(
                      worker.name,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    subtitle: Text(
                      [
                        if (worker.phone.isNotEmpty) worker.phone,
                        if (!worker.isPiecework)
                          salaryTypeLabel(context, worker.salaryType),
                      ].join(' · '),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                    ),
                    trailing: Text(
                      Formatters.money(balance),
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: balanceColor,
                      ),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WorkerDetailScreen(worker: worker),
                      ),
                    ),
                    onLongPress: () => openWorkerFormSheet(context, worker),
                  ),
                );
              },
            ),
    );
  }
}

String salaryTypeLabel(BuildContext context, WorkerSalaryType type) {
  switch (type) {
    case WorkerSalaryType.piecework:
      return AppText.t(context, 'salaryTypePiecework');
    case WorkerSalaryType.daily:
      return AppText.t(context, 'salaryTypeDaily');
    case WorkerSalaryType.weekly:
      return AppText.t(context, 'salaryTypeWeekly');
    case WorkerSalaryType.monthly:
      return AppText.t(context, 'salaryTypeMonthly');
  }
}

/// Ishchi qo'shish/tahrirlash oynasi - ism, telefon, to'lash usuli
/// (ishiga qarab / kunlik / haftalik / oylik) va belgilangan summa.
void openWorkerFormSheet(BuildContext context, Worker? existing) {
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
  final wageCtrl = TextEditingController(
      text: existing?.fixedWageAmount == null
          ? ''
          : existing!.fixedWageAmount!.toStringAsFixed(0));
  WorkerSalaryType salaryType = existing?.salaryType ?? WorkerSalaryType.piecework;
  final appData = context.read<AppDataProvider>();
  final isEdit = existing != null;
  final isDark = Theme.of(context).brightness == Brightness.dark;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF475569)
                        : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppText.t(ctx, isEdit ? 'editWorkerTitle' : 'newWorkerTitle'),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: AppText.t(ctx, 'workerName'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: AppText.t(ctx, 'phoneNumber'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppText.t(ctx, 'salaryTypeLabel'),
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: WorkerSalaryType.values.map((t) {
                  final selected = salaryType == t;
                  return ChoiceChip(
                    label: Text(salaryTypeLabel(ctx, t)),
                    selected: selected,
                    onSelected: (_) => setState(() => salaryType = t),
                    selectedColor: const Color(0xFF2563EB).withOpacity(0.15),
                    labelStyle: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? const Color(0xFF2563EB)
                          : (isDark ? Colors.white : const Color(0xFF0F172A)),
                    ),
                  );
                }).toList(),
              ),
              if (salaryType != WorkerSalaryType.piecework) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: wageCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsInputFormatter()],
                  decoration: InputDecoration(
                    labelText: AppText.t(ctx, 'fixedWageAmountLabel'),
                    helperText: AppText.t(ctx, 'fixedWageAmountHint'),
                    suffixText: "so'm",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text(AppText.t(ctx, 'workerName'))),
                    );
                    return;
                  }
                  final wage = salaryType == WorkerSalaryType.piecework
                      ? null
                      : ThousandsInputFormatter.parse(wageCtrl.text);
                  if (isEdit) {
                    await appData.updateWorker(
                      existing.id,
                      name: nameCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      salaryType: salaryType,
                      fixedWageAmount: wage,
                      clearFixedWageAmount: wage == null,
                    );
                  } else {
                    await appData.addWorker(
                      nameCtrl.text.trim(),
                      phoneCtrl.text.trim(),
                      salaryType: salaryType,
                      fixedWageAmount: wage,
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(
                  AppText.t(ctx, 'save'),
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Ishchining to'liq profil sahifasi (endi bottom-sheet emas, alohida sahifa).
class WorkerDetailScreen extends StatefulWidget {
  final Worker worker;
  const WorkerDetailScreen({super.key, required this.worker});

  @override
  State<WorkerDetailScreen> createState() => _WorkerDetailScreenState();
}

class _WorkerDetailScreenState extends State<WorkerDetailScreen>
    with SingleTickerProviderStateMixin {
  String? _workTypeFilter;
  DateTimeRange? _dateFilter;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final worker = appData.workers.firstWhere(
      (w) => w.id == widget.worker.id,
      orElse: () => widget.worker,
    );
    final balance = appData.workerBalance(worker.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    var entries = appData.workEntriesFor(worker.id);
    if (_workTypeFilter != null && _workTypeFilter!.isNotEmpty) {
      entries = entries.where((e) => e.workType == _workTypeFilter).toList();
    }
    if (_dateFilter != null) {
      entries = entries
          .where((e) =>
              !e.date.isBefore(_dateFilter!.start) &&
              !e.date.isAfter(_dateFilter!.end.add(const Duration(days: 1))))
          .toList();
    }

    final payments =
        appData.payments.where((p) => p.workerId == worker.id).toList();
    final workTypes = appData
        .workEntriesFor(worker.id)
        .map((e) => e.workType)
        .toSet()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          worker.name,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => openWorkerFormSheet(context, worker),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (worker.phone.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  worker.phone,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
            if (!worker.isPiecework)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${salaryTypeLabel(context, worker.salaryType)}'
                  '${worker.fixedWageAmount != null ? ' — ${Formatters.money(worker.fixedWageAmount!)}' : ''}',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                    color: const Color(0xFFB45309),
                  ),
                ),
              ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: const Color(0xFF2563EB).withOpacity(0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppText.t(context, 'currentBalance'),
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                  Text(
                    Formatters.money(balance),
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TabBar(
              controller: _tabController,
              isScrollable: false,
              labelStyle: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700, fontSize: 13),
              unselectedLabelStyle: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w500, fontSize: 13),
              indicatorColor: const Color(0xFF2563EB),
              indicatorWeight: 3,
              tabs: [
                Tab(text: AppText.t(context, 'workHistoryTab')),
                Tab(text: AppText.t(context, 'paymentsHistoryTab')),
                Tab(text: AppText.t(context, 'materialPricesTab')),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _SimpleSelectField(
                              label: AppText.t(context, 'workTypeLabel')
                                  .split(' (')
                                  .first,
                              value:
                                  _workTypeFilter ?? AppText.t(context, 'all'),
                              onTap: () async {
                                final options = <String>[
                                  AppText.t(context, 'all'),
                                  ...workTypes,
                                ];
                                final picked =
                                    await _pickFromList(context, options);
                                if (picked != null) {
                                  setState(() => _workTypeFilter =
                                      picked == AppText.t(context, 'all')
                                          ? null
                                          : picked);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.outlined(
                            style: IconButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              side: BorderSide(
                                color: isDark
                                    ? const Color(0xFF334155)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            icon:
                                const Icon(Icons.date_range_rounded, size: 20),
                            tooltip: AppText.t(context, 'filterByDate'),
                            onPressed: () async {
                              final picked = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                setState(() => _dateFilter = picked);
                              }
                            },
                          ),
                          if (_dateFilter != null)
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 20),
                              onPressed: () =>
                                  setState(() => _dateFilter = null),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: entries.isEmpty
                            ? Center(
                                child: Text(
                                  AppText.t(context, 'noWorkFound'),
                                  style: GoogleFonts.plusJakartaSans(
                                    color: isDark
                                        ? const Color(0xFF94A3B8)
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: entries.length,
                                itemBuilder: (context, i) =>
                                    _WorkEntryTile(entry: entries[i]),
                              ),
                      ),
                    ],
                  ),
                  payments.isEmpty
                      ? Center(
                          child: Text(
                            AppText.t(context, 'noPaymentsFound'),
                            style: GoogleFonts.plusJakartaSans(
                              color: isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: payments.length,
                          itemBuilder: (context, i) =>
                              _PaymentTile(payment: payments[i]),
                        ),
                  _MaterialPricesTab(worker: worker),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape:
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.payments_outlined, size: 20),
              label: Text(
                AppText.t(context, 'payButton'),
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600, fontSize: 15),
              ),
              onPressed: () => _openPayDialog(context, appData, worker, balance),
            ),
          ],
        ),
      ),
    );
  }

  void _openPayDialog(BuildContext context, AppDataProvider appData,
      Worker worker, double balance) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '${worker.name} ${AppText.t(ctx, 'payToWorker')}',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${AppText.t(ctx, 'currentBalance')}: ${Formatters.money(balance)}',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsInputFormatter()],
              decoration: InputDecoration(
                labelText: AppText.t(ctx, 'amountLabel'),
                suffixText: "so'm",
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              decoration: InputDecoration(
                labelText: AppText.t(ctx, 'noteOptional'),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppText.t(ctx, 'cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final amount = ThousandsInputFormatter.parse(amountCtrl.text);
              if (amount == null || amount <= 0) {
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                    content: Text(AppText.t(ctx, 'enterValidAmount'))));
                return;
              }
              await appData.addPayment(
                workerId: worker.id,
                amount: amount,
                note: noteCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppText.t(ctx, 'confirm')),
          ),
        ],
      ),
    );
  }
}

/// Ishchi uchun material bo'yicha maxsus narxlar ro'yxati - standart narxdan
/// (terakdagi ishchi narxi) farqli bo'lsa shu yerda ko'rinadi. Belgilanmagan
/// bo'lsa standart narx qo'llanadi.
class _MaterialPricesTab extends StatelessWidget {
  final Worker worker;
  const _MaterialPricesTab({required this.worker});

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!worker.isPiecework) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            AppText.t(context, 'fixedSalaryNoPricesNote'),
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
        ),
      );
    }

    final materials = appData.materials;
    if (materials.isEmpty) {
      return Center(
        child: Text(
          AppText.t(context, 'noMaterialsYet'),
          style: GoogleFonts.plusJakartaSans(
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: materials.length,
      itemBuilder: (context, i) {
        final m = materials[i];
        final override = appData.workerMaterialPriceOverride(worker.id, m.id);
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              m.name,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            subtitle: Text(
              override != null
                  ? AppText.t(context, 'customPriceSet')
                  : AppText.t(context, 'usingDefaultPrice'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: override != null
                    ? const Color(0xFF2563EB)
                    : (isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B)),
              ),
            ),
            trailing: Text(
              override != null ? Formatters.money(override) : '—',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            onTap: () => _openEditPriceDialog(context, appData, worker, m, override),
          ),
        );
      },
    );
  }

  void _openEditPriceDialog(BuildContext context, AppDataProvider appData,
      Worker worker, MaterialItem material, double? currentOverride) {
    final ctrl = TextEditingController(
        text: currentOverride == null
            ? ''
            : ThousandsInputFormatter.formatInitial(currentOverride));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          material.name,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppText.t(ctx, 'customPriceHint'),
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5, color: Theme.of(ctx).hintColor),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsInputFormatter()],
              decoration: InputDecoration(
                labelText: AppText.t(ctx, 'workerPriceUnit'),
                suffixText: "so'm",
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          if (currentOverride != null)
            TextButton(
              onPressed: () async {
                await appData.removeWorkerMaterialPrice(worker.id, material.id);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(
                AppText.t(ctx, 'useDefaultPrice'),
                style: const TextStyle(color: Color(0xFFEF4444)),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppText.t(ctx, 'cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final price = ThousandsInputFormatter.parse(ctrl.text);
              if (price == null || price < 0) return;
              await appData.setWorkerMaterialPrice(worker.id, material.id, price);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppText.t(ctx, 'save')),
          ),
        ],
      ),
    );
  }
}

class _WorkEntryTile extends StatelessWidget {
  final WorkEntry entry;
  const _WorkEntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.workType,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color:
                              isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    if (entry.isGroupWork) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEC4899).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          AppText.t(context, 'groupBadge'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFEC4899),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  Formatters.date(entry.date),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Text(
            Formatters.money(entry.amount),
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final Payment payment;
  const _PaymentTile({required this.payment});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.payments_outlined,
                color: Color(0xFF10B981), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Formatters.date(payment.date),
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                if (payment.note.isNotEmpty)
                  Text(
                    payment.note,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            Formatters.money(payment.amount),
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: const Color(0xFF10B981),
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleSelectField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _SimpleSelectField(
      {required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                '$label: $value',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ),
            const Icon(Icons.arrow_drop_down_rounded),
          ],
        ),
      ),
    );
  }
}

Future<String?> _pickFromList(BuildContext context, List<String> options) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: ListView(
          shrinkWrap: true,
          children: options
              .map((o) => ListTile(
                    title: Text(
                      o,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    onTap: () => Navigator.pop(ctx, o),
                  ))
              .toList(),
        ),
      ),
    ),
  );
}

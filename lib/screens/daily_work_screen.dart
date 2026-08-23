import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/app_data_provider.dart';
import '../providers/cube_calc_mode_provider.dart';
import '../models/worker.dart';
import '../models/material_item.dart';
import '../models/work_entry.dart';
import '../models/terak.dart';
import '../models/terak_material_stock.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/thousands_input_formatter.dart';
import '../localization/app_text.dart';

/// Kunlik ishlar - teraklar ro'yxati sifatida ko'rsatiladi (Teraklar sahifasiga
/// o'xshab). Har bir terakning ustiga bosilsa, o'sha terakka tegishli ishlar
/// ro'yxati ochiladi va ish shu terakka yoziladi. "Umumiy ishlar" - hech qanday
/// terakka bog'liq bo'lmagan ishlar (masalan sartirofka, guruh ishi) uchun.
class DailyWorkScreen extends StatelessWidget {
  const DailyWorkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final generalCount = appData.workEntries.length;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppText.t(context, 'navDailyWork'),
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // General Work Card
          _buildTerakCard(
            context,
            title: AppText.t(context, 'generalWorkTitle'),
            subtitle: '$generalCount ${AppText.t(context, 'entriesSuffix')}',
            icon: Icons.category_rounded,
            badgeColor: const Color(0xFF2563EB),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TerakWorkScreen(terak: null),
              ),
            ),
          ),
          const SizedBox(height: 12),

          if (appData.teraks.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 32),
              child: Center(
                child: Text(
                  AppText.t(context, 'noTeraksYet'),
                  style: GoogleFonts.plusJakartaSans(
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
          else
            ...appData.teraks.map((terak) {
              final count = appData.workEntriesForTerak(terak.id).length;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildTerakCard(
                  context,
                  title: terak.name,
                  subtitle: '$count ${AppText.t(context, 'entriesSuffix')}',
                  icon: Icons.forest_rounded,
                  badgeColor: const Color(0xFFF97316),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TerakWorkScreen(terak: terak),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildTerakCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color badgeColor,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: badgeColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: badgeColor, size: 22),
          ),
          title: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}

/// Bitta terakka (yoki "Umumiy" - terak==null) tegishli ishlar ro'yxati va
/// ish qo'shish.
class TerakWorkScreen extends StatefulWidget {
  final Terak? terak;
  const TerakWorkScreen({super.key, required this.terak});

  @override
  State<TerakWorkScreen> createState() => _TerakWorkScreenState();
}

class _TerakWorkScreenState extends State<TerakWorkScreen> {
  Worker? _workerFilter;
  DateTimeRange? _dateFilter;

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    List<WorkEntry> entries = widget.terak == null
        ? appData.workEntries
        : appData.workEntriesForTerak(widget.terak!.id);

    if (_workerFilter != null) {
      entries = entries.where((e) => e.workerId == _workerFilter!.id).toList();
    }
    if (_dateFilter != null) {
      entries = entries
          .where((e) =>
              !e.date.isBefore(_dateFilter!.start) &&
              !e.date.isAfter(_dateFilter!.end.add(const Duration(days: 1))))
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.terak?.name ?? AppText.t(context, 'generalWorkTitle'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        elevation: 2,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _openAddEntrySheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          AppText.t(context, 'addWork'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          // Filter Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<Worker>(
                    isExpanded: true,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                    decoration: _shadcnInputDecoration(
                      context,
                      hint: AppText.t(context, 'filterByName'),
                    ),
                    value: _workerFilter,
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(AppText.t(context, 'all')),
                      ),
                      ...appData.workers.map(
                        (w) => DropdownMenuItem(value: w, child: Text(w.name)),
                      ),
                    ],
                    onChanged: (w) => setState(() => _workerFilter = w),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.date_range_rounded, size: 20),
                    color: const Color(0xFF2563EB),
                    tooltip: AppText.t(context, 'filterByDate'),
                    onPressed: () async {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => _dateFilter = picked);
                    },
                  ),
                ),
                if (_dateFilter != null || _workerFilter != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.red),
                    onPressed: () => setState(() {
                      _dateFilter = null;
                      _workerFilter = null;
                    }),
                  ),
                ],
              ],
            ),
          ),

          // Work Entries List
          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Text(
                      AppText.t(context, 'noEntries'),
                      style: GoogleFonts.plusJakartaSans(
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: entries.length,
                    itemBuilder: (context, i) {
                      final entry = entries[i];
                      final worker = appData.workerById(entry.workerId);
                      final material = entry.materialId != null
                          ? appData.materialById(entry.materialId!)
                          : null;

                      String detail = Formatters.date(entry.date);
                      if (material != null && entry.materialQty != null) {
                        if (entry.rows != null) {
                          detail +=
                              ' • ${Formatters.number(entry.rows!)} ${material.unit}';
                        } else {
                          detail +=
                              ' • ${Formatters.number(entry.materialQty!)} ${material.unit} ${material.name}';
                        }
                      }

                      return Dismissible(
                        key: ValueKey(entry.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.delete_outline_rounded,
                              color: Colors.white),
                        ),
                        confirmDismiss: (_) async {
                          return await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20)),
                                  title: Text(
                                      AppText.t(ctx, 'deleteConfirmTitle'),
                                      style: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.bold)),
                                  content: Text(AppText.t(
                                      ctx, 'deleteWorkEntryConfirmBody')),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: Text(AppText.t(ctx, 'cancel')),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFEF4444),
                                        elevation: 0,
                                      ),
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: Text(AppText.t(ctx, 'delete'),
                                          style: const TextStyle(
                                              color: Colors.white)),
                                    ),
                                  ],
                                ),
                              ) ??
                              false;
                        },
                        onDismissed: (_) => appData.deleteWorkEntry(entry.id),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color:
                                isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF334155)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: ListTile(
                            onLongPress: () =>
                                _openEditWorkEntryDialog(context, entry),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: entry.isGroupWork
                                    ? const Color(0xFFF97316).withOpacity(0.12)
                                    : const Color(0xFF2563EB).withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                entry.isGroupWork
                                    ? Icons.groups_rounded
                                    : Icons.person_rounded,
                                color: entry.isGroupWork
                                    ? const Color(0xFFF97316)
                                    : const Color(0xFF2563EB),
                                size: 20,
                              ),
                            ),
                            title: Text(
                              '${worker?.name ?? "?"} — ${entry.workType}',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                detail,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: isDark
                                      ? const Color(0xFF94A3B8)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ),
                            trailing: Text(
                              Formatters.money(entry.amount),
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: const Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _openAddEntrySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddWorkEntrySheet(terak: widget.terak),
    );
  }
}

void _openEditWorkEntryDialog(BuildContext context, WorkEntry entry) {
  final workTypeCtrl = TextEditingController(text: entry.workType);
  final amountCtrl =
      TextEditingController(text: ThousandsInputFormatter.formatInitial(entry.amount));
  final appData = context.read<AppDataProvider>();
  DateTime date = entry.date;

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          AppText.t(ctx, 'editWorkEntryTitle'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: workTypeCtrl,
                decoration: _shadcnInputDecoration(ctx,
                    hint: AppText.t(ctx, 'workTypeLabel')),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandsInputFormatter()],
                decoration: _shadcnInputDecoration(ctx,
                    hint: "${AppText.t(ctx, 'amountLabel')} (so'm)"),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: Theme.of(ctx).brightness == Brightness.dark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                title: Text(AppText.t(ctx, 'dateLabel'),
                    style: const TextStyle(fontSize: 13)),
                subtitle: Text(Formatters.date(date),
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold)),
                trailing: const Icon(Icons.calendar_month_rounded,
                    color: Color(0xFF2563EB)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => date = picked);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppText.t(ctx, 'cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final amount = ThousandsInputFormatter.parse(amountCtrl.text);
              if (workTypeCtrl.text.trim().isEmpty ||
                  amount == null ||
                  amount < 0) return;
              await appData.updateWorkEntry(
                entry.id,
                workType: workTypeCtrl.text.trim(),
                amount: amount,
                date: date,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppText.t(ctx, 'save'),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ),
  );
}

class _AddWorkEntrySheet extends StatefulWidget {
  final Terak? terak;
  const _AddWorkEntrySheet({required this.terak});

  @override
  State<_AddWorkEntrySheet> createState() => _AddWorkEntrySheetState();
}

class _AddWorkEntrySheetState extends State<_AddWorkEntrySheet> {
  bool _isGroupMode = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF475569)
                      : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppText.t(context, 'newWorkTitle'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            _ModeSwitch(
              isGroup: _isGroupMode,
              onChanged: (v) => setState(() => _isGroupMode = v),
            ),
            const SizedBox(height: 20),
            if (_isGroupMode)
              _GroupWorkForm(terak: widget.terak)
            else
              _SingleWorkForm(terak: widget.terak),
          ],
        ),
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  final bool isGroup;
  final ValueChanged<bool> onChanged;
  const _ModeSwitch({required this.isGroup, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              label: AppText.t(context, 'singleWork'),
              selected: !isGroup,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _ModeButton(
              label: AppText.t(context, 'groupWork'),
              selected: isGroup,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ModeButton(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF2563EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: selected
                ? Colors.white
                : (Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF64748B)),
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// ISH TURI SELEKTORI (Yakka va Guruh ishida ishlatiladi)
// =====================================================================
class _WorkTypeField extends StatelessWidget {
  final String? selectedType;
  final bool isCustom;
  final TextEditingController customCtrl;
  final bool addToList;
  final bool showMaterialOption;
  final ValueChanged<String?> onTypeChanged;
  final ValueChanged<bool> onAddToListChanged;

  const _WorkTypeField({
    required this.selectedType,
    required this.isCustom,
    required this.customCtrl,
    required this.addToList,
    this.showMaterialOption = false,
    required this.onTypeChanged,
    required this.onAddToListChanged,
  });

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final otherLabel = AppText.t(context, 'customWorkTypeOption');
    final materialLabel = AppText.t(context, 'materialWorkTypeOption');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          isExpanded: true,
          decoration: _shadcnInputDecoration(
            context,
            hint: AppText.t(context, 'workTypeLabel'),
          ),
          value: selectedType,
          items: [
            ...appData.workTypes.map(
              (w) => DropdownMenuItem(value: w.name, child: Text(w.name)),
            ),
            if (showMaterialOption)
              DropdownMenuItem(
                  value: materialLabel, child: Text(materialLabel)),
            DropdownMenuItem(value: otherLabel, child: Text(otherLabel)),
          ],
          onChanged: onTypeChanged,
          validator: (v) => (v == null || v.isEmpty)
              ? AppText.t(context, 'enterWorkType')
              : null,
        ),
        if (isCustom) ...[
          const SizedBox(height: 10),
          TextField(
            controller: customCtrl,
            decoration: _shadcnInputDecoration(
              context,
              hint: AppText.t(context, 'customWorkTypeLabel'),
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: addToList,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              AppText.t(context, 'addWorkTypeToListLabel'),
              style: GoogleFonts.plusJakartaSans(fontSize: 13),
            ),
            onChanged: (v) => onAddToListChanged(v ?? false),
          ),
        ],
      ],
    );
  }
}

// =====================================================================
// YAKKA ISH
// =====================================================================
class _SingleWorkForm extends StatefulWidget {
  final Terak? terak;
  const _SingleWorkForm({required this.terak});

  @override
  State<_SingleWorkForm> createState() => _SingleWorkFormState();
}

class _SingleWorkFormState extends State<_SingleWorkForm> {
  final _formKey = GlobalKey<FormState>();
  Worker? _selectedWorker;
  DateTime _date = DateTime.now();

  String? _selectedWorkType;
  final _customWorkTypeCtrl = TextEditingController();
  bool _addWorkTypeToList = false;

  final _amountCtrl = TextEditingController();

  MaterialItem? _selectedMaterial;
  final _pieceQtyCtrl = TextEditingController();
  final _rowsCtrl = TextEditingController();
  bool _useCubePricing = false;

  bool get _isCustomWorkType => _selectedWorkType == null
      ? false
      : _selectedWorkType == _otherLabel(context);

  String _otherLabel(BuildContext context) =>
      AppText.t(context, 'customWorkTypeOption');

  bool _isMaterialSelected(BuildContext context) =>
      widget.terak != null &&
      _selectedWorkType == AppText.t(context, 'materialWorkTypeOption');

  TerakMaterialStock? _stockFor(AppDataProvider appData, String materialId) {
    if (widget.terak == null) return null;
    for (final s in appData.stocksForTerak(widget.terak!.id)) {
      if (s.materialId == materialId) return s;
    }
    return null;
  }

  double _computedAmount(BuildContext context) {
    if (!_isMaterialSelected(context) ||
        _selectedMaterial == null ||
        widget.terak == null) {
      return ThousandsInputFormatter.parse(_amountCtrl.text) ?? 0;
    }
    if (_selectedWorker == null) return 0;
    final appData = context.read<AppDataProvider>();
    final stock = _stockFor(appData, _selectedMaterial!.id);
    if (stock == null) return 0;
    if (_selectedMaterial!.pricingMode == PricingMode.perRow) {
      final price = appData.effectiveWorkerPrice(
          _selectedWorker!.id, widget.terak!.id, _selectedMaterial!.id);
      final rows = double.tryParse(_rowsCtrl.text) ?? 0;
      return rows * price;
    }
    final qtyEntered = double.tryParse(_pieceQtyCtrl.text) ?? 0;
    if (_useCubePricing && _selectedMaterial!.supportsCubeConversion) {
      final cubeCalcMode = context.read<CubeCalcModeProvider>();
      final cubePrice = appData.effectiveWorkerCubePrice(
          _selectedWorker!.id, widget.terak!.id, _selectedMaterial!.id);
      if (cubeCalcMode.isDirect) {
        // Kiritilgan raqam to'g'ridan-to'g'ri m³ - "1" kiritilsa = 1 m³.
        return qtyEntered * cubePrice;
      }
      // Kiritilgan raqam DONA - taxta o'lchamidan kelib chiqib m³ga
      // aylantiriladi.
      final cubeQty = _selectedMaterial!.pieceToCube(qtyEntered) ?? 0;
      return cubeQty * cubePrice;
    }
    final price = appData.effectiveWorkerPrice(
        _selectedWorker!.id, widget.terak!.id, _selectedMaterial!.id);
    return qtyEntered * price;
  }

  double _stockQty(BuildContext context) {
    if (_selectedMaterial == null) return 0;
    if (_selectedMaterial!.pricingMode == PricingMode.perRow) {
      return double.tryParse(_rowsCtrl.text) ?? 0;
    }
    final qtyEntered = double.tryParse(_pieceQtyCtrl.text) ?? 0;
    // Ombor har doim DONA bo'yicha yuritiladi.
    if (_useCubePricing &&
        _selectedMaterial != null &&
        _selectedMaterial!.supportsCubeConversion) {
      final cubeCalcMode = context.read<CubeCalcModeProvider>();
      if (cubeCalcMode.isDirect) {
        // Kiritilgan m³ ni donaga qaytarib aylantiramiz.
        return _selectedMaterial!.cubeToPiece(qtyEntered) ?? 0;
      }
      // Kiritilgan raqam allaqachon dona.
      return qtyEntered;
    }
    return qtyEntered;
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final cubeCalcMode = context.watch<CubeCalcModeProvider>();
    final terakMaterials = widget.terak == null
        ? <TerakMaterialStock>[]
        : appData.stocksForTerak(widget.terak!.id);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<Worker>(
            decoration: _shadcnInputDecoration(
              context,
              hint: AppText.t(context, 'workerLabel'),
            ),
            value: _selectedWorker,
            items: appData.workers
                .map((w) => DropdownMenuItem(value: w, child: Text(w.name)))
                .toList(),
            onChanged: (w) => setState(() => _selectedWorker = w),
            validator: (v) =>
                v == null ? AppText.t(context, 'selectWorker') : null,
          ),
          if (appData.workers.isEmpty) ...[
            const SizedBox(height: 6),
            Text(
              AppText.t(context, 'noWorkersHint'),
              style: TextStyle(
                  fontSize: 12, color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 12),
          _WorkTypeField(
            selectedType: _selectedWorkType,
            isCustom: _isCustomWorkType,
            customCtrl: _customWorkTypeCtrl,
            addToList: _addWorkTypeToList,
            showMaterialOption: widget.terak != null,
            onTypeChanged: (v) => setState(() => _selectedWorkType = v),
            onAddToListChanged: (v) => setState(() => _addWorkTypeToList = v),
          ),
          if (_selectedWorkType == 'Sartirofka' && widget.terak != null) ...[
            const SizedBox(height: 6),
            Text(
              '${AppText.t(context, 'resRemainingLabel')}: ${Formatters.number(appData.terakAvailableRes(widget.terak!.id))}',
              style: TextStyle(
                fontSize: 12,
                color: appData.terakAvailableRes(widget.terak!.id) <= 0
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).hintColor,
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (!_isMaterialSelected(context)) ...[
            TextFormField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsInputFormatter()],
              onChanged: (_) => setState(() {}),
              decoration: _shadcnInputDecoration(
                context,
                hint: "${AppText.t(context, 'amountLabel')} (so'm)",
              ),
              validator: (v) {
                if (_isMaterialSelected(context)) return null;
                if (v == null || v.isEmpty)
                  return AppText.t(context, 'enterAmount');
                if (double.tryParse(v) == null)
                  return AppText.t(context, 'enterValidNumber');
                return null;
              },
            ),
          ] else ...[
            DropdownButtonFormField<MaterialItem>(
              decoration: _shadcnInputDecoration(
                context,
                hint: AppText.t(context, 'materialTypeLabel'),
              ),
              value: _selectedMaterial,
              items: terakMaterials.map((s) {
                final m = appData.materialById(s.materialId);
                return DropdownMenuItem(
                    value: m,
                    child: Text('${m?.name ?? "?"} (${m?.unit ?? ""})'));
              }).toList(),
              onChanged: (m) => setState(() {
                _selectedMaterial = m;
                _useCubePricing = false;
              }),
              validator: (v) => _isMaterialSelected(context) && v == null
                  ? AppText.t(context, 'chooseMaterial')
                  : null,
            ),
            if (terakMaterials.isEmpty) ...[
              const SizedBox(height: 6),
              Text(
                AppText.t(context, 'noMaterialsInTerak'),
                style: TextStyle(
                    fontSize: 12, color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 12),
            if (_selectedMaterial != null &&
                _selectedMaterial!.pricingMode == PricingMode.perRow) ...[
              TextFormField(
                controller: _rowsCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: _shadcnInputDecoration(
                  context,
                  hint: AppText.t(context, 'rowsLabel'),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${AppText.t(context, 'addedToStock')} ${Formatters.number(_stockQty(context))} ${_selectedMaterial!.unit}',
                style:
                    TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
              ),
            ] else if (_selectedMaterial != null) ...[
              TextFormField(
                controller: _pieceQtyCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: _shadcnInputDecoration(
                  context,
                  hint: _useCubePricing && cubeCalcMode.isDirect
                      ? AppText.t(context, 'howManyM3Produced')
                      : '${AppText.t(context, 'howManyProduced')} ${_selectedMaterial!.unit} ${AppText.t(context, 'produced')}',
                ),
              ),
              Builder(builder: (context) {
                TerakMaterialStock? stock;
                for (final s in terakMaterials) {
                  if (s.materialId == _selectedMaterial!.id) {
                    stock = s;
                    break;
                  }
                }
                final hasCubePricing = stock?.cubeWorkerPrice != null &&
                    _selectedMaterial!.supportsCubeConversion;
                if (!hasCubePricing) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      Text(
                        '${AppText.t(context, 'dispatchUnitLabel')}:',
                        style: TextStyle(
                            fontSize: 12, color: Theme.of(context).hintColor),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SegmentedButton<bool>(
                          segments: [
                            ButtonSegment(
                              value: false,
                              label: Text(AppText.t(context, 'unitPiece')),
                            ),
                            ButtonSegment(
                              value: true,
                              label: Text(AppText.t(context, 'unitCube')),
                            ),
                          ],
                          selected: {_useCubePricing},
                          onSelectionChanged: (s) =>
                              setState(() => _useCubePricing = s.first),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              if (_useCubePricing && _selectedMaterial != null) Builder(
                builder: (context) {
                  final qty = double.tryParse(_pieceQtyCtrl.text) ?? 0;
                  if (qty <= 0) return const SizedBox();
                  final text = cubeCalcMode.isDirect
                      ? '${Formatters.number(qty)} m³ ≈ ${(_selectedMaterial!.cubeToPiece(qty) ?? 0).toStringAsFixed(1)} dona'
                      : '${Formatters.number(qty)} dona = ${(_selectedMaterial!.pieceToCube(qty) ?? 0).toStringAsFixed(4)} m³';
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      text,
                      style: TextStyle(
                          fontSize: 11.5, color: Theme.of(context).hintColor),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: const Color(0xFF2563EB).withOpacity(0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppText.t(context, 'computedPay'),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF2563EB),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    Formatters.money(_computedAmount(context)),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF2563EB),
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF334155)
                    : const Color(0xFFE2E8F0),
              ),
            ),
            title: Text(AppText.t(context, 'dateLabel'),
                style: const TextStyle(fontSize: 13)),
            subtitle: Text(
              Formatters.date(_date),
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
            ),
            trailing: const Icon(Icons.calendar_month_rounded,
                color: Color(0xFF2563EB)),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (picked != null) setState(() => _date = picked);
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              elevation: 0,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => _submit(context, appData),
            child: Text(
              AppText.t(context, 'save'),
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context, AppDataProvider appData) async {
    if (!_formKey.currentState!.validate()) return;

    final workerId = _selectedWorker?.id;

    if (workerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppText.t(context, 'selectWorker'))));
      return;
    }

    final workType = _isCustomWorkType
        ? _customWorkTypeCtrl.text.trim()
        : (_selectedWorkType ?? '');
    if (workType.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppText.t(context, 'enterWorkType'))));
      return;
    }
    if (_isCustomWorkType && _addWorkTypeToList) {
      await appData.addWorkType(workType);
    }

    if (workType == 'Sartirofka' && widget.terak != null) {
      if (appData.terakAvailableRes(widget.terak!.id) <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppText.t(context, 'noResAvailableError'))));
        return;
      }
    }

    final producesMaterial = _isMaterialSelected(context);

    if (producesMaterial && _selectedMaterial == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppText.t(context, 'chooseMaterial'))));
      return;
    }

    double? materialQty;
    double? rows;
    if (producesMaterial && _selectedMaterial != null) {
      if (_selectedMaterial!.pricingMode == PricingMode.perRow) {
        rows = double.tryParse(_rowsCtrl.text) ?? 0;
        materialQty = rows;
        if (rows <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppText.t(context, 'enterValidNumber'))));
          return;
        }
      } else {
        materialQty = _stockQty(context);
        if (materialQty <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppText.t(context, 'enterValidNumber'))));
          return;
        }
      }
    }

    await appData.addWorkEntry(
      workerId: workerId,
      workType: workType,
      amount: _computedAmount(context),
      date: _date,
      materialId: producesMaterial ? _selectedMaterial?.id : null,
      materialQty: materialQty,
      rows: rows,
      terakId: widget.terak?.id,
    );

    if (context.mounted) Navigator.pop(context);
  }
}

// =====================================================================
// GURUH ISHI (masalan: Res-terak kesish)
// =====================================================================
class _GroupWorkForm extends StatefulWidget {
  final Terak? terak;
  const _GroupWorkForm({required this.terak});

  @override
  State<_GroupWorkForm> createState() => _GroupWorkFormState();
}

class _GroupWorkFormState extends State<_GroupWorkForm> {
  final Set<String> _selectedWorkerIds = {};

  String? _selectedWorkType;
  final _customWorkTypeCtrl = TextEditingController();
  bool _addWorkTypeToList = false;

  final _countCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  bool _payFullToEach = false;

  MaterialItem? _selectedMaterial;
  final _pieceQtyCtrl = TextEditingController();
  final _rowsCtrl = TextEditingController();
  bool _useCubePricing = false;

  bool get _isCustomWorkType => _selectedWorkType == null
      ? false
      : _selectedWorkType == _otherLabel(context);

  String _otherLabel(BuildContext context) =>
      AppText.t(context, 'customWorkTypeOption');

  bool _isMaterialSelected(BuildContext context) =>
      widget.terak != null &&
      _selectedWorkType == AppText.t(context, 'materialWorkTypeOption');

  TerakMaterialStock? _stockFor(AppDataProvider appData, String materialId) {
    if (widget.terak == null) return null;
    for (final s in appData.stocksForTerak(widget.terak!.id)) {
      if (s.materialId == materialId) return s;
    }
    return null;
  }

  double _total(BuildContext context) {
    if (_isMaterialSelected(context) && _selectedMaterial != null) {
      final appData = context.read<AppDataProvider>();
      final stock = _stockFor(appData, _selectedMaterial!.id);
      if (stock == null) return 0;
      if (_selectedMaterial!.pricingMode == PricingMode.perRow) {
        final rows = double.tryParse(_rowsCtrl.text) ?? 0;
        return rows * stock.workerPrice;
      }
      final qtyEntered = double.tryParse(_pieceQtyCtrl.text) ?? 0;
      if (_useCubePricing &&
          _selectedMaterial!.supportsCubeConversion &&
          stock.cubeWorkerPrice != null) {
        final cubeCalcMode = context.read<CubeCalcModeProvider>();
        if (cubeCalcMode.isDirect) {
          // Kiritilgan raqam to'g'ridan-to'g'ri m³.
          return qtyEntered * stock.cubeWorkerPrice!;
        }
        // Kiritilgan raqam DONA - o'lchamdan kelib chiqib m³ga aylantiriladi.
        final cubeQty = _selectedMaterial!.pieceToCube(qtyEntered) ?? 0;
        return cubeQty * stock.cubeWorkerPrice!;
      }
      return qtyEntered * stock.workerPrice;
    }
    final count = double.tryParse(_countCtrl.text) ?? 0;
    final price = ThousandsInputFormatter.parse(_priceCtrl.text) ?? 0;
    return count * price;
  }

  double _perWorker(BuildContext context) {
    final total = _total(context);
    if (_payFullToEach) return total;
    return _selectedWorkerIds.isEmpty ? 0 : total / _selectedWorkerIds.length;
  }

  double _materialStockQty(BuildContext context) {
    if (_selectedMaterial == null) return 0;
    if (_selectedMaterial!.pricingMode == PricingMode.perRow) {
      return double.tryParse(_rowsCtrl.text) ?? 0;
    }
    final qtyEntered = double.tryParse(_pieceQtyCtrl.text) ?? 0;
    if (_useCubePricing &&
        _selectedMaterial != null &&
        _selectedMaterial!.supportsCubeConversion) {
      final cubeCalcMode = context.read<CubeCalcModeProvider>();
      if (cubeCalcMode.isDirect) {
        return _selectedMaterial!.cubeToPiece(qtyEntered) ?? 0;
      }
      return qtyEntered;
    }
    return qtyEntered;
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final cubeCalcMode = context.watch<CubeCalcModeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final terakMaterials = widget.terak == null
        ? <TerakMaterialStock>[]
        : appData.stocksForTerak(widget.terak!.id);
    final isMaterialSelected = _isMaterialSelected(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _WorkTypeField(
          selectedType: _selectedWorkType,
          isCustom: _isCustomWorkType,
          customCtrl: _customWorkTypeCtrl,
          addToList: _addWorkTypeToList,
          showMaterialOption: widget.terak != null,
          onTypeChanged: (v) => setState(() {
            _selectedWorkType = v;
            _selectedMaterial = null;
          }),
          onAddToListChanged: (v) => setState(() => _addWorkTypeToList = v),
        ),
        if (_selectedWorkType == 'Sartirofka' && widget.terak != null) ...[
          const SizedBox(height: 6),
          Text(
            '${AppText.t(context, 'resRemainingLabel')}: ${Formatters.number(appData.terakAvailableRes(widget.terak!.id))}',
            style: TextStyle(
              fontSize: 12,
              color: appData.terakAvailableRes(widget.terak!.id) <= 0
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).hintColor,
            ),
          ),
        ],
        const SizedBox(height: 14),
        Text(
          AppText.t(context, 'participantsLabel'),
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        if (appData.workers.isEmpty)
          Text(AppText.t(context, 'noWorkersYet'))
        else
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListView(
              shrinkWrap: true,
              children: appData.workers.map((w) {
                final selected = _selectedWorkerIds.contains(w.id);
                return CheckboxListTile(
                  value: selected,
                  dense: true,
                  activeColor: const Color(0xFF2563EB),
                  title: Text(w.name,
                      style: GoogleFonts.plusJakartaSans(fontSize: 14)),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _selectedWorkerIds.add(w.id);
                    } else {
                      _selectedWorkerIds.remove(w.id);
                    }
                  }),
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: 14),
        if (!isMaterialSelected) ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _countCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: _shadcnInputDecoration(
                    context,
                    hint: AppText.t(context, 'workCountLabel'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsInputFormatter()],
                  onChanged: (_) => setState(() {}),
                  decoration: _shadcnInputDecoration(
                    context,
                    hint: "${AppText.t(context, 'pricePerWorkLabel')} (so'm)",
                  ),
                ),
              ),
            ],
          ),
        ] else ...[
          DropdownButtonFormField<MaterialItem>(
            decoration: _shadcnInputDecoration(
              context,
              hint: AppText.t(context, 'materialTypeLabel'),
            ),
            value: _selectedMaterial,
            items: terakMaterials.map((s) {
              final m = appData.materialById(s.materialId);
              return DropdownMenuItem(
                  value: m,
                  child: Text('${m?.name ?? "?"} (${m?.unit ?? ""})'));
            }).toList(),
            onChanged: (m) => setState(() {
              _selectedMaterial = m;
              _useCubePricing = false;
            }),
          ),
          if (terakMaterials.isEmpty) ...[
            const SizedBox(height: 6),
            Text(
              AppText.t(context, 'noMaterialsInTerak'),
              style: TextStyle(
                  fontSize: 12, color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 12),
          if (_selectedMaterial != null &&
              _selectedMaterial!.pricingMode == PricingMode.perRow) ...[
            TextField(
              controller: _rowsCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: _shadcnInputDecoration(
                context,
                hint: AppText.t(context, 'rowsLabel'),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${AppText.t(context, 'addedToStock')} ${Formatters.number(_materialStockQty(context))} ${_selectedMaterial!.unit}',
              style:
                  TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
            ),
          ] else if (_selectedMaterial != null) ...[
            TextField(
              controller: _pieceQtyCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: _shadcnInputDecoration(
                context,
                hint: _useCubePricing && cubeCalcMode.isDirect
                    ? AppText.t(context, 'howManyM3Produced')
                    : '${AppText.t(context, 'howManyProduced')} ${_selectedMaterial!.unit} ${AppText.t(context, 'produced')}',
              ),
            ),
            Builder(builder: (context) {
              TerakMaterialStock? stock;
              for (final s in terakMaterials) {
                if (s.materialId == _selectedMaterial!.id) {
                  stock = s;
                  break;
                }
              }
              final hasCubePricing = stock?.cubeWorkerPrice != null &&
                  _selectedMaterial!.supportsCubeConversion;
              if (!hasCubePricing) return const SizedBox();
              return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Text(
                      '${AppText.t(context, 'dispatchUnitLabel')}:',
                      style: TextStyle(
                          fontSize: 12, color: Theme.of(context).hintColor),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SegmentedButton<bool>(
                        segments: [
                          ButtonSegment(
                            value: false,
                            label: Text(AppText.t(context, 'unitPiece')),
                          ),
                          ButtonSegment(
                            value: true,
                            label: Text(AppText.t(context, 'unitCube')),
                          ),
                        ],
                        selected: {_useCubePricing},
                        onSelectionChanged: (s) =>
                            setState(() => _useCubePricing = s.first),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (_useCubePricing && _selectedMaterial != null) Builder(
              builder: (context) {
                final qty = double.tryParse(_pieceQtyCtrl.text) ?? 0;
                if (qty <= 0) return const SizedBox();
                final text = cubeCalcMode.isDirect
                    ? '${Formatters.number(qty)} m³ ≈ ${(_selectedMaterial!.cubeToPiece(qty) ?? 0).toStringAsFixed(1)} dona'
                    : '${Formatters.number(qty)} dona = ${(_selectedMaterial!.pieceToCube(qty) ?? 0).toStringAsFixed(4)} m³';
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    text,
                    style: TextStyle(
                        fontSize: 11.5, color: Theme.of(context).hintColor),
                  ),
                );
              },
            ),
          ],
        ],
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _payFullToEach,
          activeColor: const Color(0xFF2563EB),
          title: Text(
            AppText.t(context, 'payFullToEachLabel'),
            style: GoogleFonts.plusJakartaSans(fontSize: 13),
          ),
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (v) => setState(() => _payFullToEach = v ?? false),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF97316).withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF97316).withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppText.t(context, 'totalAmount'),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFFF97316),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    Formatters.money(_total(context)),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFFF97316),
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${AppText.t(context, 'perPersonLabel')} (${_selectedWorkerIds.length} ${AppText.t(context, 'personsSuffix')})',
                    style: TextStyle(
                      color: const Color(0xFFF97316).withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    Formatters.money(_perWorker(context)),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFFF97316),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          title: Text(AppText.t(context, 'dateLabel'),
              style: const TextStyle(fontSize: 13)),
          subtitle: Text(
            Formatters.date(_date),
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
          ),
          trailing: const Icon(Icons.calendar_month_rounded,
              color: Color(0xFF2563EB)),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _date,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (picked != null) setState(() => _date = picked);
          },
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            elevation: 0,
            minimumSize: const Size(double.infinity, 52),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () async {
            final workType = _isCustomWorkType
                ? _customWorkTypeCtrl.text.trim()
                : (_selectedWorkType ?? '');

            if (_selectedWorkerIds.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(AppText.t(context, 'selectAtLeastOne'))));
              return;
            }
            if (workType.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppText.t(context, 'enterWorkType'))));
              return;
            }
            if (_isCustomWorkType && _addWorkTypeToList) {
              await appData.addWorkType(workType);
            }

            if (workType == 'Sartirofka' && widget.terak != null) {
              if (appData.terakAvailableRes(widget.terak!.id) <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(AppText.t(context, 'noResAvailableError'))));
                return;
              }
            }

            if (isMaterialSelected) {
              if (_selectedMaterial == null) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(AppText.t(context, 'chooseMaterial'))));
                return;
              }
              double? materialQty;
              double? payQty;
              double? rows;
              if (_selectedMaterial!.pricingMode == PricingMode.perRow) {
                rows = double.tryParse(_rowsCtrl.text) ?? 0;
                materialQty = rows;
                if (rows <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(AppText.t(context, 'enterValidNumber'))));
                  return;
                }
              } else {
                final qtyEntered = double.tryParse(_pieceQtyCtrl.text) ?? 0;
                if (qtyEntered <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(AppText.t(context, 'enterValidNumber'))));
                  return;
                }
                if (_useCubePricing &&
                    _selectedMaterial!.supportsCubeConversion) {
                  final cubeCalcMode = context.read<CubeCalcModeProvider>();
                  payQty = cubeCalcMode.isDirect
                      ? qtyEntered
                      : (_selectedMaterial!.pieceToCube(qtyEntered) ?? 0);
                } else {
                  payQty = qtyEntered;
                }
                materialQty = _materialStockQty(context);
              }
              await appData.addGroupWorkEntry(
                workerIds: _selectedWorkerIds.toList(),
                workType: workType,
                date: _date,
                materialId: _selectedMaterial!.id,
                materialQty: materialQty,
                payQty: payQty,
                rows: rows,
                payFullToEach: _payFullToEach,
                terakId: widget.terak?.id,
                useCubePricing: _useCubePricing,
              );
            } else {
              final count = double.tryParse(_countCtrl.text);
              final price = ThousandsInputFormatter.parse(_priceCtrl.text);
              if (count == null || count <= 0 || price == null || price <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content:
                        Text(AppText.t(context, 'enterValidWorkCountPrice'))));
                return;
              }
              await appData.addGroupWorkEntry(
                workerIds: _selectedWorkerIds.toList(),
                workType: workType,
                reysCount: count.round(),
                pricePerReys: price,
                date: _date,
                payFullToEach: _payFullToEach,
                terakId: widget.terak?.id,
              );
            }
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(
            AppText.t(context, 'save'),
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// HELPER FOR SHADCN INPUT DECORATION
// -----------------------------------------------------------------------------
InputDecoration _shadcnInputDecoration(BuildContext context,
    {required String hint}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return InputDecoration(
    labelText: hint,
    labelStyle: TextStyle(
      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
      fontSize: 13,
    ),
    filled: true,
    fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFEF4444)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/app_data_provider.dart';
import '../models/material_item.dart';
import '../utils/formatters.dart';
import '../localization/app_text.dart';

class MaterialsScreen extends StatelessWidget {
  const MaterialsScreen({super.key}); 

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppText.t(context, 'navMaterials'),
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          bottom: TabBar(
            labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13),
            unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500, fontSize: 13),
            indicatorColor: const Color(0xFF2563EB),
            indicatorWeight: 3,
            tabs: [
              Tab(text: AppText.t(context, 'tabStock')),
              Tab(text: AppText.t(context, 'tabDispatch')),
              Tab(text: AppText.t(context, 'tabOrders')),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _StockTab(),
            _DispatchTab(),
            _OrdersTab(),
          ],
        ),
      ),
    );
  }
}

// ---------------- OMBOR ----------------
class _StockTab extends StatelessWidget {
  const _StockTab();

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddMaterialDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          AppText.t(context, 'materialTypeLabel'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        itemCount: appData.materials.length,
        itemBuilder: (context, i) {
          final m = appData.materials[i];
          final progress = appData.materialGoalProgress(m.id);
          final isRow = m.pricingMode == PricingMode.perRow;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.2 : 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      m.name,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      '${Formatters.number(m.quantity)} ${m.unit}',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: const Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _InfoChip(
                      label: isRow
                          ? "${AppText.t(context, 'workerPriceChip')}: ${Formatters.money(m.workerPrice)} / ${AppText.t(context, 'rowsLabel').split(' ').last}"
                          : "${AppText.t(context, 'workerPriceChip')}: ${Formatters.money(m.workerPrice)} / ${m.unit}",
                      bg: const Color(0xFF8B5CF6).withOpacity(0.12),
                      fg: const Color(0xFF8B5CF6),
                    ),
                    _InfoChip(
                      label: m.sellingPrice != null
                          ? "${AppText.t(context, 'sellingPriceChip')}: ${Formatters.money(m.sellingPrice!)}"
                          : AppText.t(context, 'noSellingPrice'),
                      bg: const Color(0xFF10B981).withOpacity(0.12),
                      fg: const Color(0xFF10B981),
                    ),
                  ],
                ),
                if (m.goal != null) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress.toDouble(),
                      minHeight: 6,
                      backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                      color: const Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${AppText.t(context, 'goalLabel')}: ${Formatters.number(m.goal!)} ${m.unit} (${(progress * 100).toStringAsFixed(0)}%)',
                    style: GoogleFonts.plusJakartaSans(
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _openPricingDialog(context, appData, m),
                      child: Text(
                        AppText.t(context, 'pricesButton'),
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openGoalDialog(context, appData, m),
                      child: Text(
                        AppText.t(context, m.goal == null ? 'setGoal' : 'changeGoal'),
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openAddMaterialDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final unitCtrl = TextEditingController();
    final thicknessCtrl = TextEditingController();
    final widthCtrl = TextEditingController();
    final lengthCtrl = TextEditingController();
    PricingMode mode = PricingMode.perPiece;
    final appData = context.read<AppDataProvider>();

    double? volumeM3() {
      final t = double.tryParse(thicknessCtrl.text.replaceAll(',', '.'));
      final w = double.tryParse(widthCtrl.text.replaceAll(',', '.'));
      final l = double.tryParse(lengthCtrl.text.replaceAll(',', '.'));
      if (t == null || w == null || l == null || t <= 0 || w <= 0 || l <= 0) {
        return null;
      }
      return (t / 100) * (w / 100) * (l / 100);
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            AppText.t(ctx, 'newMaterialType'),
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: AppText.t(ctx, 'nameLabel'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: unitCtrl,
                  decoration: InputDecoration(
                    labelText: AppText.t(ctx, 'unitLabel'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<PricingMode>(
                  decoration: InputDecoration(
                    labelText: AppText.t(ctx, 'pricingModeLabel'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  value: mode,
                  items: [
                    DropdownMenuItem(
                        value: PricingMode.perPiece, child: Text(AppText.t(ctx, 'perPieceOption'))),
                    DropdownMenuItem(
                        value: PricingMode.perRow, child: Text(AppText.t(ctx, 'perRowOption'))),
                  ],
                  onChanged: (v) => setState(() => mode = v ?? PricingMode.perPiece),
                ),
                const SizedBox(height: 16),
                Text(
                  AppText.t(ctx, 'materialDimensionsLabel'),
                  style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  AppText.t(ctx, 'materialDimensionsHint'),
                  style: TextStyle(fontSize: 11.5, color: Theme.of(ctx).hintColor),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: thicknessCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: AppText.t(ctx, 'thicknessLabel'),
                          suffixText: 'sm',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: widthCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: AppText.t(ctx, 'widthLabel'),
                          suffixText: 'sm',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: lengthCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: AppText.t(ctx, 'lengthLabel'),
                          suffixText: 'sm',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
                if (volumeM3() != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${AppText.t(ctx, 'pieceVolumeLabel')}: ${volumeM3()!.toStringAsFixed(4)} m³',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppText.t(ctx, 'cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty || unitCtrl.text.trim().isEmpty) return;
                await appData.addMaterialType(
                  nameCtrl.text.trim(),
                  unitCtrl.text.trim(),
                  pricingMode: mode,
                  thicknessCm:
                      double.tryParse(thicknessCtrl.text.replaceAll(',', '.')),
                  widthCm: double.tryParse(widthCtrl.text.replaceAll(',', '.')),
                  lengthCm:
                      double.tryParse(lengthCtrl.text.replaceAll(',', '.')),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(AppText.t(ctx, 'add')),
            ),
          ],
        ),
      ),
    );
  }

  void _openGoalDialog(BuildContext context, AppDataProvider appData, MaterialItem m) {
    final goalCtrl = TextEditingController(text: m.goal?.toStringAsFixed(0) ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '${m.name} ${AppText.t(ctx, 'goalFor')}',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: goalCtrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: AppText.t(ctx, 'goalAmount'),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          if (m.goal != null)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: const Color(0xFFEF4444)),
              onPressed: () async {
                await appData.setMaterialGoal(m.id, null);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(AppText.t(ctx, 'delete')),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppText.t(ctx, 'cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final val = double.tryParse(goalCtrl.text);
              if (val == null) return;
              await appData.setMaterialGoal(m.id, val);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppText.t(ctx, 'save')),
          ),
        ],
      ),
    );
  }

  void _openPricingDialog(BuildContext context, AppDataProvider appData, MaterialItem m) {
    PricingMode mode = m.pricingMode;
    final workerPriceCtrl = TextEditingController(text: m.workerPrice.toStringAsFixed(0));
    final sellingPriceCtrl =
        TextEditingController(text: m.sellingPrice?.toStringAsFixed(0) ?? '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            '${m.name} - ${AppText.t(ctx, 'pricesButton')}',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<PricingMode>(
                  decoration: InputDecoration(
                    labelText: AppText.t(ctx, 'pricingModeLabel'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  value: mode,
                  items: [
                    DropdownMenuItem(
                        value: PricingMode.perPiece, child: Text(AppText.t(ctx, 'perPieceOption'))),
                    DropdownMenuItem(
                        value: PricingMode.perRow, child: Text(AppText.t(ctx, 'perRowOption'))),
                  ],
                  onChanged: (v) => setState(() => mode = v ?? PricingMode.perPiece),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: workerPriceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: mode == PricingMode.perRow
                        ? AppText.t(ctx, 'workerPriceRow')
                        : AppText.t(ctx, 'workerPriceUnit'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: sellingPriceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: AppText.t(ctx, 'sellingPriceOptional'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppText.t(ctx, 'cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                final workerPrice = double.tryParse(workerPriceCtrl.text) ?? 0;
                final sellingPrice = double.tryParse(sellingPriceCtrl.text);
                await appData.updateMaterialPricing(
                  m.id,
                  pricingMode: mode,
                  workerPrice: workerPrice,
                  sellingPrice: sellingPrice,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(AppText.t(ctx, 'save')),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  const _InfoChip({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ---------------- YUK CHIQARISH ----------------
class _DispatchTab extends StatefulWidget {
  const _DispatchTab();

  @override
  State<_DispatchTab> createState() => _DispatchTabState();
}

class _DispatchTabState extends State<_DispatchTab> {
  DateTimeRange? _range;

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    var dispatches = appData.dispatches;
    if (_range != null) {
      dispatches = dispatches
          .where((d) =>
              !d.date.isBefore(_range!.start) &&
              !d.date.isAfter(_range!.end.add(const Duration(days: 1))))
          .toList();
    }
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openDispatchSheet(context),
        icon: const Icon(Icons.local_shipping_rounded),
        label: Text(
          AppText.t(context, 'tabDispatch'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      side: BorderSide(
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    icon: const Icon(Icons.date_range_rounded, size: 18),
                    label: Text(
                      _range == null
                          ? AppText.t(context, 'filterByDate')
                          : '${Formatters.date(_range!.start)} — ${Formatters.date(_range!.end)}',
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                        fontSize: 13,
                      ),
                    ),
                    onPressed: () async {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => _range = picked);
                    },
                  ),
                ),
                if (_range != null)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => setState(() => _range = null),
                  ),
              ],
            ),
          ),
          Expanded(
            child: dispatches.isEmpty
                ? Center(
                    child: Text(
                      AppText.t(context, 'noDispatchYet'),
                      style: GoogleFonts.plusJakartaSans(
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: dispatches.length,
                    itemBuilder: (context, i) {
                      final d = dispatches[i];
                      final material = appData.materialById(d.materialId);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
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
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B82F6).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.local_shipping_rounded, color: Color(0xFF3B82F6), size: 22),
                          ),
                          title: Text(
                            '${material?.name ?? "?"} — ${Formatters.number(d.quantity)} ${material?.unit ?? ''}',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                          subtitle: Text(
                            '${d.address}\n${d.phone} • ${Formatters.date(d.date)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            ),
                          ),
                          trailing: Text(
                            Formatters.money(d.totalRevenue),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: const Color(0xFF10B981),
                            ),
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _openDispatchSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1E293B)
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddDispatchSheet(),
    );
  }
}

class _AddDispatchSheet extends StatefulWidget {
  const _AddDispatchSheet();

  @override
  State<_AddDispatchSheet> createState() => _AddDispatchSheetState();
}

class _AddDispatchSheetState extends State<_AddDispatchSheet> {
  MaterialItem? _material;
  final _qtyCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  DateTime _date = DateTime.now();

  double get _qty => double.tryParse(_qtyCtrl.text) ?? 0;
  double get _price => double.tryParse(_priceCtrl.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: StatefulBuilder(
        builder: (context, setState) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppText.t(context, 'tabDispatch'),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<MaterialItem>(
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'materialTypeLabel'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                value: _material,
                items: appData.materials
                    .map((m) => DropdownMenuItem(
                        value: m,
                        child: Text('${m.name} (${Formatters.number(m.quantity)} ${m.unit})')))
                    .toList(),
                onChanged: (m) => setState(() {
                  _material = m;
                  if (m?.sellingPrice != null) {
                    _priceCtrl.text = m!.sellingPrice!.toStringAsFixed(0);
                  }
                }),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'quantityLabel'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'sellingPriceUnit'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF10B981).withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppText.t(context, 'totalRevenueLabel'),
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF10B981),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      Formatters.money(_qty * _price),
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF10B981),
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(AppText.t(context, 'dateLabel'), style: GoogleFonts.plusJakartaSans(fontSize: 14)),
                subtitle: Text(Formatters.date(_date), style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.calendar_month_rounded),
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
              const SizedBox(height: 8),
              TextField(
                controller: _addressCtrl,
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'addressLabel'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'phoneNumber'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  if (_material == null || _qty <= 0) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(AppText.t(context, 'enterValidMaterialQty'))));
                    return;
                  }
                  final error = await appData.addDispatch(
                    materialId: _material!.id,
                    quantity: _qty,
                    date: _date,
                    address: _addressCtrl.text.trim(),
                    phone: _phoneCtrl.text.trim(),
                    unitPrice: _price,
                  );
                  if (error != null) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
                    }
                    return;
                  }
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(
                  AppText.t(context, 'save'),
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- ZAKAZLAR ----------------
class _OrdersTab extends StatefulWidget {
  const _OrdersTab();

  @override
  State<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<_OrdersTab> {
  DateTimeRange? _range;

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    var orders = appData.orders;
    if (_range != null) {
      orders = orders
          .where((o) =>
              !o.dueDate.isBefore(_range!.start) &&
              !o.dueDate.isAfter(_range!.end.add(const Duration(days: 1))))
          .toList();
    }
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddOrderSheet(context),
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: Text(
          AppText.t(context, 'addOrder'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      side: BorderSide(
                        color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    icon: const Icon(Icons.date_range_rounded, size: 18),
                    label: Text(
                      _range == null
                          ? AppText.t(context, 'filterByDate')
                          : '${Formatters.date(_range!.start)} — ${Formatters.date(_range!.end)}',
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                        fontSize: 13,
                      ),
                    ),
                    onPressed: () async {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => _range = picked);
                    },
                  ),
                ),
                if (_range != null)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => setState(() => _range = null),
                  ),
              ],
            ),
          ),
          Expanded(
            child: orders.isEmpty
                ? Center(
                    child: Text(
                      AppText.t(context, 'noOrdersYet'),
                      style: GoogleFonts.plusJakartaSans(
                        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: orders.length,
                    itemBuilder: (context, i) {
                      final o = orders[i];
                      final material = appData.materialById(o.materialId);
                      final ready = material != null && material.quantity >= o.quantity;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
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
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          leading: Icon(
                            o.isCompleted
                                ? Icons.check_circle_rounded
                                : (ready ? Icons.check_circle_outline_rounded : Icons.hourglass_bottom_rounded),
                            color: o.isCompleted
                                ? (isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8))
                                : (ready ? const Color(0xFF10B981) : const Color(0xFFF59E0B)),
                            size: 26,
                          ),
                          title: Text(
                            o.customerName,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                          subtitle: Text(
                            '${material?.name ?? ""} — ${Formatters.number(o.quantity)} ${material?.unit ?? ""}\n'
                            '${o.phone} • ${AppText.t(context, 'dueDateLabel')}: ${Formatters.date(o.dueDate)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            ),
                          ),
                          isThreeLine: true,
                          trailing: Checkbox(
                            activeColor: const Color(0xFF2563EB),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            value: o.isCompleted,
                            onChanged: (_) => appData.toggleOrderCompleted(o.id),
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

  void _openAddOrderSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1E293B)
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddOrderSheet(),
    );
  }
}

class _AddOrderSheet extends StatefulWidget {
  const _AddOrderSheet();

  @override
  State<_AddOrderSheet> createState() => _AddOrderSheetState();
}

class _AddOrderSheetState extends State<_AddOrderSheet> {
  MaterialItem? _material;
  final _qtyCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppText.t(context, 'newOrderTitle'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: AppText.t(context, 'customerName'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: AppText.t(context, 'phoneNumber'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<MaterialItem>(
              decoration: InputDecoration(
                labelText: AppText.t(context, 'materialTypeLabel'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              value: _material,
              items: appData.materials
                  .map((m) => DropdownMenuItem(value: m, child: Text('${m.name} (${m.unit})')))
                  .toList(),
              onChanged: (m) => setState(() => _material = m),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppText.t(context, 'neededQty'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppText.t(context, 'dueDateLabel'), style: GoogleFonts.plusJakartaSans(fontSize: 14)),
              subtitle: Text(Formatters.date(_dueDate), style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.calendar_month_rounded),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _dueDate = picked);
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final qty = double.tryParse(_qtyCtrl.text);
                if (_material == null || qty == null || qty <= 0 || _nameCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(AppText.t(context, 'fillAllFieldsCorrectly'))));
                  return;
                }
                await appData.add0rder(
                  materialId: _material!.id,
                  quantity: qty,
                  customerName: _nameCtrl.text.trim(),
                  phone: _phoneCtrl.text.trim(),
                  dueDate: _dueDate,
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(
                AppText.t(context, 'save'),
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
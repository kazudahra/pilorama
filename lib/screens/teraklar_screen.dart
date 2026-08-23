import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/app_data_provider.dart';
import '../providers/unit_display_provider.dart';
import '../providers/dimension_unit_provider.dart';
import '../models/terak.dart';
import '../models/material_item.dart';
import '../models/terak_material_stock.dart';
import '../models/terak_cost.dart';
import '../models/dispatch.dart';
import '../models/order_item.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/thousands_input_formatter.dart';
import '../localization/app_text.dart';

class TeraklarScreen extends StatelessWidget {
  const TeraklarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppText.t(context, 'navTeraklar'),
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
        onPressed: () => _openAddTerakSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          AppText.t(context, 'addTerak'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
      ),
      body: appData.teraks.isEmpty
          ? Center(
              child: Text(
                AppText.t(context, 'noTeraksYet'),
                style: GoogleFonts.plusJakartaSans(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              itemCount: appData.teraks.length,
              itemBuilder: (context, i) {
                final terak = appData.teraks[i];
                final profit = appData.terakProfit(terak.id);
                return Dismissible(
                  key: ValueKey(terak.id),
                  direction: DismissDirection.endToStart,
                  background: _deleteBackground(),
                  confirmDismiss: (_) async {
                    return await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                            title: Text(
                              AppText.t(ctx, 'deleteConfirmTitle'),
                              style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700),
                            ),
                            content: Text(
                              AppText.t(ctx, 'deleteTerakConfirmBody'),
                              style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(AppText.t(ctx, 'cancel')),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFEF4444),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(AppText.t(ctx, 'delete')),
                              ),
                            ],
                          ),
                        ) ??
                        false;
                  },
                  onDismissed: (_) => appData.deleteTerak(terak.id),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              TerakDetailScreen(terakId: terak.id)),
                    ),
                    onLongPress: () => _openEditTerakDialog(context, terak),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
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
                            color:
                                Colors.black.withOpacity(isDark ? 0.2 : 0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.pastelPeach.withOpacity(0.4),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.forest_outlined,
                                    color: Color(0xFFD97706), size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  terak.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    AppText.t(context, 'terakProfitLabel'),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: isDark
                                          ? const Color(0xFF94A3B8)
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    Formatters.money(profit),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: profit >= 0
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFFEF4444),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _InfoChip(
                                icon: Icons.calendar_today_rounded,
                                label: Formatters.date(terak.purchaseDate),
                                isDark: isDark,
                              ),
                              const SizedBox(width: 8),
                              _InfoChip(
                                icon: Icons.sell_outlined,
                                label: Formatters.money(terak.purchasePrice),
                                isDark: isDark,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _openAddTerakSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1E293B)
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddTerakSheet(),
    );
  }
}

class _PriceTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _PriceTag({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  const _InfoChip({required this.icon, required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 12,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}

class _MaterialTag extends StatelessWidget {
  final String name;
  final bool isDark;
  final bool muted;
  const _MaterialTag({required this.name, required this.isDark, this.muted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: muted
            ? (isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9))
            : const Color(0xFF2563EB).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        name,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: muted
              ? (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))
              : const Color(0xFF2563EB),
        ),
      ),
    );
  }
}

class _AddTerakSheet extends StatefulWidget {
  const _AddTerakSheet();

  @override
  State<_AddTerakSheet> createState() => _AddTerakSheetState();
}

class _AddTerakSheetState extends State<_AddTerakSheet> {
  late final TextEditingController _nameCtrl;
  final _priceCtrl = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final appData = context.read<AppDataProvider>();
    _nameCtrl =
        TextEditingController(text: 'Terak ${appData.teraks.length + 1}');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.read<AppDataProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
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
                  color: isDark
                      ? const Color(0xFF475569)
                      : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppText.t(context, 'newTerakTitle'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: AppText.t(context, 'terakNameLabel'),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsInputFormatter()],
              decoration: InputDecoration(
                labelText: AppText.t(context, 'purchasePriceLabel'),
                suffixText: "so'm",
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _date = picked);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFCBD5E1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppText.t(context, 'purchaseDateLabel'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.date(_date),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color:
                                isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const Icon(Icons.calendar_month_outlined, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final price = ThousandsInputFormatter.parse(_priceCtrl.text);
                if (_nameCtrl.text.trim().isEmpty ||
                    price == null ||
                    price < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content:
                          Text(AppText.t(context, 'fillAllFieldsCorrectly'))));
                  return;
                }
                await appData.addTerak(
                  name: _nameCtrl.text.trim(),
                  purchaseDate: _date,
                  purchasePrice: price,
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(
                AppText.t(context, 'save'),
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _openEditTerakDialog(BuildContext context, Terak terak) {
  final nameCtrl = TextEditingController(text: terak.name);
  final priceCtrl =
      TextEditingController(text: ThousandsInputFormatter.formatInitial(terak.purchasePrice));
  final appData = context.read<AppDataProvider>();
  DateTime date = terak.purchaseDate;

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          AppText.t(ctx, 'editTerakTitle'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: AppText.t(ctx, 'terakNameLabel'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandsInputFormatter()],
                decoration: InputDecoration(
                  labelText: AppText.t(ctx, 'purchasePriceLabel'),
                  suffixText: "so'm",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  AppText.t(ctx, 'purchaseDateLabel'),
                  style: GoogleFonts.plusJakartaSans(fontSize: 13),
                ),
                subtitle: Text(
                  Formatters.date(date),
                  style:
                      GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.calendar_month_outlined),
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
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await appData.updateTerak(
                terak.id,
                name: nameCtrl.text.trim(),
                purchasePrice:
                    ThousandsInputFormatter.parse(priceCtrl.text) ?? terak.purchasePrice,
                purchaseDate: date,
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

// =====================================================================
// TERAK TAFSILOTLARI
// =====================================================================
class TerakDetailScreen extends StatelessWidget {
  final String terakId;
  const TerakDetailScreen({super.key, required this.terakId});

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final terak = appData.terakById(terakId);
    if (terak == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox());
    }

    final profit = appData.terakProfit(terak.id);
    final resCount = appData.terakResCount(terak.id);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            terak.name,
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: AppText.t(context, 'editTerak'),
              onPressed: () => _openEditTerakDialog(context, terak),
            ),
          ],
          bottom: TabBar(
            labelStyle: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700, fontSize: 13),
            unselectedLabelStyle: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w500, fontSize: 13),
            indicatorColor: const Color(0xFF2563EB),
            indicatorWeight: 3,
            tabs: [
              Tab(text: AppText.t(context, 'tabStock')),
              Tab(text: AppText.t(context, 'tabDispatch')),
              Tab(text: AppText.t(context, 'tabOrders')),
              Tab(text: AppText.t(context, 'additionalCostsListTitle')),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: profit >= 0
                        ? [const Color(0xFF10B981), const Color(0xFF059669)]
                        : [const Color(0xFFEF4444), const Color(0xFFDC2626)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: (profit >= 0
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444))
                          .withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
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
                          AppText.t(context, 'terakProfitLabel'),
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${Formatters.number(resCount)} ${AppText.t(context, 'resUnitLabel')}',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      Formatters.money(profit),
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _TerakStockTab(terakId: terak.id),
                  _TerakDispatchTab(terakId: terak.id),
                  _TerakOrdersTab(terakId: terak.id),
                  _TerakCostsTab(terakId: terak.id),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStatRow extends StatelessWidget {
  final String label;
  final String value;
  const _HeroStatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: AppColors.heroDarkText.withOpacity(0.65),
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            color: AppColors.heroDarkText,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ---------------- MATERIALLAR (shu terak ichida) ----------------
class _TerakStockTab extends StatelessWidget {
  final String terakId;
  const _TerakStockTab({required this.terakId});

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final unitDisplay = context.watch<UnitDisplayProvider>();
    final stocks = appData.stocksForTerak(terakId);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _openAddMaterialToTerakDialog(context, appData),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          AppText.t(context, 'addMaterialToTerak'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
      ),
      body: stocks.isEmpty
          ? Center(
              child: Text(
                AppText.t(context, 'noMaterialsInTerak'),
                style: GoogleFonts.plusJakartaSans(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.15,
              ),
              itemCount: stocks.length,
              itemBuilder: (context, i) {
                final stock = stocks[i];
                final material = appData.materialById(stock.materialId);
                if (material == null) return const SizedBox();
                final isRow = material.pricingMode == PricingMode.perRow;
                final progress =
                    appData.terakMaterialGoalProgress(terakId, material.id);

                return Dismissible(
                  key: ValueKey(stock.id),
                  direction: DismissDirection.endToStart,
                  background: _deleteBackground(),
                  confirmDismiss: (_) =>
                      _confirmDelete(context, 'deleteMaterialConfirmBody'),
                  onDismissed: (_) =>
                      appData.removeMaterialFromTerak(terakId, material.id),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onLongPress: () => _openPricingDialog(
                        context, appData, terakId, stock, material),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  material.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () => _openGoalDialog(context, appData,
                                    terakId, stock, material),
                                child: Icon(
                                  stock.goal == null
                                      ? Icons.flag_outlined
                                      : Icons.flag,
                                  size: 14,
                                  color: stock.goal != null
                                      ? const Color(0xFF2563EB)
                                      : (isDark
                                          ? const Color(0xFF64748B)
                                          : const Color(0xFF94A3B8)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            Formatters.quantity(
                                material, stock.quantity, unitDisplay.mode),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 15.5,
                              color: const Color(0xFF2563EB),
                            ),
                          ),
                          if (stock.goal != null) ...[
                            const SizedBox(height: 5),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: progress.toDouble(),
                                minHeight: 4,
                                backgroundColor: isDark
                                    ? const Color(0xFF334155)
                                    : const Color(0xFFE2E8F0),
                                color: const Color(0xFF10B981),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${(progress * 100).toStringAsFixed(0)}% · ${Formatters.number(stock.goal!)} ${material.unit}',
                              style: GoogleFonts.plusJakartaSans(
                                color: isDark
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFF64748B),
                                fontSize: 9.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          const SizedBox(height: 5),
                          Wrap(
                            spacing: 5,
                            runSpacing: 4,
                            children: [
                              _PriceTag(
                                icon: Icons.engineering_outlined,
                                label: isRow
                                    ? "${Formatters.money(stock.workerPrice)}/q"
                                    : "${Formatters.money(stock.workerPrice)}/dona",
                                color: const Color(0xFFF59E0B),
                              ),
                              if (!isRow && stock.sellingPrice != null)
                                _PriceTag(
                                  icon: Icons.sell_outlined,
                                  label:
                                      "${Formatters.money(stock.sellingPrice!)}/dona",
                                  color: const Color(0xFF10B981),
                                ),
                              if (isRow && stock.sellingPrice != null)
                                _PriceTag(
                                  icon: Icons.sell_outlined,
                                  label:
                                      "${Formatters.money(stock.sellingPrice!)}/q",
                                  color: const Color(0xFF10B981),
                                ),
                              if (!isRow && stock.cubeWorkerPrice != null)
                                _PriceTag(
                                  icon: Icons.engineering_outlined,
                                  label:
                                      "${Formatters.money(stock.cubeWorkerPrice!)}/m³",
                                  color: const Color(0xFFF59E0B),
                                ),
                              if (!isRow && stock.cubePrice != null)
                                _PriceTag(
                                  icon: Icons.sell_outlined,
                                  label:
                                      "${Formatters.money(stock.cubePrice!)}/m³",
                                  color: const Color(0xFF10B981),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _openAddMaterialToTerakDialog(
      BuildContext context, AppDataProvider appData) {
    final nameCtrl = TextEditingController();
    final workerPriceCtrl = TextEditingController();
    final sellingPriceCtrl = TextEditingController();
    final cubeWorkerPriceCtrl = TextEditingController();
    final cubeSellingPriceCtrl = TextEditingController();
    final thicknessCtrl = TextEditingController();
    final widthCtrl = TextEditingController();
    final lengthCtrl = TextEditingController();
    PricingMode mode = PricingMode.perPiece;
    final dimUnit = context.read<DimensionUnitProvider>().unit;

    double? volumeM3() {
      final t = double.tryParse(thicknessCtrl.text.replaceAll(',', '.'));
      final w = double.tryParse(widthCtrl.text.replaceAll(',', '.'));
      final l = double.tryParse(lengthCtrl.text.replaceAll(',', '.'));
      if (t == null || w == null || l == null || t <= 0 || w <= 0 || l <= 0) {
        return null;
      }
      final tCm = dimUnit.unitToCm(t);
      final wCm = dimUnit.unitToCm(w);
      final lCm = dimUnit.unitToCm(l);
      return (tCm / 100) * (wCm / 100) * (lCm / 100);
    }

    double? parseCm(TextEditingController ctrl) {
      final v = double.tryParse(ctrl.text.replaceAll(',', '.'));
      return v == null ? null : dimUnit.unitToCm(v);
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            AppText.t(ctx, 'addMaterialToTerak'),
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
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<PricingMode>(
                  decoration: InputDecoration(
                    labelText: AppText.t(ctx, 'pricingModeLabel'),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  value: mode,
                  items: [
                    DropdownMenuItem(
                        value: PricingMode.perPiece,
                        child: Text(AppText.t(ctx, 'perPieceOption'))),
                    DropdownMenuItem(
                        value: PricingMode.perRow,
                        child: Text(AppText.t(ctx, 'perRowOption'))),
                  ],
                  onChanged: (v) =>
                      setState(() => mode = v ?? PricingMode.perPiece),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: workerPriceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsInputFormatter()],
                  decoration: InputDecoration(
                    labelText: mode == PricingMode.perRow
                        ? AppText.t(ctx, 'workerPricePerRow')
                        : AppText.t(ctx, 'workerPricePerPiece'),
                    suffixText: "so'm",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: sellingPriceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsInputFormatter()],
                  decoration: InputDecoration(
                    labelText: mode == PricingMode.perRow
                        ? AppText.t(ctx, 'sellingPricePerRow')
                        : AppText.t(ctx, 'sellingPricePerPiece'),
                    suffixText: "so'm",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                if (mode != PricingMode.perRow) ...[
                  const SizedBox(height: 18),
                  Container(height: 1, color: Theme.of(ctx).dividerColor),
                  const SizedBox(height: 14),
                  Text(
                    AppText.t(ctx, 'cubePricingSectionTitle'),
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppText.t(ctx, 'cubePricingSectionHint'),
                    style: TextStyle(
                        fontSize: 11.5, color: Theme.of(ctx).hintColor),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: thicknessCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: AppText.t(ctx, 'thicknessLabel'),
                            suffixText: dimUnit.suffix,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: widthCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: AppText.t(ctx, 'widthLabel'),
                            suffixText: dimUnit.suffix,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: lengthCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: AppText.t(ctx, 'lengthLabel'),
                            suffixText: dimUnit.suffix,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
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
                  const SizedBox(height: 10),
                  TextField(
                    controller: cubeWorkerPriceCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsInputFormatter()],
                    decoration: InputDecoration(
                      labelText: AppText.t(ctx, 'workerPricePerCube'),
                      suffixText: "so'm",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: cubeSellingPriceCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsInputFormatter()],
                    decoration: InputDecoration(
                      labelText: AppText.t(ctx, 'sellingPricePerCube'),
                      suffixText: "so'm",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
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
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final unit = mode == PricingMode.perRow ? 'qator' : 'dona';
                final workerPrice =
                    ThousandsInputFormatter.parse(workerPriceCtrl.text) ?? 0;
                final sellingPrice =
                    ThousandsInputFormatter.parse(sellingPriceCtrl.text);
                final cubeWorkerPrice = mode == PricingMode.perRow
                    ? null
                    : ThousandsInputFormatter.parse(cubeWorkerPriceCtrl.text);
                final cubePrice = mode == PricingMode.perRow
                    ? null
                    : ThousandsInputFormatter.parse(cubeSellingPriceCtrl.text);
                await appData.addMaterialTypeEverywhere(
                  name: nameCtrl.text.trim(),
                  unit: unit,
                  pricingMode: mode,
                  workerPrice: workerPrice,
                  sellingPrice: sellingPrice,
                  cubeWorkerPrice: cubeWorkerPrice,
                  cubePrice: cubePrice,
                  thicknessCm:
                      mode == PricingMode.perRow ? null : parseCm(thicknessCtrl),
                  widthCm: mode == PricingMode.perRow ? null : parseCm(widthCtrl),
                  lengthCm:
                      mode == PricingMode.perRow ? null : parseCm(lengthCtrl),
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

  void _openGoalDialog(BuildContext context, AppDataProvider appData,
      String terakId, TerakMaterialStock stock, MaterialItem material) {
    final goalCtrl =
        TextEditingController(text: stock.goal?.toStringAsFixed(0) ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '${material.name} ${AppText.t(ctx, 'goalFor')}',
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
          if (stock.goal != null)
            TextButton(
              onPressed: () async {
                await appData.setTerakMaterialGoal(terakId, material.id, null);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(AppText.t(ctx, 'delete'),
                  style: const TextStyle(color: Color(0xFFEF4444))),
            ),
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
              final val = double.tryParse(goalCtrl.text);
              if (val == null) return;
              await appData.setTerakMaterialGoal(terakId, material.id, val);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppText.t(ctx, 'save')),
          ),
        ],
      ),
    );
  }

  void _openPricingDialog(BuildContext context, AppDataProvider appData,
      String terakId, TerakMaterialStock stock, MaterialItem m) {
    PricingMode mode =
        m.pricingMode == PricingMode.perRow ? PricingMode.perRow : PricingMode.perPiece;
    final dimUnit = context.read<DimensionUnitProvider>().unit;
    final nameCtrl = TextEditingController(text: m.name);
    final workerPriceCtrl = TextEditingController(
        text: ThousandsInputFormatter.formatInitial(stock.workerPrice));
    final sellingPriceCtrl = TextEditingController(
        text: stock.sellingPrice != null
            ? ThousandsInputFormatter.formatInitial(stock.sellingPrice!)
            : '');
    final cubeWorkerPriceCtrl = TextEditingController(
        text: stock.cubeWorkerPrice != null
            ? ThousandsInputFormatter.formatInitial(stock.cubeWorkerPrice!)
            : '');
    final cubeSellingPriceCtrl = TextEditingController(
        text: stock.cubePrice != null
            ? ThousandsInputFormatter.formatInitial(stock.cubePrice!)
            : '');
    final thicknessCtrl = TextEditingController(
        text: m.thicknessCm != null
            ? Formatters.number(dimUnit.cmToUnit(m.thicknessCm!))
            : '');
    final widthCtrl = TextEditingController(
        text: m.widthCm != null
            ? Formatters.number(dimUnit.cmToUnit(m.widthCm!))
            : '');
    final lengthCtrl = TextEditingController(
        text: m.lengthCm != null
            ? Formatters.number(dimUnit.cmToUnit(m.lengthCm!))
            : '');

    double? volumeM3() {
      final t = double.tryParse(thicknessCtrl.text.replaceAll(',', '.'));
      final w = double.tryParse(widthCtrl.text.replaceAll(',', '.'));
      final l = double.tryParse(lengthCtrl.text.replaceAll(',', '.'));
      if (t == null || w == null || l == null || t <= 0 || w <= 0 || l <= 0) {
        return null;
      }
      final tCm = dimUnit.unitToCm(t);
      final wCm = dimUnit.unitToCm(w);
      final lCm = dimUnit.unitToCm(l);
      return (tCm / 100) * (wCm / 100) * (lCm / 100);
    }

    double? parseCm(TextEditingController ctrl) {
      final v = double.tryParse(ctrl.text.replaceAll(',', '.'));
      return v == null ? null : dimUnit.unitToCm(v);
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            m.name,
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
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<PricingMode>(
                  decoration: InputDecoration(
                    labelText: AppText.t(ctx, 'pricingModeLabel'),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  value: mode,
                  items: [
                    DropdownMenuItem(
                        value: PricingMode.perPiece,
                        child: Text(AppText.t(ctx, 'perPieceOption'))),
                    DropdownMenuItem(
                        value: PricingMode.perRow,
                        child: Text(AppText.t(ctx, 'perRowOption'))),
                  ],
                  onChanged: (v) =>
                      setState(() => mode = v ?? PricingMode.perPiece),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: workerPriceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsInputFormatter()],
                  decoration: InputDecoration(
                    labelText: mode == PricingMode.perRow
                        ? AppText.t(ctx, 'workerPricePerRow')
                        : AppText.t(ctx, 'workerPricePerPiece'),
                    suffixText: "so'm",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: sellingPriceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsInputFormatter()],
                  decoration: InputDecoration(
                    labelText: mode == PricingMode.perRow
                        ? AppText.t(ctx, 'sellingPricePerRow')
                        : AppText.t(ctx, 'sellingPricePerPiece'),
                    suffixText: "so'm",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                if (mode != PricingMode.perRow) ...[
                  const SizedBox(height: 18),
                  Container(height: 1, color: Theme.of(ctx).dividerColor),
                  const SizedBox(height: 14),
                  Text(
                    AppText.t(ctx, 'cubePricingSectionTitle'),
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppText.t(ctx, 'cubePricingSectionHint'),
                    style: TextStyle(
                        fontSize: 11.5, color: Theme.of(ctx).hintColor),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: thicknessCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: AppText.t(ctx, 'thicknessLabel'),
                            suffixText: dimUnit.suffix,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: widthCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: AppText.t(ctx, 'widthLabel'),
                            suffixText: dimUnit.suffix,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: lengthCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: AppText.t(ctx, 'lengthLabel'),
                            suffixText: dimUnit.suffix,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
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
                  const SizedBox(height: 10),
                  TextField(
                    controller: cubeWorkerPriceCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsInputFormatter()],
                    decoration: InputDecoration(
                      labelText: AppText.t(ctx, 'workerPricePerCube'),
                      suffixText: "so'm",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: cubeSellingPriceCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsInputFormatter()],
                    decoration: InputDecoration(
                      labelText: AppText.t(ctx, 'sellingPricePerCube'),
                      suffixText: "so'm",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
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
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final unit = mode == PricingMode.perRow ? 'qator' : 'dona';
                final workerPrice =
                    ThousandsInputFormatter.parse(workerPriceCtrl.text) ?? 0;
                final sellingPrice =
                    ThousandsInputFormatter.parse(sellingPriceCtrl.text);
                final cubeWorkerPrice = mode == PricingMode.perRow
                    ? null
                    : ThousandsInputFormatter.parse(cubeWorkerPriceCtrl.text);
                final cubePrice = mode == PricingMode.perRow
                    ? null
                    : ThousandsInputFormatter.parse(cubeSellingPriceCtrl.text);
                await appData.updateMaterialNameUnit(
                  m.id,
                  name: nameCtrl.text.trim(),
                  unit: unit,
                );
                await appData.updateMaterialDimensions(
                  m.id,
                  thicknessCm:
                      mode == PricingMode.perRow ? null : parseCm(thicknessCtrl),
                  widthCm: mode == PricingMode.perRow ? null : parseCm(widthCtrl),
                  lengthCm:
                      mode == PricingMode.perRow ? null : parseCm(lengthCtrl),
                );
                await appData.updateTerakMaterialPricing(
                  terakId,
                  m.id,
                  pricingMode: mode,
                  workerPrice: workerPrice,
                  sellingPrice: sellingPrice,
                  cubeWorkerPrice: cubeWorkerPrice,
                  cubePrice: cubePrice,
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

Widget _deleteBackground() => Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.delete_outline_rounded,
          color: Colors.white, size: 24),
    );

Future<bool> _confirmDelete(BuildContext context, String bodyKey) async {
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            AppText.t(ctx, 'deleteConfirmTitle'),
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          content: Text(
            AppText.t(ctx, bodyKey),
            style: GoogleFonts.plusJakartaSans(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(AppText.t(ctx, 'cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(AppText.t(ctx, 'delete')),
            ),
          ],
        ),
      ) ??
      false;
}

// ---------------- YUK CHIQARISH (shu terakdan) ----------------
class _TerakDispatchTab extends StatelessWidget {
  final String terakId;
  const _TerakDispatchTab({required this.terakId});

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final unitDisplay = context.watch<UnitDisplayProvider>();
    final dispatches = appData.dispatchesForTerak(terakId);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _openDispatchSheet(context, null),
        icon: const Icon(Icons.local_shipping_outlined),
        label: Text(
          AppText.t(context, 'tabDispatch'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
      ),
      body: dispatches.isEmpty
          ? Center(
              child: Text(
                AppText.t(context, 'noDispatchYet'),
                style: GoogleFonts.plusJakartaSans(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              itemCount: dispatches.length,
              itemBuilder: (context, i) {
                final d = dispatches[i];
                final material = appData.materialById(d.materialId);

                return Dismissible(
                  key: ValueKey(d.id),
                  direction: DismissDirection.endToStart,
                  background: _deleteBackground(),
                  confirmDismiss: (_) =>
                      _confirmDelete(context, 'deleteCostConfirmBody'),
                  onDismissed: (_) => appData.deleteDispatch(d.id),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB).withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.local_shipping_outlined,
                            color: Color(0xFF2563EB), size: 20),
                      ),
                      title: Text(
                        '${material?.name ?? "?"} — ${Formatters.quantity(material, d.quantity, unitDisplay.mode)}',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color:
                              isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${d.name}\n${d.address}\n${d.phone} • ${Formatters.date(d.date)}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                      trailing: Text(
                        Formatters.money(d.totalRevenue),
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: const Color(0xFF10B981),
                        ),
                      ),
                      isThreeLine: true,
                      onLongPress: () => _openDispatchSheet(context, d),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _openDispatchSheet(BuildContext context, Dispatch? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1E293B)
          : Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _AddDispatchSheet(terakId: terakId, existing: existing),
    );
  }
}

class _AddDispatchSheet extends StatefulWidget {
  final String terakId;
  final Dispatch? existing;
  const _AddDispatchSheet({required this.terakId, this.existing});

  @override
  State<_AddDispatchSheet> createState() => _AddDispatchSheetState();
}

class _AddDispatchSheetState extends State<_AddDispatchSheet> {
  MaterialItem? _material;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _priceCtrl;
  DateTime _date = DateTime.now();
  bool _inputInCube = false;

  double get _qtyEntered => double.tryParse(_qtyCtrl.text) ?? 0;
  double get _price => ThousandsInputFormatter.parse(_priceCtrl.text) ?? 0;

  /// Saqlash va ombordan ayirish uchun - doim dona (piece) asosida,
  /// foydalanuvchi kubda kiritgan bo'lsa ham.
  double get _qtyInPieces {
    if (_inputInCube && _material != null && _material!.supportsCubeConversion) {
      return _material!.cubeToPiece(_qtyEntered) ?? 0;
    }
    return _qtyEntered;
  }

  /// Umumiy summa - kiritilgan miqdor (joriy birlikda: dona yoki kub) va
  /// SHU birlikning haqiqiy narxi asosida. Kub tanlanganda kub narxi
  /// (agar terakda belgilangan bo'lsa) ishlatiladi - dona narxidan hosila
  /// qilib taxminiy hisoblanmaydi.
  double get _totalRevenue => _qtyEntered * _price;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _qtyCtrl =
        TextEditingController(text: e?.quantity.toStringAsFixed(0) ?? '');
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _addressCtrl = TextEditingController(text: e?.address ?? '');
    _phoneCtrl = TextEditingController(text: e?.phone ?? '');
    _priceCtrl =
        TextEditingController(text: e != null ? ThousandsInputFormatter.formatInitial(e.unitPrice) : '');
    if (e != null) _date = e.date;
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isEdit && _material == null) {
      _material = appData.materialById(widget.existing!.materialId);
    }
    final availableStocks = appData
        .stocksForTerak(widget.terakId)
        .where((s) =>
            s.quantity > 0 ||
            (_isEdit && s.materialId == widget.existing?.materialId))
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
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
                  color: isDark
                      ? const Color(0xFF475569)
                      : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppText.t(context, _isEdit ? 'editDispatchTitle' : 'tabDispatch'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<MaterialItem>(
              decoration: InputDecoration(
                labelText: AppText.t(context, 'materialTypeLabel'),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              value: _material,
              items: availableStocks.map((s) {
                final m = appData.materialById(s.materialId);
                final cubeInfo = m != null && m.supportsCubeConversion
                    ? ' / ${Formatters.number(m.pieceToCube(s.quantity)!)} m³'
                    : '';
                return DropdownMenuItem(
                  value: m,
                  child: Text(
                      '${m?.name ?? "?"} (bor: ${Formatters.number(s.quantity)} ${m?.unit ?? ""}$cubeInfo)'),
                );
              }).toList(),
              onChanged: _isEdit
                  ? null
                  : (m) => setState(() {
                        _material = m;
                        if (m == null || !m.supportsCubeConversion) {
                          _inputInCube = false;
                        }
                        if (m != null) {
                          final matchingStock = appData
                              .stocksForTerak(widget.terakId)
                              .firstWhere((s) => s.materialId == m.id);
                          if (matchingStock.sellingPrice != null) {
                            _priceCtrl.text =
                                ThousandsInputFormatter.formatInitial(matchingStock.sellingPrice!);
                          }
                        }
                      }),
            ),
            if (availableStocks.isEmpty) ...[
              const SizedBox(height: 6),
              Text(
                AppText.t(context, 'noMaterialsInTerak'),
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12, color: const Color(0xFFEF4444)),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _qtyCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: AppText.t(context, 'quantityLabel'),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            if (_material != null && _material!.supportsCubeConversion) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${AppText.t(context, 'dispatchUnitLabel')}:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                    ),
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
                      selected: {_inputInCube},
                      onSelectionChanged: (s) => setState(() {
                        _inputInCube = s.first;
                        if (_material == null) return;
                        final matchingStock = appData
                            .stocksForTerak(widget.terakId)
                            .firstWhere((st) => st.materialId == _material!.id);
                        if (_inputInCube) {
                          if (matchingStock.cubePrice != null) {
                            _priceCtrl.text =
                                ThousandsInputFormatter.formatInitial(matchingStock.cubePrice!);
                          }
                        } else if (matchingStock.sellingPrice != null) {
                          _priceCtrl.text =
                              ThousandsInputFormatter.formatInitial(matchingStock.sellingPrice!);
                        }
                      }),
                    ),
                  ),
                ],
              ),
              if (_inputInCube &&
                  _material != null &&
                  appData
                          .stocksForTerak(widget.terakId)
                          .firstWhere((st) => st.materialId == _material!.id)
                          .cubePrice ==
                      null) ...[
                const SizedBox(height: 6),
                Text(
                  AppText.t(context, 'noCubePriceSetWarning'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
              ],
              if (_qtyEntered > 0) ...[
                const SizedBox(height: 6),
                Text(
                  _inputInCube
                      ? '= ${Formatters.number(_qtyInPieces)} ${_material!.unit}'
                      : '= ${Formatters.number(_material!.pieceToCube(_qtyEntered) ?? 0)} m³',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2563EB),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsInputFormatter()],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: AppText.t(
                    context, _inputInCube ? 'cubePriceUnit' : 'sellingPriceUnit'),
                suffixText: "so'm",
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: const Color(0xFF10B981).withOpacity(0.2)),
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
                    Formatters.money(_totalRevenue),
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
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100));
                if (picked != null) setState(() => _date = picked);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFCBD5E1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppText.t(context, 'dateLabel'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.date(_date),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color:
                                isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const Icon(Icons.calendar_month_outlined, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: AppText.t(context, 'recipientNameLabel'),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressCtrl,
              decoration: InputDecoration(
                labelText: AppText.t(context, 'addressLabel'),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: AppText.t(context, 'phoneNumber'),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                if (_material == null || _qtyInPieces <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content:
                          Text(AppText.t(context, 'enterValidMaterialQty'))));
                  return;
                }
                if (_nameCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(AppText.t(context, 'enterYourName'))));
                  return;
                }
                // Har doim dona bo'yicha saqlaymiz, lekin narxni shunday
                // hosil qilamizki (dona * narx = umumiy summa) - kub
                // narxidan hisoblangan haqiqiy summa har yerda to'g'ri
                // ko'rinsin (hisobotlar quantity*unitPrice bo'yicha ishlaydi).
                final equivalentUnitPrice =
                    _qtyInPieces > 0 ? _totalRevenue / _qtyInPieces : 0.0;
                String? error;
                if (_isEdit) {
                  error = await appData.updateDispatch(
                    widget.existing!.id,
                    quantity: _qtyInPieces,
                    date: _date,
                    name: _nameCtrl.text.trim(),
                    address: _addressCtrl.text.trim(),
                    phone: _phoneCtrl.text.trim(),
                    unitPrice: equivalentUnitPrice,
                  );
                } else {
                  error = await appData.addDispatch(
                    terakId: widget.terakId,
                    materialId: _material!.id,
                    quantity: _qtyInPieces,
                    date: _date,
                    name: _nameCtrl.text.trim(),
                    address: _addressCtrl.text.trim(),
                    phone: _phoneCtrl.text.trim(),
                    unitPrice: equivalentUnitPrice,
                  );
                }
                if (error != null) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(error)));
                  }
                  return;
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(
                AppText.t(context, 'save'),
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- ZAKAZLAR (shu terak uchun) ----------------
class _TerakOrdersTab extends StatelessWidget {
  final String terakId;
  const _TerakOrdersTab({required this.terakId});

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final unitDisplay = context.watch<UnitDisplayProvider>();
    final orders = appData.ordersForTerak(terakId);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _openOrderSheet(context, null),
        icon: const Icon(Icons.add_shopping_cart_outlined),
        label: Text(
          AppText.t(context, 'addOrder'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
      ),
      body: orders.isEmpty
          ? Center(
              child: Text(
                AppText.t(context, 'noOrdersYet'),
                style: GoogleFonts.plusJakartaSans(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              itemCount: orders.length,
              itemBuilder: (context, i) {
                final o = orders[i];
                final material = appData.materialById(o.materialId);
                final ready = appData.terakMaterialQty(terakId, o.materialId) >=
                    o.quantity;

                return Dismissible(
                  key: ValueKey(o.id),
                  direction: DismissDirection.endToStart,
                  background: _deleteBackground(),
                  confirmDismiss: (_) =>
                      _confirmDelete(context, 'deleteCostConfirmBody'),
                  onDismissed: (_) => appData.deleteOrder(o.id),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: Icon(
                        o.isCompleted
                            ? Icons.check_circle
                            : (ready
                                ? Icons.check_circle_outline
                                : Icons.hourglass_bottom),
                        color: o.isCompleted
                            ? const Color(0xFF94A3B8)
                            : (ready
                                ? const Color(0xFF10B981)
                                : const Color(0xFFF59E0B)),
                        size: 26,
                      ),
                      title: Text(
                        o.customerName,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color:
                              isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${material?.name ?? ""} — ${Formatters.quantity(material, o.quantity, unitDisplay.mode)}\n'
                          '${o.phone}${o.address.isNotEmpty ? " • ${o.address}" : ""}\n'
                          '${AppText.t(context, 'dueDateLabel')}: ${Formatters.date(o.dueDate)}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                      isThreeLine: true,
                      trailing: Checkbox(
                        activeColor: const Color(0xFF2563EB),
                        value: o.isCompleted,
                        onChanged: (_) => appData.toggleOrderCompleted(o.id),
                      ),
                      onLongPress: () => _openOrderSheet(context, o),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _openOrderSheet(BuildContext context, OrderItem? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1E293B)
          : Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _AddOrderSheet(terakId: terakId, existing: existing),
    );
  }
}

class _AddOrderSheet extends StatefulWidget {
  final String terakId;
  final OrderItem? existing;
  const _AddOrderSheet({required this.terakId, this.existing});

  @override
  State<_AddOrderSheet> createState() => _AddOrderSheetState();
}

class _AddOrderSheetState extends State<_AddOrderSheet> {
  MaterialItem? _material;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late DateTime _dueDate;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _qtyCtrl =
        TextEditingController(text: e?.quantity.toStringAsFixed(0) ?? '');
    _nameCtrl = TextEditingController(text: e?.customerName ?? '');
    _phoneCtrl = TextEditingController(text: e?.phone ?? '');
    _addressCtrl = TextEditingController(text: e?.address ?? '');
    _dueDate = e?.dueDate ?? DateTime.now().add(const Duration(days: 7));
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isEdit && _material == null) {
      _material = appData.materialById(widget.existing!.materialId);
    }
    final stocks = appData.stocksForTerak(widget.terakId);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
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
                    color: isDark
                        ? const Color(0xFF475569)
                        : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppText.t(
                    context, _isEdit ? 'editOrderTitle' : 'newOrderTitle'),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'customerName'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'phoneNumber'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _addressCtrl,
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'addressLabel'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<MaterialItem>(
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'materialTypeLabel'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                value: _material,
                items: stocks.map((s) {
                  final m = appData.materialById(s.materialId);
                  return DropdownMenuItem(
                      value: m,
                      child: Text('${m?.name ?? "?"} (${m?.unit ?? ""})'));
                }).toList(),
                onChanged: (m) => setState(() => _material = m),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'neededQty'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                      context: context,
                      initialDate: _dueDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100));
                  if (picked != null) setState(() => _dueDate = picked);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppText.t(context, 'dueDateLabel'),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Formatters.date(_dueDate),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      const Icon(Icons.calendar_month_outlined, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  final qty = double.tryParse(_qtyCtrl.text);
                  if (_material == null ||
                      qty == null ||
                      qty <= 0 ||
                      _nameCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(
                            AppText.t(context, 'fillAllFieldsCorrectly'))));
                    return;
                  }
                  if (_isEdit) {
                    await appData.updateOrder(
                      widget.existing!.id,
                      materialId: _material!.id,
                      quantity: qty,
                      customerName: _nameCtrl.text.trim(),
                      phone: _phoneCtrl.text.trim(),
                      address: _addressCtrl.text.trim(),
                      dueDate: _dueDate,
                    );
                  } else {
                    await appData.addOrder(
                      terakId: widget.terakId,
                      materialId: _material!.id,
                      quantity: qty,
                      customerName: _nameCtrl.text.trim(),
                      phone: _phoneCtrl.text.trim(),
                      address: _addressCtrl.text.trim(),
                      dueDate: _dueDate,
                    );
                  }
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(
                  AppText.t(context, 'save'),
                  style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- XARAJATLAR (shu terak uchun) ----------------
class _TerakCostsTab extends StatelessWidget {
  final String terakId;
  const _TerakCostsTab({required this.terakId});

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final costs = appData.terakCostsFor(terakId);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => openAddOrEditTerakCostSheet(context, terakId, null),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          AppText.t(context, 'addCost'),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
      ),
      body: costs.isEmpty
          ? Center(
              child: Text(
                AppText.t(context, 'noAdditionalCostsYet'),
                style: GoogleFonts.plusJakartaSans(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              itemCount: costs.length,
              itemBuilder: (context, i) => CostListTile(cost: costs[i]),
            ),
    );
  }
}

/// Xarajat qatori - bosh sahifada ham, terak sahifasida ham ishlatiladi.
class CostListTile extends StatelessWidget {
  final TerakCost cost;
  final String? terakName;
  const CostListTile({super.key, required this.cost, this.terakName});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dismissible(
      key: ValueKey(cost.id),
      direction: DismissDirection.endToStart,
      background: _deleteBackground(),
      confirmDismiss: (_) => _confirmDelete(context, 'deleteCostConfirmBody'),
      onDismissed: (_) =>
          context.read<AppDataProvider>().deleteTerakCost(cost.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.receipt_long_outlined,
                color: Color(0xFFEF4444), size: 20),
          ),
          title: Text(
            cost.type,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          subtitle: Text(
            terakName != null
                ? '$terakName • ${Formatters.date(cost.date)}'
                : Formatters.date(cost.date),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
          trailing: Text(
            Formatters.money(cost.amount),
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: const Color(0xFFEF4444),
            ),
          ),
          onLongPress: () =>
              openAddOrEditTerakCostSheet(context, cost.terakId, cost),
        ),
      ),
    );
  }
}

/// Xarajat qo'shish/tahrirlash oynasi. `existing` null bo'lsa - yangi
/// xarajat, aks holda tahrirlash rejimi.
void openAddOrEditTerakCostSheet(
    BuildContext context, String terakId, TerakCost? existing) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1E293B)
        : Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _AddTerakCostSheet(terakId: terakId, existing: existing),
  );
}

class _AddTerakCostSheet extends StatefulWidget {
  final String terakId;
  final TerakCost? existing;
  const _AddTerakCostSheet({required this.terakId, this.existing});

  @override
  State<_AddTerakCostSheet> createState() => _AddTerakCostSheetState();
}

class _AddTerakCostSheetState extends State<_AddTerakCostSheet> {
  String? _selectedType;
  late final TextEditingController _customTypeCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _reysCountCtrl;
  late final TextEditingController _pricePerReysCtrl;
  late DateTime _date;

  bool get _isEdit => widget.existing != null;

  double get _resTotal {
    final count = double.tryParse(_reysCountCtrl.text) ?? 0;
    final price = ThousandsInputFormatter.parse(_pricePerReysCtrl.text) ?? 0;
    return count * price;
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _customTypeCtrl = TextEditingController();
    _amountCtrl =
        TextEditingController(text: e != null ? ThousandsInputFormatter.formatInitial(e.amount) : '');
    _reysCountCtrl =
        TextEditingController(text: e?.reysCount?.toStringAsFixed(0) ?? '');
    _pricePerReysCtrl =
        TextEditingController(text: e?.pricePerReys != null ? ThousandsInputFormatter.formatInitial(e!.pricePerReys!) : '');
    _date = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _customTypeCtrl.dispose();
    _amountCtrl.dispose();
    _reysCountCtrl.dispose();
    _pricePerReysCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appData = context.read<AppDataProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final transportLabel = AppText.t(context, 'costTypeTransport');
    final resLabel = AppText.t(context, 'costTypeResDelivery');
    final otherLabel = AppText.t(context, 'customExpense');
    final types = [transportLabel, resLabel, otherLabel];

    if (_selectedType == null && widget.existing != null) {
      final e = widget.existing!;
      if (e.reysCount != null) {
        _selectedType = resLabel;
      } else if (e.type == transportLabel) {
        _selectedType = transportLabel;
      } else {
        _selectedType = otherLabel;
        _customTypeCtrl.text = e.type;
      }
    }

    final isCustom = _selectedType == otherLabel;
    final isResDelivery = _selectedType == resLabel;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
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
                  color: isDark
                      ? const Color(0xFF475569)
                      : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppText.t(context, _isEdit ? 'editCostTitle' : 'addCost'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: AppText.t(context, 'expenseType'),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              value: _selectedType,
              items: types
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedType = v),
            ),
            if (isCustom) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _customTypeCtrl,
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'customExpenseLabel'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (isResDelivery) ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _reysCountCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: AppText.t(context, 'reysCountLabel'),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _pricePerReysCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [ThousandsInputFormatter()],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: AppText.t(context, 'pricePerReysLabel'),
                        suffixText: "so'm",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: const Color(0xFFEF4444).withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppText.t(context, 'totalAmount'),
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFFEF4444),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      Formatters.money(_resTotal),
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFFEF4444),
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ] else
              TextField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandsInputFormatter()],
                decoration: InputDecoration(
                  labelText: AppText.t(context, 'amountLabel'),
                  suffixText: "so'm",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _date = picked);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFCBD5E1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppText.t(context, 'dateLabel'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.date(_date),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color:
                                isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const Icon(Icons.calendar_month_outlined, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final type =
                    isCustom ? _customTypeCtrl.text.trim() : _selectedType;
                final amount = isResDelivery
                    ? _resTotal
                    : (ThousandsInputFormatter.parse(_amountCtrl.text) ?? 0);
                if (type == null || type.isEmpty || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content:
                          Text(AppText.t(context, 'fillAllFieldsCorrectly'))));
                  return;
                }
                final reysCount = isResDelivery
                    ? (double.tryParse(_reysCountCtrl.text) ?? 0)
                    : null;
                final pricePerReys = isResDelivery
                    ? (ThousandsInputFormatter.parse(_pricePerReysCtrl.text) ?? 0)
                    : null;

                if (_isEdit) {
                  await appData.updateTerakCost(
                    widget.existing!.id,
                    type: type,
                    amount: amount,
                    date: _date,
                    reysCount: reysCount,
                    pricePerReys: pricePerReys,
                  );
                } else {
                  await appData.addTerakCost(
                    terakId: widget.terakId,
                    type: type,
                    amount: amount,
                    date: _date,
                    reysCount: reysCount,
                    pricePerReys: pricePerReys,
                  );
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(
                AppText.t(context, 'save'),
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

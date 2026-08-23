import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/app_data_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/unit_display_provider.dart';
import '../models/terak.dart';
import '../models/terak_cost.dart';
import '../models/material_item.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../localization/app_text.dart';
import '../widgets/settings_sheet.dart';
import 'teraklar_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Terak? _selectedTerak;

  @override
  Widget build(BuildContext context) {
    final appData = context.watch<AppDataProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final unitDisplay = context.watch<UnitDisplayProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // agar tanlangan terak o'chirilgan bo'lsa - tanlovni bekor qilamiz
    if (_selectedTerak != null &&
        appData.terakById(_selectedTerak!.id) == null) {
      _selectedTerak = null;
    }

    // "Barchasi" degan variant endi yo'q - har doim bitta terak tanlangan
    // bo'lishi kerak. Hali tanlanmagan bo'lsa - eng oxirgi (yangi) terak
    // avtomatik tanlanadi.
    final Terak? effectiveTerak = _selectedTerak ??
        (appData.teraks.isNotEmpty ? appData.teraks.first : null);

    if (effectiveTerak == null) {
      return _buildEmptyState(context, themeProvider, isDark);
    }

    final terakId = effectiveTerak.id;

    final netProfit = appData.terakProfit(terakId);
    final expensesValue = appData.terakTotalCost(terakId);
    final laborValue = appData.terakWorkersBalance(terakId);
    final materialPotentialValue = appData.terakMaterialsValue(terakId);
    final dispatchRevenueValue = appData.terakDispatchRevenue(terakId);

    final materialRows = appData
        .stocksForTerak(terakId)
        .map((s) => (appData.materialById(s.materialId), s.quantity))
        .where((e) => e.$1 != null)
        .map((e) => (e.$1!, e.$2))
        .toList();

    final costList = appData.terakCostsFor(terakId);
    final attentionOrders = appData.attentionOrdersFor(terakId);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppText.t(context, 'appTitle'),
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            tooltip: themeProvider.isDark ? 'Light' : 'Dark',
            icon: Icon(themeProvider.isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            onPressed: () => themeProvider.toggle(),
          ),
          IconButton(
            tooltip: AppText.t(context, 'settingsTitle'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => showSettingsSheet(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => appData.loadAll(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // Terak Selector Dropdown
            _TerakSelector(
              teraks: appData.teraks,
              selected: effectiveTerak,
              onChanged: (t) => setState(() => _selectedTerak = t),
            ),
            const SizedBox(height: 14),

            // Hero Net Profit Card
            _ProfitHeroCard(profit: netProfit),
            const SizedBox(height: 14),

            // Stats Grid - Row 1
            Row(
              children: [
                Expanded(
                  child: _StatPill(
                    label: AppText.t(context, 'terakCostsLabel'),
                    value: Formatters.money(expensesValue),
                    bg: const Color(0xFF10B981),
                    fg: const Color(0xFF10B981),
                    icon: Icons.forest_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatPill(
                    label: AppText.t(context, 'workersBalance'),
                    value: Formatters.money(laborValue),
                    bg: const Color(0xFF8B5CF6),
                    fg: const Color(0xFF8B5CF6),
                    icon: Icons.groups_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Stats Grid - Row 2
            Row(
              children: [
                Expanded(
                  child: _StatPill(
                    label: AppText.t(context, 'dispatchRevenueLabel'),
                    value: Formatters.money(dispatchRevenueValue),
                    bg: const Color(0xFFEC4899),
                    fg: const Color(0xFFEC4899),
                    icon: Icons.local_shipping_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatPill(
                    label: AppText.t(context, 'materialPotentialValueLabel'),
                    value: Formatters.money(materialPotentialValue),
                    bg: const Color(0xFFF97316),
                    fg: const Color(0xFFF97316),
                    icon: Icons.sell_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Inventory Section
            _buildSectionTitle(context, AppText.t(context, 'inventoryTitle')),
            const SizedBox(height: 12),
            if (materialRows.isEmpty)
              Text(
                AppText.t(context, 'noMaterialsInTerak'),
                style: GoogleFonts.plusJakartaSans(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              )
            else
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: List.generate(materialRows.length, (i) {
                  final (material, qty) = materialRows[i];
                  final colors = [
                    const Color(0xFF8B5CF6),
                    const Color(0xFF10B981),
                    const Color(0xFFF97316),
                    const Color(0xFFEC4899),
                  ];
                  return _MaterialStockCard(
                    material: material,
                    quantity: qty,
                    mode: unitDisplay.mode,
                    fg: colors[i % colors.length],
                  );
                }),
              ),
            const SizedBox(height: 24),

            // Weekly Dispatch Chart
            _buildSectionTitle(
                context, AppText.t(context, 'weeklyDispatchTitle')),
            const SizedBox(height: 12),
            _WeeklyDispatchChart(appData: appData, terakId: terakId),
            const SizedBox(height: 24),

            // Additional Costs Section
            _buildSectionTitle(
                context, AppText.t(context, 'additionalCostsListTitle')),
            const SizedBox(height: 12),
            if (costList.isEmpty)
              Text(
                AppText.t(context, 'noAdditionalCostsYet'),
                style: GoogleFonts.plusJakartaSans(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              )
            else
              ...costList.map((c) => CostListTile(cost: c)),

            // Attention Orders Section
            if (attentionOrders.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildSectionTitle(
                  context, AppText.t(context, 'attentionOrdersTitle')),
              const SizedBox(height: 12),
              ...attentionOrders.map((o) {
                final material = appData.materialById(o.materialId);
                final materialName = material?.name ?? "?";
                final ready =
                    appData.terakMaterialQty(o.terakId, o.materialId) >=
                        o.quantity;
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
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: ready
                            ? const Color(0xFF10B981).withOpacity(0.12)
                            : const Color(0xFFF97316).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        ready
                            ? Icons.check_circle_rounded
                            : Icons.schedule_rounded,
                        color: ready
                            ? const Color(0xFF10B981)
                            : const Color(0xFFF97316),
                        size: 20,
                      ),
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
                      ready
                          ? "$materialName ${AppText.t(context, 'materialReady')}"
                          : "${AppText.t(context, 'dueDateLabel')}: ${Formatters.date(o.dueDate)}",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: isDark ? Colors.white : const Color(0xFF0F172A),
      ),
    );
  }

  Widget _buildEmptyState(
      BuildContext context, ThemeProvider themeProvider, bool isDark) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppText.t(context, 'appTitle'),
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            tooltip: themeProvider.isDark ? 'Light' : 'Dark',
            icon: Icon(themeProvider.isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            onPressed: () => themeProvider.toggle(),
          ),
          IconButton(
            tooltip: AppText.t(context, 'settingsTitle'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => showSettingsSheet(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.forest_outlined,
                size: 56,
                color: isDark
                    ? const Color(0xFF475569)
                    : const Color(0xFFCBD5E1),
              ),
              const SizedBox(height: 16),
              Text(
                AppText.t(context, 'noTeraksYet'),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppText.t(context, 'noTeraksYetShort'),
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TeraklarScreen()),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(AppText.t(context, 'addTerak')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TerakSelector extends StatelessWidget {
  final List<Terak> teraks;
  final Terak? selected;
  final ValueChanged<Terak?> onChanged;

  const _TerakSelector({
    required this.teraks,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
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
      child: DropdownButtonHideUnderline(
        child: DropdownButtonFormField<Terak?>(
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
          decoration: InputDecoration(
            border: InputBorder.none,
            labelText: AppText.t(context, 'terakSelectorLabel'),
            labelStyle: GoogleFonts.plusJakartaSans(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 12,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 4),
          ),
          value: selected,
          isExpanded: true,
          items: teraks
              .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _ProfitHeroCard extends StatelessWidget {
  final double profit;
  const _ProfitHeroCard({required this.profit});

  @override
  Widget build(BuildContext context) {
    final isPositive = profit >= 0;
    final bgColor =
        isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final accentBg =
        isPositive ? const Color(0xFF059669) : const Color(0xFFDC2626);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bgColor, accentBg],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: bgColor.withOpacity(0.3),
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
                AppText.t(context, 'netProfit'),
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPositive
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            Formatters.money(profit),
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color bg;
  final Color fg;
  final IconData icon;

  const _StatPill({
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: fg.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: fg, size: 18),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? Colors.white : const Color(0xFF0F172A),
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _WeeklyDispatchChart extends StatelessWidget {
  final AppDataProvider appData;
  final String? terakId;
  const _WeeklyDispatchChart({required this.appData, required this.terakId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));

    final recentDispatches = appData.dispatchesLastNDaysFor(7, terakId);

    final totals = days.map((d) {
      return recentDispatches
          .where((disp) =>
              disp.date.year == d.year &&
              disp.date.month == d.month &&
              disp.date.day == d.day)
          .fold<double>(0, (sum, disp) => sum + disp.quantity);
    }).toList();

    final maxVal = totals.fold<double>(1, (m, v) => v > m ? v : m);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (i) {
          final heightFactor = totals[i] / maxVal;
          final isToday = i == 6;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    totals[i] > 0 ? Formatters.number(totals[i]) : '',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 80 * (heightFactor <= 0 ? 0.04 : heightFactor),
                    decoration: BoxDecoration(
                      color: isToday
                          ? const Color(0xFF2563EB)
                          : (isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _weekdayShort(days[i].weekday),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                      color: isToday
                          ? const Color(0xFF2563EB)
                          : (isDark
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  String _weekdayShort(int weekday) {
    const names = ['Du', 'Se', 'Cho', 'Pa', 'Ju', 'Sha', 'Ya'];
    return names[weekday - 1];
  }
}

class _MaterialStockCard extends StatelessWidget {
  final MaterialItem material;
  final double quantity;
  final QuantityDisplayMode mode;
  final Color fg;

  const _MaterialStockCard({
    required this.material,
    required this.quantity,
    required this.mode,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showCube = mode == QuantityDisplayMode.cube &&
        material.supportsCubeConversion;
    final displayNumber = showCube
        ? Formatters.number(material.pieceToCube(quantity)!)
        : Formatters.number(quantity);
    final displayUnit = showCube ? 'm³' : material.unit;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(18),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: fg,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  material.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: isDark
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFF475569),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            displayNumber,
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? Colors.white : const Color(0xFF0F172A),
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            displayUnit,
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

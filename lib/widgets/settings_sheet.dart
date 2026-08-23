import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_data_provider.dart';
import '../providers/language_provider.dart';
import '../providers/unit_display_provider.dart';
import '../providers/cube_calc_mode_provider.dart';
import '../providers/dimension_unit_provider.dart';
import '../providers/subscription_provider.dart';
import '../localization/app_text.dart';
import '../services/backup_service.dart';
import '../theme/app_theme.dart';

void showSettingsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet();

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final languageProvider = context.watch<LanguageProvider>();
    final appData = context.watch<AppDataProvider>();
    final unitDisplay = context.watch<UnitDisplayProvider>();
    final cubeCalcMode = context.watch<CubeCalcModeProvider>();
    final dimensionUnit = context.watch<DimensionUnitProvider>();
    final subscription = context.watch<SubscriptionProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Row(
              children: [
                Text(AppText.t(context, 'settingsTitle'),
                    style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: _SubscriptionCountdownBanner(subscription: subscription),
          ),
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
              children: [
                _SettingsGroup(
                  icon: Icons.language_rounded,
                  title: AppText.t(context, 'languageGroupTitle'),
                  initiallyExpanded: false,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _ChipButton(
                            label: "O'zbek",
                            selected: languageProvider.language == AppLanguage.uz,
                            onTap: () =>
                                languageProvider.setLanguage(AppLanguage.uz),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ChipButton(
                            label: 'Русский',
                            selected: languageProvider.language == AppLanguage.ru,
                            onTap: () =>
                                languageProvider.setLanguage(AppLanguage.ru),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                _SettingsGroup(
                  icon: Icons.calculate_outlined,
                  title: AppText.t(context, 'calcGroupTitle'),
                  initiallyExpanded: false,
                  children: [
                    _MiniLabel(AppText.t(context, 'profitCalcModeLabel')),
                    Row(
                      children: [
                        Expanded(
                          child: _ChipButton(
                            label: AppText.t(context, 'profitModeEstimated'),
                            selected: !appData.useActualRevenueForProfit,
                            onTap: () => appData.setProfitCalcMode(false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ChipButton(
                            label: AppText.t(context, 'profitModeActual'),
                            selected: appData.useActualRevenueForProfit,
                            onTap: () => appData.setProfitCalcMode(true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _MiniLabel(AppText.t(context, 'quantityDisplayModeLabel')),
                    Row(
                      children: [
                        Expanded(
                          child: _ChipButton(
                            label: AppText.t(context, 'quantityDisplayModePiece'),
                            selected: unitDisplay.mode == QuantityDisplayMode.piece,
                            onTap: () =>
                                unitDisplay.setMode(QuantityDisplayMode.piece),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ChipButton(
                            label: AppText.t(context, 'quantityDisplayModeCube'),
                            selected: unitDisplay.mode == QuantityDisplayMode.cube,
                            onTap: () =>
                                unitDisplay.setMode(QuantityDisplayMode.cube),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _MiniLabel(AppText.t(context, 'cubeCalcModeLabel')),
                    Row(
                      children: [
                        Expanded(
                          child: _ChipButton(
                            label: AppText.t(context, 'cubeCalcModeDirect'),
                            selected: cubeCalcMode.mode == CubeCalcMode.direct,
                            onTap: () => cubeCalcMode.setMode(CubeCalcMode.direct),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ChipButton(
                            label: AppText.t(context, 'cubeCalcModeDerived'),
                            selected: cubeCalcMode.mode == CubeCalcMode.derived,
                            onTap: () =>
                                cubeCalcMode.setMode(CubeCalcMode.derived),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _MiniLabel(AppText.t(context, 'dimensionUnitLabel')),
                    Row(
                      children: DimensionUnit.values.map((u) {
                        final selected = dimensionUnit.unit == u;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                right: u == DimensionUnit.values.last ? 0 : 8),
                            child: _ChipButton(
                              label: u.suffix,
                              selected: selected,
                              onTap: () => dimensionUnit.setUnit(u),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                _SettingsGroup(
                  icon: Icons.workspace_premium_outlined,
                  title: AppText.t(context, 'subscriptionGroupTitle'),
                  initiallyExpanded: true,
                  children: [
                    _SubscriptionSection(subscription: subscription),
                  ],
                ),
                _SettingsGroup(
                  icon: Icons.backup_outlined,
                  title: AppText.t(context, 'backupTitle'),
                  initiallyExpanded: false,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.upload_outlined),
                      label: Text(AppText.t(context, 'backupExport')),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                      ),
                      onPressed: _busy
                          ? null
                          : () async {
                              setState(() => _busy = true);
                              await BackupService.exportBackup();
                              if (mounted) setState(() => _busy = false);
                            },
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.download_outlined),
                      label: Text(AppText.t(context, 'backupImport')),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                      ),
                      onPressed: _busy ? null : () => _confirmRestore(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRestore(BuildContext context) async {
    final appData = context.read<AppDataProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppText.t(ctx, 'restoreConfirmTitle')),
        content: Text(AppText.t(ctx, 'restoreConfirmBody')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(AppText.t(ctx, 'cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(AppText.t(ctx, 'confirm'))),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    final ok = await BackupService.importBackup();
    if (ok) {
      await appData.loadAll();
    }
    if (mounted) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppText.t(
                context, ok ? 'restoreSuccess' : 'fillAllFieldsCorrectly'))),
      );
    }
  }
}

/// Sozlamalar tepasida - obuna necha kun/soat qolganini ko'rsatadi.
class _SubscriptionCountdownBanner extends StatelessWidget {
  final SubscriptionProvider subscription;
  const _SubscriptionCountdownBanner({required this.subscription});

  @override
  Widget build(BuildContext context) {
    final active = subscription.isActive;
    final remaining = subscription.remaining;
    final days = remaining.inDays;
    final hours = remaining.inHours % 24;

    final bg = active ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: bg.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(
            active ? Icons.verified_outlined : Icons.error_outline_rounded,
            color: bg,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              active
                  ? '${AppText.t(context, 'subscriptionActiveLabel')}: $days ${AppText.t(context, 'daysShort')} $hours ${AppText.t(context, 'hoursShort')}'
                  : AppText.t(context, 'subscriptionExpiredLabel'),
              style: TextStyle(
                color: bg,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sozlamalardagi "Obuna" bo'limi ichi - holat, saqlangan karta, tugmalar.
class _SubscriptionSection extends StatelessWidget {
  final SubscriptionProvider subscription;
  const _SubscriptionSection({required this.subscription});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (subscription.hasSavedCard) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              children: [
                const Icon(Icons.credit_card_rounded, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '•••• •••• •••• ${subscription.cardLast4}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13.5),
                      ),
                      if (subscription.cardHolder != null &&
                          subscription.cardHolder!.isNotEmpty)
                        Text(
                          subscription.cardHolder!,
                          style: TextStyle(
                              fontSize: 11.5,
                              color: Theme.of(context).hintColor),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  tooltip: AppText.t(context, 'removeCard'),
                  onPressed: () => subscription.removeCard(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              minimumSize: const Size.fromHeight(44),
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.payments_outlined, size: 19),
            label: Text(AppText.t(context, 'paySubscription')),
            onPressed: () => _confirmPayment(context, subscription),
          ),
        ] else ...[
          Text(
            AppText.t(context, 'noCardSavedHint'),
            style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
            ),
            icon: const Icon(Icons.add_card_outlined),
            label: Text(AppText.t(context, 'addCardButton')),
            onPressed: () => _openAddCardDialog(context, subscription),
          ),
        ],
        const SizedBox(height: 10),
        Text(
          AppText.t(context, 'subscriptionDemoNotice'),
          style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor),
        ),
      ],
    );
  }

  void _confirmPayment(BuildContext context, SubscriptionProvider subscription) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(AppText.t(ctx, 'paySubscription')),
        content: Text(
          '${AppText.t(ctx, 'paySubscriptionConfirmBody')} •••• ${subscription.cardLast4}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppText.t(ctx, 'cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
            onPressed: () async {
              // TODO(click-backend): saqlangan karta tokeni bilan backendga
              // so'rov yuborilib, Click orqali haqiqiy to'lov olinadi.
              // Hozircha DEMO - to'lov muvaffaqiyatli deb hisoblab, 1 oy
              // qo'shiladi.
              await subscription.activateSubscription(days: 30);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppText.t(context, 'paymentSuccessDemo'))),
                );
              }
            },
            child: Text(AppText.t(ctx, 'confirm')),
          ),
        ],
      ),
    );
  }

  void _openAddCardDialog(BuildContext context, SubscriptionProvider subscription) {
    final numberCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();
    final holderCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(AppText.t(ctx, 'addCardButton')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppText.t(ctx, 'subscriptionDemoNotice'),
              style: TextStyle(fontSize: 11.5, color: Theme.of(ctx).hintColor),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: numberCtrl,
              keyboardType: TextInputType.number,
              maxLength: 19,
              decoration: InputDecoration(
                labelText: AppText.t(ctx, 'cardNumberLabel'),
                hintText: '8600 0000 0000 0000',
                counterText: '',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: expiryCtrl,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: InputDecoration(
                labelText: AppText.t(ctx, 'cardExpiryLabel'),
                hintText: 'MM/YY',
                counterText: '',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: holderCtrl,
              decoration: InputDecoration(
                labelText: AppText.t(ctx, 'cardHolderLabel'),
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
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
            onPressed: () async {
              final digits = numberCtrl.text.replaceAll(RegExp(r'\D'), '');
              if (digits.length < 12) {
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                    content: Text(AppText.t(ctx, 'enterValidCardNumber'))));
                return;
              }
              // XAVFSIZLIK: to'liq raqam hech qayerga saqlanmaydi - faqat
              // oxirgi 4 tasi. `digits` shu funksiyadan tashqariga chiqmaydi.
              final last4 = digits.substring(digits.length - 4);
              await subscription.saveCard(
                last4: last4,
                holder: holderCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppText.t(ctx, 'save')),
          ),
        ],
      ),
    );
  }
}

/// Yig'iladigan (expandable) sozlamalar guruhi - ikonka + nom, bosilganda
/// ochiladi. Bu bilan sozlamalar sahifasi ixcham va tartibli ko'rinadi.
class _SettingsGroup extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;
  final bool initiallyExpanded;

  const _SettingsGroup({
    required this.icon,
    required this.title,
    required this.children,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
          leading: Icon(icon, color: const Color(0xFF2563EB), size: 22),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
          ),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

/// Guruh ichidagi kichik bo'lim nomi (masalan "Foyda hisoblash usuli")
class _MiniLabel extends StatelessWidget {
  final String text;
  const _MiniLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).hintColor,
        ),
      ),
    );
  }
}

/// Ixcham tanlov tugmasi - katta tavsif matnisiz, faqat nom. Bir nechtasi
/// yonma-yon Row ichida ishlatiladi.
class _ChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ChipButton(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.heroDark : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.heroDark
                : Theme.of(context).dividerColor,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? AppColors.heroDarkText : null,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/market_engine.dart';
import '../theme/accu_theme.dart';
import 'hyper_widgets.dart';

void showItemDetailCalculatorSheet(
  BuildContext context,
  MarketItem item,
  MarketEngine engine,
) {
  HapticFeedback.mediumImpact();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ItemDetailSheet(item: item, engine: engine),
  );
}

class _ItemDetailSheet extends StatefulWidget {
  final MarketItem item;
  final MarketEngine engine;

  const _ItemDetailSheet({required this.item, required this.engine});

  @override
  State<_ItemDetailSheet> createState() => _ItemDetailSheetState();
}

class _ItemDetailSheetState extends State<_ItemDetailSheet> {
  final TextEditingController _qtyController = TextEditingController(text: '10');
  double _qty = 10.0;
  bool _includeWorkmanship = true;

  Color _accent() {
    switch (widget.item.category) {
      case AssetCategory.gold:
        return AccuColors.goldPrimary;
      case AssetCategory.silver:
        return AccuColors.silverPrimary;
      case AssetCategory.fx:
        return AccuColors.emeraldBright;
      case AssetCategory.crypto:
        return AccuColors.cryptoAmber;
    }
  }

  String _unitLabel() {
    switch (widget.item.category) {
      case AssetCategory.gold:
      case AssetCategory.silver:
        return 'الوزن / العدد';
      case AssetCategory.fx:
      case AssetCategory.crypto:
        return 'المبلغ / الكمية';
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accent();
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ListenableBuilder(
      listenable: widget.engine,
      builder: (context, _) {
        final workAdd =
            (_includeWorkmanship && widget.item.workmanshipEgp > 0)
                ? widget.item.workmanshipEgp
                : 0.0;
        final unitSellEgp = widget.item.sellEgp + workAdd;
        final totalEgp = unitSellEgp * _qty;
        final totalUsd = totalEgp / widget.engine.usdToEgp;
        final totalTry = totalUsd * widget.engine.usdToTry;

        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
            decoration: BoxDecoration(
              color: AccuColors.bgSurface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: accent.withValues(alpha: 0.45)),
                        ),
                        child: Text(
                          widget.item.badgeText,
                          style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.item.titleAr,
                              style: const TextStyle(
                                color: AccuColors.textPrimary,
                                fontSize: 17.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              widget.item.subtitleAr,
                              style: const TextStyle(
                                color: AccuColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Live Sparkline Chart Box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AccuColors.bgCard,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'سعر البيع اللحظي',
                                  style: TextStyle(
                                    color: AccuColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.engine
                                      .formatPrice(widget.item.sellEgp),
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'سعر الشراء',
                                  style: TextStyle(
                                    color: AccuColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.engine.formatPrice(widget.item.buyEgp),
                                  style: const TextStyle(
                                    color: AccuColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        LiveSparkline(
                          data: widget.item.sparkline,
                          lineColor: accent,
                          width: double.infinity,
                          height: 64,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Interactive Quantity / Gram Calculator
                  Text(
                    'حاسبة القيمة الفورية (${_unitLabel()})',
                    style: const TextStyle(
                      color: AccuColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _qtyController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          style: const TextStyle(
                            color: AccuColors.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AccuColors.bgCard,
                            labelText: _unitLabel(),
                            labelStyle: const TextStyle(
                                color: AccuColors.textSecondary),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                  color: accent.withValues(alpha: 0.30)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  BorderSide(color: accent, width: 1.5),
                            ),
                          ),
                          onChanged: (v) {
                            final parsed = double.tryParse(v) ?? 0.0;
                            setState(() => _qty = parsed >= 0 ? parsed : 0.0);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      for (final preset in [1.0, 5.0, 10.0, 50.0])
                        Padding(
                          padding: const EdgeInsets.only(right: 5),
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _qty = preset;
                                _qtyController.text =
                                    preset.toStringAsFixed(0);
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 12),
                              decoration: BoxDecoration(
                                color: _qty == preset
                                    ? accent
                                    : AccuColors.bgCardElevated,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                preset.toStringAsFixed(0),
                                style: TextStyle(
                                  color: _qty == preset
                                      ? const Color(0xFF090B10)
                                      : AccuColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (widget.item.workmanshipEgp > 0) ...[
                    const SizedBox(height: 10),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: accent,
                      value: _includeWorkmanship,
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        setState(() => _includeWorkmanship = val);
                      },
                      title: Text(
                        'إضافة متوسط المصنعية والدمغة (+${widget.engine.formatPrice(widget.item.workmanshipEgp)} للوحدة)',
                        style: const TextStyle(
                          color: AccuColors.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  // Simultaneous 3-Currency Live Valuation Breakdown (EGP / USD / TRY)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AccuColors.bgCardElevated,
                          accent.withValues(alpha: 0.14),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: accent.withValues(alpha: 0.35)),
                    ),
                    child: Column(
                      children: [
                        _CurrencyTotalRow(
                          flag: '🇪🇬',
                          label: 'الإجمالي بالجنيه المصري',
                          value: '${totalEgp.toStringAsFixed(2)} ج.م',
                          highlight: widget.engine.selectedCurrency ==
                              DisplayCurrency.egp,
                          accent: accent,
                        ),
                        const Divider(color: Colors.white12, height: 16),
                        _CurrencyTotalRow(
                          flag: '🇺🇸',
                          label: 'الإجمالي بالدولار الأمريكي',
                          value: '\$${totalUsd.toStringAsFixed(2)}',
                          highlight: widget.engine.selectedCurrency ==
                              DisplayCurrency.usd,
                          accent: accent,
                        ),
                        const Divider(color: Colors.white12, height: 16),
                        _CurrencyTotalRow(
                          flag: '🇹🇷',
                          label: 'الإجمالي بالليرة التركية',
                          value: '₺${totalTry.toStringAsFixed(2)}',
                          highlight: widget.engine.selectedCurrency ==
                              DisplayCurrency.tryLira,
                          accent: accent,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CurrencyTotalRow extends StatelessWidget {
  final String flag;
  final String label;
  final String value;
  final bool highlight;
  final Color accent;

  const _CurrencyTotalRow({
    required this.flag,
    required this.label,
    required this.value,
    required this.highlight,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: highlight
                    ? AccuColors.textPrimary
                    : AccuColors.textSecondary,
                fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            color: highlight ? accent : AccuColors.textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: highlight ? 16.5 : 14.5,
          ),
        ),
      ],
    );
  }
}

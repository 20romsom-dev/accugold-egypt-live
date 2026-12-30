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
  bool _includeWorkmanship = false;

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
        return 'الوزن (جرام / عدد)';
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
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
            decoration: BoxDecoration(
              color: AccuColors.bgSurface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(color: accent.withValues(alpha: 0.30)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              widget.item.badgeText,
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w900,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            widget.item.titleAr,
                            style: const TextStyle(
                              color: AccuColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        widget.engine.formatPrice(widget.item.sellEgp),
                        style: TextStyle(
                          color: accent,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AccuColors.bgCard,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: LiveSparkline(
                      data: widget.item.sparkline,
                      lineColor: accent,
                      height: 48,
                    ),
                  ),
                  const SizedBox(height: 14),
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
                            fontSize: 15.5,
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: AccuColors.bgCard,
                            labelText: _unitLabel(),
                            labelStyle: const TextStyle(
                                color: AccuColors.textSecondary, fontSize: 12),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                  color: accent.withValues(alpha: 0.25)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  BorderSide(color: accent, width: 1.4),
                            ),
                          ),
                          onChanged: (v) {
                            final parsed = double.tryParse(v) ?? 0.0;
                            setState(() => _qty = parsed >= 0 ? parsed : 0.0);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      for (final preset in [1.0, 5.0, 10.0, 50.0])
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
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
                                  horizontal: 9, vertical: 10),
                              decoration: BoxDecoration(
                                color: _qty == preset
                                    ? accent
                                    : AccuColors.bgCardElevated,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                preset.toStringAsFixed(0),
                                style: TextStyle(
                                  color: _qty == preset
                                      ? const Color(0xFF090B10)
                                      : AccuColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (widget.item.workmanshipEgp > 0)
                    SwitchListTile.adaptive(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: accent,
                      value: _includeWorkmanship,
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        setState(() => _includeWorkmanship = val);
                      },
                      title: Text(
                        '+ مصنعية (${widget.engine.formatPrice(widget.item.workmanshipEgp)})',
                        style: const TextStyle(
                          color: AccuColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AccuColors.bgCardElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: accent.withValues(alpha: 0.28)),
                    ),
                    child: Column(
                      children: [
                        _TotalRow(
                          flag: '🇪🇬',
                          code: 'EGP',
                          value: '${totalEgp.toStringAsFixed(2)} ج.م',
                          highlight: widget.engine.selectedCurrency ==
                              DisplayCurrency.egp,
                          accent: accent,
                        ),
                        const Divider(color: Colors.white12, height: 14),
                        _TotalRow(
                          flag: '🇺🇸',
                          code: 'USD',
                          value: '\$${totalUsd.toStringAsFixed(2)}',
                          highlight: widget.engine.selectedCurrency ==
                              DisplayCurrency.usd,
                          accent: accent,
                        ),
                        const Divider(color: Colors.white12, height: 14),
                        _TotalRow(
                          flag: '🇹🇷',
                          code: 'TRY',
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

class _TotalRow extends StatelessWidget {
  final String flag;
  final String code;
  final String value;
  final bool highlight;
  final Color accent;

  const _TotalRow({
    required this.flag,
    required this.code,
    required this.value,
    required this.highlight,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$flag $code',
          style: TextStyle(
            color:
                highlight ? AccuColors.textPrimary : AccuColors.textSecondary,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: highlight ? accent : AccuColors.textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: highlight ? 16 : 14.5,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/market_engine.dart';
import '../theme/accu_theme.dart';
import '../widgets/detail_calculator_sheet.dart';
import '../widgets/hyper_widgets.dart';

class HomeShellScreen extends StatefulWidget {
  final MarketEngine engine;

  const HomeShellScreen({super.key, required this.engine});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _activeTab = 0;

  final TextEditingController _fxConvCtrl = TextEditingController(text: '100');
  double _fxConvAmount = 100.0;
  int _selectedFxIndex = 0;

  @override
  void dispose() {
    _fxConvCtrl.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    if (_activeTab == index) return;
    HapticFeedback.selectionClick();
    setState(() => _activeTab = index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.engine,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AccuColors.bgDeep,
          body: SafeArea(
            child: Column(
              children: [
                _buildTopHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                  child: CurrencySelectorBar(engine: widget.engine),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: _buildActiveTabBody(),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomNav(),
        );
      },
    );
  }

  Widget _buildTopHeader() {
    final timeStr =
        '${widget.engine.lastUpdated.hour.toString().padLeft(2, '0')}:'
        '${widget.engine.lastUpdated.minute.toString().padLeft(2, '0')}:'
        '${widget.engine.lastUpdated.second.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _switchTab(0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Image.asset(
                'assets/images/app_icon.png',
                width: 38,
                height: 38,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AccuGold مصر',
                  style: TextStyle(
                    color: AccuColors.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.engine.hyperLiveEnabled
                            ? (widget.engine.hasLiveConnection
                                ? AccuColors.emeraldBright
                                : AccuColors.goldPrimary)
                            : AccuColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      widget.engine.hyperLiveEnabled
                          ? (widget.engine.hasLiveConnection
                              ? 'مباشر • $timeStr'
                              : 'جاري التحديث...')
                          : 'متوقف',
                      style: const TextStyle(
                        color: AccuColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          HyperPressable(
            borderRadius: 10,
            glowColor: AccuColors.emeraldBright,
            onTap: widget.engine.toggleHyperLive,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: widget.engine.hyperLiveEnabled
                    ? AccuColors.emerald.withValues(alpha: 0.16)
                    : AccuColors.bgCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: widget.engine.hyperLiveEnabled
                      ? AccuColors.emeraldBright.withValues(alpha: 0.4)
                      : Colors.white12,
                ),
              ),
              child: Text(
                widget.engine.hyperLiveEnabled ? 'LIVE' : 'OFF',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: widget.engine.hyperLiveEnabled
                      ? AccuColors.emeraldBright
                      : AccuColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          HyperPressable(
            borderRadius: 10,
            onTap: widget.engine.syncLiveNetworkRates,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AccuColors.bgCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: widget.engine.isSyncingNetwork
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AccuColors.goldBright,
                      ),
                    )
                  : const Icon(
                      Icons.refresh_rounded,
                      color: AccuColors.goldBright,
                      size: 16,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTabBody() {
    switch (_activeTab) {
      case 0:
        return _buildDashboardTab();
      case 1:
        return _buildSimpleListTab(
          key: const ValueKey('tab_gold'),
          title: 'أسعار الذهب في مصر',
          tag: 'الأوقية \$${widget.engine.goldOunceUsd.toStringAsFixed(2)}',
          accent: AccuColors.goldPrimary,
          items: widget.engine.goldItems,
        );
      case 2:
        return _buildSimpleListTab(
          key: const ValueKey('tab_silver'),
          title: 'أسعار الفضة في مصر',
          tag: 'الأوقية \$${widget.engine.silverOunceUsd.toStringAsFixed(2)}',
          accent: AccuColors.silverPrimary,
          items: widget.engine.silverItems,
        );
      case 3:
        return _buildCurrenciesTab();
      case 4:
        return _buildSimpleListTab(
          key: const ValueKey('tab_crypto'),
          title: 'العملات الرقمية',
          tag: '1\$ = ${widget.engine.usdToEgp.toStringAsFixed(2)} ج.م',
          accent: AccuColors.cryptoAmber,
          items: widget.engine.cryptoItems,
        );
      default:
        return _buildDashboardTab();
    }
  }

  /// TAB 0: Clean, High-Density Overview Dashboard (In-the-core, zero filler)
  Widget _buildDashboardTab() {
    final g21 = widget.engine.goldItems[2];
    final s999 = widget.engine.silverItems[0];
    final usd = widget.engine.fxItems[0];
    final btc = widget.engine.cryptoItems[0];

    return RefreshIndicator(
      key: const ValueKey('tab_dashboard'),
      color: AccuColors.goldBright,
      backgroundColor: AccuColors.bgCard,
      onRefresh: widget.engine.syncLiveNetworkRates,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
        children: [
          AutoPlayPriceSlider(
            engine: widget.engine,
            onItemTap: (item) =>
                showItemDetailCalculatorSheet(context, item, widget.engine),
          ),
          const SizedBox(height: 14),

          // 4 Compact Summary Cards
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 9,
            crossAxisSpacing: 9,
            childAspectRatio: 1.55,
            children: [
              _QuickSummaryTile(
                title: 'ذهب 21',
                price: widget.engine.formatPrice(g21.sellEgp),
                pct: g21.changePercent,
                accent: AccuColors.goldPrimary,
                onTap: () => _switchTab(1),
              ),
              _QuickSummaryTile(
                title: 'فضة 999',
                price: widget.engine.formatPrice(s999.sellEgp),
                pct: s999.changePercent,
                accent: AccuColors.silverPrimary,
                onTap: () => _switchTab(2),
              ),
              _QuickSummaryTile(
                title: 'الدولار',
                price: widget.engine.formatPrice(usd.sellEgp),
                pct: usd.changePercent,
                accent: AccuColors.emeraldBright,
                onTap: () => _switchTab(3),
              ),
              _QuickSummaryTile(
                title: 'بيتكوين',
                price: widget.engine.formatPrice(btc.sellEgp),
                pct: btc.changePercent,
                accent: AccuColors.cryptoAmber,
                onTap: () => _switchTab(4),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'الأكثر متابعة',
              style: TextStyle(
                color: AccuColors.textPrimary,
                fontWeight: FontWeight.w900,
                fontSize: 14.5,
              ),
            ),
          ),
          MarketItemCard(
            item: widget.engine.goldItems[0], // عيار 24
            engine: widget.engine,
            onTap: () => showItemDetailCalculatorSheet(
                context, widget.engine.goldItems[0], widget.engine),
          ),
          MarketItemCard(
            item: widget.engine.goldItems[2], // عيار 21
            engine: widget.engine,
            onTap: () => showItemDetailCalculatorSheet(
                context, widget.engine.goldItems[2], widget.engine),
          ),
          MarketItemCard(
            item: widget.engine.goldItems[6], // الجنيه الذهب
            engine: widget.engine,
            onTap: () => showItemDetailCalculatorSheet(
                context, widget.engine.goldItems[6], widget.engine),
          ),
          MarketItemCard(
            item: widget.engine.silverItems[1], // فضة 925
            engine: widget.engine,
            onTap: () => showItemDetailCalculatorSheet(
                context, widget.engine.silverItems[1], widget.engine),
          ),
          MarketItemCard(
            item: widget.engine.fxItems[1], // اليورو
            engine: widget.engine,
            onTap: () => showItemDetailCalculatorSheet(
                context, widget.engine.fxItems[1], widget.engine),
          ),
          const SizedBox(height: 8),
          const AccuDesignShowcaseCard(),
        ],
      ),
    );
  }

  /// Focused List Tab for Gold, Silver, Crypto — Zero heavy hero images, straight to live prices
  Widget _buildSimpleListTab({
    required Key key,
    required String title,
    required String tag,
    required Color accent,
    required List<MarketItem> items,
  }) {
    return RefreshIndicator(
      key: key,
      color: accent,
      backgroundColor: AccuColors.bgCard,
      onRefresh: widget.engine.syncLiveNetworkRates,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AccuColors.bgCardElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: 0.28)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AccuColors.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 15.5,
                  ),
                ),
                Text(
                  tag,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          for (final item in items)
            MarketItemCard(
              item: item,
              engine: widget.engine,
              onTap: () =>
                  showItemDetailCalculatorSheet(context, item, widget.engine),
            ),
          const SizedBox(height: 8),
          const AccuDesignShowcaseCard(),
        ],
      ),
    );
  }

  /// TAB 3: Currencies + Compact Converter
  Widget _buildCurrenciesTab() {
    final selectedFx = widget.engine.fxItems[_selectedFxIndex];
    final inEgp = _fxConvAmount * selectedFx.sellEgp;
    final inUsd = inEgp / widget.engine.usdToEgp;
    final inTry = inUsd * widget.engine.usdToTry;

    return RefreshIndicator(
      key: const ValueKey('tab_fx'),
      color: AccuColors.emeraldBright,
      backgroundColor: AccuColors.bgCard,
      onRefresh: widget.engine.syncLiveNetworkRates,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AccuColors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: AccuColors.emeraldBright.withValues(alpha: 0.28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.engine.fxItems.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, idx) {
                      final fx = widget.engine.fxItems[idx];
                      final active = idx == _selectedFxIndex;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedFxIndex = idx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: active
                                ? AccuColors.emeraldBright
                                : AccuColors.bgCardElevated,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            fx.badgeText,
                            style: TextStyle(
                              color: active
                                  ? const Color(0xFF06110D)
                                  : AccuColors.textPrimary,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _fxConvCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(
                    color: AccuColors.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: AccuColors.bgSurface,
                    suffixText: selectedFx.badgeText,
                    suffixStyle: const TextStyle(
                      color: AccuColors.emeraldBright,
                      fontWeight: FontWeight.w900,
                    ),
                    labelText: 'تحويل ${selectedFx.titleAr}',
                    labelStyle: const TextStyle(
                        color: AccuColors.textSecondary, fontSize: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide(
                          color:
                              AccuColors.emeraldBright.withValues(alpha: 0.22)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(
                          color: AccuColors.emeraldBright, width: 1.3),
                    ),
                  ),
                  onChanged: (v) {
                    final parsed = double.tryParse(v) ?? 0.0;
                    setState(() => _fxConvAmount = parsed >= 0 ? parsed : 0.0);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _ConvChip(
                        code: '🇪🇬 EGP',
                        val: inEgp.toStringAsFixed(2),
                        col: AccuColors.goldBright,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _ConvChip(
                        code: '🇺🇸 USD',
                        val: inUsd.toStringAsFixed(2),
                        col: AccuColors.emeraldBright,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _ConvChip(
                        code: '🇹🇷 TRY',
                        val: inTry.toStringAsFixed(2),
                        col: AccuColors.cyanAccent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          for (final item in widget.engine.fxItems)
            MarketItemCard(
              item: item,
              engine: widget.engine,
              onTap: () =>
                  showItemDetailCalculatorSheet(context, item, widget.engine),
            ),
          const SizedBox(height: 8),
          const AccuDesignShowcaseCard(),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final navItems = [
      (
        label: 'الرئيسية',
        asset: 'assets/icons/badge_accu.png',
        color: AccuColors.goldBright
      ),
      (
        label: 'الذهب',
        asset: 'assets/icons/badge_gold.png',
        color: AccuColors.goldPrimary
      ),
      (
        label: 'الفضة',
        asset: 'assets/icons/badge_silver.png',
        color: AccuColors.silverPrimary
      ),
      (
        label: 'العملات',
        asset: 'assets/icons/badge_fx.png',
        color: AccuColors.emeraldBright
      ),
      (
        label: 'الكريبتو',
        asset: 'assets/icons/badge_crypto.png',
        color: AccuColors.cryptoAmber
      ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
      decoration: BoxDecoration(
        color: AccuColors.bgSurface,
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(navItems.length, (i) {
            final item = navItems[i];
            final selected = _activeTab == i;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _switchTab(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: selected
                        ? item.color.withValues(alpha: 0.13)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedGeneratedBadge(
                        assetPath: item.asset,
                        ringColor: item.color,
                        size: selected ? 28 : 24,
                        isSelected: selected,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              selected ? FontWeight.w900 : FontWeight.w600,
                          color:
                              selected ? item.color : AccuColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _QuickSummaryTile extends StatelessWidget {
  final String title;
  final String price;
  final double pct;
  final Color accent;
  final VoidCallback onTap;

  const _QuickSummaryTile({
    required this.title,
    required this.price,
    required this.pct,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUp = pct >= 0;
    return HyperPressable(
      glowColor: accent,
      borderRadius: 15,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: AccuColors.bgCard,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: accent.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AccuColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
                Text(
                  '${isUp ? '+' : ''}${pct.toStringAsFixed(2)}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isUp
                        ? AccuColors.emeraldBright
                        : AccuColors.crimsonBright,
                  ),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                price,
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConvChip extends StatelessWidget {
  final String code;
  final String val;
  final Color col;

  const _ConvChip({
    required this.code,
    required this.val,
    required this.col,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
      decoration: BoxDecoration(
        color: AccuColors.bgSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            code,
            style: const TextStyle(
              color: AccuColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              val,
              style: TextStyle(
                color: col,
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

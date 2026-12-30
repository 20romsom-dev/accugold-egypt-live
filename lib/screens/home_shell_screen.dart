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

  // Quick Converter State for Currencies Tab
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
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: CurrencySelectorBar(engine: widget.engine),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) {
                      return FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.03, 0.0),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      );
                    },
                    child: _buildActiveTabBody(),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _buildHyperBottomNav(),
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
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          HyperPressable(
            borderRadius: 14,
            onTap: () => _switchTab(0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Image.asset(
                'assets/images/app_icon.png',
                width: 42,
                height: 42,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'أكيو جولد مصر • AccuGold',
                  style: TextStyle(
                    color: AccuColors.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 16.5,
                  ),
                ),
                Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 7.5,
                      height: 7.5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.engine.hyperLiveEnabled
                            ? AccuColors.emeraldBright
                            : AccuColors.textMuted,
                        boxShadow: widget.engine.hyperLiveEnabled
                            ? [
                                BoxShadow(
                                  color: AccuColors.emeraldBright
                                      .withValues(alpha: 0.7),
                                  blurRadius: 8,
                                )
                              ]
                            : null,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        widget.engine.hyperLiveEnabled
                            ? (widget.engine.hasLiveConnection
                                ? 'متصل بالسوق الحي • آخر مزامنة $timeStr'
                                : 'جاري جلب الأسعار الحقيقية...')
                            : 'التحديث التلقائي متوقف',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AccuColors.textSecondary,
                          fontSize: 11.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Live Pulse Toggle + Manual Refresh Button
          HyperPressable(
            borderRadius: 12,
            glowColor: AccuColors.emeraldBright,
            onTap: () => widget.engine.toggleHyperLive(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: widget.engine.hyperLiveEnabled
                    ? AccuColors.emerald.withValues(alpha: 0.16)
                    : AccuColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.engine.hyperLiveEnabled
                      ? AccuColors.emeraldBright.withValues(alpha: 0.45)
                      : Colors.white12,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.engine.hyperLiveEnabled
                        ? Icons.bolt_rounded
                        : Icons.pause_rounded,
                    size: 16,
                    color: widget.engine.hyperLiveEnabled
                        ? AccuColors.emeraldBright
                        : AccuColors.textSecondary,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'LIVE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: widget.engine.hyperLiveEnabled
                          ? AccuColors.emeraldBright
                          : AccuColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          HyperPressable(
            borderRadius: 12,
            onTap: () => widget.engine.syncLiveNetworkRates(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AccuColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: widget.engine.isSyncingNetwork
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AccuColors.goldBright,
                      ),
                    )
                  : const Icon(
                      Icons.sync_rounded,
                      color: AccuColors.goldBright,
                      size: 17,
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
        return _buildMainDashboardTab();
      case 1:
        return _buildCategoryDetailTab(
          key: const ValueKey('tab_gold'),
          heroImage: 'assets/images/gold_hero.jpg',
          badgeIcon: 'assets/icons/badge_gold.png',
          title: 'بورصة الذهب في مصر • تحديث فوري',
          subtitle:
              'جميع أعيرة الذهب في الصاغة المصرية (24 • 22 • 21 • 18 • 14 • 12) والجنيه الذهب والسبائك',
          accent: AccuColors.goldPrimary,
          items: widget.engine.goldItems,
          spotLabel:
              'الأوقية عالمياً: \$${widget.engine.goldOunceUsd.toStringAsFixed(2)}',
        );
      case 2:
        return _buildCategoryDetailTab(
          key: const ValueKey('tab_silver'),
          heroImage: 'assets/images/silver_hero.jpg',
          badgeIcon: 'assets/icons/badge_silver.png',
          title: 'بورصة الفضة في مصر • السبائك والأعيرة',
          subtitle:
              'أسعار الفضة النقية 999 والإسترليني 925 وعيارات 958 و900 و800 والسبائك لحظة بلحظة',
          accent: AccuColors.silverPrimary,
          items: widget.engine.silverItems,
          spotLabel:
              'أوقية الفضة XAG: \$${widget.engine.silverOunceUsd.toStringAsFixed(2)}',
        );
      case 3:
        return _buildCurrenciesTab();
      case 4:
        return _buildCategoryDetailTab(
          key: const ValueKey('tab_crypto'),
          heroImage: 'assets/images/crypto_hero.jpg',
          badgeIcon: 'assets/icons/badge_crypto.png',
          title: 'بورصة العملات الرقمية والذهب الرقمي',
          subtitle:
              'أسعار البيتكوين والإيثيريوم و USDT و PAXG مقومة فوراً بالجنيه والدولار والليرة',
          accent: AccuColors.cryptoAmber,
          items: widget.engine.cryptoItems,
          spotLabel:
              'دولار الصاغة: ${widget.engine.usdToEgp.toStringAsFixed(2)} ج.م',
        );
      default:
        return _buildMainDashboardTab();
    }
  }

  /// TAB 0: General Overview Dashboard (الرئيسية العامة)
  Widget _buildMainDashboardTab() {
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
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          // Section 1: Auto-Play Live Price Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome_motion_rounded,
                      color: AccuColors.goldBright, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'سلايدر الأسعار المباشر المتحرك',
                    style: TextStyle(
                      color: AccuColors.textPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              Text(
                'عملة العرض: ${widget.engine.selectedCurrency.labelAr}',
                style: const TextStyle(
                  color: AccuColors.goldPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AutoPlayPriceSlider(
            engine: widget.engine,
            onItemTap: (item) =>
                showItemDetailCalculatorSheet(context, item, widget.engine),
          ),
          const SizedBox(height: 18),

          // Section 2: 4 Hyper-Active Quick Portal Tiles (Gold, Silver, FX, Crypto)
          const Text(
            'ملخص الأسواق السريع (اضغط للتفاصيل والعيارات)',
            style: TextStyle(
              color: AccuColors.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 11,
            crossAxisSpacing: 11,
            childAspectRatio: 1.24,
            children: [
              _DashboardPortalCard(
                title: 'الذهب عيار 21',
                subtitle: 'الأكثر مبيعاً في مصر',
                price: widget.engine.formatPrice(g21.sellEgp),
                changePercent: g21.changePercent,
                badgeAsset: 'assets/icons/badge_gold.png',
                accent: AccuColors.goldPrimary,
                onTap: () => _switchTab(1),
              ),
              _DashboardPortalCard(
                title: 'الفضة عيار 999',
                subtitle: 'سبائك فضة سويسرية',
                price: widget.engine.formatPrice(s999.sellEgp),
                changePercent: s999.changePercent,
                badgeAsset: 'assets/icons/badge_silver.png',
                accent: AccuColors.silverPrimary,
                onTap: () => _switchTab(2),
              ),
              _DashboardPortalCard(
                title: 'الدولار الأمريكي',
                subtitle: 'البنوك والصاغة المصرية',
                price: widget.engine.formatPrice(usd.sellEgp),
                changePercent: usd.changePercent,
                badgeAsset: 'assets/icons/badge_fx.png',
                accent: AccuColors.emeraldBright,
                onTap: () => _switchTab(3),
              ),
              _DashboardPortalCard(
                title: 'بيتكوين BTC',
                subtitle: 'سوق الكريبتو العالمي',
                price: widget.engine.formatPrice(btc.sellEgp),
                changePercent: btc.changePercent,
                badgeAsset: 'assets/icons/badge_crypto.png',
                accent: AccuColors.cryptoAmber,
                onTap: () => _switchTab(4),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Section 3: Cross-Rate Live Bar (EGP / USD / TRY)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AccuColors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MiniCrossRate(
                  pair: '🇺🇸 USD / 🇪🇬 EGP',
                  val: widget.engine.usdToEgp.toStringAsFixed(2),
                ),
                Container(width: 1, height: 26, color: Colors.white12),
                _MiniCrossRate(
                  pair: '🇺🇸 USD / 🇹🇷 TRY',
                  val: widget.engine.usdToTry.toStringAsFixed(2),
                ),
                Container(width: 1, height: 26, color: Colors.white12),
                _MiniCrossRate(
                  pair: '🇹🇷 TRY / 🇪🇬 EGP',
                  val: widget.engine.tryToEgp.toStringAsFixed(3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section 4: Highlighted Movers on Dashboard
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'أبرز التحركات اللحظية في مصر',
                style: TextStyle(
                  color: AccuColors.textPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              GestureDetector(
                onTap: () => _switchTab(1),
                child: const Text(
                  'عرض كل الأعيرة ←',
                  style: TextStyle(
                    color: AccuColors.goldBright,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
          const SizedBox(height: 10),

          // Section 5: AccuDesign Studio Signature Showcase Card
          const AccuDesignShowcaseCard(),
        ],
      ),
    );
  }

  /// Detailed Tab for Gold, Silver, or Crypto
  Widget _buildCategoryDetailTab({
    required Key key,
    required String heroImage,
    required String badgeIcon,
    required String title,
    required String subtitle,
    required Color accent,
    required List<MarketItem> items,
    required String spotLabel,
  }) {
    return RefreshIndicator(
      key: key,
      color: accent,
      backgroundColor: AccuColors.bgCard,
      onRefresh: widget.engine.syncLiveNetworkRates,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          _CategoryHeroBanner(
            heroImage: heroImage,
            badgeIcon: badgeIcon,
            title: title,
            subtitle: subtitle,
            accent: accent,
            spotLabel: spotLabel,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'جدول الأسعار التفصيلي (${widget.engine.selectedCurrency.code})',
                style: const TextStyle(
                  color: AccuColors.textPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              const Text(
                'اضغط على أي عنصر للحاسبة',
                style: TextStyle(
                  color: AccuColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final item in items)
            MarketItemCard(
              item: item,
              engine: widget.engine,
              onTap: () =>
                  showItemDetailCalculatorSheet(context, item, widget.engine),
            ),
          const SizedBox(height: 10),
          const AccuDesignShowcaseCard(),
        ],
      ),
    );
  }

  /// TAB 3: Currencies Tab with Interactive Multi-Currency Converter + Full Bank Rates
  Widget _buildCurrenciesTab() {
    final selectedFx = widget.engine.fxItems[_selectedFxIndex];
    final convertedInEgp = _fxConvAmount * selectedFx.sellEgp;
    final convertedInUsd = convertedInEgp / widget.engine.usdToEgp;
    final convertedInTry = convertedInUsd * widget.engine.usdToTry;

    return RefreshIndicator(
      key: const ValueKey('tab_fx'),
      color: AccuColors.emeraldBright,
      backgroundColor: AccuColors.bgCard,
      onRefresh: widget.engine.syncLiveNetworkRates,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          _CategoryHeroBanner(
            heroImage: 'assets/images/fx_hero.jpg',
            badgeIcon: 'assets/icons/badge_fx.png',
            title: 'أسعار العملات في مصر • محول فوري',
            subtitle:
                'أسعار الدولار واليورو والريال والليرة التركية والدينار الكويتي مع محول عملات ثلاثي مباشر',
            accent: AccuColors.emeraldBright,
            spotLabel:
                '1 USD = ${widget.engine.usdToEgp.toStringAsFixed(2)} EGP | ${widget.engine.usdToTry.toStringAsFixed(2)} TRY',
          ),
          const SizedBox(height: 16),
          // Interactive Multi-Option Currency Converter Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AccuColors.bgCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AccuColors.emeraldBright.withValues(alpha: 0.32),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.currency_exchange_rounded,
                        color: AccuColors.emeraldBright, size: 19),
                    SizedBox(width: 8),
                    Text(
                      'محول العملات المباشر متعدد الاختيارات',
                      style: TextStyle(
                        color: AccuColors.textPrimary,
                        fontWeight: FontWeight.w900,
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Selectable currency pills
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.engine.fxItems.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final fx = widget.engine.fxItems[idx];
                      final active = idx == _selectedFxIndex;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedFxIndex = idx);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: active
                                ? AccuColors.emeraldBright
                                : AccuColors.bgCardElevated,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            fx.badgeText,
                            style: TextStyle(
                              color: active
                                  ? const Color(0xFF06110D)
                                  : AccuColors.textPrimary,
                              fontWeight: FontWeight.w900,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _fxConvCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(
                    color: AccuColors.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AccuColors.bgSurface,
                    prefixIcon: const Icon(Icons.calculate_outlined,
                        color: AccuColors.emeraldBright),
                    suffixText: selectedFx.badgeText,
                    suffixStyle: const TextStyle(
                      color: AccuColors.emeraldBright,
                      fontWeight: FontWeight.w900,
                    ),
                    labelText: 'أدخل المبلغ بعملة (${selectedFx.titleAr})',
                    labelStyle: const TextStyle(
                        color: AccuColors.textSecondary, fontSize: 12.5),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                          color:
                              AccuColors.emeraldBright.withValues(alpha: 0.25)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                          color: AccuColors.emeraldBright, width: 1.4),
                    ),
                  ),
                  onChanged: (v) {
                    final parsed = double.tryParse(v) ?? 0.0;
                    setState(() => _fxConvAmount = parsed >= 0 ? parsed : 0.0);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ConvertedMiniBox(
                        label: '🇪🇬 بالجنيه',
                        value: '${convertedInEgp.toStringAsFixed(2)} ج.م',
                        color: AccuColors.goldBright,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ConvertedMiniBox(
                        label: '🇺🇸 بالدولار',
                        value: '\$${convertedInUsd.toStringAsFixed(2)}',
                        color: AccuColors.emeraldBright,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ConvertedMiniBox(
                        label: '🇹🇷 بالليرة',
                        value: '₺${convertedInTry.toStringAsFixed(2)}',
                        color: AccuColors.cyanAccent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'جميع أسعار العملات (${widget.engine.selectedCurrency.code})',
            style: const TextStyle(
              color: AccuColors.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          for (final item in widget.engine.fxItems)
            MarketItemCard(
              item: item,
              engine: widget.engine,
              onTap: () =>
                  showItemDetailCalculatorSheet(context, item, widget.engine),
            ),
          const SizedBox(height: 10),
          const AccuDesignShowcaseCard(),
        ],
      ),
    );
  }

  Widget _buildHyperBottomNav() {
    final navItems = [
      (
        label: 'الرئيسية',
        asset: 'assets/icons/badge_accu.png',
        color: AccuColors.goldBright,
      ),
      (
        label: 'الذهب',
        asset: 'assets/icons/badge_gold.png',
        color: AccuColors.goldPrimary,
      ),
      (
        label: 'الفضة',
        asset: 'assets/icons/badge_silver.png',
        color: AccuColors.silverPrimary,
      ),
      (
        label: 'العملات',
        asset: 'assets/icons/badge_fx.png',
        color: AccuColors.emeraldBright,
      ),
      (
        label: 'الكريبتو',
        asset: 'assets/icons/badge_crypto.png',
        color: AccuColors.cryptoAmber,
      ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
      decoration: BoxDecoration(
        color: AccuColors.bgSurface,
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(navItems.length, (i) {
            final item = navItems[i];
            final selected = _activeTab == i;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _switchTab(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutBack,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: selected
                        ? item.color.withValues(alpha: 0.14)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: selected
                        ? Border.all(
                            color: item.color.withValues(alpha: 0.40),
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedGeneratedBadge(
                        assetPath: item.asset,
                        ringColor: item.color,
                        size: selected ? 34 : 28,
                        isSelected: selected,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: selected ? 11.5 : 10.5,
                          fontWeight:
                              selected ? FontWeight.w900 : FontWeight.w600,
                          color: selected
                              ? item.color
                              : AccuColors.textSecondary,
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

class _DashboardPortalCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String price;
  final double changePercent;
  final String badgeAsset;
  final Color accent;
  final VoidCallback onTap;

  const _DashboardPortalCard({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.changePercent,
    required this.badgeAsset,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUp = changePercent >= 0;
    return HyperPressable(
      glowColor: accent,
      borderRadius: 20,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              AccuColors.bgCardElevated,
              AccuColors.bgCard,
              accent.withValues(alpha: 0.12),
            ],
          ),
          border: Border.all(color: accent.withValues(alpha: 0.28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AnimatedGeneratedBadge(
                  assetPath: badgeAsset,
                  ringColor: accent,
                  size: 36,
                  isSelected: true,
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: (isUp ? AccuColors.emerald : AccuColors.crimson)
                        .withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${isUp ? '+' : ''}${changePercent.toStringAsFixed(2)}%',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: isUp
                          ? AccuColors.emeraldBright
                          : AccuColors.crimsonBright,
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AccuColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AccuColors.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryHeroBanner extends StatelessWidget {
  final String heroImage;
  final String badgeIcon;
  final String title;
  final String subtitle;
  final Color accent;
  final String spotLabel;

  const _CategoryHeroBanner({
    required this.heroImage,
    required this.badgeIcon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.spotLabel,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 168,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(heroImage, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomRight,
                  end: Alignment.topLeft,
                  colors: [
                    const Color(0xFF07090D).withValues(alpha: 0.94),
                    const Color(0xFF0B0F17).withValues(alpha: 0.72),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: accent.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.60),
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: accent.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          spotLabel,
                          style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                      AnimatedGeneratedBadge(
                        assetPath: badgeIcon,
                        ringColor: accent,
                        size: 44,
                        isSelected: true,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AccuColors.textPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 17.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AccuColors.textSecondary,
                          fontSize: 11.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCrossRate extends StatelessWidget {
  final String pair;
  final String val;

  const _MiniCrossRate({required this.pair, required this.val});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          pair,
          style: const TextStyle(
            color: AccuColors.textSecondary,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          val,
          style: const TextStyle(
            color: AccuColors.textPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _ConvertedMiniBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ConvertedMiniBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AccuColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AccuColors.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

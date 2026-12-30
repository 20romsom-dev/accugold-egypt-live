import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/market_engine.dart';
import '../theme/accu_theme.dart';

/// 1. Tactile Spring Pressable Wrapper
class HyperPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color glowColor;
  final double borderRadius;

  const HyperPressable({
    super.key,
    required this.child,
    this.onTap,
    this.glowColor = AccuColors.goldPrimary,
    this.borderRadius = 16,
  });

  @override
  State<HyperPressable> createState() => _HyperPressableState();
}

class _HyperPressableState extends State<HyperPressable> {
  bool _pressed = false;

  void _handleDown(TapDownDetails _) {
    HapticFeedback.lightImpact();
    setState(() => _pressed = true);
  }

  void _handleUp([dynamic _]) {
    if (_pressed) setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleDown,
      onTapUp: (_) {
        _handleUp();
        widget.onTap?.call();
      },
      onTapCancel: _handleUp,
      child: AnimatedScale(
        scale: _pressed ? 0.968 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: _pressed
                ? [
                    BoxShadow(
                      color: widget.glowColor.withValues(alpha: 0.25),
                      blurRadius: 14,
                    ),
                  ]
                : const [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// 2. Subtle Animated Generated Icon (used cleanly in Navigation & Slider)
class AnimatedGeneratedBadge extends StatefulWidget {
  final String assetPath;
  final Color ringColor;
  final double size;
  final bool isSelected;

  const AnimatedGeneratedBadge({
    super.key,
    required this.assetPath,
    required this.ringColor,
    this.size = 36,
    this.isSelected = false,
  });

  @override
  State<AnimatedGeneratedBadge> createState() => _AnimatedGeneratedBadgeState();
}

class _AnimatedGeneratedBadgeState extends State<AnimatedGeneratedBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final scale = widget.isSelected ? (1.0 + 0.06 * _ctrl.value) : 1.0;
        return Transform.scale(scale: scale, child: child);
      },
      child: Image.asset(
        widget.assetPath,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
      ),
    );
  }
}

/// 3. Sparkline Chart (kept only where meaningful: Detail Calculator Sheet)
class LiveSparkline extends StatelessWidget {
  final List<double> data;
  final Color lineColor;
  final double width;
  final double height;

  const LiveSparkline({
    super.key,
    required this.data,
    required this.lineColor,
    this.width = double.infinity,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SparklinePainter(data: data, color: lineColor),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;

  _SparklinePainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final minV = data.reduce(math.min);
    final maxV = data.reduce(math.max);
    final span = maxV - minV;

    final path = Path();
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final norm = span < 1e-6 ? 0.5 : (data[i] - minV) / span;
      final y = size.height - (norm * (size.height - 8)) - 4;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => true;
}

/// 4. Compact 3-Currency Switcher (ج.م / $ / ₺)
class CurrencySelectorBar extends StatelessWidget {
  final MarketEngine engine;

  const CurrencySelectorBar({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AccuColors.bgSurface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: DisplayCurrency.values.map((cur) {
          final selected = engine.selectedCurrency == cur;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                engine.setCurrency(cur);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  gradient: selected ? AccuColors.goldGradient : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(cur.flag, style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 5),
                    Text(
                      '${cur.code} ${cur.symbol}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            selected ? FontWeight.w900 : FontWeight.w600,
                        color: selected
                            ? const Color(0xFF090B10)
                            : AccuColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// 5. Clean Auto-Play Live Price Slider (Focused numbers, no clutter)
class AutoPlayPriceSlider extends StatefulWidget {
  final MarketEngine engine;
  final ValueChanged<MarketItem>? onItemTap;

  const AutoPlayPriceSlider({
    super.key,
    required this.engine,
    this.onItemTap,
  });

  @override
  State<AutoPlayPriceSlider> createState() => _AutoPlayPriceSliderState();
}

class _AutoPlayPriceSliderState extends State<AutoPlayPriceSlider> {
  late final PageController _pageController;
  Timer? _autoTimer;
  int _currentPage = 600;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.78,
      initialPage: _currentPage,
    );
    _autoTimer = Timer.periodic(const Duration(milliseconds: 3000), (_) {
      if (!mounted || !_pageController.hasClients) return;
      _currentPage++;
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Color _accentFor(AssetCategory cat) {
    switch (cat) {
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

  @override
  Widget build(BuildContext context) {
    final items = widget.engine.sliderHighlights;
    return SizedBox(
      height: 112,
      child: PageView.builder(
        controller: _pageController,
        onPageChanged: (idx) => _currentPage = idx,
        itemBuilder: (context, index) {
          final item = items[index % items.length];
          final accent = _accentFor(item.category);
          final isUp = item.changePercent >= 0;
          final moved = item.lastDeltaEgp.abs() >= 0.005;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: HyperPressable(
              glowColor: accent,
              borderRadius: 18,
              onTap: () => widget.onItemTap?.call(item),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                decoration: BoxDecoration(
                  color: AccuColors.bgCardElevated,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: moved
                        ? (item.lastDeltaEgp > 0
                            ? AccuColors.emeraldBright
                            : AccuColors.crimsonBright)
                        : accent.withValues(alpha: 0.26),
                    width: moved ? 1.4 : 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                item.badgeText,
                                style: TextStyle(
                                  color: accent,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              item.titleAr,
                              style: const TextStyle(
                                color: AccuColors.textPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${isUp ? '▲ +' : '▼ '}${item.changePercent.toStringAsFixed(2)}%',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: isUp
                                ? AccuColors.emeraldBright
                                : AccuColors.crimsonBright,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          widget.engine.formatPrice(item.sellEgp),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: moved
                                ? (item.lastDeltaEgp > 0
                                    ? AccuColors.emeraldBright
                                    : AccuColors.crimsonBright)
                                : accent,
                          ),
                        ),
                        Text(
                          'شراء ${widget.engine.formatPrice(item.buyEgp)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AccuColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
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
}

/// 6. Direct, Razor-Clean Market Price Row (Badge + Name + Buy + Sell + Change — Zero Clutter)
class MarketItemCard extends StatelessWidget {
  final MarketItem item;
  final MarketEngine engine;
  final VoidCallback onTap;

  const MarketItemCard({
    super.key,
    required this.item,
    required this.engine,
    required this.onTap,
  });

  Color _accentColor() {
    switch (item.category) {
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

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor();
    final isUp = item.changePercent >= 0;
    final moved = item.lastDeltaEgp.abs() >= 0.005;
    final flashColor = item.lastDeltaEgp > 0
        ? AccuColors.emeraldBright
        : AccuColors.crimsonBright;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: HyperPressable(
        glowColor: accent,
        borderRadius: 14,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          decoration: BoxDecoration(
            color: moved
                ? flashColor.withValues(alpha: 0.09)
                : AccuColors.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: moved
                  ? flashColor.withValues(alpha: 0.55)
                  : Colors.white.withValues(alpha: 0.05),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: Text(
                  item.badgeText,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w900,
                    fontSize: item.badgeText.length > 3 ? 10.5 : 12.5,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.titleAr,
                      style: const TextStyle(
                        color: AccuColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'شراء: ${engine.formatPrice(item.buyEgp)}',
                      style: const TextStyle(
                        color: AccuColors.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (moved) ...[
                        Icon(
                          item.lastDeltaEgp > 0
                              ? Icons.north_rounded
                              : Icons.south_rounded,
                          size: 13,
                          color: flashColor,
                        ),
                        const SizedBox(width: 3),
                      ],
                      Text(
                        engine.formatPrice(item.sellEgp),
                        style: TextStyle(
                          color: moved ? flashColor : AccuColors.textPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 15.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${isUp ? '+' : ''}${item.changePercent.toStringAsFixed(2)}%',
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
            ],
          ),
        ),
      ),
    );
  }
}

/// 7. Minimal, Clean AccuDesign Footer Bar (accudesign.net) — No heavy background image
class AccuDesignShowcaseCard extends StatelessWidget {
  const AccuDesignShowcaseCard({super.key});

  Future<void> _openAccuDesign() async {
    HapticFeedback.selectionClick();
    final uri = Uri.parse('https://accudesign.net');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return HyperPressable(
      glowColor: AccuColors.goldPrimary,
      borderRadius: 14,
      onTap: _openAccuDesign,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AccuColors.bgSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AccuColors.goldPrimary.withValues(alpha: 0.25),
          ),
        ),
        child: const Row(
          children: [
            AnimatedGeneratedBadge(
              assetPath: 'assets/icons/badge_accu.png',
              ringColor: AccuColors.goldPrimary,
              size: 32,
              isSelected: true,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'تصميم شركة أكيو ديزاين للمزيد accudesign.net',
                style: TextStyle(
                  color: AccuColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              Icons.open_in_new_rounded,
              color: AccuColors.goldPrimary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

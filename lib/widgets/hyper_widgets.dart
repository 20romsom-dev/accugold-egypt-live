import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/market_engine.dart';
import '../theme/accu_theme.dart';

/// 1. Spring Scale + Specular Shimmer + Haptic Feedback Interactive Wrapper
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
    this.borderRadius = 20,
  });

  @override
  State<HyperPressable> createState() => _HyperPressableState();
}

class _HyperPressableState extends State<HyperPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _handleDown(TapDownDetails _) {
    HapticFeedback.lightImpact();
    setState(() => _pressed = true);
    _ctrl.forward(from: 0.0);
  }

  void _handleUp([dynamic _]) {
    if (_pressed) {
      setState(() => _pressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleDown,
      onTapUp: (d) {
        _handleUp();
        widget.onTap?.call();
      },
      onTapCancel: _handleUp,
      child: AnimatedScale(
        scale: _pressed ? 0.962 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: _pressed
                ? [
                    BoxShadow(
                      color: widget.glowColor.withValues(alpha: 0.34),
                      blurRadius: 22,
                      spreadRadius: 1,
                    ),
                  ]
                : const [],
          ),
          child: Stack(
            children: [
              widget.child,
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _ctrl,
                    builder: (context, _) {
                      if (!_ctrl.isAnimating && _ctrl.value == 0.0) {
                        return const SizedBox.shrink();
                      }
                      final sweepPos = -1.2 + (_ctrl.value * 2.6);
                      return ClipRRect(
                        borderRadius:
                            BorderRadius.circular(widget.borderRadius),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(sweepPos - 0.5, -1.0),
                              end: Alignment(sweepPos + 0.5, 1.0),
                              colors: [
                                Colors.transparent,
                                widget.glowColor.withValues(
                                    alpha: 0.22 * (1.0 - _ctrl.value)),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 2. Animated Custom Generated Icon Badge (Continuous breathing + orbital ring + burst spin on tap)
class AnimatedGeneratedBadge extends StatefulWidget {
  final String assetPath;
  final Color ringColor;
  final double size;
  final bool isSelected;

  const AnimatedGeneratedBadge({
    super.key,
    required this.assetPath,
    required this.ringColor,
    this.size = 46,
    this.isSelected = false,
  });

  @override
  State<AnimatedGeneratedBadge> createState() => _AnimatedGeneratedBadgeState();
}

class _AnimatedGeneratedBadgeState extends State<AnimatedGeneratedBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitCtrl;

  @override
  void initState() {
    super.initState();
    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _orbitCtrl,
      builder: (context, child) {
        final pulse = 1.0 + 0.055 * math.sin(_orbitCtrl.value * 2 * math.pi);
        final tilt = 0.06 * math.sin(_orbitCtrl.value * 2 * math.pi);
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: _orbitCtrl.value * 2 * math.pi,
                child: CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _OrbitalArcPainter(
                    color: widget.ringColor,
                    active: widget.isSelected,
                  ),
                ),
              ),
              Transform.scale(
                scale: widget.isSelected ? pulse * 1.06 : pulse,
                child: Transform.rotate(
                  angle: tilt,
                  child: child,
                ),
              ),
            ],
          ),
        );
      },
      child: Image.asset(
        widget.assetPath,
        width: widget.size * 0.80,
        height: widget.size * 0.80,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _OrbitalArcPainter extends CustomPainter {
  final Color color;
  final bool active;

  _OrbitalArcPainter({required this.color, required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = active ? 2.3 : 1.4
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [
          Colors.transparent,
          color.withValues(alpha: active ? 0.95 : 0.55),
          Colors.transparent,
        ],
      ).createShader(rect);

    canvas.drawArc(
      rect.deflate(2),
      0,
      math.pi * 1.35,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitalArcPainter oldDelegate) =>
      oldDelegate.active != active || oldDelegate.color != color;
}

/// 3. Smooth Glowing Sparkline Chart
class LiveSparkline extends StatelessWidget {
  final List<double> data;
  final Color lineColor;
  final double width;
  final double height;

  const LiveSparkline({
    super.key,
    required this.data,
    required this.lineColor,
    this.width = 84,
    this.height = 34,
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
    final range = (maxV - minV).abs() < 1e-6 ? 1.0 : (maxV - minV);

    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final norm = (data[i] - minV) / range;
      final y = size.height - (norm * (size.height - 6)) - 3;
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.30),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, strokePaint);

    // Glowing live end dot
    final lastNorm = (data.last - minV) / range;
    final lastY = size.height - (lastNorm * (size.height - 6)) - 3;
    canvas.drawCircle(
      Offset(size.width, lastY),
      4.5,
      Paint()..color = color.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      Offset(size.width, lastY),
      2.3,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => true;
}

/// 4. Global Multi-Currency Segmented Switcher (EGP / USD / TRY)
class CurrencySelectorBar extends StatelessWidget {
  final MarketEngine engine;

  const CurrencySelectorBar({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AccuColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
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
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                padding:
                    const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
                decoration: BoxDecoration(
                  gradient: selected ? AccuColors.goldGradient : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color:
                                AccuColors.goldPrimary.withValues(alpha: 0.32),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          )
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(cur.flag, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        '${cur.code} (${cur.symbol})',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          color: selected
                              ? const Color(0xFF0A0C10)
                              : AccuColors.textSecondary,
                        ),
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

/// 5. Auto-Play Live Price Slider Carousel with Live Delta Flashes & Sparklines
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
  int _currentPage = 1000;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.84,
      initialPage: _currentPage,
    );
    _autoTimer = Timer.periodic(const Duration(milliseconds: 3200), (_) {
      if (!mounted || !_pageController.hasClients) return;
      _currentPage++;
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 650),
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

  String _badgeAssetFor(AssetCategory cat) {
    switch (cat) {
      case AssetCategory.gold:
        return 'assets/icons/badge_gold.png';
      case AssetCategory.silver:
        return 'assets/icons/badge_silver.png';
      case AssetCategory.fx:
        return 'assets/icons/badge_fx.png';
      case AssetCategory.crypto:
        return 'assets/icons/badge_crypto.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.engine.sliderHighlights;
    return SizedBox(
      height: 156,
      child: PageView.builder(
        controller: _pageController,
        onPageChanged: (idx) => _currentPage = idx,
        itemBuilder: (context, index) {
          final item = items[index % items.length];
          final accent = _accentFor(item.category);
          final isUp = item.changePercent >= 0;
          final deltaUp = item.lastDeltaEgp >= 0;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: HyperPressable(
              glowColor: accent,
              borderRadius: 22,
              onTap: () => widget.onItemTap?.call(item),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      AccuColors.bgCardElevated,
                      AccuColors.bgCard,
                      accent.withValues(alpha: 0.10),
                    ],
                  ),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.28),
                    width: 1.1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        AnimatedGeneratedBadge(
                          assetPath: _badgeAssetFor(item.category),
                          ringColor: accent,
                          size: 42,
                          isSelected: true,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.titleAr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AccuColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.subtitleAr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AccuColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: (isUp
                                    ? AccuColors.emerald
                                    : AccuColors.crimson)
                                .withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isUp
                                    ? Icons.trending_up_rounded
                                    : Icons.trending_down_rounded,
                                size: 14,
                                color: isUp
                                    ? AccuColors.emeraldBright
                                    : AccuColors.crimsonBright,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${isUp ? '+' : ''}${item.changePercent.toStringAsFixed(2)}%',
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
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: deltaUp
                                          ? AccuColors.emeraldBright
                                          : AccuColors.crimsonBright,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'سعر البيع اللحظي (${widget.engine.selectedCurrency.code})',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AccuColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 260),
                                transitionBuilder: (child, anim) =>
                                    FadeTransition(opacity: anim, child: child),
                                child: Text(
                                  widget.engine.formatPrice(item.sellEgp),
                                  key: ValueKey(
                                      '${item.id}_${widget.engine.selectedCurrency}_${item.sellEgp.toStringAsFixed(2)}'),
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w900,
                                    color: accent,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        LiveSparkline(
                          data: item.sparkline,
                          lineColor: isUp
                              ? AccuColors.emeraldBright
                              : AccuColors.crimsonBright,
                          width: 96,
                          height: 38,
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

/// 6. Hyper-Active Market Item Row Card with Live Flash Delta & Tap Calculator Sheet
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
    final flashUp = item.lastDeltaEgp >= 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: HyperPressable(
        glowColor: accent,
        borderRadius: 18,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: AccuColors.bgCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: item.lastDeltaEgp.abs() > 0.0001
                  ? (flashUp
                      ? AccuColors.emerald.withValues(alpha: 0.25)
                      : AccuColors.crimson.withValues(alpha: 0.25))
                  : Colors.white.withValues(alpha: 0.06),
            ),
          ),
          child: Row(
            children: [
              // Sculpted metallic badge
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withValues(alpha: 0.26),
                      accent.withValues(alpha: 0.06),
                    ],
                  ),
                  border: Border.all(color: accent.withValues(alpha: 0.45)),
                ),
                child: Text(
                  item.badgeText,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w900,
                    fontSize: item.badgeText.length > 3 ? 11.5 : 13.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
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
                    const SizedBox(height: 3),
                    Text(
                      item.subtitleAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AccuColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'شراء: ${engine.formatPrice(item.buyEgp)}',
                          style: const TextStyle(
                            color: AccuColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      engine.formatPrice(item.sellEgp),
                      key: ValueKey(
                          '${item.id}_${engine.selectedCurrency}_${item.sellEgp.toStringAsFixed(2)}'),
                      style: const TextStyle(
                        color: AccuColors.textPrimary,
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LiveSparkline(
                        data: item.sparkline,
                        lineColor: isUp
                            ? AccuColors.emeraldBright
                            : AccuColors.crimsonBright,
                        width: 52,
                        height: 20,
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color:
                              (isUp ? AccuColors.emerald : AccuColors.crimson)
                                  .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${isUp ? '+' : ''}${item.changePercent.toStringAsFixed(2)}%',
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
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 7. AccuDesign Signature Brand Showcase Card (accudesign.net)
class AccuDesignShowcaseCard extends StatelessWidget {
  const AccuDesignShowcaseCard({super.key});

  Future<void> _openAccuDesign(BuildContext context) async {
    HapticFeedback.mediumImpact();
    final uri = Uri.parse('https://accudesign.net');
    try {
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('زوروا موقعنا الرسمي: https://accudesign.net'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('زوروا موقعنا الرسمي: https://accudesign.net'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return HyperPressable(
      glowColor: AccuColors.goldBright,
      borderRadius: 22,
      onTap: () => _openAccuDesign(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/accudesign_banner.jpg',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [
                      const Color(0xFF080A0F).withValues(alpha: 0.93),
                      const Color(0xFF0D111A).withValues(alpha: 0.80),
                      const Color(0xFF1A1408).withValues(alpha: 0.55),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AccuColors.goldPrimary.withValues(alpha: 0.42),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  const AnimatedGeneratedBadge(
                    assetPath: 'assets/icons/badge_accu.png',
                    ringColor: AccuColors.goldBright,
                    size: 58,
                    isSelected: true,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                gradient: AccuColors.goldGradient,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'ACCUDESIGN STUDIO',
                                style: TextStyle(
                                  color: Color(0xFF090B10),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 10,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'تصميم شركة أكيو ديزاين',
                          style: TextStyle(
                            color: AccuColors.textPrimary,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'حلول برمجية وتصميم تطبيقات وهويات رقمية احترافية • للمزيد accudesign.net',
                          style: TextStyle(
                            color: AccuColors.textSecondary,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AccuColors.goldPrimary.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AccuColors.goldPrimary.withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Icon(
                      Icons.open_in_new_rounded,
                      color: AccuColors.goldBright,
                      size: 18,
                    ),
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

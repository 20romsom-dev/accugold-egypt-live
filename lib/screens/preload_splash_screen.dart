import 'package:flutter/material.dart';
import '../services/market_engine.dart';
import '../theme/accu_theme.dart';

class PreloadSplashScreen extends StatefulWidget {
  final MarketEngine engine;
  final VoidCallback onFinished;

  const PreloadSplashScreen({
    super.key,
    required this.engine,
    required this.onFinished,
  });

  @override
  State<PreloadSplashScreen> createState() => _PreloadSplashScreenState();
}

class _PreloadSplashScreenState extends State<PreloadSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    )..forward();
    _opacity = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _waitAndProceed();
  }

  Future<void> _waitAndProceed() async {
    // Wait up to 1.2s for first live network sync, then open immediately
    final start = DateTime.now();
    while (widget.engine.isSyncingNetwork &&
        DateTime.now().difference(start).inMilliseconds < 1200) {
      await Future.delayed(const Duration(milliseconds: 60));
    }
    final elapsed = DateTime.now().difference(start).inMilliseconds;
    if (elapsed < 850) {
      await Future.delayed(Duration(milliseconds: 850 - elapsed));
    }
    if (mounted) {
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.sizeOf(context);
    final logoSize = (mq.shortestSide * 0.22).clamp(72.0, 96.0);

    return Scaffold(
      backgroundColor: AccuColors.bgDeep,
      body: SizedBox.expand(
        child: ColoredBox(
          color: AccuColors.bgDeep,
          child: SafeArea(
            child: FadeTransition(
              opacity: _opacity,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(logoSize * 0.24),
                          child: Image.asset(
                            'assets/images/app_icon.png',
                            width: logoSize,
                            height: logoSize,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'AccuGold مصر',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AccuColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: (mq.width * 0.32).clamp(96.0, 140.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: const LinearProgressIndicator(
                              minHeight: 2.5,
                              backgroundColor: AccuColors.bgCardElevated,
                              color: AccuColors.goldPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'تصميم أكيو ديزاين • accudesign.net',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AccuColors.textSecondary.withValues(alpha: 0.75),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

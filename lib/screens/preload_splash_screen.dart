import 'package:flutter/material.dart';
import '../services/market_engine.dart';
import '../theme/accu_theme.dart';

/// Clean, understated native-feeling preload screen that waits for the initial live market fetch
/// (capped at ~1.3s so the user is never held up) — no fake percentages or gimmicky text.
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
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _opacity = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOutCubic),
    );

    _fadeCtrl.forward();
    _bootAndProceed();
  }

  Future<void> _bootAndProceed() async {
    // Wait briefly so the logo settles cleanly while live HTTP quotes arrive
    await Future.any([
      Future.delayed(const Duration(milliseconds: 1250)),
      Future.microtask(() async {
        while (widget.engine.isSyncingNetwork) {
          await Future.delayed(const Duration(milliseconds: 80));
        }
        await Future.delayed(const Duration(milliseconds: 700));
      }),
    ]);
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
    return Scaffold(
      backgroundColor: AccuColors.bgDeep,
      body: SafeArea(
        child: FadeTransition(
          opacity: _opacity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
            child: Column(
              children: [
                const Spacer(flex: 3),
                ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.45),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.asset(
                            'assets/images/app_icon.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'أكيو جولد مصر',
                        style: TextStyle(
                          color: AccuColors.textPrimary,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'أسعار الذهب والفضة والعملات',
                        style: TextStyle(
                          color: AccuColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: 110,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: const LinearProgressIndicator(
                            minHeight: 2.5,
                            backgroundColor: AccuColors.bgCardElevated,
                            color: AccuColors.goldPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 3),
                Text(
                  'تصميم شركة أكيو ديزاين • accudesign.net',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AccuColors.textSecondary.withValues(alpha: 0.78),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

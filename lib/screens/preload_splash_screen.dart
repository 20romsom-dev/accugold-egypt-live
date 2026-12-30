import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/accu_theme.dart';

class PreloadSplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const PreloadSplashScreen({super.key, required this.onFinished});

  @override
  State<PreloadSplashScreen> createState() => _PreloadSplashScreenState();
}

class _PreloadSplashScreenState extends State<PreloadSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _orbitController;
  late final AnimationController _progressController;
  late final Animation<double> _logoScale;
  int _stageIndex = 0;

  final List<String> _stages = const [
    'جاري الاتصال ببورصة الذهب والصاغة المصرية...',
    'معايرة أسعار الفضة عيار 999 و 925...',
    'تحديث أسعار الصرف (EGP • USD • TRY)...',
    'تشغيل محرك البث اللحظي فائق السرعة...',
  ];

  Timer? _stageTimer;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2700),
    );

    _logoScale = CurvedAnimation(
      parent: _progressController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
    );

    _stageTimer = Timer.periodic(const Duration(milliseconds: 650), (t) {
      if (!mounted) return;
      if (_stageIndex < _stages.length - 1) {
        setState(() => _stageIndex++);
      }
    });

    _progressController.forward().whenComplete(() {
      if (mounted) {
        widget.onFinished();
      }
    });
  }

  @override
  void dispose() {
    _stageTimer?.cancel();
    _orbitController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AccuColors.bgDeep,
      body: Stack(
        children: [
          // Ambient radial golden aura
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _orbitController,
              builder: (context, _) {
                final pulse =
                    0.20 + 0.08 * math.sin(_orbitController.value * 2 * math.pi);
                return Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.15),
                      radius: 0.85,
                      colors: [
                        AccuColors.goldPrimary.withValues(alpha: pulse),
                        AccuColors.bgDeep,
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  // Animated Orbital Gold Bullion Icon
                  ScaleTransition(
                    scale: _logoScale,
                    child: SizedBox(
                      width: 190,
                      height: 190,
                      child: AnimatedBuilder(
                        animation: _orbitController,
                        builder: (context, child) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Transform.rotate(
                                angle: _orbitController.value * 2 * math.pi,
                                child: CustomPaint(
                                  size: const Size(190, 190),
                                  painter: _SplashOrbitPainter(),
                                ),
                              ),
                              Transform.rotate(
                                angle: -_orbitController.value * 2 * math.pi,
                                child: Container(
                                  width: 152,
                                  height: 152,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AccuColors.goldPrimary
                                          .withValues(alpha: 0.25),
                                      width: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                              child!,
                            ],
                          );
                        },
                        child: Container(
                          width: 122,
                          height: 122,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: AccuColors.goldPrimary
                                    .withValues(alpha: 0.40),
                                blurRadius: 30,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: Image.asset(
                              'assets/images/app_icon.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Text(
                    'ACCUGOLD EGYPT',
                    style: TextStyle(
                      color: AccuColors.goldBright,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'أكيو جولد مصر • البث المباشر',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AccuColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'الذهب • الفضة • العملات • الكريبتو لحظة بلحظة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AccuColors.textSecondary,
                      fontSize: 13.5,
                    ),
                  ),
                  const Spacer(flex: 2),
                  // Animated Preloader Bar + Percentage
                  AnimatedBuilder(
                    animation: _progressController,
                    builder: (context, _) {
                      final pct = (_progressController.value * 100).round();
                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  _stages[_stageIndex],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AccuColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$pct%',
                                style: const TextStyle(
                                  color: AccuColors.goldBright,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              height: 7,
                              width: double.infinity,
                              color: AccuColors.bgCardElevated,
                              alignment: Alignment.centerRight,
                              child: FractionallySizedBox(
                                widthFactor:
                                    _progressController.value.clamp(0.03, 1.0),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: AccuColors.goldGradient,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 26),
                  // AccuDesign Footer Signature on Preload Screen
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AccuColors.bgSurface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AccuColors.goldPrimary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          color: AccuColors.goldBright,
                          size: 16,
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'تصميم شركة أكيو ديزاين للمزيد accudesign.net',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AccuColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashOrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [
          Colors.transparent,
          AccuColors.goldPrimary,
          AccuColors.goldBright,
          Colors.transparent,
        ],
      ).createShader(rect);

    canvas.drawArc(rect.deflate(6), 0, math.pi * 1.25, false, paint);
    canvas.drawArc(rect.deflate(6), math.pi, math.pi * 0.45, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

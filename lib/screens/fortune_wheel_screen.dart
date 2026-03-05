import 'dart:math';

import 'package:flutter/material.dart';

import '../logic/weighted_selector.dart';
import '../models/option_model.dart';
import '../theme/app_colors.dart';
import '../widgets/result_dialog.dart';
import '../widgets/wheel_painter.dart';

/// The main screen that displays the fortune wheel with a spin animation.
///
/// ### How the spin works
///
/// 1. On tap "SPIN", the weighted selector picks a winner by probability.
/// 2. We compute the **target angle** so the pointer (fixed at the top)
///    lands inside the winner's equal-sized arc.
/// 3. We add several full rotations for dramatic effect, then animate
///    from the current angle to the target using a **decelerate** curve
///    so the wheel gradually slows down.
/// 4. When the animation completes we show the [ResultDialog].
class FortuneWheelScreen extends StatefulWidget {
  const FortuneWheelScreen({super.key});

  @override
  State<FortuneWheelScreen> createState() => _FortuneWheelScreenState();
}

class _FortuneWheelScreenState extends State<FortuneWheelScreen>
    with SingleTickerProviderStateMixin {
  // ── Options ──────────────────────────────────────────────────────────
  // Colors are picked at random from AppColors.wheelSegments each time the
  // screen is created, so adding more options requires no extra color work.
  late final List<WheelOption> _options;

  /// Builds the raw option definitions (without colors).
  static const List<({int id, String title, double weight})> _rawOptions = [
    (id: 1, title: 'Reward A', weight: 0.50),
    (id: 2, title: 'Reward B', weight: 0.25),
    (id: 3, title: 'Reward C', weight: 0.15),
    (id: 4, title: 'Reward D', weight: 0.05),
    (id: 5, title: 'Reward E', weight: 0.05),
  ];

  /// Assigns a random color from [AppColors.wheelSegments] to each option.
  /// Adjacent segments are guaranteed to have different colors.
  List<WheelOption> _buildOptionsWithColors(Random rng) {
    final palette = AppColors.wheelSegments;
    int? prevIndex;
    return _rawOptions.map((o) {
      // Pick a random index that differs from the previous segment's index.
      int colorIndex;
      do {
        colorIndex = rng.nextInt(palette.length);
      } while (colorIndex == prevIndex);
      prevIndex = colorIndex;
      return WheelOption(
        id: o.id,
        title: o.title,
        weight: o.weight,
        color: palette[colorIndex],
      );
    }).toList();
  }

  // ── Animation ────────────────────────────────────────────────────────
  late final AnimationController _controller;
  late Animation<double> _animation;
  double _currentAngle = 0.0; // accumulated angle in radians
  bool _isSpinning = false;

  final _random = Random();

  @override
  void initState() {
    super.initState();
    _options = _buildOptionsWithColors(_random);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Starts the spin animation.
  void _spin() {
    if (_isSpinning) return;
    setState(() => _isSpinning = true);

    // 1️⃣  Pick winner using weighted probability.
    final winnerIndex = weightedSelect(_options, _random);

    // 2️⃣  Compute target angle.
    final segmentAngle = 2 * pi / _options.length;
    final segmentCenter =
        segmentAngle * winnerIndex + _random.nextDouble() * segmentAngle;

    final fullTurns = (5 + _random.nextInt(4)) * 2 * pi;
    final targetAngle = _currentAngle + fullTurns + (2 * pi - segmentCenter);

    // 3️⃣  Random duration for variety (4–7 seconds).
    final durationMs = 4000 + _random.nextInt(3000);
    _controller.duration = Duration(milliseconds: durationMs);

    // 4️⃣  Animate with deceleration curve.
    _animation = Tween<double>(
      begin: _currentAngle,
      end: targetAngle,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.reset();
    _controller.forward();
    _controller.addStatusListener(_onAnimationStatus);

    _pendingWinnerIndex = winnerIndex;
  }

  int _pendingWinnerIndex = 0;

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _controller.removeStatusListener(_onAnimationStatus);
      _currentAngle = _animation.value % (2 * pi);
      setState(() => _isSpinning = false);

      _showResult(_options[_pendingWinnerIndex]);
    }
  }

  void _showResult(WheelOption winner) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => ResultDialog(winner: winner),
    ).then((_) {
      setState(() => _currentAngle = 0.0);
    });
  }

  // ── Build ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.surfaceLight, AppColors.backgroundLight],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ──
              const SizedBox(height: 24),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [AppColors.primary, AppColors.darkOrchid],
                ).createShader(bounds),
                child: const Text(
                  'Spin the Wheel!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the button to try your luck',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.darkPrimary.withAlpha(140),
                ),
              ),

              // ── Wheel area ──
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      // Wheel
                      Padding(
                        padding: const EdgeInsets.only(top: 28),
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (_, child) {
                            final angle = _controller.isAnimating
                                ? _animation.value
                                : _currentAngle;
                            return Transform.rotate(
                              angle: angle,
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: CustomPaint(
                                    painter: WheelPainter(options: _options),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Pointer triangle (fixed at top-center)
                      _buildPointer(),
                    ],
                  ),
                ),
              ),

              // ── Spin button ──
              Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: GestureDetector(
                  onTap: _isSpinning ? null : _spin,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      gradient: _isSpinning
                          ? LinearGradient(
                              colors: [
                                AppColors.africanViolet.withAlpha(120),
                                AppColors.africanViolet.withAlpha(100),
                              ],
                            )
                          : const LinearGradient(
                              colors: [AppColors.primary, AppColors.darkOrchid],
                            ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: _isSpinning
                          ? []
                          : [
                              BoxShadow(
                                color: AppColors.primary.withAlpha(80),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                    ),
                    child: Text(
                      _isSpinning ? 'Spinning…' : 'SPIN',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        color: _isSpinning
                            ? AppColors.darkPrimary.withAlpha(120)
                            : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the fixed pointer triangle at the top of the wheel.
  Widget _buildPointer() {
    return SizedBox(
      width: 36,
      height: 36,
      child: CustomPaint(painter: _PointerPainter()),
    );
  }
}

/// Paints a downward-pointing triangle used as the wheel pointer.
class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = AppColors.darkPrimary.withAlpha(60)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path.shift(const Offset(1, 2)), shadowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

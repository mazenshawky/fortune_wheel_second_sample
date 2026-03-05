import 'dart:math';

import 'package:flutter/material.dart';

import '../logic/weighted_selector.dart';
import '../models/option_model.dart';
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
  final List<WheelOption> _options = const [
    WheelOption(
      id: 1,
      title: 'Reward A',
      weight: 0.50,
      color: Color(0xFFE53935),
    ),
    WheelOption(
      id: 2,
      title: 'Reward B',
      weight: 0.25,
      color: Color(0xFF8E24AA),
    ),
    WheelOption(
      id: 3,
      title: 'Reward C',
      weight: 0.15,
      color: Color(0xFF1E88E5),
    ),
    WheelOption(
      id: 4,
      title: 'Reward D',
      weight: 0.10,
      color: Color(0xFF43A047),
    ),
  ];

  // ── Animation ────────────────────────────────────────────────────────
  late final AnimationController _controller;
  late Animation<double> _animation;
  double _currentAngle = 0.0; // accumulated angle in radians
  bool _isSpinning = false;

  final _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      // Duration will be set per-spin for variety.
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
    //
    //     Each segment spans an equal arc of (2π / N).
    //     The pointer sits at the TOP of the wheel (angle = −π/2 in
    //     standard math coordinates, but we draw from −π/2 already).
    //
    //     Because the wheel *rotates clockwise* as the angle increases,
    //     to land on segment `i` we need the wheel's rotation to place
    //     segment `i` under the pointer.
    //
    //     Segment i occupies angles [i * segmentAngle, (i+1) * segmentAngle).
    //     We pick a random spot within that segment for a natural look.
    final segmentAngle = 2 * pi / _options.length;
    final segmentCenter =
        segmentAngle * winnerIndex + _random.nextDouble() * segmentAngle;

    // We want the pointer (top, 0 rad at our drawing origin) to align
    // with that segment. Wheel rotation is *subtracted* from segment
    // positions, so target = full_turns + (2π − segmentCenter).
    final fullTurns = (5 + _random.nextInt(4)) * 2 * pi; // 5-8 full turns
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

    // Store reference to show result when done.
    _pendingWinnerIndex = winnerIndex;
  }

  int _pendingWinnerIndex = 0;

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _controller.removeStatusListener(_onAnimationStatus);
      _currentAngle = _animation.value % (2 * pi);
      setState(() => _isSpinning = false);

      // Show result dialog.
      _showResult(_options[_pendingWinnerIndex]);
    }
  }

  void _showResult(WheelOption winner) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => ResultDialog(winner: winner),
    ).then((_) {
      // Reset wheel angle after returning from the dialog.
      setState(() => _currentAngle = 0.0);
    });
  }

  // ── Build ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade900,
              Colors.indigo.shade900,
              Colors.black,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ──
              const SizedBox(height: 24),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.amberAccent, Colors.orangeAccent],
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
                  color: Colors.white.withAlpha(150),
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
                                Colors.grey.shade700,
                                Colors.grey.shade600,
                              ],
                            )
                          : const LinearGradient(
                              colors: [Colors.amberAccent, Colors.orangeAccent],
                            ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: _isSpinning
                          ? []
                          : [
                              BoxShadow(
                                color: Colors.amberAccent.withAlpha(100),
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
                        color: _isSpinning ? Colors.white54 : Colors.black87,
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
      ..color = Colors.amberAccent
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = Colors.black38
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = Path()
      ..moveTo(size.width / 2, size.height) // bottom center (tip)
      ..lineTo(0, 0) // top left
      ..lineTo(size.width, 0) // top right
      ..close();

    // Draw shadow first, then the triangle.
    canvas.drawPath(path.shift(const Offset(1, 2)), shadowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

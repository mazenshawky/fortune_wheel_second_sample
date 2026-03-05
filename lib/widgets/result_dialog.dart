import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../models/option_model.dart';
import '../theme/app_colors.dart';

/// A celebratory dialog shown when the wheel stops.
///
/// Displays confetti, the winning option title, and a
/// "Back to Home" button that pops to the root route.
class ResultDialog extends StatefulWidget {
  final WheelOption winner;

  const ResultDialog({super.key, required this.winner});

  @override
  State<ResultDialog> createState() => _ResultDialogState();
}

class _ResultDialogState extends State<ResultDialog> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    // Start confetti immediately when the dialog appears.
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // --- Card content ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFAF7FF), // very light purple
                    Color(0xFFF0EAFF), // soft lavender
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.floralLavender, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary,
                    blurRadius: 30,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Trophy icon
                  const Text('🏆', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 16),
                  // Title
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [AppColors.primary, AppColors.darkOrchid],
                    ).createShader(bounds),
                    child: const Text(
                      'You Won!',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Winning option
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: widget.winner.color.withAlpha(60),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: widget.winner.color.withAlpha(150),
                      ),
                    ),
                    child: Text(
                      widget.winner.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Back button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Pop the dialog, then pop back to home.
                        Navigator.of(context).pop(); // close dialog
                        Navigator.of(context).pop(); // back to home
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('Back to Home'),
                    ),
                  ),
                ],
              ),
            ),

            // --- Confetti ---
            ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              maxBlastForce: 20,
              minBlastForce: 8,
              emissionFrequency: 0.06,
              numberOfParticles: 25,
              gravity: 0.15,
              shouldLoop: false,
              colors: const [
                Colors.amberAccent,
                Colors.redAccent,
                Colors.greenAccent,
                Colors.blueAccent,
                Colors.pinkAccent,
                Colors.orangeAccent,
              ],
            ),
          ],
        ),
      ),
    );
  }
}

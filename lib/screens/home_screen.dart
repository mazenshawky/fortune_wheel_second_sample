import 'package:flutter/material.dart';

import 'fortune_wheel_screen.dart';

/// The landing page of the app.
///
/// Shows a centered title and a button that navigates
/// to the [FortuneWheelScreen].
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Decorative icon
              const Text('🎡', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 24),

              // Title
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.amberAccent, Colors.orangeAccent],
                ).createShader(bounds),
                child: const Text(
                  'Fortune Wheel',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Spin to win amazing rewards!',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withAlpha(180),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 48),

              // CTA button
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const FortuneWheelScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amberAccent.shade700,
                  foregroundColor: Colors.black87,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 36,
                    vertical: 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 8,
                  shadowColor: Colors.amberAccent.withAlpha(120),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                child: const Text('Open Fortune Wheel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

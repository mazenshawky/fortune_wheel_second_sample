import 'dart:math';

import '../models/option_model.dart';

/// Selects a winning option index using **weighted random selection**.
///
/// ### Algorithm (cumulative-weight / roulette-wheel selection):
///
/// 1. Generate a random number `r` in `[0, 1)`.
/// 2. Walk through the options, accumulating their weights.
/// 3. The first option whose cumulative weight exceeds `r` is the winner.
///
/// **Example with the default options:**
///
/// | Option   | Weight | Cumulative |
/// |----------|--------|------------|
/// | Reward A | 0.50   | 0.50       |
/// | Reward B | 0.25   | 0.75       |
/// | Reward C | 0.15   | 0.90       |
/// | Reward D | 0.10   | 1.00       |
///
/// If `r = 0.63`, cumulative first exceeds `r` at Reward B (0.75),
/// so Reward B wins.
///
/// This guarantees that over many spins the distribution of winners
/// matches the declared weights.
int weightedSelect(List<WheelOption> options, [Random? rng]) {
  final random = rng ?? Random();
  final r = random.nextDouble(); // random value in [0, 1)

  double cumulative = 0.0;
  for (int i = 0; i < options.length; i++) {
    cumulative += options[i].weight;
    if (r < cumulative) {
      return i;
    }
  }

  // Fallback – should only be reached due to floating-point rounding.
  return options.length - 1;
}

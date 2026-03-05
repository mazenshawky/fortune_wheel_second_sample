import 'dart:ui';

/// Represents a single option (segment) on the fortune wheel.
///
/// [weight] is a value between 0.0 and 1.0 indicating the probability
/// of this option being selected. The sum of all weights across all
/// options should equal 1.0.
///
/// Note: The visual segment size on the wheel is intentionally equal
/// for every option regardless of weight, so the player cannot
/// distinguish high-probability items from low-probability ones.
class WheelOption {
  final int id;
  final String title;
  final double weight;
  final Color color;

  const WheelOption({
    required this.id,
    required this.title,
    required this.weight,
    required this.color,
  });
}

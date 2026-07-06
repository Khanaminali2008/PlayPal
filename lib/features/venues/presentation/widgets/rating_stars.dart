import 'package:flutter/material.dart';

/// Displays a numeric [rating] as a row of filled/half/empty star icons.
class RatingStars extends StatelessWidget {
  final double rating;
  final double size;

  const RatingStars({super.key, required this.rating, this.size = 14});

  @override
  Widget build(BuildContext context) {
    const starCount = 5;
    final filled = rating.floor();
    final hasHalf = (rating - filled) >= 0.5;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(starCount, (i) {
        if (i < filled) {
          return Icon(Icons.star_rounded, color: const Color(0xFFF59E0B), size: size);
        } else if (i == filled && hasHalf) {
          return Icon(Icons.star_half_rounded, color: const Color(0xFFF59E0B), size: size);
        } else {
          return Icon(Icons.star_outline_rounded, color: const Color(0xFFF59E0B), size: size);
        }
      }),
    );
  }
}

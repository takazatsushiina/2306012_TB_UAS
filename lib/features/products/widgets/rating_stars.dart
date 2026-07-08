import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final double size;
  final bool interactive;
  final Function(int)? onRatingChanged;

  const RatingStars({super.key, required this.rating, this.size = 18, this.interactive = false, this.onRatingChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final starValue = i + 1;
        IconData icon;
        Color color;
        if (rating >= starValue) {
          icon = Icons.star_rounded;
          color = AppColors.starFilled;
        } else if (rating >= starValue - 0.5) {
          icon = Icons.star_half_rounded;
          color = AppColors.starFilled;
        } else {
          icon = Icons.star_outline_rounded;
          color = AppColors.starEmpty;
        }
        return GestureDetector(
          onTap: interactive ? () => onRatingChanged?.call(starValue) : null,
          child: Icon(icon, size: size, color: color),
        );
      }),
    );
  }
}

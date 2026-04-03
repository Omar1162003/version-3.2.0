// lib/features/review/rating_stars.dart
import 'package:flutter/material.dart';

/// Interactive or read-only 5-star rating widget.
///
/// Interactive mode: tap/drag a star to set the rating.
/// Read-only mode:   displays filled/half/empty stars based on [rating].
class RatingStars extends StatefulWidget {
  /// The current rating value (1–5 for interactive, 0.0–5.0 for read-only).
  final num rating;

  /// Called when the user selects a new integer rating. Null in read-only mode.
  final ValueChanged<int>? onRatingChanged;

  /// When true the widget only displays the rating without allowing interaction.
  final bool readOnly;

  /// Size of each star icon. (✅ استخدم size وليس starSize)
  final double size;

  /// Color of filled stars. Defaults to amber.
  final Color? filledColor;

  const RatingStars({
    super.key,
    required this.rating,
    this.onRatingChanged,
    this.readOnly = false,
    this.size = 28, // ✅ اسم المعامل هو size
    this.filledColor,
  });

  @override
  State<RatingStars> createState() => _RatingStarsState();
}

class _RatingStarsState extends State<RatingStars> {
  late int _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.rating.round().clamp(0, 5);
  }

  @override
  void didUpdateWidget(RatingStars old) {
    super.didUpdateWidget(old);
    if (old.rating != widget.rating) {
      _selected = widget.rating.round().clamp(0, 5);
    }
  }

  void _onTap(int star) {
    if (widget.readOnly) return;
    setState(() => _selected = star);
    widget.onRatingChanged?.call(star);
  }

  @override
  Widget build(BuildContext context) {
    final filled = widget.filledColor ?? Colors.amber.shade600;
    final empty = Colors.grey.shade400;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final starNumber = i + 1;
        final isFilled = widget.readOnly
            ? widget.rating >= starNumber - 0.25
            : _selected >= starNumber;

        final icon = isFilled ? Icons.star_rounded : Icons.star_outline_rounded;

        if (widget.readOnly) {
          return Icon(icon,
              size: widget.size, color: isFilled ? filled : empty);
        }

        return GestureDetector(
          onTap: () => _onTap(starNumber),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Icon(
              icon,
              key: ValueKey('$starNumber-$isFilled'),
              size: widget.size,
              color: isFilled ? filled : empty,
            ),
          ),
        );
      }),
    );
  }
}

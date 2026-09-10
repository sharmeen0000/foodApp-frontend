import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class VegIndicator extends StatelessWidget {
  final bool isVeg;
  final double size;

  const VegIndicator({
    super.key,
    required this.isVeg,
    this.size = 14.0,
  });

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? AppTheme.vegGreen : AppTheme.nonVegRed;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(3),
      ),
      alignment: Alignment.center,
      child: Container(
        width: size * 0.45,
        height: size * 0.45,
        decoration: BoxDecoration(
          color: color,
          shape: isVeg ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isVeg ? null : BorderRadius.circular(1),
        ),
      ),
    );
  }
}

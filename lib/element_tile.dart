import 'package:flutter/material.dart';

/// The category colors, gradient, symbol, and selection style used by Learn.
class ElementTile extends StatelessWidget {
  const ElementTile({
    super.key,
    required this.number,
    required this.symbol,
    required this.category,
    this.selected = false,
    this.highlightColor,
  });

  final int number;
  final String symbol;
  final String category;
  final bool selected;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final color = colorFor(number, category);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, Colors.white, 0.18)!,
            Color.lerp(color, Colors.black, 0.07)!,
          ],
        ),
        border: Border.all(
          color:
              highlightColor ??
              (selected
                  ? Colors.white
                  : Color.lerp(color, Colors.white, 0.47)!),
          width: selected || highlightColor != null ? 1.5 : 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color:
                highlightColor ??
                (selected
                    ? const Color(0xFF00EAFF)
                    : color.withValues(alpha: 0.45)),
            blurRadius: selected || highlightColor != null ? 6 : 2,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            symbol,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF063251),
              fontSize: symbol.length == 1 ? 15 : 13,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  static Color colorFor(int number, String elementCategory) {
    if (number == 1) return const Color(0xFF20BFF2);
    if (number == 8 || number == 16) {
      return const Color(0xFFF5D340);
    }
    final category = elementCategory.toLowerCase();
    if (category.contains('noble gas')) return const Color(0xFFF078B9);
    if (category.contains('halogen')) return const Color(0xFFF9CC40);
    if (category.contains('lanthanide') || category.contains('actinide')) {
      return const Color(0xFFB776EB);
    }
    if (category.contains('alkaline')) return const Color(0xFFF08DC7);
    if (category.contains('alkali')) return const Color(0xFFEC64D5);
    if (category.contains('transition metal') &&
        !category.contains('post-transition')) {
      return const Color(0xFF29B9F2);
    }
    return const Color(0xFF26D3AD);
  }
}

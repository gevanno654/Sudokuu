import 'package:flutter/material.dart';

/// The Sudokuu mark: a cobalt tile holding a 3x3 grid with one gold center.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40, this.showNumbers = false});

  final double size;
  final bool showNumbers;

  static const _numbers = <int, String>{
    0: '9',
    2: '4',
    4: '1',
    6: '7',
    8: '3',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final padding = size >= 64 ? 12.0 : 4.0;
    final gap = 4.0;
    final cellRadius = size * 0.0625;
    final numberStyle = TextStyle(
      fontFamily: 'Mulish',
      fontSize: size * 0.15,
      height: 1,
      fontWeight: FontWeight.w700,
      fontVariations: const [FontVariation('wght', 700)],
    );

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: GridView.count(
        crossAxisCount: 3,
        padding: EdgeInsets.zero,
        mainAxisSpacing: gap,
        crossAxisSpacing: gap,
        physics: const NeverScrollableScrollPhysics(),
        children: List<Widget>.generate(9, (index) {
          final isCenter = index == 4;
          final isPrimaryCell = index.isOdd;
          final color = isCenter
              ? const Color(0xFFFEF3C7)
              : isPrimaryCell
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerLowest;
          final textColor = isCenter
              ? const Color(0xFF92400E)
              : scheme.primary;
          final label = _numbers[index];

          return DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(cellRadius),
            ),
            child: showNumbers && label != null
                ? Center(
                    child: Text(
                      label,
                      style: numberStyle.copyWith(color: textColor),
                    ),
                  )
                : null,
          );
        }),
      ),
    );
  }
}
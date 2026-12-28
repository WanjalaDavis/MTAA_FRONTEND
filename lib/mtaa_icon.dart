import 'package:flutter/material.dart';

final ValueNotifier<int> mtaaIconStyle = ValueNotifier<int>(0);
final ValueNotifier<bool> mtaaChristmasIconDecorations = ValueNotifier<bool>(false);

class MtaaIcon extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double? size;
  final String? semanticLabel;
  final TextDirection? textDirection;
  final List<Shadow>? shadows;
  final double? fill;
  final double? weight;
  final double? grade;
  final double? opticalSize;
  final bool? applyTextScaling;

  const MtaaIcon(
    this.icon, {
    super.key,
    this.color,
    this.size,
    this.semanticLabel,
    this.textDirection,
    this.shadows,
    this.fill,
    this.weight,
    this.grade,
    this.opticalSize,
    this.applyTextScaling,
  });

  @override
  Widget build(BuildContext context) {
    if (mtaaIconStyle.value == 4) {
      // Keep the original Material glyph (never an emoji/font-dependent symbol)
      // and give it a restrained pastel glass finish with a soft 3D lift.
      final iconSize = size ?? 24.0;
      final palettes = <List<Color>>[
        [
          const Color(0xFFFFF0F5),
          const Color(0xFFF3BFD7),
          const Color(0xFFB98BCB),
        ],
        [
          const Color(0xFFE9FAFF),
          const Color(0xFFB6E7F3),
          const Color(0xFF83B8D8),
        ],
        [
          const Color(0xFFF0F8E9),
          const Color(0xFFCDE6B8),
          const Color(0xFF8CBF9D),
        ],
        [
          const Color(0xFFFFF4E7),
          const Color(0xFFF7D3A8),
          const Color(0xFFD7A5A0),
        ],
      ];
      final palette = palettes[icon.codePoint.abs() % palettes.length];
      return _withSeasonalHat(SizedBox(
        width: iconSize + 2,
        height: iconSize + 3,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: const Offset(0, 1.4),
              child: Icon(icon, size: iconSize, color: const Color(0x557B8CA2)),
            ),
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: palette,
                stops: const [0, .48, 1],
              ).createShader(bounds),
              child: Icon(
                icon,
                size: iconSize,
                color: Colors.white,
                semanticLabel: semanticLabel,
                textDirection: textDirection,
                applyTextScaling: applyTextScaling,
              ),
            ),
          ],
        ),
      ), iconSize);
    }
    return _withSeasonalHat(Icon(
      icon,
      color: color,
      size: size,
      semanticLabel: semanticLabel,
      textDirection: textDirection,
      shadows: shadows,
      fill: fill,
      weight: weight,
      grade: grade,
      opticalSize: opticalSize,
      applyTextScaling: applyTextScaling,
    ), size ?? 24.0);
  }

  Widget _withSeasonalHat(Widget iconWidget, double iconSize) =>
      ValueListenableBuilder<bool>(
        valueListenable: mtaaChristmasIconDecorations,
        child: iconWidget,
        builder: (context, festive, child) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            child!,
            if (festive)
              Positioned(
                top: -iconSize * .20,
                right: -iconSize * .18,
                child: CustomPaint(
                  size: Size(iconSize * .58, iconSize * .42),
                  painter: _SantaHatPainter(),
                ),
              ),
          ],
        ),
      );
}

class _SantaHatPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final red = Paint()..color = const Color(0xFFC6283D)..isAntiAlias = true;
    final white = Paint()..color = const Color(0xFFFFF8F2)..isAntiAlias = true;
    final hat = Path()
      ..moveTo(size.width * .04, size.height * .78)
      ..quadraticBezierTo(size.width * .36, size.height * .20, size.width * .82, size.height * .08)
      ..quadraticBezierTo(size.width * .88, size.height * .46, size.width * .72, size.height * .82)
      ..close();
    canvas.drawPath(hat, red);
    canvas.drawLine(
      Offset(size.width * .03, size.height * .78),
      Offset(size.width * .74, size.height * .82),
      white..strokeWidth = size.height * .20..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(size.width * .84, size.height * .10), size.height * .15, white);
  }

  @override
  bool shouldRepaint(covariant _SantaHatPainter oldDelegate) => false;
}

import 'package:flutter/material.dart';
import 'package:ubsi_sport/models/field_model.dart';

class FieldArtwork extends StatelessWidget {
  final FieldModel field;
  final double? height;
  final double? width;

  const FieldArtwork({super.key, required this.field, this.height, this.width});

  String get _sport {
    final type = field.type.toLowerCase();
    final name = field.name.toLowerCase();
    final value = '$type $name';

    if (value.contains('futsal') ||
        value.contains('soccer') ||
        value.contains('sepak')) {
      return 'futsal';
    }
    if (value.contains('badminton') || value.contains('bulu tangkis')) {
      return 'badminton';
    }
    if (value.contains('basket')) {
      return 'basket';
    }
    if (value.contains('voli') || value.contains('volleyball')) {
      return 'voli';
    }
    if (value.contains('padel')) {
      return 'padel';
    }
    return 'futsal';
  }

  _ArtColors get _colors {
    switch (_sport) {
      case 'badminton':
        return const _ArtColors(
          begin: Color(0xFF60A5FA),
          end: Color(0xFF7C3AED),
          accent: Color(0xFFBFDBFE),
        );
      case 'basket':
        return const _ArtColors(
          begin: Color(0xFFFBBF24),
          end: Color(0xFFEA580C),
          accent: Color(0xFFFDE68A),
        );
      case 'voli':
        return const _ArtColors(
          begin: Color(0xFFF472B6),
          end: Color(0xFFDB2777),
          accent: Color(0xFFFBCFE8),
        );
      case 'padel':
        return const _ArtColors(
          begin: Color(0xFF22D3EE),
          end: Color(0xFF0E7490),
          accent: Color(0xFFCFFAFE),
        );
      default:
        return const _ArtColors(
          begin: Color(0xFF34D399),
          end: Color(0xFF0F766E),
          accent: Color(0xFFA7F3D0),
        );
    }
  }

  IconData get _icon {
    switch (_sport) {
      case 'badminton':
        return Icons.sports_tennis_rounded;
      case 'basket':
        return Icons.sports_basketball_rounded;
      case 'voli':
        return Icons.sports_volleyball_rounded;
      case 'padel':
        return Icons.sports_tennis_rounded;
      default:
        return Icons.sports_soccer_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;

    return SizedBox(
      height: height,
      width: width,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shortest = constraints.biggest.shortestSide;
          final iconSize = shortest * 0.46;

          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.begin, colors.end],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  top: -shortest * 0.35,
                  left: -shortest * 0.2,
                  child: _Blob(
                    size: shortest * 1.15,
                    color: Colors.white.withOpacity(0.18),
                  ),
                ),
                Positioned(
                  bottom: -shortest * 0.4,
                  right: -shortest * 0.2,
                  child: _Blob(
                    size: shortest * 1.3,
                    color: colors.accent.withOpacity(0.22),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(painter: _CourtPainter(_sport)),
                ),
                Center(
                  child: Container(
                    width: shortest * 1.5,
                    height: shortest * 1.5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(0.24),
                          Colors.white.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Transform.rotate(
                    angle: -0.12,
                    child: Icon(
                      _icon,
                      size: iconSize,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: colors.end.withOpacity(0.55),
                          blurRadius: iconSize * 0.22,
                          offset: Offset(0, iconSize * 0.1),
                        ),
                        const Shadow(
                          color: Colors.white70,
                          blurRadius: 2,
                          offset: Offset(-1, -1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ArtColors {
  final Color begin;
  final Color end;
  final Color accent;

  const _ArtColors({
    required this.begin,
    required this.end,
    required this.accent,
  });
}

class _Blob extends StatelessWidget {
  final double size;
  final Color color;

  const _Blob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
      ),
    );
  }
}

class _CourtPainter extends CustomPainter {
  final String sport;

  const _CourtPainter(this.sport);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide < 90 ? 0.9 : 1.4
      ..color = Colors.white.withOpacity(0.22);

    final rect = Rect.fromLTWH(
      size.width * 0.1,
      size.height * 0.18,
      size.width * 0.8,
      size.height * 0.64,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide * 0.03)),
      paint,
    );

    switch (sport) {
      case 'badminton':
        canvas.drawLine(
          Offset(rect.center.dx, rect.top),
          Offset(rect.center.dx, rect.bottom),
          paint,
        );
        final quarter = rect.height / 4;
        canvas.drawLine(
          Offset(rect.left, rect.top + quarter),
          Offset(rect.right, rect.top + quarter),
          paint,
        );
        canvas.drawLine(
          Offset(rect.left, rect.bottom - quarter),
          Offset(rect.right, rect.bottom - quarter),
          paint,
        );
        break;
      case 'basket':
        canvas.drawLine(
          Offset(rect.left, rect.center.dy),
          Offset(rect.right, rect.center.dy),
          paint,
        );
        canvas.drawCircle(rect.center, rect.shortestSide * 0.14, paint);
        canvas.drawCircle(rect.center, rect.shortestSide * 0.04, paint);
        break;
      case 'voli':
        canvas.drawLine(
          Offset(rect.center.dx, rect.top),
          Offset(rect.center.dx, rect.bottom),
          paint,
        );
        canvas.drawLine(
          Offset(rect.left + rect.width * 0.22, rect.top),
          Offset(rect.left + rect.width * 0.22, rect.bottom),
          paint,
        );
        canvas.drawLine(
          Offset(rect.right - rect.width * 0.22, rect.top),
          Offset(rect.right - rect.width * 0.22, rect.bottom),
          paint,
        );
        break;
      case 'padel':
        // Net in the middle
        canvas.drawLine(
          Offset(rect.left, rect.center.dy),
          Offset(rect.right, rect.center.dy),
          paint,
        );
        // Service lines
        final serviceOffset = rect.height * 0.18;
        canvas.drawLine(
          Offset(rect.left, rect.center.dy - serviceOffset),
          Offset(rect.right, rect.center.dy - serviceOffset),
          paint,
        );
        canvas.drawLine(
          Offset(rect.left, rect.center.dy + serviceOffset),
          Offset(rect.right, rect.center.dy + serviceOffset),
          paint,
        );
        // Center service line
        canvas.drawLine(
          Offset(rect.center.dx, rect.center.dy - serviceOffset),
          Offset(rect.center.dx, rect.center.dy + serviceOffset),
          paint,
        );
        break;
      default:
        canvas.drawLine(
          Offset(rect.left, rect.center.dy),
          Offset(rect.right, rect.center.dy),
          paint,
        );
        canvas.drawCircle(rect.center, rect.shortestSide * 0.16, paint);
        final boxWidth = rect.width * 0.16;
        final boxHeight = rect.height * 0.4;
        canvas.drawRect(
          Rect.fromLTWH(
            rect.left,
            rect.center.dy - boxHeight / 2,
            boxWidth,
            boxHeight,
          ),
          paint,
        );
        canvas.drawRect(
          Rect.fromLTWH(
            rect.right - boxWidth,
            rect.center.dy - boxHeight / 2,
            boxWidth,
            boxHeight,
          ),
          paint,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CourtPainter oldDelegate) =>
      oldDelegate.sport != sport;
}

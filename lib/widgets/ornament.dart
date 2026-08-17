import 'package:flutter/material.dart';

/// The framed "page" the Arabic text sits in: a double rule with a small
/// rosette in every corner, echoing the printed layout of the collection.
class OrnamentalFrame extends StatelessWidget {
  const OrnamentalFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(22, 26, 22, 26),
    this.strokeScale = 1,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Multiplies the rule widths and the corner rosettes. Raised when the frame
  /// is drawn large, such as in the launcher artwork.
  final double strokeScale;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _FramePainter(
        color: scheme.primary.withValues(alpha: 0.55),
        accent: scheme.primary,
        scale: strokeScale,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter({
    required this.color,
    required this.accent,
    required this.scale,
  });

  final Color color;
  final Color accent;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * scale
      ..color = color;
    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7 * scale
      ..color = color.withValues(alpha: 0.5);

    final inset = 5 * scale;
    final outerRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(10 * scale),
    );
    final innerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, size.width - inset * 2, size.height - inset * 2),
      Radius.circular(7 * scale),
    );
    canvas.drawRRect(outerRect, outer);
    canvas.drawRRect(innerRect, inner);

    // A small diamond tucked into each corner of the outer rule.
    final rosette = Paint()..color = accent.withValues(alpha: 0.75);
    final margin = 11 * scale;
    final arm = 4 * scale;
    for (final corner in <Offset>[
      Offset(margin, margin),
      Offset(size.width - margin, margin),
      Offset(margin, size.height - margin),
      Offset(size.width - margin, size.height - margin),
    ]) {
      final path = Path()
        ..moveTo(corner.dx, corner.dy - arm)
        ..lineTo(corner.dx + arm, corner.dy)
        ..lineTo(corner.dx, corner.dy + arm)
        ..lineTo(corner.dx - arm, corner.dy)
        ..close();
      canvas.drawPath(path, rosette);
    }
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.accent != accent ||
      oldDelegate.scale != scale;
}

/// Rule with a centred diamond, used between the headings and the body text.
class OrnamentalDivider extends StatelessWidget {
  const OrnamentalDivider({super.key, this.width = 180});

  final double width;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary.withValues(alpha: 0.45);
    return SizedBox(
      width: width,
      height: 14,
      child: CustomPaint(painter: _DividerPainter(color)),
    );
  }
}

class _DividerPainter extends CustomPainter {
  const _DividerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..strokeWidth = 0.9;
    final middle = size.height / 2;
    const gap = 9.0;
    canvas.drawLine(
      Offset(0, middle),
      Offset(size.width / 2 - gap, middle),
      line,
    );
    canvas.drawLine(
      Offset(size.width / 2 + gap, middle),
      Offset(size.width, middle),
      line,
    );

    final diamond = Path()
      ..moveTo(size.width / 2, middle - 5)
      ..lineTo(size.width / 2 + 5, middle)
      ..lineTo(size.width / 2, middle + 5)
      ..lineTo(size.width / 2 - 5, middle)
      ..close();
    canvas.drawPath(diamond, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DividerPainter oldDelegate) => oldDelegate.color != color;
}

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Arabic passage rendered with the bundled Amiri face, always right-to-left
/// regardless of the surrounding interface direction.
class ArabicText extends StatelessWidget {
  const ArabicText(
    this.text, {
    super.key,
    required this.fontSize,
    this.color,
    this.selectable = false,
    this.textAlign = TextAlign.right,
    this.maxLines,
    this.height = 2.0,
    this.fontWeight = FontWeight.w400,
  });

  final String text;
  final double fontSize;
  final Color? color;
  final bool selectable;
  final TextAlign textAlign;
  final int? maxLines;
  final double height;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: arabicFontFamily,
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: selectable
          ? SelectableText(
              text,
              style: style,
              textAlign: textAlign,
              maxLines: maxLines,
              textDirection: TextDirection.rtl,
            )
          : Text(
              text,
              style: style,
              textAlign: textAlign,
              maxLines: maxLines,
              overflow: maxLines == null ? null : TextOverflow.ellipsis,
              textDirection: TextDirection.rtl,
            ),
    );
  }
}

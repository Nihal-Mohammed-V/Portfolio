import 'package:flutter/material.dart';

import 'fluid_text_stub.dart'
    if (dart.library.js_interop) 'fluid_text_web.dart';

/// Reusable cursor-driven WebGL2 fluid typography widget.
///
/// On Flutter Web (when WebGL2 + float render targets are available and reduced
/// motion is disabled), mounts the scoped `fluid_typography.js` simulation via
/// [HtmlElementView] and keeps accessible `<p>` DOM text for screen readers.
/// Automatically falls back to a normal static [Text] block on non-web builds,
/// reduced-motion preferences, unsupported WebGL2 devices, or context loss.
class FluidText extends StatelessWidget {
  final List<String> paragraphs;
  final String fontFamily;
  final double fontSize;
  final FontWeight fontWeight;
  final double lineHeight;
  final double paragraphSpacingEm;
  final Color textColor;
  final Color highlightColor;
  final double padX;
  final double padY;
  final void Function(double deltaY, double deltaX)? onWheel;

  const FluidText({
    super.key,
    required this.paragraphs,
    required this.fontFamily,
    required this.fontSize,
    this.fontWeight = FontWeight.w400,
    this.lineHeight = 1.62,
    this.paragraphSpacingEm = 1.15,
    required this.textColor,
    required this.highlightColor,
    this.padX = 0,
    this.padY = 0,
    this.onWheel,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      return FluidTextStaticFallback(
        paragraphs: paragraphs,
        fontFamily: fontFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        lineHeight: lineHeight,
        paragraphSpacingEm: paragraphSpacingEm,
        textColor: textColor,
        padX: padX,
        padY: padY,
      );
    }

    return buildFluidTextPlatform(
      key: key,
      paragraphs: paragraphs,
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      lineHeight: lineHeight,
      paragraphSpacingEm: paragraphSpacingEm,
      textColor: textColor,
      highlightColor: highlightColor,
      padX: padX,
      padY: padY,
      onWheel: onWheel,
    );
  }
}

/// Accessible static paragraph fallback shared across stub & web implementations.
class FluidTextStaticFallback extends StatelessWidget {
  final List<String> paragraphs;
  final String fontFamily;
  final double fontSize;
  final FontWeight fontWeight;
  final double lineHeight;
  final double paragraphSpacingEm;
  final Color textColor;
  final double padX;
  final double padY;

  const FluidTextStaticFallback({
    super.key,
    required this.paragraphs,
    required this.fontFamily,
    required this.fontSize,
    required this.fontWeight,
    required this.lineHeight,
    required this.paragraphSpacingEm,
    required this.textColor,
    required this.padX,
    required this.padY,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: const ['system-ui', 'sans-serif'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: lineHeight,
      color: textColor,
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padX, vertical: padY),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < paragraphs.length; i++) ...[
            if (i > 0) SizedBox(height: fontSize * paragraphSpacingEm),
            Text(paragraphs[i], style: style),
          ],
        ],
      ),
    );
  }
}

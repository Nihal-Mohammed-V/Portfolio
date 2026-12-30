import 'package:flutter/material.dart';

import 'fluid_text.dart';

Widget buildFluidTextPlatform({
  Key? key,
  required List<String> paragraphs,
  required String fontFamily,
  required double fontSize,
  required FontWeight fontWeight,
  required double lineHeight,
  required double paragraphSpacingEm,
  required Color textColor,
  required Color highlightColor,
  required double padX,
  required double padY,
  void Function(double deltaY, double deltaX)? onWheel,
}) {
  return FluidTextStaticFallback(
    key: key,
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

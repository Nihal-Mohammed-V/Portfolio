import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'fluid_text.dart';

@JS('FluidTypography')
external _FluidTypographyGlobal? get _fluidTypographyGlobal;

extension type _FluidTypographyGlobal._(JSObject _) implements JSObject {
  external _FluidInstance mount(
    web.HTMLElement element,
    _FluidMountOptions options,
  );
}

extension type _FluidInstance._(JSObject _) implements JSObject {
  external void update(_FluidUpdateOptions options);
  external void dispose();
}

extension type _FluidMountOptions._(JSObject _) implements JSObject {
  external factory _FluidMountOptions({
    required JSArray<JSString> paragraphs,
    required String fontFamily,
    required double fontSize,
    required int fontWeight,
    required double lineHeight,
    required double paragraphSpacing,
    required String textColor,
    required String highlightColor,
    required double padX,
    required double padY,
    required JSFunction onResize,
    required JSFunction onWheel,
    required JSFunction onFallback,
  });
}

extension type _FluidUpdateOptions._(JSObject _) implements JSObject {
  external factory _FluidUpdateOptions({
    required JSArray<JSString> paragraphs,
    required String fontFamily,
    required double fontSize,
    required int fontWeight,
    required double lineHeight,
    required double paragraphSpacing,
    required String textColor,
    required String highlightColor,
    required double padX,
    required double padY,
  });
}

int _viewIdCounter = 0;

String _colorToCssHex(Color color) {
  final argb = color.toARGB32();
  final rgb = argb & 0x00FFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0')}';
}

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
  return _FluidTextWeb(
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

class _FluidTextWeb extends StatefulWidget {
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

  const _FluidTextWeb({
    super.key,
    required this.paragraphs,
    required this.fontFamily,
    required this.fontSize,
    required this.fontWeight,
    required this.lineHeight,
    required this.paragraphSpacingEm,
    required this.textColor,
    required this.highlightColor,
    required this.padX,
    required this.padY,
    this.onWheel,
  });

  @override
  State<_FluidTextWeb> createState() => _FluidTextWebState();
}

class _FluidTextWebState extends State<_FluidTextWeb> {
  late final String _viewType;
  _FluidInstance? _instance;
  bool _useFallback = false;
  double? _measuredHeight;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _viewType = 'fluid-typography-${_viewIdCounter++}';

    final global = _fluidTypographyGlobal;
    if (global == null) {
      _useFallback = true;
      return;
    }

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
      final host = web.document.createElement('div') as web.HTMLDivElement;
      host.style.width = '100%';
      host.style.background = 'transparent';

      // Wait a microtask/frame so the element has been mounted into the DOM.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_disposed) return;
        _mountInstance(host);
      });
      return host;
    });
  }

  void _mountInstance(web.HTMLDivElement host) {
    final global = _fluidTypographyGlobal;
    if (global == null) {
      if (mounted) setState(() => _useFallback = true);
      return;
    }

    _instance?.dispose();
    _instance = global.mount(
      host,
      _FluidMountOptions(
        paragraphs: widget.paragraphs.map((p) => p.toJS).toList().toJS,
        fontFamily: widget.fontFamily,
        fontSize: widget.fontSize,
        fontWeight: widget.fontWeight.value,
        lineHeight: widget.lineHeight,
        paragraphSpacing: widget.paragraphSpacingEm,
        textColor: _colorToCssHex(widget.textColor),
        highlightColor: _colorToCssHex(widget.highlightColor),
        padX: widget.padX,
        padY: widget.padY,
        onResize: ((JSNumber height) {
          final h = height.toDartDouble;
          if (!_disposed && mounted && h > 0) {
            if (_measuredHeight == null || (_measuredHeight! - h).abs() > 0.5) {
              setState(() => _measuredHeight = h);
            }
          }
        }).toJS,
        onWheel: ((JSNumber deltaY, JSNumber deltaX) {
          if (!_disposed && mounted) {
            widget.onWheel?.call(deltaY.toDartDouble, deltaX.toDartDouble);
          }
        }).toJS,
        onFallback: ((JSString _) {
          if (!_disposed && mounted) {
            setState(() => _useFallback = true);
          }
        }).toJS,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant _FluidTextWeb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_useFallback) return;

    final changed = oldWidget.fontFamily != widget.fontFamily ||
        oldWidget.fontSize != widget.fontSize ||
        oldWidget.fontWeight != widget.fontWeight ||
        oldWidget.lineHeight != widget.lineHeight ||
        oldWidget.paragraphSpacingEm != widget.paragraphSpacingEm ||
        oldWidget.textColor != widget.textColor ||
        oldWidget.highlightColor != widget.highlightColor ||
        oldWidget.padX != widget.padX ||
        oldWidget.padY != widget.padY ||
        oldWidget.paragraphs.join('\n') != widget.paragraphs.join('\n');

    if (changed) {
      _instance?.update(
        _FluidUpdateOptions(
          paragraphs: widget.paragraphs.map((p) => p.toJS).toList().toJS,
          fontFamily: widget.fontFamily,
          fontSize: widget.fontSize,
          fontWeight: widget.fontWeight.value,
          lineHeight: widget.lineHeight,
          paragraphSpacing: widget.paragraphSpacingEm,
          textColor: _colorToCssHex(widget.textColor),
          highlightColor: _colorToCssHex(widget.highlightColor),
          padX: widget.padX,
          padY: widget.padY,
        ),
      );
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _instance?.dispose();
    _instance = null;
    super.dispose();
  }

  double _estimateHeight(double maxWidth) {
    final effectiveWidth = (maxWidth - widget.padX * 2).clamp(60.0, 2000.0);
    final style = TextStyle(
      fontFamily: widget.fontFamily,
      fontFamilyFallback: const ['system-ui', 'sans-serif'],
      fontSize: widget.fontSize,
      fontWeight: widget.fontWeight,
      height: widget.lineHeight,
    );

    double total = widget.padY * 2;
    for (int i = 0; i < widget.paragraphs.length; i++) {
      if (i > 0) total += widget.fontSize * widget.paragraphSpacingEm;
      final painter = TextPainter(
        text: TextSpan(text: widget.paragraphs[i], style: style),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: effectiveWidth);
      total += painter.height;
      painter.dispose();
    }
    return total.ceilToDouble() + 2;
  }

  @override
  Widget build(BuildContext context) {
    if (_useFallback) {
      return FluidTextStaticFallback(
        paragraphs: widget.paragraphs,
        fontFamily: widget.fontFamily,
        fontSize: widget.fontSize,
        fontWeight: widget.fontWeight,
        lineHeight: widget.lineHeight,
        paragraphSpacingEm: widget.paragraphSpacingEm,
        textColor: widget.textColor,
        padX: widget.padX,
        padY: widget.padY,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final fallbackHeight = _estimateHeight(constraints.maxWidth);
        final height = _measuredHeight ?? fallbackHeight;

        return Semantics(
          label: widget.paragraphs.join('\n\n'),
          child: SizedBox(
            width: double.infinity,
            height: height,
            child: HtmlElementView(viewType: _viewType),
          ),
        );
      },
    );
  }
}

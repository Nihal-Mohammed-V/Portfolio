import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_portfolio/core/theme/editorial_theme.dart';

class _ScatterSpec {
  final double dropOffsetY;
  final double scatterX;
  final double scatterY;
  final double rotZ;
  final double rotX;
  final double rotY;

  const _ScatterSpec({
    required this.dropOffsetY,
    required this.scatterX,
    required this.scatterY,
    required this.rotZ,
    required this.rotX,
    required this.rotY,
  });
}

/// Pure-Flutter 3D falling letter animation for the hero display name.
///
/// Choreography:
/// 1. Each 3D extruded letter drops from above one-by-one with gravity.
/// 2. Letters bounce on landing and tumble into a disorganized scattered pile.
/// 3. After a brief pause, a staggered elastic sweep reorganizes every letter
///    cleanly into the aligned name with a subtle cyan glint as each snaps home.
///
/// Tapping the name replays the sequence. Automatically renders static text
/// when `MediaQuery.disableAnimationsOf` (reduced motion) is enabled.
class FallingName3D extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Color depthColor;
  final Color glintColor;

  const FallingName3D({
    super.key,
    required this.text,
    required this.style,
    this.depthColor = const Color(0xFF334155),
    this.glintColor = EditorialColors.accent,
  });

  @override
  State<FallingName3D> createState() => _FallingName3DState();
}

class _FallingName3DState extends State<FallingName3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<_ScatterSpec> _specs;
  late int _letterCount;

  // Total choreography length (~4.4s): drop+bounce -> brief pause -> reassemble
  static const Duration _duration = Duration(milliseconds: 4400);

  @override
  void initState() {
    super.initState();
    _initSpecs();
    _controller = AnimationController(
      vsync: this,
      duration: _duration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.value = 1.0;
    } else if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant FallingName3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _initSpecs();
    }
  }

  void _initSpecs() {
    final rng = math.Random(2026);
    _letterCount = widget.text.replaceAll(' ', '').length;
    _specs = List.generate(_letterCount, (i) {
      final sign = i.isEven ? 1.0 : -1.0;
      return _ScatterSpec(
        dropOffsetY: -(170.0 + rng.nextDouble() * 90.0),
        scatterX: sign * (6.0 + rng.nextDouble() * 14.0),
        scatterY: 6.0 + rng.nextDouble() * 24.0,
        rotZ: sign * (0.14 + rng.nextDouble() * 0.36),
        rotX: (rng.nextDouble() - 0.5) * 0.72,
        rotY: (rng.nextDouble() - 0.5) * 0.85,
      );
    });
  }

  void _replay() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Damped physical bounce curve (0 -> 1 with realistic rebound hops).
  double _bounceDrop(double t) {
    if (t <= 0.0) return 0.0;
    if (t >= 1.0) return 1.0;
    const n1 = 7.5625;
    const d1 = 2.75;
    if (t < 1.0 / d1) {
      return n1 * t * t;
    } else if (t < 2.0 / d1) {
      final p = t - 1.5 / d1;
      return n1 * p * p + 0.75;
    } else if (t < 2.5 / d1) {
      final p = t - 2.25 / d1;
      return n1 * p * p + 0.9375;
    } else {
      final p = t - 2.625 / d1;
      return n1 * p * p + 0.984375;
    }
  }

  double _smoothInterval(double value, double start, double end) {
    if (value <= start) return 0.0;
    if (value >= end) return 1.0;
    return (value - start) / (end - start);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      return Semantics(
        header: true,
        label: widget.text,
        child: Text(widget.text, style: widget.style),
      );
    }

    final words = widget.text.split(' ');
    final baseColor = widget.style.color ?? EditorialColors.inkPrimary;
    final fontSize = widget.style.fontSize ?? 48.0;

    return Semantics(
      header: true,
      label: widget.text,
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: _replay,
            behavior: HitTestBehavior.opaque,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                final total = math.max(1, _letterCount);
                int globalIdx = 0;

                // Phase boundaries on normalized timeline [0..1]
                const dropWindowStart = 0.0;
                const dropStaggerSpan = 0.40;
                const dropDuration = 0.24;
                const organizeStart = 0.68;
                const organizeStaggerSpan = 0.16;
                const organizeDuration = 0.16;

                return Wrap(
                  spacing: fontSize * 0.28,
                  runSpacing: fontSize * 0.06,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final word in words)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int c = 0; c < word.length; c++)
                            Builder(
                              builder: (context) {
                                final idx = globalIdx++;
                                final spec = _specs[idx];
                                final frac = total > 1 ? idx / (total - 1) : 0.0;

                                // Phase 1: staggered gravity drop with bounce
                                final dStart = dropWindowStart + frac * dropStaggerSpan;
                                final dRaw = _smoothInterval(t, dStart, dStart + dropDuration);
                                final dropProgress = _bounceDrop(dRaw);

                                // Phase 3: staggered elastic magnetic reassembly
                                final oStart = organizeStart + frac * organizeStaggerSpan;
                                final oRaw = _smoothInterval(t, oStart, oStart + organizeDuration);
                                final organizeProgress = Curves.easeOutBack.transform(oRaw);
                                final clampedOrg = organizeProgress.clamp(0.0, 1.15);

                                // Blend opacity quickly as each letter enters from above
                                final opacity = (dRaw * 4.5).clamp(0.0, 1.0);

                                // Position interpolation: sky -> disorganized scatter -> aligned home
                                final fallY = spec.dropOffsetY * (1.0 - dropProgress) +
                                    spec.scatterY * dropProgress;
                                final tx = spec.scatterX * dropProgress * (1.0 - clampedOrg);
                                final ty = fallY * (1.0 - clampedOrg);

                                // 3D tumbling rotation: chaotic in air/pile -> 0 at aligned home
                                final spinFactor = (1.0 - dropProgress * 0.35) * (1.0 - oRaw);
                                final rz = spec.rotZ * spinFactor;
                                final rx = spec.rotX * spinFactor;
                                final ry = spec.rotY * spinFactor;

                                // Brief cyan glint as each letter snaps into final alignment
                                final glint = (oRaw > 0.0 && oRaw < 1.0)
                                    ? math.sin(oRaw * math.pi)
                                    : 0.0;
                                final faceColor = Color.lerp(
                                  baseColor,
                                  widget.glintColor,
                                  glint * 0.55,
                                )!;

                                // Extruded 3D depth fades away gently once settled flat
                                final depthStrength = (1.0 - oRaw).clamp(0.0, 1.0);

                                return Opacity(
                                  opacity: opacity,
                                  child: Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.0022)
                                      ..setTranslationRaw(tx, ty, 0.0)
                                      ..rotateX(rx)
                                      ..rotateY(ry)
                                      ..rotateZ(rz),
                                    child: _ExtrudedGlyph3D(
                                      char: word[c],
                                      style: widget.style.copyWith(color: faceColor),
                                      depthColor: Color.lerp(
                                        widget.depthColor,
                                        widget.glintColor,
                                        glint * 0.4,
                                      )!,
                                      depthStrength: depthStrength,
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders a single glyph with subtle stacked 3D side-depth layers while
/// falling/tumbling, flattening seamlessly into razor-sharp editorial type.
class _ExtrudedGlyph3D extends StatelessWidget {
  final String char;
  final TextStyle style;
  final Color depthColor;
  final double depthStrength;

  const _ExtrudedGlyph3D({
    required this.char,
    required this.style,
    required this.depthColor,
    required this.depthStrength,
  });

  @override
  Widget build(BuildContext context) {
    if (depthStrength <= 0.02) {
      return Text(char, style: style);
    }

    const layers = 3;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (int i = layers; i >= 1; i--)
          Transform.translate(
            offset: Offset(i * 1.15 * depthStrength, i * 1.45 * depthStrength),
            child: Text(
              char,
              style: style.copyWith(
                color: depthColor.withValues(
                  alpha: (0.42 + (layers - i) * 0.14) * depthStrength,
                ),
              ),
            ),
          ),
        Text(char, style: style),
      ],
    );
  }
}

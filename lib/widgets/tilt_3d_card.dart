import 'package:flutter/material.dart';
import 'package:flutter_portfolio/core/theme/editorial_theme.dart';

class _TiltState {
  final bool hovered;
  final Offset normalized; // -1..1

  const _TiltState({
    this.hovered = false,
    this.normalized = Offset.zero,
  });

  static const _TiltState idle = _TiltState();
}

/// Subtle 3D perspective tilt and dynamic surface sheen on pointer hover.
///
/// Uses a [ValueNotifier] + [RepaintBoundary] so pointer motion updates only
/// the GPU transform/sheen layer without rebuilding [child].
class Tilt3DCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Color backgroundColor;
  final double maxTilt;
  final VoidCallback? onTap;

  const Tilt3DCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.backgroundColor = EditorialColors.surface,
    this.maxTilt = 0.065,
    this.onTap,
  });

  @override
  State<Tilt3DCard> createState() => _Tilt3DCardState();
}

class _Tilt3DCardState extends State<Tilt3DCard> {
  final ValueNotifier<_TiltState> _tilt = ValueNotifier(_TiltState.idle);

  @override
  void dispose() {
    _tilt.dispose();
    super.dispose();
  }

  void _onHover(PointerEvent event) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || box.size.width == 0 || box.size.height == 0) return;

    final dx = ((event.localPosition.dx / box.size.width) - 0.5) * 2;
    final dy = ((event.localPosition.dy / box.size.height) - 0.5) * 2;
    final next = Offset(dx.clamp(-1.0, 1.0), dy.clamp(-1.0, 1.0));

    final current = _tilt.value;
    if (!current.hovered || (next - current.normalized).distanceSquared > 0.0004) {
      _tilt.value = _TiltState(hovered: true, normalized: next);
    }
  }

  void _onExit(PointerEvent _) {
    if (_tilt.value.hovered) {
      _tilt.value = _TiltState.idle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final cachedChild = RepaintBoundary(
      child: Padding(
        padding: widget.padding,
        child: widget.child,
      ),
    );

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onHover: _onHover,
      onExit: _onExit,
      child: GestureDetector(
        onTap: widget.onTap,
        child: ValueListenableBuilder<_TiltState>(
          valueListenable: _tilt,
          child: cachedChild,
          builder: (context, state, child) {
            final hovered = state.hovered;
            final norm = state.normalized;
            final allowMotion = !reduceMotion;
            final rotateY = (hovered && allowMotion) ? norm.dx * widget.maxTilt : 0.0;
            final rotateX = (hovered && allowMotion) ? -norm.dy * widget.maxTilt : 0.0;
            final lift = (hovered && allowMotion) ? -4.0 : 0.0;

            final matrix = Matrix4.identity()
              ..setEntry(3, 2, 0.0011)
              ..setTranslationRaw(0.0, lift, 0.0)
              ..rotateX(rotateX)
              ..rotateY(rotateY);

            return AnimatedContainer(
              duration: Duration(milliseconds: allowMotion ? 190 : 0),
              curve: Curves.easeOutCubic,
              transform: matrix,
              transformAlignment: Alignment.center,
              decoration: BoxDecoration(
                color: widget.backgroundColor,
                borderRadius: widget.borderRadius,
                border: Border.all(
                  color: hovered
                      ? EditorialColors.borderStrong
                      : EditorialColors.border,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: hovered ? 0.075 : 0.032,
                    ),
                    blurRadius: hovered ? 32 : 16,
                    offset: Offset(
                      (hovered && allowMotion) ? -norm.dx * 8 : 0,
                      (hovered && allowMotion) ? 18 - norm.dy * 4 : 6,
                    ),
                    spreadRadius: hovered ? -6 : -4,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: widget.borderRadius,
                child: Stack(
                  children: [
                    child!,
                    if (hovered && allowMotion)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: Alignment(norm.dx, norm.dy),
                                radius: 0.95,
                                colors: [
                                  Colors.white.withValues(alpha: 0.24),
                                  Colors.white.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

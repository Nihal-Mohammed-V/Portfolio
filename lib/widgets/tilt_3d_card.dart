import 'package:flutter/material.dart';
import 'package:flutter_portfolio/core/theme/editorial_theme.dart';

/// Subtle 3D perspective tilt and dynamic surface sheen on pointer hover.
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
  bool _hovered = false;
  Offset _localNormalized = Offset.zero; // -1..1

  void _onHover(PointerEvent event, Size size) {
    if (size.width == 0 || size.height == 0) return;
    final dx = ((event.localPosition.dx / size.width) - 0.5) * 2;
    final dy = ((event.localPosition.dy / size.height) - 0.5) * 2;
    setState(() {
      _hovered = true;
      _localNormalized = Offset(dx.clamp(-1.0, 1.0), dy.clamp(-1.0, 1.0));
    });
  }

  void _onExit(PointerEvent _) {
    setState(() {
      _hovered = false;
      _localNormalized = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rotateY = _hovered ? _localNormalized.dx * widget.maxTilt : 0.0;
    final rotateX = _hovered ? -_localNormalized.dy * widget.maxTilt : 0.0;
    final lift = _hovered ? -4.0 : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        return MouseRegion(
          cursor: widget.onTap != null
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onHover: (event) {
            final box = context.findRenderObject() as RenderBox?;
            if (box != null) {
              _onHover(event, box.size);
            }
          },
          onExit: _onExit,
          child: GestureDetector(
            onTap: widget.onTap,
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              tween: Tween(begin: 0, end: _hovered ? 1.0 : 0.0),
              builder: (context, hoverProgress, _) {
                final matrix = Matrix4.identity()
                  ..setEntry(3, 2, 0.0011)
                  ..setTranslationRaw(0.0, lift * hoverProgress, 0.0)
                  ..rotateX(rotateX)
                  ..rotateY(rotateY);

                return Transform(
                  alignment: Alignment.center,
                  transform: matrix,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: widget.backgroundColor,
                      borderRadius: widget.borderRadius,
                      border: Border.all(
                        color: _hovered
                            ? EditorialColors.borderStrong
                            : EditorialColors.border,
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: _hovered ? 0.075 : 0.032,
                          ),
                          blurRadius: _hovered ? 34 : 16,
                          offset: Offset(
                            _hovered ? -_localNormalized.dx * 8 : 0,
                            _hovered ? 18 - _localNormalized.dy * 4 : 6,
                          ),
                          spreadRadius: _hovered ? -6 : -4,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: widget.borderRadius,
                      child: Stack(
                        children: [
                          Padding(
                            padding: widget.padding,
                            child: widget.child,
                          ),
                          if (_hovered)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      center: Alignment(
                                        _localNormalized.dx,
                                        _localNormalized.dy,
                                      ),
                                      radius: 0.95,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.28),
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
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

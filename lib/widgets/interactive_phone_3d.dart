import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_portfolio/core/theme/editorial_theme.dart';

class _AppPreviewSpec {
  final String shortLabel;
  final String appName;
  final String subtitle;
  final String badge;

  const _AppPreviewSpec({
    required this.shortLabel,
    required this.appName,
    required this.subtitle,
    required this.badge,
  });
}

const List<_AppPreviewSpec> _previews = [
  _AppPreviewSpec(
    shortLabel: 'Gold KYC',
    appName: 'Gold Investment',
    subtitle: 'Trading & Face Landmarker KYC',
    badge: 'Live · Play & App Store',
  ),
  _AppPreviewSpec(
    shortLabel: 'QR Print',
    appName: 'Loyalty & QR Print',
    subtitle: 'BT / USB / Wi-Fi Thermal Queue',
    badge: 'Live · Play & App Store',
  ),
  _AppPreviewSpec(
    shortLabel: 'Pump Ops',
    appName: 'Petroleum Platform',
    subtitle: 'Mobile · Tablet · Flutter Web',
    badge: 'Live · SSE & WebSocket',
  ),
  _AppPreviewSpec(
    shortLabel: 'Dekozy AR',
    appName: 'Dekozy Store',
    subtitle: 'AR Previews & Stripe Checkout',
    badge: 'Personal · Web Admin',
  ),
];

/// Interactive 3D smartphone showcase with drag-to-orbit camera, layered
/// metallic bezel depth, ambient drift, and live Flutter app screen switchers.
class InteractivePhone3D extends StatefulWidget {
  const InteractivePhone3D({super.key});

  @override
  State<InteractivePhone3D> createState() => _InteractivePhone3DState();
}

class _InteractivePhone3DState extends State<InteractivePhone3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idleController;

  // User-controlled orbit angles (radians)
  double _yaw = -0.34;
  double _pitch = 0.14;
  double _targetYaw = -0.34;
  double _targetPitch = 0.14;
  bool _isDragging = false;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails _) {
    setState(() => _isDragging = true);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _targetYaw = (_targetYaw + details.delta.dx * 0.0085).clamp(-0.95, 0.95);
      _targetPitch = (_targetPitch - details.delta.dy * 0.0065).clamp(-0.48, 0.48);
      _yaw = _targetYaw;
      _pitch = _targetPitch;
    });
  }

  void _onPanEnd(DragEndDetails _) {
    setState(() {
      _isDragging = false;
      // Gently ease back toward a flattering hero angle while keeping feel
      _targetYaw = (_targetYaw * 0.65).clamp(-0.65, 0.65);
      _targetPitch = (_targetPitch * 0.65).clamp(-0.32, 0.32);
    });
  }

  void _resetAngle() {
    setState(() {
      _targetYaw = -0.34;
      _targetPitch = 0.14;
      _yaw = -0.34;
      _pitch = 0.14;
    });
  }

  void _selectPreview(int index) {
    setState(() {
      _activeIndex = index;
      // Subtle playful 3D nudge when switching screens
      _targetYaw = index.isEven ? -0.32 : 0.28;
      _targetPitch = index.isEven ? 0.12 : 0.10;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = EditorialLayout.isMobile(context);
    final double phoneWidth = isMobile ? 236 : 268;
    final double phoneHeight = isMobile ? 484 : 548;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Interactive drag-to-orbit 3D stage
        GestureDetector(
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          onDoubleTap: _resetAngle,
          child: MouseRegion(
            cursor: _isDragging
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
            child: AnimatedBuilder(
              animation: _idleController,
              builder: (context, _) {
                final t = _idleController.value * math.pi * 2;
                final floatY = _isDragging ? 0.0 : math.sin(t) * 7.0;
                final idleYaw = _isDragging ? 0.0 : math.sin(t * 0.5) * 0.08;
                final idlePitch = _isDragging ? 0.0 : math.cos(t * 0.5) * 0.03;

                // Smooth lerp toward target when not dragging
                if (!_isDragging) {
                  _yaw += (_targetYaw - _yaw) * 0.08;
                  _pitch += (_targetPitch - _pitch) * 0.08;
                }

                final effectiveYaw = _yaw + idleYaw;
                final effectivePitch = _pitch + idlePitch;

                return SizedBox(
                  width: phoneWidth + 110,
                  height: phoneHeight + 64,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Grounded ambient studio pedestal shadow
                      Positioned(
                        bottom: 10,
                        child: Transform.translate(
                          offset: Offset(effectiveYaw * 18, 0),
                          child: Container(
                            width: phoneWidth * (0.86 - effectiveYaw.abs() * 0.14),
                            height: 26,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(100),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.14),
                                  blurRadius: 34,
                                  spreadRadius: 2,
                                ),
                                BoxShadow(
                                  color: EditorialColors.accent
                                      .withValues(alpha: 0.09),
                                  blurRadius: 56,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Subtle architectural halo ring behind device
                      Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateX(effectivePitch * 0.45)
                          ..rotateY(effectiveYaw * 0.45),
                        child: Container(
                          width: phoneWidth + 72,
                          height: phoneWidth + 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: EditorialColors.borderStrong
                                  .withValues(alpha: 0.55),
                              width: 1,
                            ),
                          ),
                        ),
                      ),

                      // Floating metadata chip (top-left, parallax layer)
                      if (!isMobile)
                        Positioned(
                          top: 66,
                          left: 0,
                          child: Transform.translate(
                            offset: Offset(-effectiveYaw * 16, floatY * 0.55),
                            child: _FloatingBadge(
                              label: 'BLoC · DDD',
                              sub: '300+ APIs',
                            ),
                          ),
                        ),

                      // Floating metadata chip (bottom-right, parallax layer)
                      if (!isMobile)
                        Positioned(
                          bottom: 84,
                          right: 0,
                          child: Transform.translate(
                            offset: Offset(-effectiveYaw * 14, -floatY * 0.45),
                            child: const _FloatingBadge(
                              label: '5 Apps Live',
                              sub: 'Play & App Store',
                            ),
                          ),
                        ),

                      // The 3D layered smartphone body
                      Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.00125)
                          ..translateByDouble(0.0, floatY - 6, 0.0, 1.0)
                          ..rotateX(effectivePitch)
                          ..rotateY(effectiveYaw),
                        child: _buildLayeredPhone(
                          width: phoneWidth,
                          height: phoneHeight,
                          yaw: effectiveYaw,
                          pitch: effectivePitch,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Subtle drag hint
        Text(
          'DRAG TO ORBIT  ·  DOUBLE-CLICK TO RESET',
          style: EditorialTheme.mono(
            size: 10,
            color: EditorialColors.inkMuted,
            letterSpacing: 0.14,
          ),
        ),

        const SizedBox(height: 16),

        // Live mockup switcher pills
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_previews.length, (i) {
            final selected = i == _activeIndex;
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => _selectPreview(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? EditorialColors.inkPrimary
                        : EditorialColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selected
                          ? EditorialColors.inkPrimary
                          : EditorialColors.border,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    _previews[i].shortLabel,
                    style: EditorialTheme.mono(
                      size: 11,
                      weight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? Colors.white
                          : EditorialColors.inkSecondary,
                      letterSpacing: 0.04,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildLayeredPhone({
    required double width,
    required double height,
    required double yaw,
    required double pitch,
  }) {
    // Stacked Z-depth slices simulate real machined aluminum frame thickness
    const int slices = 6;
    const double sliceStep = -2.4;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          for (int i = slices; i >= 1; i--)
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setTranslationRaw(
                  -yaw * i * 2.2,
                  pitch * i * 1.4,
                  i * sliceStep,
                ),
              child: Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(42),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: i == slices
                        ? const [Color(0xFF232528), Color(0xFF141517)]
                        : const [Color(0xFF42454A), Color(0xFF26282C)],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                    width: 0.8,
                  ),
                ),
              ),
            ),

          // Front glass face + display screen
          Container(
            width: width,
            height: height,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(42),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF2D2F33),
                  Color(0xFF141517),
                  Color(0xFF222428),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 32,
                  offset: Offset(-yaw * 22, 22),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(33),
              child: Stack(
                children: [
                  // Screen background
                  Container(color: const Color(0xFFFAF9F6)),

                  // Screen content
                  Column(
                    children: [
                      // Status bar + dynamic island
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '9:41',
                              style: EditorialTheme.mono(
                                size: 10,
                                weight: FontWeight.w600,
                                color: EditorialColors.inkPrimary,
                              ),
                            ),
                            Container(
                              width: 68,
                              height: 19,
                              decoration: BoxDecoration(
                                color: const Color(0xFF141413),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            const Row(
                              children: [
                                Icon(Icons.wifi_rounded,
                                    size: 12, color: EditorialColors.inkPrimary),
                                SizedBox(width: 4),
                                Icon(Icons.battery_full_rounded,
                                    size: 13, color: EditorialColors.inkPrimary),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Animated mockup app body
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 340),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0.06, 0.02),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: KeyedSubtree(
                            key: ValueKey(_activeIndex),
                            child: _buildMockupScreen(_activeIndex),
                          ),
                        ),
                      ),

                      // Home indicator bar
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8, top: 4),
                        child: Container(
                          width: 96,
                          height: 4,
                          decoration: BoxDecoration(
                            color: EditorialColors.inkPrimary
                                .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Specular glass reflection reacting to 3D orbit angle
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment(-0.8 + yaw * 0.8, -1.0),
                            end: Alignment(0.8 + yaw * 0.4, 0.9),
                            colors: [
                              Colors.white.withValues(alpha: 0.22),
                              Colors.white.withValues(alpha: 0.0),
                              Colors.white.withValues(alpha: 0.04),
                            ],
                            stops: const [0.0, 0.36, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMockupScreen(int index) {
    switch (index) {
      case 0:
        return const _GoldAppMockup();
      case 1:
        return const _QrPrintMockup();
      case 2:
        return const _PumpOpsMockup();
      default:
        return const _DekozyArMockup();
    }
  }
}

class _FloatingBadge extends StatelessWidget {
  final String label;
  final String sub;

  const _FloatingBadge({required this.label, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: EditorialColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EditorialColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: EditorialTheme.heading(
              size: 12,
              weight: FontWeight.w700,
              color: EditorialColors.inkPrimary,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            sub,
            style: EditorialTheme.mono(
              size: 9.5,
              color: EditorialColors.inkMuted,
              letterSpacing: 0.04,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldAppMockup extends StatelessWidget {
  const _GoldAppMockup();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Gold Vault',
                  style: EditorialTheme.heading(size: 15, weight: FontWeight.w700)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: EditorialColors.statusLiveBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'KYC OK',
                  style: EditorialTheme.mono(
                    size: 9,
                    weight: FontWeight.w600,
                    color: EditorialColors.statusLive,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: EditorialColors.inkPrimary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '24K LIVE RATE / GM',
                  style: EditorialTheme.mono(
                    size: 9,
                    color: Colors.white60,
                    letterSpacing: 0.08,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '₹8,940.00',
                  style: EditorialTheme.display(
                    size: 24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const CustomPaint(painter: _MiniSparklinePainter()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _MockRowCard(
            icon: Icons.face_retouching_natural_rounded,
            title: 'Face Landmarker',
            sub: 'Native channel verified',
            accent: EditorialColors.gold,
            bg: EditorialColors.goldBg,
          ),
          const SizedBox(height: 8),
          _MockRowCard(
            icon: Icons.savings_outlined,
            title: 'Monthly Gold Scheme',
            sub: 'Auto-saved · 11/12 paid',
            accent: EditorialColors.accent,
            bg: EditorialColors.accentSoft,
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: EditorialColors.gold,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'Buy 24K Gold',
                style: EditorialTheme.heading(
                  size: 12,
                  weight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _QrPrintMockup extends StatelessWidget {
  const _QrPrintMockup();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Loyalty & QR Print',
              style: EditorialTheme.heading(size: 15, weight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text('Thermal printer queue active',
              style: EditorialTheme.body(size: 10.5, color: EditorialColors.inkMuted)),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: EditorialColors.border),
            ),
            child: Column(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: EditorialColors.canvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EditorialColors.border),
                  ),
                  child: const Icon(
                    Icons.qr_code_2_rounded,
                    size: 76,
                    color: EditorialColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'TICKET #A-2049',
                  style: EditorialTheme.mono(
                    size: 10.5,
                    weight: FontWeight.w600,
                    color: EditorialColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '240 pts credited',
                  style: EditorialTheme.body(
                    size: 10.5,
                    color: EditorialColors.statusLive,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _MockRowCard(
            icon: Icons.bluetooth_connected_rounded,
            title: 'Bluetooth · USB · Wi-Fi',
            sub: 'Custom platform channels',
            accent: EditorialColors.accent,
            bg: EditorialColors.accentSoft,
          ),
          const SizedBox(height: 8),
          _MockRowCard(
            icon: Icons.layers_outlined,
            title: 'Floating Overlay Queue',
            sub: 'Zero race conditions',
            accent: EditorialColors.statusLive,
            bg: EditorialColors.statusLiveBg,
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: EditorialColors.inkPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'Print Thermal Receipt',
                style: EditorialTheme.heading(
                  size: 12,
                  weight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _PumpOpsMockup extends StatelessWidget {
  const _PumpOpsMockup();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Station Ops',
                  style: EditorialTheme.heading(size: 15, weight: FontWeight.w700)),
              Text(
                'SSE LIVE',
                style: EditorialTheme.mono(
                  size: 9,
                  weight: FontWeight.w600,
                  color: EditorialColors.statusLive,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(child: _MiniStatTile(label: 'BAY 01', value: '1,420 L')),
              SizedBox(width: 8),
              Expanded(child: _MiniStatTile(label: 'BAY 02', value: '985 L')),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: const [
              Expanded(child: _MiniStatTile(label: 'SHIFT', value: 'Active')),
              SizedBox(width: 8),
              Expanded(child: _MiniStatTile(label: 'SYNC', value: '0.2s')),
            ],
          ),
          const SizedBox(height: 12),
          _MockRowCard(
            icon: Icons.devices_rounded,
            title: 'Adaptive Multi-Device',
            sub: 'Mobile, tablet & Flutter Web',
            accent: EditorialColors.accent,
            bg: EditorialColors.accentSoft,
          ),
          const SizedBox(height: 8),
          _MockRowCard(
            icon: Icons.sync_rounded,
            title: 'DDD + BLoC Stream',
            sub: 'Real-time station telemetry',
            accent: EditorialColors.statusLive,
            bg: EditorialColors.statusLiveBg,
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: EditorialColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'Close Shift Summary  →',
                style: EditorialTheme.heading(
                  size: 11.5,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _DekozyArMockup extends StatelessWidget {
  const _DekozyArMockup();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dekozy.',
              style: EditorialTheme.heading(size: 16, weight: FontWeight.w700)),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            height: 142,
            decoration: BoxDecoration(
              color: EditorialColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: EditorialColors.border),
            ),
            child: Stack(
              children: [
                const Center(
                  child: Icon(
                    Icons.chair_outlined,
                    size: 62,
                    color: EditorialColors.inkPrimary,
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: EditorialColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: EditorialColors.border),
                    ),
                    child: Text(
                      'AR VIEW',
                      style: EditorialTheme.mono(
                        size: 8.5,
                        weight: FontWeight.w600,
                        color: EditorialColors.inkPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nordic Lounge Chair',
                style: EditorialTheme.heading(size: 13, weight: FontWeight.w600),
              ),
              Text(
                '\$249',
                style: EditorialTheme.mono(
                  size: 12,
                  weight: FontWeight.w600,
                  color: EditorialColors.inkPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Oak frame · Linen upholstery',
            style: EditorialTheme.body(size: 10.5, color: EditorialColors.inkMuted),
          ),
          const SizedBox(height: 12),
          _MockRowCard(
            icon: Icons.credit_card_rounded,
            title: 'Stripe & Firebase',
            sub: 'Cloudinary + Web Admin Panel',
            accent: EditorialColors.accent,
            bg: EditorialColors.accentSoft,
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: EditorialColors.inkPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'Preview in Room (AR)',
                style: EditorialTheme.heading(
                  size: 12,
                  weight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _MockRowCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final Color accent;
  final Color bg;

  const _MockRowCard({
    required this.icon,
    required this.title,
    required this.sub,
    required this.accent,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EditorialColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: accent),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: EditorialTheme.heading(
                    size: 11,
                    weight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  sub,
                  style: EditorialTheme.body(
                    size: 9.5,
                    color: EditorialColors.inkMuted,
                    height: 1.25,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatTile extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EditorialColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: EditorialTheme.mono(
              size: 8.5,
              color: EditorialColors.inkMuted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: EditorialTheme.heading(size: 13.5, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _MiniSparklinePainter extends CustomPainter {
  const _MiniSparklinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD6B260)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final points = [0.72, 0.64, 0.68, 0.45, 0.52, 0.34, 0.38, 0.22, 0.28, 0.16];
    for (int i = 0; i < points.length; i++) {
      final x = (size.width - 16) * (i / (points.length - 1)) + 8;
      final y = size.height * points[i];
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

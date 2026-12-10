import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/client_config_repository.dart';

class ScanOverlay extends ConsumerStatefulWidget {
  final bool active;
  final String? label;
  const ScanOverlay({super.key, this.active = true, this.label});
  @override
  ConsumerState<ScanOverlay> createState() => _ScanOverlayState();
}

class _ScanOverlayState extends ConsumerState<ScanOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: ref.read(clientConfigProvider).scanDuration,
  );

  void _updateAnimation() {
    if (widget.active && !MediaQuery.disableAnimationsOf(context)) {
      _animation.repeat(reverse: true);
    } else {
      _animation.stop();
      _animation.value = 0.5;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAnimation();
  }

  @override
  void didUpdateWidget(covariant ScanOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _updateAnimation();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Stack(
      fit: StackFit.expand,
      children: [
        const CustomPaint(painter: _FramePainter()),
        Positioned(
          top: 16,
          left: 17,
          right: 17,
          child: Row(
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: Color(0xffc9f28f),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'FRESHLIFE / VISION STUDIO',
                  style: TextStyle(
                    color: Color(0xffe2f3cf),
                    fontSize: 8,
                    letterSpacing: 1.4,
                    shadows: [Shadow(blurRadius: 8, color: Colors.black)],
                  ),
                ),
              ),
              Text(
                widget.label ??
                    (widget.active ? 'LIVE PREVIEW' : 'PHOTO CAPTURED'),
                style: const TextStyle(
                  color: Color(0xffdaf5b6),
                  fontSize: 7,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        Positioned.fill(
          left: 25,
          right: 25,
          top: 40,
          bottom: 40,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) => Align(
              alignment: Alignment(0, -0.7 + _animation.value * 1.4),
              child: Container(
                height: 1,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Color(0xffd9ffa4),
                      Colors.transparent,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(color: Color(0xffb6df81), blurRadius: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      size.width * .1,
      size.height * .16,
      size.width * .8,
      size.height * .68,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x55d9ffa4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(17)),
      paint,
    );
    paint
      ..strokeWidth = 2
      ..color = const Color(0xffd9ffa4)
      ..strokeCap = StrokeCap.round;
    const length = 28.0;
    const radius = 16.0;
    final path = Path()
      ..moveTo(rect.left, rect.top + length)
      ..lineTo(rect.left, rect.top + radius)
      ..quadraticBezierTo(rect.left, rect.top, rect.left + radius, rect.top)
      ..lineTo(rect.left + length, rect.top)
      ..moveTo(rect.right - length, rect.top)
      ..lineTo(rect.right - radius, rect.top)
      ..quadraticBezierTo(rect.right, rect.top, rect.right, rect.top + radius)
      ..lineTo(rect.right, rect.top + length)
      ..moveTo(rect.right, rect.bottom - length)
      ..lineTo(rect.right, rect.bottom - radius)
      ..quadraticBezierTo(
        rect.right,
        rect.bottom,
        rect.right - radius,
        rect.bottom,
      )
      ..lineTo(rect.right - length, rect.bottom)
      ..moveTo(rect.left + length, rect.bottom)
      ..lineTo(rect.left + radius, rect.bottom)
      ..quadraticBezierTo(
        rect.left,
        rect.bottom,
        rect.left,
        rect.bottom - radius,
      )
      ..lineTo(rect.left, rect.bottom - length);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FramePainter oldDelegate) => false;
}

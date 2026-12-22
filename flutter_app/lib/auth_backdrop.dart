import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class AuthBackdrop extends StatefulWidget {
  const AuthBackdrop({super.key});

  @override
  State<AuthBackdrop> createState() => _AuthBackdropState();
}

class _AuthBackdropState extends State<AuthBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.stop();
    } else if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _AuroraPainter(
          controller,
          Theme.of(context).brightness == Brightness.dark,
        ),
        size: Size.infinite,
      ),
    ),
  );
}

class _AuroraPainter extends CustomPainter {
  final Animation<double> animation;
  final bool dark;
  _AuroraPainter(this.animation, this.dark) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value * math.pi * 2;
    final bounds = Offset.zero & size;
    canvas.save();
    canvas.clipRect(bounds);
    final radius = math.max(size.width, size.height) * .72;
    void glow(Offset center, Color color) {
      final tint = color.withValues(alpha: dark ? .28 : .48);
      final paint = Paint()
        ..shader = RadialGradient(colors: [tint, tint.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    glow(
      Offset(
        size.width * (.12 + .12 * math.sin(t)),
        size.height * (.12 + .1 * math.cos(t)),
      ),
      const Color(0xff9564ff),
    );
    glow(
      Offset(
        size.width * (.94 + .1 * math.cos(t)),
        size.height * (.86 + .1 * math.sin(t)),
      ),
      const Color(0xff22d3ee),
    );
    glow(
      Offset(
        size.width * (.23 + .14 * math.cos(t)),
        size.height * (.95 + .08 * math.sin(t)),
      ),
      const Color(0xfff472b6),
    );

    final grid = Paint()
      ..color = const Color(0xff8b5cf6).withValues(alpha: dark ? .12 : .09)
      ..strokeWidth = 1;
    final shift = (animation.value * 48) % 48;
    for (double x = shift - 48; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = shift - 48; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    for (int i = 0; i < 24; i++) {
      final x = size.width * ((i * 37 + 7) % 100) / 100;
      final y =
          size.height * ((i * 53 + 11) % 100) / 100 + 12 * math.sin(t + i);
      final alpha = .35 + .2 * math.sin(t + i);
      canvas.drawCircle(
        Offset(x, y),
        1.5 + i % 3 * .4,
        Paint()..color = const Color(0xffa78bfa).withValues(alpha: alpha),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter oldDelegate) =>
      oldDelegate.dark != dark || oldDelegate.animation != animation;
}

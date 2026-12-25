import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../animations/pet_action.dart';
import '../models/pet_appearance.dart';

class AnimatedPip extends StatefulWidget {
  const AnimatedPip({
    super.key,
    this.action = PetAction.idle,
    this.appearance = const PetAppearance(),
    this.talkAmplitude = 0,
  });

  final PetAction action;
  final PetAppearance appearance;
  final double talkAmplitude;

  @override
  State<AnimatedPip> createState() => _AnimatedPipState();
}

class _AnimatedPipState extends State<AnimatedPip>
    with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _blinkController;
  late final AnimationController _actionController;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
    _actionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _startActionIfNeeded();
  }

  @override
  void didUpdateWidget(AnimatedPip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.action != widget.action) {
      _startActionIfNeeded();
    }
  }

  void _startActionIfNeeded() {
    if (widget.action == PetAction.idle ||
        widget.action == PetAction.sleep ||
        widget.action == PetAction.talk) {
      _actionController.stop();
      _actionController.value = 0;
      return;
    }
    _actionController
      ..duration = Duration(
        milliseconds: widget.action == PetAction.walk ? 1400 : 900,
      )
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _idleController.dispose();
    _blinkController.dispose();
    _actionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Pip, the animated pet',
      button: true,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _idleController,
            _blinkController,
            _actionController,
          ]),
          builder: (context, child) {
            final blinkCycle = (_blinkController.value * 8) % 1;
            final blink = blinkCycle > 0.92 && blinkCycle < 0.98
                ? 1 - ((blinkCycle - 0.92) / 0.06)
                : 1.0;
            return CustomPaint(
              painter: _PipPainter(
                appearance: widget.appearance,
                action: widget.action,
                breath: _idleController.value,
                blink: blink,
                actionProgress: _actionController.value,
                talkAmplitude: widget.talkAmplitude.clamp(0, 1).toDouble(),
              ),
              child: const SizedBox.expand(),
            );
          },
        ),
      ),
    );
  }
}

class _PipPainter extends CustomPainter {
  const _PipPainter({
    required this.appearance,
    required this.action,
    required this.breath,
    required this.blink,
    required this.actionProgress,
    required this.talkAmplitude,
  });

  final PetAppearance appearance;
  final PetAction action;
  final double breath;
  final double blink;
  final double actionProgress;
  final double talkAmplitude;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 260, size.height / 330);
    final centerX = size.width / 2;
    final breathOffset = math.sin(breath * math.pi * 2) * 1.8;

    canvas.translate(centerX, size.height * 0.78);
    canvas.scale(scale);
    canvas.translate(0, breathOffset);

    if (action == PetAction.jump) {
      final jump = math.sin(actionProgress * math.pi);
      canvas.translate(0, -jump * 55);
    } else if (action == PetAction.walk) {
      canvas.translate(math.sin(actionProgress * math.pi * 4) * 8, 0);
      canvas.rotate(math.sin(actionProgress * math.pi * 4) * 0.025);
    } else if (action == PetAction.celebrate) {
      canvas.translate(
        0,
        -math.sin(actionProgress * math.pi * 2) * 12,
      );
    }

    _paintShadow(canvas);
    _paintTail(canvas);
    _paintBody(canvas);
    _paintLegs(canvas);
    _paintHead(canvas);
  }

  void _paintShadow(Canvas canvas) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, 145),
        width: 175,
        height: 34,
      ),
      Paint()
        ..color = const Color(0x25384B55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
  }

  void _paintTail(Canvas canvas) {
    final sway = action == PetAction.walk
        ? math.sin(actionProgress * math.pi * 4) * 0.18
        : math.sin(breath * math.pi * 2) * 0.12;
    canvas.save();
    canvas.translate(-76, 62);
    canvas.rotate(-0.65 + sway);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-16, -78, 32, 96),
        const Radius.circular(16),
      ),
      Paint()
        ..shader = LinearGradient(
          colors: [appearance.furDark, appearance.fur],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ).createShader(const Rect.fromLTWH(-16, -78, 32, 96)),
    );
    canvas.restore();
  }

  void _paintBody(Canvas canvas) {
    final bodyRect = Rect.fromCenter(
      center: Offset(0, 50),
      width: 150,
      height: 190,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, const Radius.circular(70)),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.45),
          radius: 0.9,
          colors: [appearance.fur, appearance.furDark],
        ).createShader(bodyRect),
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(0, 78),
        width: 92,
        height: 118,
      ),
      Paint()..color = appearance.belly,
    );

    final collarRect = const Rect.fromLTWH(-66, 10, 132, 18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(collarRect, const Radius.circular(9)),
      Paint()..color = appearance.accent,
    );
  }

  void _paintLegs(Canvas canvas) {
    final legPaint = Paint()
      ..shader = LinearGradient(
        colors: [appearance.fur, appearance.furDark],
      ).createShader(const Rect.fromLTWH(-90, 120, 180, 42));
    final leftOffset =
        action == PetAction.walk ? math.sin(actionProgress * math.pi * 4) * 10 : 0;
    final rightOffset =
        action == PetAction.walk ? -math.sin(actionProgress * math.pi * 4) * 10 : 0;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset((-48 + leftOffset).toDouble(), 142),
          width: 54,
          height: 36,
        ),
        const Radius.circular(18),
      ),
      legPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset((48 + rightOffset).toDouble(), 142),
          width: 54,
          height: 36,
        ),
        const Radius.circular(18),
      ),
      legPaint,
    );
  }

  void _paintHead(Canvas canvas) {
    canvas.save();
    final tilt = action == PetAction.look
        ? math.sin(actionProgress * math.pi) * 0.08
        : action == PetAction.cry
            ? -0.04
            : action == PetAction.celebrate
                ? math.sin(actionProgress * math.pi * 2) * 0.05
                : 0.0;
    canvas.rotate(tilt);

    _paintEars(canvas);

    final headRect = Rect.fromCenter(
      center: const Offset(0, -78),
      width: 178,
      height: 154,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(headRect, const Radius.circular(68)),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.28, -0.38),
          radius: 0.95,
          colors: [appearance.fur, appearance.furDark],
        ).createShader(headRect),
    );

    _paintEyes(canvas);
    _paintMuzzle(canvas);
    canvas.restore();
  }

  void _paintEars(Canvas canvas) {
    for (final side in [-1.0, 1.0]) {
      final earPath = Path()
        ..moveTo(side * 52, -132)
        ..quadraticBezierTo(side * 92, -178, side * 82, -126)
        ..quadraticBezierTo(side * 70, -108, side * 52, -132)
        ..close();
      canvas.drawPath(
        earPath,
        Paint()..color = appearance.furDark,
      );
      final innerPath = Path()
        ..moveTo(side * 58, -132)
        ..quadraticBezierTo(side * 78, -158, side * 72, -132)
        ..quadraticBezierTo(side * 68, -122, side * 58, -132)
        ..close();
      canvas.drawPath(
        innerPath,
        Paint()..color = const Color(0xFFF2A0A0),
      );
    }
  }

  void _paintEyes(Canvas canvas) {
    final eyeClosed = action == PetAction.sleep ||
        action == PetAction.cry ||
        blink < 0.85;

    for (final side in [-1.0, 1.0]) {
      final cx = side * 43;
      if (eyeClosed) {
        final eyePath = Path()
          ..moveTo(cx - 19, -86)
          ..quadraticBezierTo(cx, -72, cx + 19, -86);
        canvas.drawPath(
          eyePath,
          Paint()
            ..color = const Color(0xFF263238)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round,
        );
      } else {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx, -86),
            width: 40,
            height: 48,
          ),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(cx + (action == PetAction.look ? 5 : 0), -82),
          13,
          Paint()..color = const Color(0xFF5A7A90),
        );
        canvas.drawCircle(
          Offset(cx + (action == PetAction.look ? 5 : 0), -82),
          6,
          Paint()..color = const Color(0xFF263238),
        );
        canvas.drawCircle(
          Offset(cx - 3 + (action == PetAction.look ? 5 : 0), -88),
          3,
          Paint()..color = Colors.white,
        );
      }
    }

    if (action == PetAction.cry) {
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(side * 48, -54),
            width: 8,
            height: 18,
          ),
          Paint()..color = const Color(0xFF74C9E8),
        );
      }
    }
  }

  void _paintMuzzle(Canvas canvas) {
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(0, -48),
        width: 76,
        height: 52,
      ),
      Paint()..color = appearance.belly,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -62),
        width: 19,
        height: 13,
      ),
      Paint()..color = const Color(0xFF6E4A45),
    );

    final mouthOpen = action == PetAction.talk ||
            action == PetAction.laugh ||
            action == PetAction.eat
        ? 1
        : action == PetAction.cry
            ? 0.45
            : 0;
    final amplitude =
        (action == PetAction.talk
                ? 5 + talkAmplitude * 16
                : mouthOpen * 12)
            .toDouble();

    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(0, -38),
        width: 30,
        height: 8 + amplitude,
      ),
      Paint()..color = const Color(0xFF78484A),
    );

    if (action == PetAction.laugh) {
      canvas.drawCircle(
        const Offset(-58, -48),
        9,
        Paint()..color = const Color(0xFFF6A5A5),
      );
      canvas.drawCircle(
        const Offset(58, -48),
        9,
        Paint()..color = const Color(0xFFF6A5A5),
      );
    }

    if (action == PetAction.bathe) {
      final bubblePaint = Paint()..color = const Color(0xAABAE8F7);
      for (final bubble in const [
        Offset(-72, -138),
        Offset(82, -118),
        Offset(68, -15),
      ]) {
        canvas.drawCircle(bubble, 12, bubblePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PipPainter oldDelegate) {
    return oldDelegate.action != action ||
        oldDelegate.breath != breath ||
        oldDelegate.blink != blink ||
        oldDelegate.actionProgress != actionProgress ||
        oldDelegate.talkAmplitude != talkAmplitude ||
        oldDelegate.appearance != appearance;
  }
}

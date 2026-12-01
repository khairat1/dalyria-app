import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// In-app launch transition. Place around the first real app screen, once.
/// The OS launch screen is separate and should use the same Wine background.
class DalyriaSplash extends StatefulWidget {
  const DalyriaSplash({super.key, required this.child});
  final Widget child;

  @override
  State<DalyriaSplash> createState() => _DalyriaSplashState();
}

class _DalyriaSplashState extends State<DalyriaSplash>
    with SingleTickerProviderStateMixin {
  static const wine = Color(0xFF591D32);
  late final AnimationController _clock;
  ui.Picture? _pin;
  ui.Picture? _ring;
  bool _started = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _finished = true);
        }
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _finished = true;
      _started = true;
      _clock.stop();
    } else if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<ui.Picture> _loadSvg(String name) async {
    final source = await rootBundle.loadString('assets/branding/$name.svg');
    final info = await vg.loadPicture(SvgStringLoader(source), null);
    return info.picture;
  }

  Future<void> _load() async {
    ui.Picture? pin;
    ui.Picture? ring;
    try {
      pin = await _loadSvg('dalyria_pin');
      ring = await _loadSvg('dalyria_ring');
      if (!mounted || _finished) {
        pin.dispose();
        ring.dispose();
        return;
      }
      setState(() {
        _pin = pin;
        _ring = ring;
      });
      _clock.forward(from: 0);
    } catch (error) {
      pin?.dispose();
      ring?.dispose();
      debugPrint('Dalyria launch animation skipped: $error');
      if (mounted) setState(() => _finished = true);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _pin?.dispose();
    _ring?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(excluding: !_finished, child: widget.child),
        if (!_finished)
          Positioned.fill(
            child: AbsorbPointer(
              child: _pin == null || _ring == null
                  ? const ColoredBox(color: wine)
                  : RepaintBoundary(
                      child: CustomPaint(
                        painter: _SplashPainter(_clock, _pin!, _ring!),
                      ),
                    ),
            ),
          ),
      ],
    );
  }
}

class _SplashPainter extends CustomPainter {
  _SplashPainter(this.clock, this.pin, this.ring) : super(repaint: clock);
  final Animation<double> clock;
  final ui.Picture pin;
  final ui.Picture ring;
  static const wine = Color(0xFF591D32);
  static const cream = Color(0xFFF7F1EA);

  double clamp01(double x) => x.clamp(0.0, 1.0).toDouble();
  double smooth(double x) {
    final u = clamp01(x);
    return u * u * (3 - 2 * u);
  }

  double sway(double t) {
    const times = [0.65, 0.77, 0.94, 1.06, 1.15];
    const degrees = [0.0, -7.0, 4.0, -1.5, 0.0];
    for (var i = 0; i < times.length - 1; i++) {
      if (t >= times[i] && t < times[i + 1]) {
        final u = smooth((t - times[i]) / (times[i + 1] - times[i]));
        return (degrees[i] + (degrees[i + 1] - degrees[i]) * u) * math.pi / 180;
      }
    }
    return 0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value * 2.3;
    final bounds = Offset.zero & size;
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(bounds);

    // The home screen is already mounted behind this overlay. No screenshot.
    if (t >= 1.95) {
      final opacity = 1 - smooth((t - 2.05) / .25);
      canvas.drawRect(bounds, Paint()..color = cream.withAlpha((255 * opacity).round()));
      canvas.restore();
      return;
    }

    canvas.drawRect(bounds, Paint()..color = wine);
    // Reference render: 540 x 1140; scale proportionally for the viewport.
    final k = math.min(size.width / 540, size.height / 1140);
    final s = 3.35 * k;
    final x = size.width / 2 - 60 * s;
    final y = size.height / 2 - 60 * s;
    final u = clamp01(t / .65);
    final drop = -235 * (1 - u * u);
    final ringScale = .04 + .96 * (1 - (1 - u) * (1 - u));
    final q = smooth((t - 1.35) / .60);
    // Zoom toward a cream-only area left of the split, below the letter.
    const cx = 50.16;
    const cy = 67.6;
    final aspectFactor = math.max(size.width / (540 * k), size.height / (1140 * k));
    final zoom = math.exp(math.log(36 * aspectFactor) * q);
    final offX = (size.width / 2 - (x + s * cx)) * q / s;
    final offY = (size.height / 2 - (y + s * cy)) * q / s;
    final ringAlpha = 1 - smooth((t - 1.35) / .25);

    canvas.translate(x, y);
    canvas.scale(s);
    if (ringAlpha > 0) {
      canvas.save();
      canvas.translate(60, 106);
      canvas.scale(ringScale);
      canvas.translate(-60, -106);
      if (ringAlpha < 1) {
        canvas.saveLayer(const Rect.fromLTWH(0, 0, 120, 120),
            Paint()..color = Colors.white.withAlpha((255 * ringAlpha).round()));
      }
      canvas.drawPicture(ring);
      if (ringAlpha < 1) canvas.restore();
      canvas.restore();
    }

    canvas.save();
    canvas.translate(offX, drop + offY);
    canvas.translate(cx, cy);
    canvas.scale(zoom);
    canvas.translate(-cx, -cy);
    // Exact pin-tip pivot from the original SVG artboard.
    canvas.translate(60, 97.94);
    canvas.rotate(sway(t));
    canvas.translate(-60, -97.94);
    canvas.drawPicture(pin);
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SplashPainter oldDelegate) =>
      oldDelegate.clock != clock || oldDelegate.pin != pin || oldDelegate.ring != ring;
}

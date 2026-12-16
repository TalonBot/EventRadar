import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'profile_store.dart';
import 'appearance.dart';

abstract final class RadarColors {
  static const background = Color(0xFF080A14);
  static const surface = Color(0xFF141626);
  static const purple = Color(0xFFA878FF);
  static const blue = Color(0xFF52C2FF);
  static const pink = Color(0xFFFF79CB);
  static const muted = Color(0xFF9C9CB6);
  static const line = Color(0xFF303047);
  static Color tone(AvatarTone tone) => tone == AvatarTone.blue ? blue : pink;
}

class Atmosphere extends StatelessWidget {
  const Atmosphere({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.palette.background,
      gradient: RadialGradient(
        center: Alignment(0.65, -0.65),
        radius: 1.15,
        colors: [context.palette.glow, context.palette.background],
        stops: [0, .8],
      ),
    ),
    child: child,
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: compact ? 36 : 40,
        height: compact ? 36 : 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [context.palette.raised, context.palette.surface],
          ),
          border: Border.all(
            color: context.palette.accent.withValues(alpha: .45),
          ),
        ),
        child: Icon(
          Icons.radar_rounded,
          color: context.palette.accent,
          size: 25,
        ),
      ),
      SizedBox(width: 11),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'event',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(
              text: 'radar',
              style: TextStyle(
                color: context.palette.accent,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        style: TextStyle(fontSize: compact ? 21 : 23, letterSpacing: -.8),
      ),
    ],
  );
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.accent,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? accent;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          context.palette.raised.withValues(alpha: .96),
          context.palette.surface.withValues(alpha: .96),
        ],
      ),
      border: Border.all(
        color: (accent ?? context.palette.accent).withValues(alpha: .22),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .3),
          blurRadius: 28,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: child,
  );
}

class NeonButton extends StatelessWidget {
  const NeonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.color,
    this.icon = Icons.arrow_forward_rounded,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final Color? color;
  final IconData icon;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: (color ?? context.palette.accent).withValues(alpha: .24),
          blurRadius: 24,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color ?? context.palette.accent,
        foregroundColor: Color(0xFF140D25),
        disabledBackgroundColor: (color ?? context.palette.accent).withValues(
          alpha: .5,
        ),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        minimumSize: Size(double.infinity, 58),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (busy)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Flexible(
              child: Text(
                label,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          if (!busy) ...[SizedBox(width: 12), Icon(icon, size: 21)],
        ],
      ),
    ),
  );
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w700,
      letterSpacing: 2.6,
      color: color ?? context.palette.accent,
    ),
  );
}

class RadarHero extends StatelessWidget {
  const RadarHero({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 224,
    width: double.infinity,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _RadarPainter(context.palette.accent)),
        ),
        Container(
          width: 91,
          height: 91,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(context.palette.accent, Colors.white, .12)!,
                Color.lerp(context.palette.accent, Colors.black, .25)!,
              ],
            ),
            border: Border.all(
              color: Color.lerp(context.palette.accent, Colors.white, .6)!,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: context.palette.accent.withValues(alpha: .45),
                blurRadius: 46,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Icon(Icons.graphic_eq_rounded, size: 45, color: Colors.white),
        ),
        Positioned(
          top: 28,
          right: 51,
          child: _OrbitBadge(
            Icons.music_note_rounded,
            context.palette.id == RadarThemeId.monochrome
                ? context.palette.accent
                : RadarColors.pink,
          ),
        ),
        Positioned(
          left: 42,
          bottom: 36,
          child: _OrbitBadge(
            Icons.near_me_rounded,
            context.palette.id == RadarThemeId.monochrome
                ? context.palette.accent
                : RadarColors.blue,
          ),
        ),
        Positioned(
          top: 37,
          left: 56,
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: context.palette.accent,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    ),
  );
}

class _OrbitBadge extends StatelessWidget {
  const _OrbitBadge(this.icon, this.color);
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: Color(0xFF181A2E),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: color.withValues(alpha: .35)),
    ),
    child: Icon(icon, size: 19, color: color),
  );
}

class _RadarPainter extends CustomPainter {
  _RadarPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (final radius in [64.0, 91.0, 117.0]) {
      final oval = Rect.fromCenter(
        center: center,
        width: radius * 2,
        height: radius * 1.6,
      );
      canvas.drawOval(
        oval,
        Paint()
          ..color = color.withValues(alpha: .16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      canvas.drawArc(
        oval,
        -math.pi * .48,
        .55,
        false,
        Paint()
          ..color = color.withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }
    final line = Paint()
      ..color = color.withValues(alpha: .08)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(20, center.dy),
      Offset(size.width - 20, center.dy),
      line,
    );
    canvas.drawLine(
      Offset(center.dx, 5),
      Offset(center.dx, size.height - 5),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.color != color;
}

class Stickman extends StatelessWidget {
  const Stickman({super.key, required this.tone, this.size = 82});
  final AvatarTone tone;
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size * .72, size),
    painter: _StickmanPainter(RadarColors.tone(tone)),
  );
}

class _StickmanPainter extends CustomPainter {
  _StickmanPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 72, size.height / 100);
    void figure(Paint paint) {
      canvas.drawCircle(Offset(36, 16), 10, paint);
      final body = Path()
        ..moveTo(36, 31)
        ..lineTo(36, 63)
        ..moveTo(15, 44)
        ..lineTo(36, 38)
        ..lineTo(57, 44)
        ..moveTo(36, 63)
        ..lineTo(19, 88)
        ..moveTo(36, 63)
        ..lineTo(53, 88);
      canvas.drawPath(body, paint);
    }

    figure(
      Paint()
        ..color = color.withValues(alpha: .5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8),
    );
    figure(
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StickmanPainter oldDelegate) =>
      oldDelegate.color != color;
}

class AvatarChoice extends StatelessWidget {
  const AvatarChoice({
    super.key,
    required this.tone,
    required this.selected,
    required this.onTap,
  });
  final AvatarTone tone;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final color = RadarColors.tone(tone);
    final name = tone == AvatarTone.blue ? 'Moder' : 'Rožnat';
    return Semantics(
      label: '$name stickman',
      selected: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: AnimatedContainer(
            duration: Duration(milliseconds: 180),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: color.withValues(alpha: selected ? .09 : .025),
              border: Border.all(
                color: selected ? color : context.palette.line,
                width: selected ? 1.5 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: .10),
                        blurRadius: 22,
                      ),
                    ]
                  : [],
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: selected ? color : context.palette.line,
                    size: 19,
                  ),
                ),
                Stickman(tone: tone),
                SizedBox(height: 10),
                Text(
                  name,
                  style: TextStyle(
                    color: selected ? color : context.palette.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RoundControl extends StatelessWidget {
  const RoundControl({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = const Color(0xFFEEE9FF),
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.palette.surface.withValues(alpha: .97),
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: context.palette.line),
      boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 15)],
    ),
    child: IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon, color: color, size: 23),
      constraints: BoxConstraints(minWidth: 48, minHeight: 48),
    ),
  );
}

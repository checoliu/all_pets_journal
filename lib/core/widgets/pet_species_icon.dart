import 'package:flutter/material.dart';

import '../../models/pet.dart';

/// 万宠日记自有的物种线性符号，不依赖外部图标素材。
class PetSpeciesIcon extends StatelessWidget {
  const PetSpeciesIcon({
    required this.species,
    this.size = 24,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final PetSpecies species;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final icon = CustomPaint(
      size: Size.square(size),
      painter: _PetSpeciesPainter(
        species: species,
        color: color ?? IconTheme.of(context).color ?? Colors.black,
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: icon)
        : Semantics(image: true, label: label, child: icon);
  }
}

class _PetSpeciesPainter extends CustomPainter {
  const _PetSpeciesPainter({required this.species, required this.color});

  final PetSpecies species;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (species) {
      case PetSpecies.cat:
        _cat(canvas, stroke, fill);
      case PetSpecies.dog:
        _dog(canvas, stroke, fill);
      case PetSpecies.bird:
        _bird(canvas, stroke, fill);
      case PetSpecies.aquatic:
        _fish(canvas, stroke, fill);
      case PetSpecies.reptile:
        _lizard(canvas, stroke, fill);
      case PetSpecies.turtle:
        _turtle(canvas, stroke, fill);
      case PetSpecies.rodent:
        _rodent(canvas, stroke, fill);
      case PetSpecies.other:
        _other(canvas, stroke, fill);
    }
    canvas.restore();
  }

  void _cat(Canvas c, Paint s, Paint f) {
    final face = Path()
      ..moveTo(11, 17)
      ..lineTo(13, 8)
      ..lineTo(21, 14)
      ..quadraticBezierTo(24, 13, 27, 14)
      ..lineTo(35, 8)
      ..lineTo(37, 18)
      ..quadraticBezierTo(40, 25, 35, 33)
      ..quadraticBezierTo(24, 42, 13, 33)
      ..quadraticBezierTo(8, 26, 11, 17);
    c.drawPath(face, s);
    _eyesAndNose(c, f, 18, 30);
    c.drawLine(const Offset(13, 28), const Offset(5, 26), s);
    c.drawLine(const Offset(13, 31), const Offset(5, 33), s);
    c.drawLine(const Offset(35, 28), const Offset(43, 26), s);
    c.drawLine(const Offset(35, 31), const Offset(43, 33), s);
  }

  void _dog(Canvas c, Paint s, Paint f) {
    final face = Path()
      ..moveTo(15, 13)
      ..quadraticBezierTo(24, 8, 33, 13)
      ..quadraticBezierTo(39, 19, 36, 29)
      ..quadraticBezierTo(34, 38, 24, 40)
      ..quadraticBezierTo(14, 38, 12, 29)
      ..quadraticBezierTo(9, 19, 15, 13);
    c.drawPath(face, s);
    c.drawPath(
      Path()
        ..moveTo(15, 14)
        ..quadraticBezierTo(7, 10, 5, 17)
        ..quadraticBezierTo(5, 27, 13, 28),
      s,
    );
    c.drawPath(
      Path()
        ..moveTo(33, 14)
        ..quadraticBezierTo(41, 10, 43, 17)
        ..quadraticBezierTo(43, 27, 35, 28),
      s,
    );
    _eyesAndNose(c, f, 18, 30);
    c.drawPath(
      Path()
        ..moveTo(18, 33)
        ..quadraticBezierTo(24, 38, 30, 33),
      s,
    );
  }

  void _eyesAndNose(Canvas c, Paint f, double eyeLeft, double eyeRight) {
    c.drawCircle(Offset(eyeLeft, 24), 1.25, f);
    c.drawCircle(Offset(eyeRight, 24), 1.25, f);
    c.drawCircle(const Offset(24, 29), 1.6, f);
  }

  void _bird(Canvas c, Paint s, Paint f) {
    c.drawOval(const Rect.fromLTWH(12, 11, 24, 28), s);
    c.drawPath(
      Path()
        ..moveTo(17, 21)
        ..quadraticBezierTo(28, 24, 30, 34)
        ..quadraticBezierTo(19, 34, 17, 21),
      s,
    );
    c.drawPath(
      Path()
        ..moveTo(36, 18)
        ..lineTo(44, 22)
        ..lineTo(36, 25),
      s,
    );
    c.drawCircle(const Offset(30, 17), 1.35, f);
    c.drawLine(const Offset(19, 39), const Offset(17, 43), s);
    c.drawLine(const Offset(28, 39), const Offset(30, 43), s);
  }

  void _fish(Canvas c, Paint s, Paint f) {
    c.drawPath(
      Path()
        ..moveTo(8, 24)
        ..quadraticBezierTo(21, 9, 37, 24)
        ..quadraticBezierTo(21, 39, 8, 24)
        ..close(),
      s,
    );
    c.drawPath(
      Path()
        ..moveTo(8, 24)
        ..lineTo(2, 15)
        ..lineTo(2, 33)
        ..close(),
      s,
    );
    c.drawCircle(const Offset(30, 21), 1.25, f);
    c.drawLine(const Offset(21, 13), const Offset(23, 35), s);
  }

  void _lizard(Canvas c, Paint s, Paint f) {
    c.drawOval(const Rect.fromLTWH(16, 17, 19, 12), s);
    c.drawCircle(const Offset(37, 21), 4, s);
    c.drawCircle(const Offset(38, 20), 1, f);
    c.drawPath(
      Path()
        ..moveTo(16, 23)
        ..quadraticBezierTo(7, 16, 4, 24)
        ..quadraticBezierTo(3, 31, 9, 34),
      s,
    );
    for (final pair in const [
      [Offset(19, 18), Offset(14, 12), Offset(10, 14)],
      [Offset(29, 18), Offset(32, 11), Offset(37, 12)],
      [Offset(20, 29), Offset(15, 36), Offset(10, 35)],
      [Offset(29, 29), Offset(33, 36), Offset(38, 35)],
    ]) {
      c.drawLine(pair[0], pair[1], s);
      c.drawLine(pair[1], pair[2], s);
    }
  }

  void _turtle(Canvas c, Paint s, Paint f) {
    c.drawOval(const Rect.fromLTWH(10, 14, 28, 22), s);
    c.drawPath(
      Path()
        ..moveTo(16, 30)
        ..quadraticBezierTo(24, 16, 32, 30),
      s,
    );
    c.drawLine(const Offset(11, 25), const Offset(37, 25), s);
    c.drawCircle(const Offset(42, 24), 4, s);
    c.drawCircle(const Offset(43, 23), 0.9, f);
    c.drawLine(const Offset(14, 34), const Offset(11, 40), s);
    c.drawLine(const Offset(34, 34), const Offset(37, 40), s);
    c.drawLine(const Offset(14, 16), const Offset(10, 10), s);
    c.drawLine(const Offset(34, 16), const Offset(38, 10), s);
  }

  void _rodent(Canvas c, Paint s, Paint f) {
    c.drawCircle(const Offset(15, 13), 6, s);
    c.drawCircle(const Offset(33, 13), 6, s);
    c.drawPath(
      Path()
        ..moveTo(12, 18)
        ..quadraticBezierTo(24, 11, 36, 18)
        ..quadraticBezierTo(40, 30, 24, 40)
        ..quadraticBezierTo(8, 30, 12, 18),
      s,
    );
    c.drawCircle(const Offset(18, 24), 1.2, f);
    c.drawCircle(const Offset(30, 24), 1.2, f);
    c.drawCircle(const Offset(24, 30), 1.5, f);
    c.drawLine(const Offset(19, 30), const Offset(7, 27), s);
    c.drawLine(const Offset(29, 30), const Offset(41, 27), s);
  }

  void _other(Canvas c, Paint s, Paint f) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(8, 8, 32, 32),
        const Radius.circular(12),
      ),
      s,
    );
    c.drawCircle(const Offset(18, 19), 2, f);
    c.drawCircle(const Offset(30, 19), 2, f);
    c.drawPath(
      Path()
        ..moveTo(16, 29)
        ..quadraticBezierTo(24, 35, 32, 29),
      s,
    );
  }

  @override
  bool shouldRepaint(covariant _PetSpeciesPainter oldDelegate) =>
      oldDelegate.species != species || oldDelegate.color != color;
}

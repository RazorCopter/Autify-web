import 'dart:math' as math;

import 'package:flutter/material.dart';

const _ink = Color(0xff183250);
const _muted = Color(0xff506881);
const _blue = Color(0xff3f61dd);
const _teal = Color(0xff138a7b);
const _line = Color(0xffdce7f1);

Text _ui(
  String text, {
  double size = 14,
  Color color = _ink,
  bool bold = false,
}) => Text(
  text,
  style: TextStyle(
    fontFamily: 'InterLocal',
    color: color,
    fontSize: size,
    fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    height: 1.24,
  ),
);

class ProductScene extends StatelessWidget {
  const ProductScene({super.key, required this.chapter, this.hero = false});

  final int chapter;
  final bool hero;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: [
      'Anteprima dimostrativa del controllo documentale',
      'Anteprima dimostrativa delle scale di valutazione',
      'Grafico a ragnatela e a barre per il confronto tra POS e San Martín.',
    ][chapter],
    child: ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 760 / 504,
        child: FittedBox(
          fit: BoxFit.contain,
          child: Container(
            width: 760,
            height: 504,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xff15263e),
              border: Border.all(color: const Color(0xff5995a7), width: 1.5),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xff020914).withValues(alpha: .75),
                  blurRadius: hero ? 72 : 30,
                  offset: const Offset(0, 27),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: ColoredBox(
                color: const Color(0xfff0f5fc),
                child: Column(
                  children: [
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      color: Colors.white,
                      child: Row(
                        children: [
                          for (final color in [
                            const Color(0xffb0c1db),
                            const Color(0xffc7d4e5),
                            const Color(0xffdbe5ed),
                          ])
                            Container(
                              width: 7,
                              height: 7,
                              margin: const EdgeInsets.only(right: 5),
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          const Spacer(),
                          _ui(
                            'Spazio dimostrativo',
                            size: 12,
                            color: _muted,
                            bold: true,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          if (chapter != 2) _Sidebar(chapter: chapter),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                22,
                                21,
                                22,
                                16,
                              ),
                              child: [
                                const _Documents(),
                                const _Assessments(),
                                const _Reports(),
                              ][chapter],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.chapter});
  final int chapter;

  @override
  Widget build(BuildContext context) => Container(
    width: 159,
    padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
    color: const Color(0xffe6eefb),
    child: Column(
      children: [
        Row(
          children: [
            const AutifyMark(size: 31),
            const SizedBox(width: 7),
            Flexible(child: _ui('Autify', size: 21, bold: true)),
          ],
        ),
        const SizedBox(height: 27),
        for (final (index, label, icon) in [
          (0, 'Documenti', Icons.space_dashboard_outlined),
          (1, 'Valutazioni', Icons.checklist_rounded),
          (2, 'Relazioni', Icons.bar_chart_rounded),
        ])
          Container(
            margin: const EdgeInsets.only(bottom: 7),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
            decoration: BoxDecoration(
              color: chapter == index
                  ? const Color(0xffd2ddfc)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Row(
              children: [
                Icon(icon, size: 17, color: chapter == index ? _blue : _muted),
                const SizedBox(width: 8),
                Flexible(child: _ui(label, size: 13, bold: chapter == index)),
              ],
            ),
          ),
      ],
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.accent = false});

  final Widget child;
  final bool accent;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: accent ? _blue : Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: accent ? _blue : _line),
    ),
    child: child,
  );
}

class _Documents extends StatelessWidget {
  const _Documents();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _ui('Centro di controllo documentale', size: 25, bold: true),
      const SizedBox(height: 7),
      _ui('Riepilogo del centro', size: 13, color: _muted),
      const SizedBox(height: 17),
      Row(
        children: [
          _stat('21', 'Fascicoli', accent: true),
          const SizedBox(width: 9),
          _stat('16', 'In regola'),
          const SizedBox(width: 9),
          _stat('5', 'Da verificare'),
        ],
      ),
      const SizedBox(height: 12),
      Expanded(
        child: _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ui('Copertura documentale', bold: true),
              const SizedBox(height: 12),
              Expanded(
                child: CustomPaint(
                  painter: const _Chart(),
                  child: const SizedBox.expand(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final month in [
                    'Gen',
                    'Feb',
                    'Mar',
                    'Apr',
                    'Mag',
                    'Giu',
                  ])
                    _ui(month, size: 11, color: _muted),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _stat(String number, String label, {bool accent = false}) => Expanded(
    child: _Card(
      accent: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ui(
            number,
            size: 33,
            color: accent ? Colors.white : _ink,
            bold: true,
          ),
          const SizedBox(height: 6),
          _ui(label, size: 12, color: accent ? Colors.white : _muted),
        ],
      ),
    ),
  );
}

class _Assessments extends StatelessWidget {
  const _Assessments();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _ui('Scale di valutazione', size: 25, bold: true),
      const SizedBox(height: 7),
      _ui('Strumenti di valutazione per il team', size: 13, color: _muted),
      const SizedBox(height: 18),
      for (final (name, description) in [
        ('POS', 'Personal Outcomes Scale'),
        ('San Martín', 'Valutazione della qualità della vita'),
        ('SIS', 'Supports Intensity Scale'),
      ]) ...[
        _Card(
          child: Row(
            children: [
              const Icon(Icons.assignment_outlined, color: _blue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ui(name, size: 16, bold: true),
                    const SizedBox(height: 3),
                    _ui(description, size: 12, color: _muted),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: _blue),
            ],
          ),
        ),
        const SizedBox(height: 9),
      ],
    ],
  );
}

class _Reports extends StatelessWidget {
  const _Reports();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _ui('Profilo multidimensionale', size: 25, bold: true),
      const SizedBox(height: 7),
      _ui('Confronto tra scale per dominio', size: 13, color: _muted),
      const SizedBox(height: 12),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Image.asset(
            'assets/images/profilo-multidimensionale.png',
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
      ),
      const SizedBox(height: 10),
      _Card(
        child: Row(
          children: [
            const Icon(Icons.edit_document, color: _teal, size: 19),
            const SizedBox(width: 8),
            Flexible(
              child: _ui('Bozza assistita dall’IA · In revisione', bold: true),
            ),
          ],
        ),
      ),
    ],
  );
}

class _Chart extends CustomPainter {
  const _Chart();

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = _line;
    for (var index = 0; index <= 4; index++) {
      final y = size.height * index / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    const values = [.32, .48, .43, .66, .64, .83];
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
          6 + (size.width - 12) * i / (values.length - 1),
          size.height * (1 - values[i]),
        ),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final middle = (points[i - 1].dx + points[i].dx) / 2;
      path.cubicTo(
        middle,
        points[i - 1].dy,
        middle,
        points[i].dy,
        points[i].dx,
        points[i].dy,
      );
    }
    final fill = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x443f61dd), Color(0x003f61dd)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = _blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    for (final point in points) {
      canvas.drawCircle(point, 4, Paint()..color = _blue);
      canvas.drawCircle(point, 2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_Chart oldDelegate) => false;
}

class SignalField extends CustomPainter {
  const SignalField({this.progress = 0});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final horizon = size.height * (.76 - progress * .23);
    final center = Offset(size.width * .50, horizon);
    canvas.drawRect(bounds, Paint()..color = const Color(0xff050d1b));
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1, .52);
    final lightRadius = math.max(size.width * .68, size.height * .82);
    canvas.drawCircle(
      Offset.zero,
      lightRadius,
      Paint()
        ..shader =
            const RadialGradient(
              colors: [
                Color(0xff307578),
                Color(0xff184b61),
                Color(0xff0a213c),
                Color(0x000a213c),
              ],
              stops: [0, .28, .63, 1],
            ).createShader(
              Rect.fromCircle(center: Offset.zero, radius: lightRadius),
            ),
    );
    canvas.restore();

    final random = math.Random(143);
    for (var index = 0; index < 145; index++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final intensity = random.nextDouble();
      final spread = 1 + progress * .19;
      final point = Offset(
        center.dx + (x - center.dx) * spread,
        center.dy + (y - center.dy) * spread,
      );
      canvas.drawCircle(
        point,
        .4 + intensity * .82,
        Paint()
          ..color = const Color(
            0xffb7fff2,
          ).withValues(alpha: .05 + intensity * .39),
      );
    }

    final ribbons = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final ribbonWidth = size.width;
    for (var index = 0; index < 36; index++) {
      final ratio = index / 35;
      final wave = Path()
        ..moveTo(
          -ribbonWidth * .12,
          horizon + (ratio - .25) * size.height * .51,
        )
        ..cubicTo(
          ribbonWidth * .33,
          horizon + (.42 + ratio * .18) * size.height,
          ribbonWidth * .54,
          horizon - (.36 - ratio * .19) * size.height,
          ribbonWidth * 1.10,
          horizon - (.23 - ratio * .47) * size.height,
        );
      final strength = math.sin(ratio * math.pi) * (1 - progress * .55);
      ribbons.shader = LinearGradient(
        colors: [
          const Color(0xff4382d9).withValues(alpha: .07 * strength),
          const Color(0xff62e3bc).withValues(alpha: .45 * strength),
          const Color(0xff7fb4ff).withValues(alpha: .20 * strength),
          const Color(0xff1093b0).withValues(alpha: .03 * strength),
        ],
        stops: const [0, .36, .70, 1],
      ).createShader(bounds);
      canvas.drawPath(wave, ribbons);
    }

    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xff07101f),
            Color(0x9507101f),
            Color(0x0007101f),
            Color(0x66050d1b),
          ],
          stops: [0, .29, .67, 1],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(SignalField oldDelegate) =>
      oldDelegate.progress != progress;
}

class AutifyMark extends StatelessWidget {
  const AutifyMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minWidth: size * 1.65,
        maxWidth: size * 1.65,
        minHeight: size * 1.48,
        maxHeight: size * 1.48,
        child: Image.asset(
          'assets/images/logo_autify_dark.png',
          excludeFromSemantics: true,
        ),
      ),
    ),
  );
}

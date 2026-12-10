import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../widgets/demo_form_stub.dart'
    if (dart.library.js_interop) '../widgets/demo_form_web.dart';
import '../widgets/product_scene.dart';

const _night = Color(0xff091526);
const _ink = Color(0xff10263c);
const _paper = Color(0xfff4f9fa);
const _mint = Color(0xffa0f4e3);
const _muted = Color(0xffa8becd);
const _teal = Color(0xff086659);

TextStyle _display(double size, Color color, {double weight = 550}) =>
    TextStyle(
      fontFamily: 'Outfit',
      fontVariations: [FontVariation.weight(weight)],
      fontSize: size,
      color: color,
      height: 1.01,
      letterSpacing: -size * .048,
    );

TextStyle _body(double size, Color color) => TextStyle(
  fontFamily: 'InterLocal',
  fontSize: size,
  color: color,
  height: 1.58,
);

Widget _overline(String text, Color color) => Text(
  text.toUpperCase(),
  style: TextStyle(
    fontFamily: 'InterLocal',
    color: color,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 2,
    height: 1.5,
  ),
);

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _scroll = ScrollController();
  final _workflow = GlobalKey();
  final _impact = GlobalKey();
  final _contact = GlobalKey();

  void _go(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      final compact = width < 900;
      final reduced = MediaQuery.disableAnimationsOf(context);
      final gutter = width < 500 ? 22.0 : 44.0;
      final navHeight = compact ? 64.0 : 74.0;

      return Scaffold(
        backgroundColor: _night,
        body: Column(
          children: [
            SizedBox(
              height: navHeight,
              child: _Frame(
                gutter: gutter,
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => reduced
                          ? _scroll.jumpTo(0)
                          : _scroll.animateTo(
                              0,
                              duration: const Duration(milliseconds: 550),
                              curve: Curves.easeInOutCubic,
                            ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 0),
                      ),
                      child: const _Brand(),
                    ),
                    const Spacer(),
                    if (!compact) ...[
                      TextButton(
                        onPressed: () => _go(_workflow),
                        child: const Text('Come funziona'),
                      ),
                      const SizedBox(width: 14),
                      TextButton(
                        onPressed: () => _go(_impact),
                        child: const Text('Impatto'),
                      ),
                      const SizedBox(width: 25),
                    ],
                    _Action(
                      label: compact ? 'Demo' : 'Richiedi una demo',
                      onPressed: () => _go(_contact),
                      compact: true,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  children: [
                    _Hero(
                      scroll: _scroll,
                      gutter: gutter,
                      viewportHeight: height - navHeight,
                      compact: compact,
                      reduced: reduced,
                      onDiscover: () => _go(_workflow),
                    ),
                    _Workflow(
                      key: _workflow,
                      scroll: _scroll,
                      gutter: gutter,
                      viewportHeight: height - navHeight,
                      compact: compact,
                      reduced: reduced,
                    ),
                    _Impact(key: _impact, gutter: gutter),
                    _Contact(key: _contact, gutter: gutter),
                    _Frame(
                      gutter: gutter,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        child: Wrap(
                          spacing: 24,
                          runSpacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const _Brand(),
                            Text(
                              'Qualità della vita · Centri e servizi educativi',
                              style: _body(13, _muted),
                            ),
                          ],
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
    },
  );
}

class _Frame extends StatelessWidget {
  const _Frame({required this.gutter, required this.child});

  final double gutter;
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1340),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter),
        child: child,
      ),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const AutifyMark(size: 35),
      const SizedBox(width: 8),
      Text('Autify', style: _display(28, Colors.white, weight: 650)),
    ],
  );
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.onPressed,
    this.compact = false,
    this.discover = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool compact;
  final bool discover;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      foregroundColor: _night,
      backgroundColor: _mint,
      padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 22),
      minimumSize: Size(0, compact ? 44 : 54),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 9),
        Icon(
          discover ? Icons.south_rounded : Icons.north_east_rounded,
          size: 15,
        ),
      ],
    ),
  );
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.scroll,
    required this.gutter,
    required this.viewportHeight,
    required this.compact,
    required this.reduced,
    required this.onDiscover,
  });

  final ScrollController scroll;
  final double gutter;
  final double viewportHeight;
  final bool compact;
  final bool reduced;
  final VoidCallback onDiscover;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = math.max(viewportHeight, compact ? 620.0 : 675.0);
      final cinematic =
          !reduced &&
          viewportHeight >= 590 &&
          MediaQuery.textScalerOf(context).scale(16) <= 20;
      final distance = cinematic ? height * .92 : 0.0;
      final titleSize = compact
          ? (width * .119).clamp(38.0, 76.0)
          : (width * .080).clamp(75.0, 118.0);
      final copy = _Frame(
        gutter: gutter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _overline('Per centri e servizi educativi', _mint),
            const SizedBox(height: 17),
            Semantics(
              header: true,
              child: Text.rich(
                TextSpan(
                  text: 'Più tempo per\n',
                  children: [
                    TextSpan(
                      text: 'le persone.',
                      style: _display(titleSize, _mint),
                    ),
                  ],
                ),
                style: _display(titleSize, Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: compact ? 17 : 19),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                'Valutazioni, scadenze e relazioni in un unico spazio per chi segue persone con autismo e disabilità.',
                style: _body(compact ? 15 : 17, const Color(0xffc7dce5)),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: compact ? 22 : 24),
            _Action(
              label: 'Esplora la piattaforma',
              onPressed: onDiscover,
              discover: true,
            ),
          ],
        ),
      );

      const product = RepaintBoundary(
        child: ProductScene(chapter: 0, hero: true),
      );

      if (!cinematic) {
        return Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: SignalField())),
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, 46, gutter, 54),
              child: Column(
                children: [
                  copy,
                  const SizedBox(height: 32),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: product,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }

      final heroCopy = TweenAnimationBuilder<double>(
        tween: Tween(begin: .0, end: 1.0),
        duration: const Duration(milliseconds: 820),
        curve: Curves.easeOutCubic,
        child: copy,
        builder: (context, reveal, child) => Opacity(
          opacity: reveal,
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - reveal)),
            child: child,
          ),
        ),
      );

      return SizedBox(
        height: height + distance,
        child: AnimatedBuilder(
          animation: scroll,
          builder: (context, _) {
            final offset = scroll.hasClients ? scroll.offset : 0.0;
            final pinned = offset.clamp(0.0, distance);
            final progress = pinned / distance;
            final camera = Curves.easeInOutCubic.transform(progress);
            final fade = ((progress - .07) / .40).clamp(0.0, 1.0);
            final titleOpacity = 1 - Curves.easeOut.transform(fade);
            final deviceWidth = math.min(
              compact ? width * .89 : width * .66,
              1060.0,
            );
            final center =
                height * (compact ? .78 : .975) -
                height * (compact ? .31 : .485) * camera;
            final size = 1 + (compact ? .19 : .36) * camera;

            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  top: pinned,
                  left: 0,
                  right: 0,
                  height: height,
                  child: ClipRect(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: SignalField(progress: camera),
                          ),
                        ),
                        Positioned(
                          top: center - deviceWidth * (504 / 760) / 2,
                          left: (width - deviceWidth) / 2,
                          width: deviceWidth,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, compact ? .002 : .00115)
                              ..scaleByDouble(size, size, 1, 1)
                              ..rotateX((compact ? .35 : .64) * (1 - camera))
                              ..rotateZ(
                                (compact ? -.025 : -.075) * (1 - camera),
                              ),
                            child: product,
                          ),
                        ),
                        Positioned(
                          top: height * .085 - 65 * camera,
                          left: 0,
                          right: 0,
                          child: IgnorePointer(
                            ignoring: fade > .65,
                            child: ExcludeSemantics(
                              excluding: fade > .65,
                              child: Opacity(
                                opacity: titleOpacity,
                                child: heroCopy,
                              ),
                            ),
                          ),
                        ),
                        if (progress > .82)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ColoredBox(
                                color: const Color(0xff101f36).withValues(
                                  alpha:
                                      ((progress - .82) / .18).clamp(0.0, 1.0) *
                                      .66,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}

const _chapters = [
  (
    label: 'Documenti',
    title: 'Ritrova il filo.',
    copy:
        'Una vista d’insieme su documenti, scadenze e attività da completare. Il team sa dove intervenire e cosa manca.',
  ),
  (
    label: 'Valutazioni',
    title: 'Dai ordine alle valutazioni.',
    copy:
        'Compila le scale con un percorso guidato e consulta i punteggi. Tra le scale disponibili ci sono POS, San Martín e SIS.',
  ),
  (
    label: 'Relazioni',
    title: 'Dal profilo alla relazione.',
    copy:
        'Il grafico a ragnatela affianca i risultati di POS e San Martín per dominio. L’IA aiuta a preparare una bozza della relazione a partire dalle valutazioni. Il professionista la rivede e la approva.',
  ),
];

class _Workflow extends StatelessWidget {
  const _Workflow({
    super.key,
    required this.scroll,
    required this.gutter,
    required this.viewportHeight,
    required this.compact,
    required this.reduced,
  });

  final ScrollController scroll;
  final double gutter;
  final double viewportHeight;
  final bool compact;
  final bool reduced;

  double _start(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !scroll.hasClients) return 0;
    final viewport = RenderAbstractViewport.of(box);
    return viewport.getOffsetToReveal(box, 0).offset;
  }

  @override
  Widget build(BuildContext context) {
    final stageHeight = math.max(viewportHeight, compact ? 640.0 : 610.0);
    final step = viewportHeight.clamp(460.0, 840.0) * .68;
    final staticLayout =
        reduced ||
        viewportHeight < 610 ||
        MediaQuery.textScalerOf(context).scale(16) > 20;

    if (staticLayout) {
      return ColoredBox(
        color: const Color(0xff101f36),
        child: Column(
          children: [
            for (var index = 0; index < _chapters.length; index++)
              _panel(index, progress: index.toDouble()),
          ],
        ),
      );
    }

    return ColoredBox(
      color: const Color(0xff101f36),
      child: SizedBox(
        height: stageHeight + step * 2.45,
        child: Builder(
          builder: (stageContext) => AnimatedBuilder(
            animation: scroll,
            builder: (context, _) {
              final offset = scroll.hasClients ? scroll.offset : 0.0;
              final start = _start(stageContext);
              final pinned = (offset - start).clamp(0.0, step * 2.45);
              final progress = pinned / step;
              final index = progress.round().clamp(0, 2);

              return Stack(
                children: [
                  Positioned(
                    top: pinned,
                    left: 0,
                    right: 0,
                    height: stageHeight,
                    child: Center(
                      child: _panel(
                        index,
                        progress: progress,
                        onChapter: (chapter) => scroll.animateTo(
                          start + step * chapter,
                          duration: const Duration(milliseconds: 550),
                          curve: Curves.easeInOutCubic,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _panel(
    int index, {
    required double progress,
    ValueChanged<int>? onChapter,
  }) {
    final chapter = _chapters[index];
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _overline('Dentro Autify / ${chapter.label}', _mint),
        const SizedBox(height: 14),
        Semantics(
          header: true,
          child: Text(
            chapter.title,
            style: _display(compact ? 49 : 62, Colors.white),
          ),
        ),
        const SizedBox(height: 17),
        Text(chapter.copy, style: _body(16, _muted)),
      ],
    );
    final distance = (progress - index).abs().clamp(0.0, .5);
    final cut = onChapter == null
        ? 0.0
        : Curves.easeInOut.transform(((distance - .25) / .25).clamp(0.0, 1.0));
    final direction = (progress - index).sign;
    Widget transition(
      Widget child, {
      required double travel,
      double scale = 1,
    }) => Opacity(
      opacity: 1 - cut,
      child: Transform.translate(
        offset: Offset(0, -direction * travel * cut),
        child: Transform.scale(scale: scale, child: child),
      ),
    );
    final scene = transition(
      RepaintBoundary(child: ProductScene(chapter: index)),
      travel: 34,
      scale: 1 - cut * .12,
    );
    final chapterCopy = transition(content, travel: 23);
    return _Frame(
      gutter: gutter,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 29 : 50),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (onChapter != null) ...[
              Row(
                children: [
                  for (var i = 0; i < _chapters.length; i++)
                    Expanded(
                      child: TextButton(
                        onPressed: () => onChapter(i),
                        style: TextButton.styleFrom(
                          foregroundColor: i == index ? _mint : _muted,
                          minimumSize: const Size(0, 44),
                          shape: const RoundedRectangleBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                        ),
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.only(top: 10),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: i == index
                                    ? _mint
                                    : const Color(0xff466079),
                                width: 2,
                              ),
                            ),
                          ),
                          child: Text(
                            _chapters[i].label,
                            textAlign: TextAlign.left,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: compact ? 18 : 42),
            ],
            if (compact) ...[
              chapterCopy,
              const SizedBox(height: 24),
              scene,
            ] else
              Row(
                children: [
                  Expanded(flex: 4, child: chapterCopy),
                  const SizedBox(width: 55),
                  Expanded(flex: 7, child: scene),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Impact extends StatefulWidget {
  const _Impact({super.key, required this.gutter});
  final double gutter;

  @override
  State<_Impact> createState() => _ImpactState();
}

class _ImpactState extends State<_Impact> {
  static const _scenarios = [
    (name: 'Prudente', scale: 20, relation: 60),
    (name: 'Intermedio', scale: 15, relation: 20),
    (name: 'Esteso', scale: 10, relation: 10),
  ];
  int _selected = 1;

  @override
  Widget build(BuildContext context) {
    final scenario = _scenarios[_selected];
    const manual = 189;
    final digital = (scenario.scale * 6 + scenario.relation) * 42 ~/ 60;
    final saved = manual - digital;
    return ColoredBox(
      color: _paper,
      child: _Frame(
        gutter: widget.gutter,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 88),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 750;
              final intro = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _overline('Analisi costi-benefici', _teal),
                  const SizedBox(height: 17),
                  Semantics(
                    header: true,
                    child: Text(
                      'Quanto tempo può\nrecuperare un centro?',
                      style: _display(narrow ? 46 : 64, _ink),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Un caso illustrativo con 21 persone, due cicli l’anno, sei scale e una relazione per ciclo.',
                    style: _body(17, const Color(0xff3d5667)),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Il modello assume 30 minuti per scala e 90 per relazione nel flusso manuale. I tempi digitali sono ipotesi da validare sul campo.',
                    style: _body(14, const Color(0xff3d5667)),
                  ),
                ],
              );
              final results = Container(
                padding: EdgeInsets.all(narrow ? 20 : 32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xffd5e5e9)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 7,
                      runSpacing: 4,
                      children: [
                        for (var i = 0; i < _scenarios.length; i++)
                          ChoiceChip(
                            label: Text(_scenarios[i].name),
                            selected: i == _selected,
                            onSelected: (_) => setState(() => _selected = i),
                            selectedColor: const Color(0xffccf6eb),
                            labelStyle: const TextStyle(
                              color: _ink,
                              fontSize: 12,
                            ),
                            side: const BorderSide(color: Color(0xffd2e3e7)),
                            backgroundColor: Colors.white,
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Semantics(
                      liveRegion: true,
                      child: Text('$saved ore', style: _display(70, _teal)),
                    ),
                    Text(
                      'di tempo documentale recuperabile in un anno',
                      style: _body(14, _ink),
                    ),
                    const SizedBox(height: 22),
                    _ImpactBar(label: 'Senza Autify', hours: manual, ratio: 1),
                    const SizedBox(height: 14),
                    _ImpactBar(
                      label: 'Con Autify',
                      hours: digital,
                      ratio: digital / manual,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Ipotesi con Autify: ${scenario.scale} min per scala e ${scenario.relation} min per relazione, revisione inclusa.',
                      style: _body(13, const Color(0xff3d5667)),
                    ),
                  ],
                ),
              );
              if (narrow) {
                return Column(
                  children: [intro, const SizedBox(height: 34), results],
                );
              }
              return Row(
                children: [
                  Expanded(child: intro),
                  const SizedBox(width: 65),
                  Expanded(child: results),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ImpactBar extends StatelessWidget {
  const _ImpactBar({
    required this.label,
    required this.hours,
    required this.ratio,
  });
  final String label;
  final int hours;
  final double ratio;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Text(label, style: _body(13, _ink)),
          const Spacer(),
          Text('$hours h', style: _body(13, _ink)),
        ],
      ),
      const SizedBox(height: 5),
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: ratio,
          minHeight: 8,
          backgroundColor: const Color(0xffecf4f6),
          color: ratio == 1 ? const Color(0xffa5bcc6) : const Color(0xff24a38e),
        ),
      ),
    ],
  );
}

class _Contact extends StatelessWidget {
  const _Contact({super.key, required this.gutter});
  final double gutter;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xff0e3346), _night]),
    ),
    child: _Frame(
      gutter: gutter,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 78),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 800;
            final intro = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _overline('Demo per il tuo team', _mint),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: Text(
                    'Vediamo Autify\nnel tuo centro.',
                    style: _display(narrow ? 50 : 72, Colors.white),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Raccontaci come gestite valutazioni e documenti. Durante la demo possiamo partire dal vostro flusso di lavoro.',
                  style: _body(17, _muted),
                ),
              ],
            );
            final form = SizedBox(
              height: narrow ? 660 : 505,
              child: const DemoForm(),
            );
            if (narrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [intro, const SizedBox(height: 32), form],
              );
            }
            return Row(
              children: [
                Expanded(child: intro),
                const SizedBox(width: 70),
                Expanded(child: form),
              ],
            );
          },
        ),
      ),
    ),
  );
}

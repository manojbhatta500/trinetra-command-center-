import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';
import 'package:trinetra_command_center/presentation/initials/pages/login/login.dart';
import 'package:trinetra_command_center/utils/theme.dart';

// ---------------------------------------------------------------------------
// Constants & helpers
// ---------------------------------------------------------------------------

const double _kMinWidth = 600;
const double _kMaxContent = 1180;

/// One master clock drives every animation. Each painter reads it through
/// [_loop] using a cycle length that divides evenly into the master length,
/// so every loop is seamless and only ONE ticker runs on the whole page.
const int _kMasterSeconds = 24;

const Color _cyan = Color(0xFF49B9E9);
const Color _teal = Color(0xFF28A68A);
const Color _mid = Color(0xFF2B92C0);
const Color _line = Color(0xFF71BDE0);
const Color _amber = Color(0xFFE8A33D);

/// Version-safe replacement for the deprecated `withOpacity`.
Color _a(Color c, double o) =>
    c.withAlpha((o.clamp(0.0, 1.0) * 255).round());

/// Position (0..1) inside a cycle of [seconds] length. [seconds] must divide
/// [_kMasterSeconds] (1, 2, 3, 4, 6, 8, 12, 24).
double _loop(double t, int seconds) => (t * (_kMasterSeconds / seconds)) % 1.0;

/// Smooth 0 -> 1 -> 0 bump over x in 0..1.
double _bump(double x) => math.sin(math.pi * x.clamp(0.0, 1.0));

// ---------------------------------------------------------------------------
// Page
// ---------------------------------------------------------------------------

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _kMasterSeconds),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the OS / browser "reduce motion" setting: show a calm still frame.
    if (MediaQuery.of(context).disableAnimations) {
      _clock
        ..stop()
        ..value = 0.18;
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.glacier,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < _kMinWidth) {
            return _WidthNotice(width: constraints.maxWidth);
          }

          return Stack(
            children: [
              const Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _BackgroundPainter()),
                ),
              ),
              SafeArea(
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxWidth: _kMaxContent),
                      child: _buildContent(constraints.maxWidth),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(double pageWidth) {
    final compact = pageWidth < 900;
    final headlineSize = compact ? 48.0 : 70.0;

    return Column(
      children: [
        const _Header(),
        const SizedBox(height: 8),

        // Hero network.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: AspectRatio(
              aspectRatio: 2.4,
              child: RepaintBoundary(
                child: CustomPaint(painter: _NetworkPainter(_clock)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const _Tag(label: 'THE FUTURE IS CONNECTED'),
        const SizedBox(height: 26),

        // Headline.
        Text(
          'Many nodes.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.black,
            fontSize: headlineSize,
            height: 1.04,
            fontWeight: FontWeight.w800,
            letterSpacing: -headlineSize * 0.05,
          ),
        ),
        Text(
          'One purpose.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.deepBlue,
            fontSize: headlineSize,
            height: 1.08,
            fontWeight: FontWeight.w800,
            letterSpacing: -headlineSize * 0.05,
          ),
        ),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Text(
              'A connected energy ecosystem, bringing distributed resources '
              'together to build a smarter, more flexible energy future.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 15,
                height: 1.75,
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),

        // The one and only action.
        _DiveButton(
          onPressed: () {
            // ScaffoldMessenger.of(context)
            //   ..hideCurrentSnackBar()
            //   ..showSnackBar(
            //     const SnackBar(
            //       content: Text(
            //         'The Jashaling command center is coming next.',
            //       ),
            //       behavior: SnackBarBehavior.floating,
            //     ),
            //   );
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const LoginPage(),
              ),
            );
          },
        ),

        const SizedBox(height: 84),
        _buildCapabilities(),
        const SizedBox(height: 72),
        const _Footer(),
        const SizedBox(height: 28),
      ],
    );
  }

  Widget _buildCapabilities() {
    final items = <_Capability>[
      _Capability(
        title: 'Solar generation',
        description: 'Turn sunlight into distributed energy.',
        painter: _SolarPainter(_clock),
      ),
      _Capability(
        title: 'Smart storage',
        description: 'Store energy and make it available when needed.',
        painter: _StoragePainter(_clock),
      ),
      _Capability(
        title: 'Intelligent coordination',
        description: 'Connect energy nodes into one coordinated network.',
        painter: _CoordinationPainter(_clock),
      ),
      _Capability(
        title: 'Every site is different',
        description:
            'Homes, schools and factories each use energy in their own way.',
        painter: _DemandPainter(_clock),
      ),
      _Capability(
        title: 'Flexible balance',
        description:
            'Where possible, shift energy to smooth out peaks and dips.',
        painter: _BalancePainter(_clock),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 16.0;
          final available = constraints.maxWidth;
          final columns = available >= 900 ? 3 : 2;
          final cardWidth =
              ((available - gap * (columns - 1)) / columns).floorToDouble();

          return Column(
            children: [
              Text(
                'ONE ECOSYSTEM. MANY WAYS ENERGY MOVES.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var i = 0; i < items.length; i++)
                    SizedBox(
                      width: cardWidth,
                      child: _CapabilityCard(index: i + 1, item: items[i]),
                    ),
                ],
              ),
              const SizedBox(height: gap),
              SizedBox(
                width: available,
                child: _SmartBoxCard(clock: _clock),
              ),
              const SizedBox(height: gap),
              SizedBox(
                width: available,
                child: _FleetCard(clock: _clock),
              ),
                            const SizedBox(height: gap),

               SizedBox(
                width: available,
                child: _InvestCard(clock: _clock),
              ),


            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Static page pieces
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 26),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _a(AppColors.white, 0.9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.white),
              boxShadow: [
                BoxShadow(
                  color: _a(_mid, 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.bolt_rounded,
              color: AppColors.deepBlue,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'JASHALING',
            style: TextStyle(
              color: AppColors.black,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 4,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _a(AppColors.white, 0.85),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _a(_line, 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.deepBlue,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 2,
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          Text(
            'ENERGY  ·  INTELLIGENCE  ·  CONNECTION',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Building towards a more connected energy future.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(
            'Illustrations show the vision and planned capabilities, '
            'not live operations.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _a(AppColors.secondaryText, 0.7),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _WidthNotice extends StatelessWidget {
  const _WidthNotice({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final ratio = (width / _kMinWidth).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      color: AppColors.glacier,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.open_in_full_rounded,
                  size: 42,
                  color: AppColors.deepBlue,
                ),
                const SizedBox(height: 22),
                Text(
                  'Make a little more room.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.black,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Jashaling needs a wider view. Please widen your browser '
                  'window to at least ${_kMinWidth.toInt()} pixels.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 26),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 6,
                    backgroundColor: _a(_line, 0.25),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.deepBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Current width ${width.round()} px  ·  '
                  'Needed ${_kMinWidth.toInt()} px',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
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

// ---------------------------------------------------------------------------
// CTA
// ---------------------------------------------------------------------------

class _DiveButton extends StatefulWidget {
  const _DiveButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_DiveButton> createState() => _DiveButtonState();
}

class _DiveButtonState extends State<_DiveButton> {
  bool _hovered = false;
  bool _focused = false;

  bool get _active => _hovered || _focused;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      transform: Matrix4.translationValues(0, _active ? -2 : 0, 0),
      decoration: BoxDecoration(
        color: _active ? AppColors.commandBlue : AppColors.deepBlue,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _focused ? AppColors.skyBlue : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _a(AppColors.deepBlue, _active ? 0.34 : 0.18),
            blurRadius: _active ? 30 : 16,
            offset: Offset(0, _active ? 14 : 8),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          mouseCursor: SystemMouseCursors.click,
          onTap: widget.onPressed,
          onHover: (v) => setState(() => _hovered = v),
          onFocusChange: (v) => setState(() => _focused = v),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 19),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Let's dive in",
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(width: 16),
                AnimatedSlide(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  offset: Offset(_active ? 0.3 : 0, 0),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 19,
                    color: AppColors.white,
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

// ---------------------------------------------------------------------------
// Capability cards
// ---------------------------------------------------------------------------

class _Capability {
  const _Capability({
    required this.title,
    required this.description,
    required this.painter,
  });

  final String title;
  final String description;
  final CustomPainter painter;
}

class _CapabilityCard extends StatelessWidget {
  const _CapabilityCard({required this.index, required this.item});

  final int index;
  final _Capability item;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 270),
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
        decoration: BoxDecoration(
          color: _a(AppColors.white, 0.7),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _a(AppColors.white, 0.95)),
          boxShadow: [
            BoxShadow(
              color: _a(const Color(0xFF245B77), 0.05),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              index.toString().padLeft(2, '0'),
              style: TextStyle(
                color: AppColors.skyBlue,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              width: double.infinity,
              child: RepaintBoundary(
                child: CustomPaint(painter: item.painter),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              item.title,
              style: TextStyle(
                color: AppColors.black,
                fontSize: 17,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.35,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.description,
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Painters
// ---------------------------------------------------------------------------

/// Static background (painted once): glacier gradient, soft glows, dot grid
/// and delicate horizontal lines.
class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.glacier,
            const Color(0xFFF2FAFF),
            const Color(0xFFE5F6FF),
          ],
        ).createShader(rect),
    );

    void glow(Offset c, double r, Color color) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [_a(color, 0.2), _a(color, 0)],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    glow(Offset(size.width * 0.9, 0), 340, const Color(0xFF8BDFFF));
    glow(Offset(size.width * 0.05, size.height), 380, const Color(0xFF65E0D0));

    final dots = <Offset>[];
    for (double x = 10; x < size.width; x += 22) {
      for (double y = 10; y < size.height; y += 22) {
        dots.add(Offset(x, y));
      }
    }
    canvas.drawPoints(
      PointMode.points,
      dots,
      Paint()
        ..color = _a(const Color(0xFF6CAFD0), 0.2)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    final linePaint = Paint()
      ..color = _a(const Color(0xFF7EB8D4), 0.11)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 140) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Hero: a living network. Light pulses travel the edges and a wave of light
/// spreads outward from the central coordination node.
class _NetworkPainter extends CustomPainter {
  _NetworkPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  static const _points = <Offset>[
    Offset(0.50, 0.08),
    Offset(0.24, 0.25),
    Offset(0.76, 0.25),
    Offset(0.14, 0.55),
    Offset(0.86, 0.55),
    Offset(0.31, 0.75),
    Offset(0.69, 0.75),
    Offset(0.50, 0.94),
    Offset(0.50, 0.48), // 8: centre
    Offset(0.37, 0.38),
    Offset(0.63, 0.38),
    Offset(0.37, 0.58),
    Offset(0.63, 0.58),
  ];

  static const _edges = <List<int>>[
    [0, 1], [0, 2], [0, 8],
    [1, 3], [1, 9], [2, 4], [2, 10],
    [3, 5], [3, 9], [4, 6], [4, 10],
    [5, 7], [6, 7], [8, 9], [8, 10],
    [8, 11], [8, 12], [9, 11], [10, 12],
    [5, 11], [6, 12],
  ];

  static const _centre = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    Offset pt(int i) =>
        Offset(_points[i].dx * size.width, _points[i].dy * size.height);

    final linePaint = Paint()
      ..color = _a(_line, 0.5)
      ..strokeWidth = 1.1;
    for (final e in _edges) {
      canvas.drawLine(pt(e[0]), pt(e[1]), linePaint);
    }

    // Travelling pulses with a short comet tail.
    final travel = _loop(t, 6);
    final trailPaint = Paint()
      ..color = _a(_cyan, 0.55)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < _edges.length; i++) {
      final a = pt(_edges[i][0]);
      final b = pt(_edges[i][1]);
      final p = (travel + i * 0.137) % 1.0;
      final head = Offset.lerp(a, b, p)!;
      final tail = Offset.lerp(a, b, math.max(0.0, p - 0.12))!;
      canvas.drawLine(tail, head, trailPaint);
      canvas.drawCircle(head, 5, Paint()..color = _a(_cyan, 0.18));
      canvas.drawCircle(head, 2.2, Paint()..color = _cyan);
    }

    // Coordination wave radiating from the centre node.
    final centre = pt(_centre);
    var maxDist = 1.0;
    for (var i = 0; i < _points.length; i++) {
      maxDist = math.max(maxDist, (pt(i) - centre).distance);
    }
    final wave = _loop(t, 8);

    for (var i = 0; i < _points.length; i++) {
      final p = pt(i);
      final isCentre = i == _centre;
      final isTop = i == 0;
      final d = (p - centre).distance / maxDist;
      final x = (wave - d * 0.75) % 1.0;
      final glow = x < 0.3 ? _bump(x / 0.3) : 0.0;

      if (isCentre) {
        final ring = _loop(t, 4);
        canvas.drawCircle(
          p,
          14 + ring * 36,
          Paint()
            ..color = _a(_cyan, (1 - ring) * 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3,
        );
        canvas.drawCircle(p, 22, Paint()..color = _a(_cyan, 0.16));
      }

      if (glow > 0.01) {
        canvas.drawCircle(
          p,
          8 + glow * 10,
          Paint()..color = _a(_cyan, glow * 0.3),
        );
      }

      final r = isCentre ? 12.0 : (isTop ? 8.0 : 4.3);
      canvas.drawCircle(
        p,
        r,
        Paint()..color = (isCentre || isTop) ? AppColors.deepBlue : _cyan,
      );
      canvas.drawCircle(
        p,
        isCentre ? 5 : (isTop ? 3.6 : 1.9),
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NetworkPainter old) => old.clock != clock;
}

/// 01 Solar: sun with breathing rays, photons travelling to a panel, and a
/// pulse leaving the panel towards a connected node.
class _SolarPainter extends CustomPainter {
  _SolarPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final w = size.width;
    final h = size.height;
    final p = _loop(t, 3);

    final sun = Offset(w * 0.2, h * 0.28);
    final panelTarget = Offset(w * 0.56, h * 0.6);

    // Sun glow + body.
    final breathe = 0.5 + 0.5 * math.sin(2 * math.pi * p);
    canvas.drawCircle(sun, 28 + breathe * 5, Paint()..color = _a(_cyan, 0.12));
    canvas.drawCircle(sun, 13, Paint()..color = _cyan);

    // Rays: slow rotation plus a travelling shimmer.
    final spin = _loop(t, 12) * (2 * math.pi / 10);
    final rayPaint = Paint()
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final angle = i * 2 * math.pi / 10 + spin;
      final dir = Offset(math.cos(angle), math.sin(angle));
      final s = 0.5 + 0.5 * math.sin(2 * math.pi * (p - i * 0.1));
      rayPaint.color = _a(_cyan, 0.35 + 0.5 * s);
      canvas.drawLine(sun + dir * 19, sun + dir * (24 + 6 * s), rayPaint);
    }

    // Photons flying to the panel.
    for (var k = 0; k < 3; k++) {
      final q = (p + k / 3) % 1.0;
      final pos = Offset.lerp(sun, panelTarget, 0.2 + 0.8 * q)!;
      canvas.drawCircle(pos, 5, Paint()..color = _a(_cyan, 0.18 * _bump(q)));
      canvas.drawCircle(pos, 2.2, Paint()..color = _a(_cyan, _bump(q)));
    }

    // Panel.
    final panel = Path()
      ..moveTo(w * 0.40, h * 0.6)
      ..lineTo(w * 0.76, h * 0.6)
      ..lineTo(w * 0.70, h * 0.92)
      ..lineTo(w * 0.34, h * 0.92)
      ..close();
    canvas.drawPath(panel, Paint()..color = _a(_mid, 0.92));

    final grid = Paint()
      ..color = _a(Colors.white, 0.7)
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      final f = i / 4;
      canvas.drawLine(
        Offset(w * (0.40 + 0.36 * f), h * 0.6),
        Offset(w * (0.34 + 0.36 * f), h * 0.92),
        grid,
      );
    }
    canvas.drawLine(
      Offset(w * 0.37, h * 0.76),
      Offset(w * 0.73, h * 0.76),
      grid,
    );

    // Output wire to a connected node.
    final out = Offset(w * 0.76, h * 0.7);
    final node = Offset(w * 0.93, h * 0.45);
    canvas.drawLine(
      out,
      node,
      Paint()
        ..color = _a(_line, 0.6)
        ..strokeWidth = 1.2,
    );
    final lit = _bump((p - 0.55) / 0.45);
    canvas.drawCircle(node, 9, Paint()..color = _a(_teal, 0.18 * lit));
    canvas.drawCircle(node, 4.5, Paint()..color = _teal);
    canvas.drawCircle(node, 1.9, Paint()..color = Colors.white);

    final q = p;
    final pulse = Offset.lerp(out, node, q)!;
    canvas.drawCircle(pulse, 4.5, Paint()..color = _a(_teal, 0.2 * _bump(q)));
    canvas.drawCircle(pulse, 2.4, Paint()..color = _a(_teal, _bump(q)));
  }

  @override
  bool shouldRepaint(covariant _SolarPainter old) => old.clock != clock;
}

/// 02 Storage: charge level rises then falls; energy flows in while charging
/// and out while discharging.
class _StoragePainter extends CustomPainter {
  _StoragePainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final w = size.width;
    final h = size.height;
    final p = _loop(t, 6);
    final level = 0.12 + 0.78 * (0.5 - 0.5 * math.cos(2 * math.pi * p));
    final charging = p < 0.5;

    final bw = math.min(w * 0.5, 124.0);
    final body = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.5),
      width: bw,
      height: 58,
    );
    final bodyR = RRect.fromRectAndRadius(body, const Radius.circular(10));

    // Soft breathing halo.
    final halo = 0.5 + 0.5 * math.sin(2 * math.pi * _loop(t, 3));
    canvas.drawRRect(
      bodyR.inflate(5 + halo * 4),
      Paint()..color = _a(_cyan, 0.08 + 0.06 * halo),
    );

    // Fill.
    final inner = body.deflate(5);
    final innerR = RRect.fromRectAndRadius(inner, const Radius.circular(6));
    canvas.save();
    canvas.clipRRect(innerR);
    final fill = Rect.fromLTWH(
      inner.left,
      inner.top,
      inner.width * level,
      inner.height,
    );
    canvas.drawRect(
      fill,
      Paint()
        ..shader = LinearGradient(
          colors: [_a(_cyan, 0.85), _a(_teal, 0.85)],
        ).createShader(inner),
    );
    final seg = Paint()
      ..color = _a(Colors.white, 0.35)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final x = inner.left + inner.width * i / 4;
      canvas.drawLine(Offset(x, inner.top), Offset(x, inner.bottom), seg);
    }
    canvas.restore();

    // Outline + terminal.
    canvas.drawRRect(
      bodyR,
      Paint()
        ..color = _mid
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(body.right + 1, body.center.dy - 9, 6, 18),
        const Radius.circular(2),
      ),
      Paint()..color = _mid,
    );

    // Bolt.
    final c = body.center;
    final bolt = Path()
      ..moveTo(c.dx + 3, c.dy - 15)
      ..lineTo(c.dx - 7, c.dy + 2)
      ..lineTo(c.dx - 1, c.dy + 2)
      ..lineTo(c.dx - 4, c.dy + 15)
      ..lineTo(c.dx + 8, c.dy - 3)
      ..lineTo(c.dx + 2, c.dy - 3)
      ..close();
    canvas.drawPath(bolt, Paint()..color = _a(Colors.white, 0.95));

    // Energy in / out.
    final flow = _loop(t, 3);
    for (var j = 0; j < 3; j++) {
      final q = (flow + j / 3) % 1.0;
      final Offset a;
      final Offset b;
      if (charging) {
        a = Offset(w * 0.02, c.dy);
        b = Offset(body.left - 6, c.dy);
      } else {
        a = Offset(body.right + 10, c.dy);
        b = Offset(w * 0.98, c.dy);
      }
      final pos = Offset.lerp(a, b, q)!;
      canvas.drawCircle(pos, 2.4, Paint()..color = _a(_cyan, _bump(q)));
    }
  }

  @override
  bool shouldRepaint(covariant _StoragePainter old) => old.clock != clock;
}

/// 03 Coordination: nodes report to a central intelligence node one after
/// another, then the centre sends coordination back out.
class _CoordinationPainter extends CustomPainter {
  _CoordinationPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final w = size.width;
    final h = size.height;
    final p = _loop(t, 6);

    final centre = Offset(w * 0.5, h * 0.5);
    const n = 6;
    final outer = <Offset>[
      for (var i = 0; i < n; i++)
        Offset(
          w * 0.5 + w * 0.38 * math.cos(-math.pi / 2 + i * 2 * math.pi / n),
          h * 0.5 + h * 0.4 * math.sin(-math.pi / 2 + i * 2 * math.pi / n),
        ),
    ];

    final spoke = Paint()
      ..color = _a(_line, 0.6)
      ..strokeWidth = 1.2;
    final ring = Paint()
      ..color = _a(_line, 0.3)
      ..strokeWidth = 1;
    for (var i = 0; i < n; i++) {
      canvas.drawLine(centre, outer[i], spoke);
      canvas.drawLine(outer[i], outer[(i + 1) % n], ring);
    }

    final nodeGlow = List<double>.filled(n, 0);
    var centreGlow = 0.0;

    for (var i = 0; i < n; i++) {
      final local = (p - i * 0.08) % 1.0;

      if (local < 0.35) {
        // Report inwards.
        final q = local / 0.35;
        final pos = Offset.lerp(outer[i], centre, q)!;
        canvas.drawCircle(pos, 5, Paint()..color = _a(_cyan, 0.2 * _bump(q)));
        canvas.drawCircle(pos, 2.4, Paint()..color = _a(_cyan, _bump(q)));
        nodeGlow[i] = math.max(nodeGlow[i], 1 - q);
        if (q > 0.85) centreGlow = math.max(centreGlow, (q - 0.85) / 0.15);
      } else if (local > 0.5 && local < 0.85) {
        // Coordinate outwards.
        final q = (local - 0.5) / 0.35;
        final pos = Offset.lerp(centre, outer[i], q)!;
        canvas.drawCircle(pos, 5, Paint()..color = _a(_teal, 0.2 * _bump(q)));
        canvas.drawCircle(pos, 2.4, Paint()..color = _a(_teal, _bump(q)));
        if (q > 0.85) nodeGlow[i] = math.max(nodeGlow[i], (q - 0.85) / 0.15);
        centreGlow = math.max(centreGlow, 1 - q);
      }
    }

    // Nodes.
    for (var i = 0; i < n; i++) {
      final g = nodeGlow[i];
      canvas.drawCircle(outer[i], 7 + g * 8, Paint()..color = _a(_cyan, g * 0.3));
      canvas.drawCircle(outer[i], 5, Paint()..color = _cyan);
      canvas.drawCircle(outer[i], 2.1, Paint()..color = Colors.white);
    }

    // Intelligence node.
    final expand = _loop(t, 3);
    canvas.drawCircle(
      centre,
      12 + expand * 22,
      Paint()
        ..color = _a(_cyan, (1 - expand) * 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(
      centre,
      15 + centreGlow * 4,
      Paint()..color = _a(_cyan, 0.16 + centreGlow * 0.14),
    );
    canvas.drawCircle(centre, 9, Paint()..color = AppColors.deepBlue);
    canvas.drawCircle(centre, 3.6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _CoordinationPainter old) => old.clock != clock;
}

/// 04 Demand: a home, a school and a factory, each with its own rhythm of
/// energy use, all hanging off the same shared network line.
class _DemandPainter extends CustomPainter {
  _DemandPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final w = size.width;
    final h = size.height;
    final p = _loop(t, 12);

    final base = h * 0.72;
    final busY = h * 0.1;
    final xs = [w * 0.2, w * 0.5, w * 0.8];
    const freq = [1, 2, 3];
    const phase = [0.0, 0.3, 0.6];

    // Shared network line.
    canvas.drawLine(
      Offset(xs.first, busY),
      Offset(xs.last, busY),
      Paint()
        ..color = _a(_line, 0.6)
        ..strokeWidth = 1.2,
    );

    final outline = Paint()
      ..color = _mid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;
    final fillPaint = Paint()..color = _a(Colors.white, 0.6);

    final tops = [base - 38.0, base - 30.0, base - 34.0];

    for (var i = 0; i < 3; i++) {
      final level =
          0.5 + 0.5 * math.sin(2 * math.pi * (freq[i] * p + phase[i]));
      final x = xs[i];

      // Stub up to the shared line + pulse (stronger when demand is high).
      canvas.drawLine(
        Offset(x, tops[i]),
        Offset(x, busY),
        Paint()
          ..color = _a(_line, 0.5)
          ..strokeWidth = 1.1,
      );
      final q = (_loop(t, 3) + i * 0.33) % 1.0;
      final pos = Offset.lerp(Offset(x, busY), Offset(x, tops[i]), q)!;
      canvas.drawCircle(
        pos,
        2.2,
        Paint()..color = _a(_cyan, _bump(q) * (0.3 + 0.7 * level)),
      );

      // Building silhouette.
      final path = Path();
      if (i == 0) {
        // House.
        path
          ..moveTo(x - 18, base)
          ..lineTo(x - 18, base - 22)
          ..lineTo(x, tops[i])
          ..lineTo(x + 18, base - 22)
          ..lineTo(x + 18, base)
          ..close();
      } else if (i == 1) {
        // School.
        path
          ..moveTo(x - 26, base)
          ..lineTo(x - 26, base - 22)
          ..lineTo(x - 8, base - 22)
          ..lineTo(x, tops[i])
          ..lineTo(x + 8, base - 22)
          ..lineTo(x + 26, base - 22)
          ..lineTo(x + 26, base)
          ..close();
      } else {
        // Factory with sawtooth roof.
        path
          ..moveTo(x - 24, base)
          ..lineTo(x - 24, base - 26)
          ..lineTo(x - 8, tops[i])
          ..lineTo(x - 8, base - 26)
          ..lineTo(x + 8, tops[i])
          ..lineTo(x + 8, base - 26)
          ..lineTo(x + 24, tops[i])
          ..lineTo(x + 24, base)
          ..close();
      }
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, outline);

      // Lit window reflects current demand.
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, base - 11), width: 9, height: 8),
        Paint()..color = _a(_cyan, 0.2 + 0.8 * level),
      );

      // Demand meter.
      final meter = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, base + 15), width: 40, height: 6),
        const Radius.circular(3),
      );
      canvas.drawRRect(meter, Paint()..color = _a(_line, 0.25));
      canvas.save();
      canvas.clipRRect(meter);
      canvas.drawRect(
        Rect.fromLTWH(meter.left, meter.top, meter.width * level, meter.height),
        Paint()..color = _cyan,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _DemandPainter old) => old.clock != clock;
}

/// 05 Balance: supply and demand curves scroll past; a scanner shows the
/// gap between them, which is the room for flexibility.
class _BalancePainter extends CustomPainter {
  _BalancePainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  double _supply(double u, double p) =>
      math.sin(2 * math.pi * (u - p)) * 0.8;

  double _demand(double u, double p) =>
      math.sin(2 * math.pi * (u - p) + 1.3) * 0.5 +
      math.sin(2 * math.pi * (2 * u - 2 * p)) * 0.25;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final w = size.width;
    final h = size.height;
    final p = _loop(t, 12);
    final midY = h * 0.5;
    final amp = h * 0.36;
    const step = 3.0;

    Offset at(double x, double Function(double, double) f) =>
        Offset(x, midY - f(x / w, p) * amp);

    // Baseline.
    canvas.drawLine(
      Offset(0, midY),
      Offset(w, midY),
      Paint()
        ..color = _a(_line, 0.3)
        ..strokeWidth = 1,
    );

    // Gap between supply and demand.
    final gap = Path()..moveTo(0, at(0, _supply).dy);
    for (double x = step; x <= w; x += step) {
      gap.lineTo(x, at(x, _supply).dy);
    }
    for (double x = w; x >= 0; x -= step) {
      gap.lineTo(x, at(x, _demand).dy);
    }
    gap.close();
    canvas.drawPath(gap, Paint()..color = _a(_cyan, 0.1));

    Path curve(double Function(double, double) f) {
      final path = Path()..moveTo(0, at(0, f).dy);
      for (double x = step; x <= w; x += step) {
        path.lineTo(x, at(x, f).dy);
      }
      return path;
    }

    canvas.drawPath(
      curve(_demand),
      Paint()
        ..color = _a(_teal, 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      curve(_supply),
      Paint()
        ..color = _cyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    // Scanner.
    final sx = (w * 0.08) + (w * 0.84) * _loop(t, 8);
    canvas.drawLine(
      Offset(sx, h * 0.06),
      Offset(sx, h * 0.94),
      Paint()
        ..color = _a(AppColors.deepBlue, 0.25)
        ..strokeWidth = 1,
    );
    final s = at(sx, _supply);
    final d = at(sx, _demand);
    canvas.drawLine(
      s,
      d,
      Paint()
        ..color = _a(AppColors.deepBlue, 0.45)
        ..strokeWidth = 1.4,
    );
    canvas.drawCircle(s, 4, Paint()..color = _cyan);
    canvas.drawCircle(s, 1.6, Paint()..color = Colors.white);
    canvas.drawCircle(d, 4, Paint()..color = _teal);
    canvas.drawCircle(d, 1.6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _BalancePainter old) => old.clock != clock;
}


//invest card 
// ===========================================================================
// INVEST CARD  (paste this whole block at the END of homepage.dart)
//
// It reuses the helpers and colours already in homepage.dart:
//   _a, _loop, _bump, _teal, _cyan, _mid, _line, _amber, AppColors, math
// so it needs no new imports.
//
// Usage (same pattern as the fleet card):
//   SizedBox(width: available, child: _InvestCard(clock: _clock)),
// ===========================================================================

class _InvestCard extends StatelessWidget {
  const _InvestCard({required this.clock});

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
      decoration: BoxDecoration(
        color: _a(AppColors.white, 0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _a(AppColors.white, 0.95)),
        boxShadow: [
          BoxShadow(
            color: _a(const Color(0xFF245B77), 0.05),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;

          final text = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'COMMUNITY INVESTMENT  ·  CONCEPT',
                style: TextStyle(
                  color: AppColors.skyBlue,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Fund clean capacity. Share in what it earns.',
                style: TextStyle(
                  color: AppColors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Your contribution adds capacity to the Jashaling network. '
                'As that capacity generates and coordinates energy, a share '
                'of the revenue can flow back to you.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 16),
              const _InvestStep(n: '1', label: 'Contribute to the network'),
              const _InvestStep(n: '2', label: 'System capacity grows'),
              const _InvestStep(n: '3', label: 'Revenue is shared with you'),
              const _InvestStep(n: '4', label: 'Withdraw after the lock-in'),
              const SizedBox(height: 14),
              Text(
                'Concept illustration. Returns are not guaranteed and capital '
                'is at risk. A real offer needs clear terms and the required '
                'approvals.',
                style: TextStyle(
                  color: _a(AppColors.secondaryText, 0.75),
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ],
          );

          final scene = SizedBox(
            height: 250,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                const h = 250.0;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(painter: _InvestPainter(clock)),
                      ),
                    ),
                    Positioned(
                      left: w * 0.14 - 56,
                      top: h * 0.70,
                      width: 112,
                      child: const _SceneCaption('NPR 50,000', bold: true),
                    ),
                    Positioned(
                      left: w * 0.62 - 60,
                      top: h * 0.72,
                      width: 120,
                      child: const _SceneCaption('SYSTEM CAPACITY'),
                    ),
                    Positioned(
                      left: w * 0.1,
                      top: h * 0.9,
                      child: const _SceneCaption('LOCK-IN PERIOD'),
                    ),
                    Positioned(
                      right: w * 0.1,
                      top: h * 0.9,
                      child: const _SceneCaption('WITHDRAW'),
                    ),
                  ],
                );
              },
            ),
          );

          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: scene),
                const SizedBox(width: 28),
                SizedBox(width: 290, child: text),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [text, const SizedBox(height: 20), scene],
          );
        },
      ),
    );
  }
}

class _InvestStep extends StatelessWidget {
  const _InvestStep({required this.n, required this.label});

  final String n;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _a(_cyan, 0.16),
            ),
            child: Text(
              n,
              style: TextStyle(
                color: AppColors.deepBlue,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.black,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SceneCaption extends StatelessWidget {
  const _SceneCaption(this.text, {this.bold = false});

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: bold ? AppColors.black : AppColors.secondaryText,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.3,
      ),
    );
  }
}

/// Story (12s loop, ends in the same state it starts in):
///  1. Coins leave the investor and enter the system.
///  2. Four dim nodes light up and the capacity bar grows.
///  3. The sun-powered system earns; revenue pulses flow back to the
///     investor while the lock-in bar fills.
///  4. The padlock opens and the original contribution returns.
class _InvestPainter extends CustomPainter {
  _InvestPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  /// Grid indices (row * 3 + col) that light up when capacity grows.
  static const _extra = [2, 5, 7, 8];

  static double _smooth(double x) {
    final v = x.clamp(0.0, 1.0).toDouble();
    return v * v * (3 - 2 * v);
  }

  static Offset _quad(Offset a, Offset c, Offset b, double t) {
    final u = 1 - t;
    return a * (u * u) + c * (2 * u * t) + b * (t * t);
  }

  void _coin(Canvas canvas, Offset c, double r, double alpha) {
    canvas.drawCircle(c, r + 3, Paint()..color = _a(_amber, 0.16 * alpha));
    canvas.drawCircle(c, r, Paint()..color = _a(_amber, alpha));
    canvas.drawCircle(
      c,
      r * 0.55,
      Paint()
        ..color = _a(Colors.white, 0.7 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final p = _loop(t, 12);
    final w = size.width;
    final h = size.height;

    // --- Geometry ----------------------------------------------------------
    final inv = Offset(w * 0.14, h * 0.42);
    final gc = Offset(w * 0.62, h * 0.34);
    final cs = math.min(w * 0.07, 36.0);
    final rs = math.min(h * 0.12, 28.0);
    final sun = Offset(w * 0.92, h * 0.26);

    final gridLeft = Offset(gc.dx - cs - 14, gc.dy + 6);
    final gridRight = Offset(gc.dx + cs + 12, gc.dy);
    final gridTL = Offset(gc.dx - cs - 8, gc.dy - rs - 8);
    final invOut = Offset(inv.dx + 26, inv.dy + 6);
    final invTop = Offset(inv.dx + 14, inv.dy - 22);
    final arcCtrl = Offset(w * 0.36, h * 0.0);

    // --- Timeline values ---------------------------------------------------
    final extraLevel = [
      for (var k = 0; k < _extra.length; k++)
        _smooth((p - (0.28 + 0.03 * k)) / 0.05) *
            (1 - _smooth((p - 0.92) / 0.07)),
    ];
    final capacity =
        (5 + extraLevel.reduce((x, y) => x + y)) / 9; // 0.56 .. 1.0
    final earnFade =
        _smooth((p - 0.42) / 0.04) * (1 - _smooth((p - 0.88) / 0.06));
    final lockProgress = ((p - 0.1) / 0.8).clamp(0.0, 1.0).toDouble();
    final lockFade = 1 - _smooth((p - 0.96) / 0.04);
    final open = _smooth((p - 0.9) / 0.03) * (1 - _smooth((p - 0.96) / 0.03));

    // --- Guide paths --------------------------------------------------------
    final guide = Paint()
      ..color = _a(_line, 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawLine(invOut, gridLeft, guide);
    canvas.drawPath(
      Path()
        ..moveTo(gridTL.dx, gridTL.dy)
        ..quadraticBezierTo(arcCtrl.dx, arcCtrl.dy, invTop.dx, invTop.dy),
      guide,
    );

    // --- System grid ----------------------------------------------------------
    final pos = <Offset>[
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++)
          Offset(gc.dx + (c - 1) * cs, gc.dy + (r - 1) * rs),
    ];
    final level = List<double>.filled(9, 1);
    for (var k = 0; k < _extra.length; k++) {
      level[_extra[k]] = 0.12 + 0.88 * extraLevel[k];
    }

    void link(int a, int b) {
      final l = math.min(level[a], level[b]);
      canvas.drawLine(
        pos[a],
        pos[b],
        Paint()
          ..color = _a(_line, 0.2 + 0.45 * l)
          ..strokeWidth = 1.1,
      );
    }

    for (var r = 0; r < 3; r++) {
      for (var c = 0; c < 3; c++) {
        final i = r * 3 + c;
        if (c < 2) link(i, i + 1);
        if (r < 2) link(i, i + 3);
      }
    }

    for (var i = 0; i < 9; i++) {
      final l = level[i];
      final isExtra = _extra.contains(i);
      if (isExtra && l > 0.15 && l < 0.97) {
        canvas.drawCircle(pos[i], 7 + (1 - l) * 10, Paint()..color = _a(_cyan, 0.3 * l));
      }
      canvas.drawCircle(
        pos[i],
        4.2,
        Paint()..color = Color.lerp(const Color(0xFF9DB7C6), _cyan, l)!,
      );
      canvas.drawCircle(pos[i], 1.7, Paint()..color = _a(Colors.white, 0.3 + 0.7 * l));
    }

    // --- Capacity bar ---------------------------------------------------------
    final barW = cs * 2 + 24;
    final barRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(gc.dx, h * 0.66), width: barW, height: 6),
      const Radius.circular(3),
    );
    canvas.drawRRect(barRect, Paint()..color = _a(_line, 0.25));
    canvas.save();
    canvas.clipRRect(barRect);
    canvas.drawRect(
      Rect.fromLTWH(barRect.left, barRect.top, barW * capacity, barRect.height),
      Paint()
        ..shader = LinearGradient(
          colors: [_cyan, _teal],
        ).createShader(barRect.outerRect),
    );
    canvas.restore();

    // --- Sun and energy pulses -----------------------------------------------
    final spin = _loop(t, 12) * (2 * math.pi / 8);
    canvas.drawCircle(sun, 17, Paint()..color = _a(_cyan, 0.12));
    canvas.drawCircle(sun, 7, Paint()..color = _cyan);
    final ray = Paint()
      ..color = _a(_cyan, 0.7)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * 2 * math.pi / 8 + spin;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(sun + d * 11, sun + d * 15, ray);
    }
    final energy = _smooth((p - 0.3) / 0.04) * (1 - _smooth((p - 0.9) / 0.05));
    if (energy > 0.01) {
      for (var k = 0; k < 2; k++) {
        final u = (((p - 0.3) / 0.15) + k * 0.5) % 1.0;
        final e = Offset.lerp(sun, gridRight, u)!;
        canvas.drawCircle(e, 5, Paint()..color = _a(_cyan, 0.16 * energy));
        canvas.drawCircle(e, 2.2, Paint()..color = _a(_cyan, energy * (0.4 + 0.6 * _bump(u))));
      }
    }

    // --- Investor -------------------------------------------------------------
    var arrival = 0.0;
    if (earnFade > 0.01) {
      for (var k = 0; k < 3; k++) {
        final u = (((p - 0.42) / 0.2) + k / 3) % 1.0;
        final rp = _quad(gridTL, arcCtrl, invTop, u);
        canvas.drawCircle(rp, 5, Paint()..color = _a(_teal, 0.18 * earnFade));
        canvas.drawCircle(rp, 2.4, Paint()..color = _a(_teal, earnFade * (0.4 + 0.6 * _bump(u))));
        if (u > 0.85) arrival = math.max(arrival, (u - 0.85) / 0.15 * earnFade);
      }
    }

    canvas.drawCircle(inv, 34 + arrival * 4, Paint()..color = _a(_teal, 0.07 + 0.16 * arrival));
    final body = RRect.fromRectAndCorners(
      Rect.fromCenter(center: Offset(inv.dx, inv.dy + 10), width: 34, height: 22),
      topLeft: const Radius.circular(12),
      topRight: const Radius.circular(12),
    );
    final headC = Offset(inv.dx, inv.dy - 14);
    final fill = Paint()..color = _a(Colors.white, 0.65);
    final stroke = Paint()
      ..color = _mid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawRRect(body, fill);
    canvas.drawRRect(body, stroke);
    canvas.drawCircle(headC, 8, fill);
    canvas.drawCircle(headC, 8, stroke);

    // --- Capital leaving, and returning ----------------------------------------
    for (var k = 0; k < 4; k++) {
      final q = (p - (0.08 + 0.05 * k)) / 0.1;
      if (q > 0 && q < 1) {
        _coin(canvas, Offset.lerp(invOut, gridLeft, _smooth(q))!, 4.5, 1 - _smooth((q - 0.8) / 0.2));
      }
    }
    final back = (p - 0.92) / 0.07;
    if (back > 0 && back < 1) {
      _coin(canvas, Offset.lerp(gridLeft, invOut, _smooth(back))!, 6.5, 1);
    }

    // --- Lock-in timeline ---------------------------------------------------------
    final x0 = w * 0.1;
    final x1 = w * 0.9;
    final y = h * 0.86;
    final track = RRect.fromRectAndRadius(
      Rect.fromLTRB(x0, y - 2, x1, y + 2),
      const Radius.circular(2),
    );
    canvas.drawRRect(track, Paint()..color = _a(_line, 0.25));
    if (lockFade > 0.01 && lockProgress > 0) {
      final fx = x0 + (x1 - x0) * lockProgress;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x0, y - 2, fx, y + 2),
          const Radius.circular(2),
        ),
        Paint()..color = _a(_cyan, 0.9 * lockFade),
      );
      canvas.drawCircle(Offset(fx, y), 5, Paint()..color = _a(_cyan, 0.2 * lockFade));
      canvas.drawCircle(Offset(fx, y), 3, Paint()..color = _a(AppColors.deepBlue, lockFade));
    }
    for (final fx in [x0, x1]) {
      canvas.drawLine(
        Offset(fx, y - 6),
        Offset(fx, y + 6),
        Paint()
          ..color = _a(_line, 0.5)
          ..strokeWidth = 1.2,
      );
    }

    // Padlock at the start of the bar.
    final lc = Offset(x0 - 18, y);
    final lockTop = lc.dy - 1;
    final lift = open * 4;
    canvas.drawPath(
      Path()
        ..moveTo(lc.dx - 3.5, lockTop)
        ..lineTo(lc.dx - 3.5, lockTop - 3 - lift)
        ..arcTo(
          Rect.fromCenter(
            center: Offset(lc.dx, lockTop - 3 - lift),
            width: 7,
            height: 7,
          ),
          math.pi,
          math.pi,
          false,
        )
        ..lineTo(lc.dx + 3.5, lockTop - lift * 0.9),
      Paint()
        ..color = open > 0.5 ? _teal : _mid
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(lc.dx, lockTop + 4), width: 12, height: 9),
        const Radius.circular(2.5),
      ),
      Paint()..color = open > 0.5 ? _teal : _mid,
    );
  }

  @override
  bool shouldRepaint(covariant _InvestPainter old) => old.clock != clock;
}

//smart box card 
// ===========================================================================
// SMART BOX CARD  (paste this whole block at the END of homepage.dart)
//
// Reuses helpers/colours already in homepage.dart:
//   _a, _loop, _bump, _teal, _cyan, _mid, _line, AppColors, math
// It does NOT depend on the invest card or fleet card classes.
//
// Usage (same pattern as the other cards):
//   SizedBox(width: available, child: _SmartBoxCard(clock: _clock)),
// ===========================================================================

class _SmartBoxCard extends StatelessWidget {
  const _SmartBoxCard({required this.clock});

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
      decoration: BoxDecoration(
        color: _a(AppColors.white, 0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _a(AppColors.white, 0.95)),
        boxShadow: [
          BoxShadow(
            color: _a(const Color(0xFF245B77), 0.05),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;

          final text = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'THE SMART BOX  ·  HOW IT WORKS',
                style: TextStyle(
                  color: AppColors.skyBlue,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Small box. Big intelligence.',
                style: TextStyle(
                  color: AppColors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'The Smart Box is the doorway. It reads a site\'s solar and '
                'battery, joins the network through a secure link, and acts '
                'on guidance from the software behind it. The hardware is '
                'simple. The intelligence is the product.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 16),
              const _BoxStep(n: '1', label: 'Read the site'),
              const _BoxStep(n: '2', label: 'Connect securely'),
              const _BoxStep(n: '3', label: 'Share with the network'),
              const _BoxStep(n: '4', label: 'Act on smart guidance'),
              const SizedBox(height: 6),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _BoxChip('Edge device'),
                  _BoxChip('Secure messaging'),
                  _BoxChip('Cloud intelligence'),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Concept illustration of how the system is designed to work. '
                'The platform is still in development.',
                style: TextStyle(
                  color: _a(AppColors.secondaryText, 0.75),
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ],
          );

          final scene = SizedBox(
            height: 250,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                const h = 250.0;

                Widget caption(double fx, String label) => Positioned(
                      left: w * fx - 55,
                      top: h * 0.84,
                      width: 110,
                      child: _BoxCaption(label),
                    );

                return Stack(
                  children: [
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(painter: _SmartBoxPainter(clock)),
                      ),
                    ),
                    caption(0.09, 'SITE'),
                    caption(0.34, 'SMART BOX'),
                    caption(0.565, 'SECURE LINK'),
                    caption(0.83, 'INTELLIGENCE'),
                  ],
                );
              },
            ),
          );

          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: 290, child: text),
                const SizedBox(width: 28),
                Expanded(child: scene),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [text, const SizedBox(height: 20), scene],
          );
        },
      ),
    );
  }
}

class _BoxStep extends StatelessWidget {
  const _BoxStep({required this.n, required this.label});

  final String n;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _a(_cyan, 0.16),
            ),
            child: Text(
              n,
              style: TextStyle(
                color: AppColors.deepBlue,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.black,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BoxChip extends StatelessWidget {
  const _BoxChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _a(AppColors.white, 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _a(_line, 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.deepBlue,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _BoxCaption extends StatelessWidget {
  const _BoxCaption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppColors.secondaryText,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.3,
      ),
    );
  }
}

/// Story (12s loop, ends in the state it starts in):
///  1. The site's solar, inverter and battery send readings to the box.
///  2. Handshake: the box and the intelligence layer exchange a challenge
///     and reply, the padlock closes and the link turns verified.
///  3. Encrypted data flows to the intelligence layer, which "thinks".
///  4. Guidance flows back; the box passes it to the battery, whose level
///     rises. Then everything resets.
class _SmartBoxPainter extends CustomPainter {
  _SmartBoxPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  static double _smooth(double x) {
    final v = x.clamp(0.0, 1.0).toDouble();
    return v * v * (3 - 2 * v);
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    final d = b - a;
    final len = d.distance;
    if (len <= 0) return;
    final dir = d / len;
    for (double s = 0; s < len; s += 9) {
      canvas.drawLine(a + dir * s, a + dir * math.min(s + 4, len), paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final p = _loop(t, 12);
    final w = size.width;
    final h = size.height;

    // --- Geometry -----------------------------------------------------------
    final y0 = h * 0.44;
    final sx = w * 0.09;
    final bx = w * 0.34;
    final lx = w * 0.565;
    final cx = w * 0.83;
    final r = math.min(w * 0.1, 52.0);

    final box = Offset(bx, y0);
    final cloud = Offset(cx, y0);
    final linkA = Offset(bx + 30, y0);
    final linkB = Offset(cx - r - 6, y0);
    final lockC = Offset(lx, y0);

    final ys = [h * 0.2, h * 0.44, h * 0.68];
    final srcs = [for (final y in ys) Offset(sx + 17, y)];
    final dsts = [
      for (var i = 0; i < 3; i++) Offset(bx - 27, y0 + (i - 1) * 10),
    ];

    // --- Timeline values ------------------------------------------------------
    final closed =
        _smooth((p - 0.36) / 0.05) * (1 - _smooth((p - 0.96) / 0.04));
    final readFade =
        _smooth((p - 0.08) / 0.03) * (1 - _smooth((p - 0.66) / 0.05));
    final upFade =
        _smooth((p - 0.42) / 0.03) * (1 - _smooth((p - 0.64) / 0.04));
    final think =
        _smooth((p - 0.44) / 0.04) * (1 - _smooth((p - 0.7) / 0.05));
    final level = 0.35 +
        0.5 * _smooth((p - 0.8) / 0.1) * (1 - _smooth((p - 0.93) / 0.07));

    // --- Site -> box guide lines --------------------------------------------------
    final guide = Paint()
      ..color = _a(_line, 0.3)
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(srcs[i], dsts[i], guide);
    }

    // --- Site icons -------------------------------------------------------------------
    final fill = Paint()..color = _a(Colors.white, 0.7);
    final outline = Paint()
      ..color = _mid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;

    // Solar panel.
    final sp = Path()
      ..moveTo(sx - 14, ys[0] + 7)
      ..lineTo(sx + 14, ys[0] + 7)
      ..lineTo(sx + 9, ys[0] - 7)
      ..lineTo(sx - 9, ys[0] - 7)
      ..close();
    canvas.drawPath(sp, Paint()..color = _a(_mid, 0.9));
    final panelLine = Paint()
      ..color = _a(Colors.white, 0.7)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(sx - 11.5, ys[0]), Offset(sx + 11.5, ys[0]), panelLine);
    canvas.drawLine(Offset(sx, ys[0] - 7), Offset(sx, ys[0] + 7), panelLine);

    // Inverter.
    final inv = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(sx, ys[1]), width: 26, height: 18),
      const Radius.circular(4),
    );
    canvas.drawRRect(inv, fill);
    canvas.drawRRect(inv, outline);
    final wave = Path();
    for (var i = 0; i <= 14; i++) {
      final x = sx - 7 + i;
      final y = ys[1] - math.sin(i / 14 * 2 * math.pi) * 3.5;
      i == 0 ? wave.moveTo(x, y) : wave.lineTo(x, y);
    }
    canvas.drawPath(
      wave,
      Paint()
        ..color = _cyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Battery.
    final bat = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(sx, ys[2]), width: 28, height: 15),
      const Radius.circular(4),
    );
    canvas.drawRRect(bat, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(sx - 11, ys[2] - 5, 22 * level, 10),
        const Radius.circular(2),
      ),
      Paint()..color = _a(_teal, 0.85),
    );
    canvas.drawRRect(bat, outline);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(sx + 14.5, ys[2] - 3, 3, 6),
        const Radius.circular(1),
      ),
      Paint()..color = _mid,
    );

    // --- Link (dashed until verified) -----------------------------------------------
    _dashed(
      canvas,
      linkA,
      linkB,
      Paint()
        ..color = _a(_line, 0.45)
        ..strokeWidth = 1.2,
    );
    if (closed > 0.01) {
      canvas.drawLine(
        linkA,
        linkB,
        Paint()
          ..color = _a(_teal, 0.55 * closed)
          ..strokeWidth = 1.6,
      );
    }

    // --- Smart Box -----------------------------------------------------------------------
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: box, width: 54, height: 38),
      const Radius.circular(9),
    );
    canvas.drawRRect(
      body.inflate(5),
      Paint()..color = _a(_cyan, 0.08 + 0.1 * closed),
    );
    canvas.drawRRect(body, Paint()..color = _a(Colors.white, 0.85));
    canvas.drawRRect(
      body,
      Paint()
        ..color = AppColors.deepBlue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    // Chip with pins.
    final chip = Rect.fromCenter(center: box, width: 15, height: 15);
    final pin = Paint()
      ..color = _a(_mid, 0.8)
      ..strokeWidth = 1.2;
    for (var i = -1; i <= 1; i++) {
      final o = i * 5.0;
      canvas.drawLine(Offset(chip.left - 4, box.dy + o), Offset(chip.left, box.dy + o), pin);
      canvas.drawLine(Offset(chip.right, box.dy + o), Offset(chip.right + 4, box.dy + o), pin);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(chip, const Radius.circular(2)),
      Paint()..color = _a(AppColors.deepBlue, 0.9),
    );
    canvas.drawCircle(box, 2, Paint()..color = _a(Colors.white, 0.9));
    // Status LED.
    canvas.drawCircle(
      Offset(box.dx + 19, box.dy - 12),
      2.6,
      Paint()..color = Color.lerp(const Color(0xFF9DB7C6), _teal, closed)!,
    );

    // --- Padlock ---------------------------------------------------------------------------
    final lift = (1 - closed) * 4;
    final lockColor = Color.lerp(_mid, _teal, closed)!;
    canvas.drawCircle(lockC, 14, Paint()..color = _a(_teal, 0.06 + 0.1 * closed));
    canvas.drawPath(
      Path()
        ..moveTo(lockC.dx - 3.5, lockC.dy - 1)
        ..lineTo(lockC.dx - 3.5, lockC.dy - 4 - lift)
        ..arcTo(
          Rect.fromCenter(
            center: Offset(lockC.dx, lockC.dy - 4 - lift),
            width: 7,
            height: 7,
          ),
          math.pi,
          math.pi,
          false,
        )
        ..lineTo(lockC.dx + 3.5, lockC.dy - 1 - lift * 0.9),
      Paint()
        ..color = lockColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(lockC.dx, lockC.dy + 4), width: 14, height: 10),
        const Radius.circular(3),
      ),
      Paint()..color = lockColor,
    );
    final verify = (p - 0.4) / 0.07;
    if (verify > 0 && verify < 1) {
      canvas.drawCircle(
        lockC,
        12 + verify * 16,
        Paint()
          ..color = _a(_teal, (1 - verify) * 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }

    // --- Intelligence layer ---------------------------------------------------------------------
    canvas.drawCircle(cloud, r + 6, Paint()..color = _a(_cyan, 0.05 + 0.07 * think));
    canvas.drawCircle(
      cloud,
      r,
      Paint()
        ..color = _a(_line, 0.22 + 0.3 * think)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    final spin = _loop(t, 12) * 2 * math.pi;
    final sats = <Offset>[
      for (var i = 0; i < 6; i++)
        cloud + Offset(math.cos(spin + i * math.pi / 3), math.sin(spin + i * math.pi / 3)) * r,
    ];
    for (final s in sats) {
      canvas.drawLine(
        cloud,
        s,
        Paint()
          ..color = _a(_line, 0.25 + 0.3 * think)
          ..strokeWidth = 1,
      );
    }
    if (think > 0.02) {
      final ring = _loop(t, 3);
      canvas.drawCircle(
        cloud,
        r * (0.3 + 0.7 * ring),
        Paint()
          ..color = _a(_cyan, (1 - ring) * 0.4 * think)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    for (final s in sats) {
      canvas.drawCircle(s, 3.6, Paint()..color = _cyan);
      canvas.drawCircle(s, 1.5, Paint()..color = Colors.white);
    }
    canvas.drawCircle(cloud, 16 + think * 4, Paint()..color = _a(_cyan, 0.16 + 0.12 * think));
    canvas.drawCircle(cloud, 10.5, Paint()..color = AppColors.deepBlue);
    canvas.drawCircle(cloud, 4, Paint()..color = Colors.white);

    // --- Moving data -------------------------------------------------------------------------------
    // 1. Readings: site -> box.
    if (readFade > 0.01) {
      for (var i = 0; i < 3; i++) {
        final u = (((p - 0.08) / 0.1) + i * 0.33) % 1.0;
        final pos = Offset.lerp(srcs[i], dsts[i], u)!;
        canvas.drawCircle(pos, 4.5, Paint()..color = _a(_cyan, 0.18 * readFade));
        canvas.drawCircle(
          pos,
          2.1,
          Paint()..color = _a(_cyan, readFade * (0.4 + 0.6 * _bump(u))),
        );
      }
    }

    // 2. Handshake: challenge out, reply back.
    final out = (p - 0.28) / 0.06;
    if (out > 0 && out < 1) {
      final pos = Offset.lerp(linkA, linkB, out)!;
      canvas.drawCircle(pos, 2.6, Paint()..color = _a(AppColors.deepBlue, _bump(out)));
    }
    final reply = (p - 0.34) / 0.06;
    if (reply > 0 && reply < 1) {
      final pos = Offset.lerp(linkB, linkA, reply)!;
      canvas.drawCircle(pos, 2.6, Paint()..color = _a(_teal, _bump(reply)));
    }

    // 3. Encrypted data: box -> intelligence.
    if (upFade > 0.01) {
      for (var k = 0; k < 3; k++) {
        final u = (((p - 0.42) / 0.12) + k / 3) % 1.0;
        final pos = Offset.lerp(linkA, linkB, u)!;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: pos, width: 6, height: 6),
            const Radius.circular(1.5),
          ),
          Paint()..color = _a(_teal, upFade * (0.4 + 0.6 * _bump(u))),
        );
      }
    }

    // 4. Guidance back: intelligence -> box -> battery.
    final down = (p - 0.64) / 0.1;
    if (down > 0 && down < 1) {
      final pos = Offset.lerp(linkB, linkA, down)!;
      canvas.drawCircle(pos, 6, Paint()..color = _a(AppColors.deepBlue, 0.16 * _bump(down)));
      canvas.drawCircle(pos, 2.8, Paint()..color = _a(AppColors.deepBlue, _bump(down)));
    }
    final act = (p - 0.74) / 0.06;
    if (act > 0 && act < 1) {
      final pos = Offset.lerp(dsts[2], srcs[2], act)!;
      canvas.drawCircle(pos, 6, Paint()..color = _a(AppColors.deepBlue, 0.16 * _bump(act)));
      canvas.drawCircle(pos, 2.8, Paint()..color = _a(AppColors.deepBlue, _bump(act)));
    }
  }

  @override
  bool shouldRepaint(covariant _SmartBoxPainter old) => old.clock != clock;
}

// ---------------------------------------------------------------------------
// Fleet control (featured concept)
// ---------------------------------------------------------------------------

class _FleetCard extends StatelessWidget {
  const _FleetCard({required this.clock});

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
      decoration: BoxDecoration(
        color: _a(AppColors.white, 0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _a(AppColors.white, 0.95)),
        boxShadow: [
          BoxShadow(
            color: _a(const Color(0xFF245B77), 0.05),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;

          final text = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'FLEET CONTROL  ·  CONCEPT',
                style: TextStyle(
                  color: AppColors.skyBlue,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'One fleet, many cities.',
                style: TextStyle(
                  color: AppColors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'When one city faces load-shedding, flexible nodes in '
                'another can be coordinated to help cover the gap.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Concept illustration. Real dispatch depends on hardware, '
                'commercial agreements and grid rules.',
                style: TextStyle(
                  color: _a(AppColors.secondaryText, 0.75),
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ],
          );

          final scene = Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 240,
                width: double.infinity,
                child: RepaintBoundary(
                  child: CustomPaint(painter: _FleetPainter(clock)),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 16,
                runSpacing: 6,
                children: [
                  _SceneLabel(color: _teal, label: 'Kathmandu  ·  SURPLUS NODES'),
                  _SceneLabel(
                    color: AppColors.deepBlue,
                    label: 'FLEET CONTROL',
                  ),
                  _SceneLabel(color: _amber, label: 'Lalitpur  ·  LOAD-SHEDDING'),
                ],
              ),
            ],
          );

          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: 290, child: text),
                const SizedBox(width: 28),
                Expanded(child: scene),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [text, const SizedBox(height: 20), scene],
          );
        },
      ),
    );
  }
}

class _SceneLabel extends StatelessWidget {
  const _SceneLabel({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}

/// Story (12s loop): both cities are lit -> City B loses power -> fleet
/// control pings City A's surplus nodes -> power flows A -> hub -> B and
/// City B's lights come back one building at a time. Ends fully lit, so the
/// loop is seamless.
class _FleetPainter extends CustomPainter {
  _FleetPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  static const _n = 6;
  static const _heights = [28.0, 40.0, 22.0, 48.0, 32.0, 26.0];

  static double _smooth(double x) {
    final v = x.clamp(0.0, 1.0).toDouble();
    return v * v * (3 - 2 * v);
  }

  static Offset _quad(Offset a, Offset c, Offset b, double t) {
    final u = 1 - t;
    return a * (u * u) + c * (2 * u * t) + b * (t * t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final p = _loop(t, 12);
    final w = size.width;
    final h = size.height;
    final sc = h / 240;

    final base = h * 0.88;
    final span = w * 0.27;
    final step = span / _n;
    final bw = math.min(step * 0.66, 20.0);
    final hub = Offset(w * 0.5, h * 0.2);

    final startA = w * 0.05;
    final startB = w * 0.95 - span;

    List<Offset> roofs(double startX) => [
          for (var i = 0; i < _n; i++)
            Offset(
              startX + step * (i + 0.5),
              base - _heights[i] * sc - 9,
            ),
        ];

    final aRoofs = roofs(startA);
    final bRoofs = roofs(startB);

    final ca = [
      for (final a in aRoofs) Offset(a.dx + (hub.dx - a.dx) * 0.25, hub.dy),
    ];
    final cb = [
      for (final b in bRoofs) Offset(b.dx + (hub.dx - b.dx) * 0.25, hub.dy),
    ];

    // --- Timeline values -------------------------------------------------
    final drop = _smooth((p - 0.12) / 0.14);
    final levels = [
      for (var i = 0; i < _n; i++)
        1 -
            drop *
                0.9 *
                (1 - _smooth((p - (0.54 + 0.06 * i)) / 0.08)),
    ];
    final avgLevel = levels.reduce((x, y) => x + y) / _n;
    final hubOn = _smooth((p - 0.26) / 0.06) * (1 - _smooth((p - 0.95) / 0.05));
    final sendFade = ((0.96 - p) / 0.04).clamp(0.0, 1.0).toDouble();

    // --- Links ------------------------------------------------------------
    final linkPaint = Paint()
      ..color = _a(_line, 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < _n; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(aRoofs[i].dx, aRoofs[i].dy)
          ..quadraticBezierTo(ca[i].dx, ca[i].dy, hub.dx, hub.dy),
        linkPaint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(hub.dx, hub.dy)
          ..quadraticBezierTo(cb[i].dx, cb[i].dy, bRoofs[i].dx, bRoofs[i].dy),
        linkPaint,
      );
    }

    // --- Ground lines -----------------------------------------------------
    final ground = Paint()
      ..color = _a(_line, 0.4)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(startA - 8, base),
      Offset(startA + span + 8, base),
      ground,
    );
    canvas.drawLine(
      Offset(startB - 8, base),
      Offset(startB + span + 8, base),
      ground,
    );

    // --- City B outage alert ---------------------------------------------
    final alert = (1 - avgLevel).clamp(0.0, 1.0).toDouble();
    if (alert > 0.02) {
      final c = Offset(startB + span / 2, base - 34 * sc);
      final pulse = _loop(t, 2);
      canvas.drawCircle(c, 64, Paint()..color = _a(_amber, alert * 0.08));
      canvas.drawCircle(
        c,
        34 + pulse * 20,
        Paint()
          ..color = _a(_amber, alert * (1 - pulse) * 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }

    // --- Buildings --------------------------------------------------------
    void building(Offset roof, double level, Color lit, Color alertTint) {
      final bh = base - roof.dy - 9;
      final rect = Rect.fromLTWH(roof.dx - bw / 2, base - bh, bw, bh);
      canvas.drawRect(rect, Paint()..color = _a(Colors.white, 0.55));
      canvas.drawRect(
        rect,
        Paint()
          ..color = _a(_mid, 0.4 + 0.6 * level)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      final win = Paint()..color = _a(lit, 0.12 + 0.88 * level);
      for (var row = 0; row < 2; row++) {
        final y = rect.top + 7 + row * 10;
        canvas.drawRect(
          Rect.fromLTWH(rect.left + bw * 0.2, y, bw * 0.24, 4),
          win,
        );
        canvas.drawRect(
          Rect.fromLTWH(rect.left + bw * 0.56, y, bw * 0.24, 4),
          win,
        );
      }
      if (level < 0.6) {
        canvas.drawCircle(
          roof,
          9,
          Paint()..color = _a(alertTint, (0.6 - level) * 0.5),
        );
      }
    }

    for (var i = 0; i < _n; i++) {
      building(aRoofs[i], 1, _teal, _amber);
      building(bRoofs[i], levels[i], _cyan, _amber);
    }

    // --- Fleet control pings City A's surplus nodes ------------------------
    final ping = (p - 0.26) / 0.14;
    if (ping > 0 && ping < 1) {
      canvas.drawCircle(
        hub,
        ping * w * 0.3,
        Paint()
          ..color = _a(AppColors.deepBlue, (1 - ping) * 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    for (var i = 0; i < _n; i++) {
      final q = (p - 0.28 - 0.012 * i) / 0.1;
      if (q > 0 && q < 1) {
        final pos = _quad(aRoofs[i], ca[i], hub, 1 - q);
        canvas.drawCircle(
          pos,
          2.1,
          Paint()..color = _a(AppColors.deepBlue, _bump(q)),
        );
      }
    }

    // --- Power packets: A -> hub -> B ------------------------------------
    final aGlow = List<double>.filled(_n, 0);
    final bGlow = List<double>.filled(_n, 0);
    for (var i = 0; i < _n; i++) {
      final s = 0.36 + 0.06 * i;
      if (p < s || sendFade <= 0) continue;

      final u = ((p - s) / 0.22) % 1.0;
      aGlow[i] = math.max(0, 1 - u * 4) * sendFade;
      bGlow[i] = (u > 0.8 ? (u - 0.8) / 0.2 : (u < 0.1 ? 1 - u / 0.1 : 0.0)) *
          sendFade;

      final Offset pos;
      final Color color;
      if (u < 0.5) {
        pos = _quad(aRoofs[i], ca[i], hub, u * 2);
        color = _cyan;
      } else {
        pos = _quad(hub, cb[i], bRoofs[i], (u - 0.5) * 2);
        color = _teal;
      }
      final alpha = sendFade * (0.35 + 0.65 * _bump(u));
      canvas.drawCircle(pos, 6, Paint()..color = _a(color, 0.18 * alpha));
      canvas.drawCircle(pos, 2.5, Paint()..color = _a(color, alpha));
    }

    // --- Roof nodes -------------------------------------------------------
    for (var i = 0; i < _n; i++) {
      final a = aRoofs[i];
      canvas.drawCircle(
        a,
        7 + aGlow[i] * 7,
        Paint()..color = _a(_teal, 0.12 + aGlow[i] * 0.3),
      );
      canvas.drawCircle(a, 4, Paint()..color = _teal);
      canvas.drawCircle(a, 1.6, Paint()..color = Colors.white);

      final b = bRoofs[i];
      final lv = levels[i];
      if (bGlow[i] > 0.01) {
        canvas.drawCircle(
          b,
          7 + bGlow[i] * 8,
          Paint()..color = _a(_cyan, bGlow[i] * 0.35),
        );
      }
      canvas.drawCircle(
        b,
        4,
        Paint()..color = Color.lerp(const Color(0xFF9DB7C6), _cyan, lv)!,
      );
      canvas.drawCircle(b, 1.6, Paint()..color = _a(Colors.white, 0.3 + 0.7 * lv));
    }

    // --- Fleet control hub ------------------------------------------------
    final ring = _loop(t, 4);
    canvas.drawCircle(
      hub,
      12 + ring * 22,
      Paint()
        ..color = _a(AppColors.deepBlue, (1 - ring) * (0.1 + 0.2 * hubOn))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(
      hub,
      17 + hubOn * 3,
      Paint()..color = _a(_cyan, 0.14 + 0.14 * hubOn),
    );
    canvas.drawCircle(hub, 10, Paint()..color = AppColors.deepBlue);
    canvas.drawCircle(hub, 3.8, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _FleetPainter old) => old.clock != clock;
}
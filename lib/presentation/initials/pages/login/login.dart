import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trinetra_command_center/blocs/auth/auth_cubit.dart';
import 'package:trinetra_command_center/blocs/my_cred/my_cred_cubit.dart';
import 'package:trinetra_command_center/models/auth/my_cred.dart';
import 'package:trinetra_command_center/presentation/initials/pages/dashboard/screens/dashboard.dart';
import 'package:trinetra_command_center/presentation/initials/pages/login/widgets/invite_onboarding_dialog.dart';
import 'package:trinetra_command_center/utils/theme.dart';

// Suggested location:
//   lib/presentation/initials/pages/login_page.dart
//
// Self-contained: it only needs AppColors from utils/theme.dart. All helpers
// are private to this file, so nothing collides with homepage.dart.

const double _kMinWidth = 600;

const Color _cyan = Color(0xFF49B9E9);
const Color _line = Color(0xFF71BDE0);
const Color _amber = Color(0xFFE8A33D);
const Color _errorText = Color(0xFFB4532A);

/// Version-safe replacement for the deprecated `withOpacity`.
Color _a(Color c, double o) => c.withAlpha((o.clamp(0.0, 1.0) * 255).round());

// ---------------------------------------------------------------------------
// Page
// ---------------------------------------------------------------------------

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _obscure = true;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the OS / browser "reduce motion" setting.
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
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
    final email = _email.text.trim();
    final pass = _password.text;

    setState(() {
      _emailError = email.isEmpty ? 'Enter your email' : null;
      _passwordError = pass.isEmpty ? 'Enter your password' : null;
    });
    if (_emailError != null || _passwordError != null) return;

    final cubit = context.read<AuthCubit>();
    if (cubit.state is AuthLoading)
      return; // blocks double submit via Enter key

    cubit.emailLogin(email, pass);
  }

  /// Invited user: check the code, create the account, then sign in.
  Future<void> _useInviteCode() async {
    final result = await showInviteOnboardingDialog(context);
    if (!mounted || result == null) return;

    _email.text = result.email;
    _password.text = result.password ?? '';
    if (result.password != null) _signIn();
  }

  @override
  Widget build(BuildContext context){
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardPage()),
        );
      }
      },
      builder: (context, state) {
      final loading = state is AuthLoading;
      final serverError = state is AuthError ? state.message : null;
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
                      child: CustomPaint(painter: _BackdropPainter()),
                    ),
                  ),
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _NetworkBackdropPainter(_clock),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: CustomScrollView(
                      slivers: [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Column(
                            children: [
                              _buildHeader(),
                              Expanded(
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 12,
                                    ),
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0, end: 1),
                                      duration: reduceMotion
                                          ? Duration.zero
                                          : const Duration(milliseconds: 450),
                                      curve: Curves.easeOutCubic,
                                      builder: (context, v, child) => Opacity(
                                        opacity: v,
                                        child: Transform.translate(
                                          offset: Offset(0, (1 - v) * 12),
                                          child: child,
                                        ),
                                      ),
child: _buildCardAndFooter(loading, serverError),                                    ),
                                  ),
                                ),
                              ),
                              _buildBottomBar(),
                            ],
                          ),
                        ),
                      ],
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
      child: Align(
        alignment: Alignment.centerLeft,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          mouseCursor: SystemMouseCursors.click,
          onTap: () => Navigator.of(context).maybePop(),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.deepBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.bolt_rounded,
                    color: AppColors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'JASHALING',
                  style: TextStyle(
                    color: AppColors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 3.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardAndFooter(bool loading, String? serverError) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(32, 32, 32, 26),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: _a(const Color(0xFF245B77), 0.07),
                  blurRadius: 40,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'COMMAND CENTER',
                    style: TextStyle(
                      color: AppColors.deepBlue,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Welcome back.',
                    style: TextStyle(
                      color: const Color(0xFF14283A),
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Sign in to coordinate your connected energy network.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  if (serverError != null) ...[
                    const SizedBox(height: 18),
                    _ErrorBanner(message: serverError!),
                  ],
                  const SizedBox(height: 24),
                  _LabeledField(
                    label: 'Email',
                    hint: 'you@organisation.com',
                    controller: _email,
                    enabled: !loading,
                    errorText: _emailError,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.username],
                  ),
                  const SizedBox(height: 18),
                  _LabeledField(
                    label: 'Password',
                    hint: 'Enter your password',
                    controller: _password,
                    enabled: !loading,
                    errorText: _passwordError,
                    obscure: _obscure,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onSubmitted: (_) => _signIn(),
                    suffix: IconButton(
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                      splashRadius: 18,
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  const SizedBox(height: 14),
                  _PrimaryButton(
                    label: 'Sign in',
                    loadingLabel: 'Signing in...',
                    loading: loading,
                    onPressed: _signIn,
                  ),
                  const SizedBox(height: 22),
                  Divider(height: 1, color: _a(_line, 0.3)),
                  const SizedBox(height: 16),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Need access? ',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                        _TextLink(
                          label: 'Use your invite code',
                          onPressed: loading ? null : _useInviteCode,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'ENERGY  ·  INTELLIGENCE  ·  CONNECTION',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final style = TextStyle(
      color: _a(AppColors.secondaryText, 0.85),
      fontSize: 11,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 16, 40, 28),
      child: Row(
        children: [
          Flexible(child: Text('Many nodes. One purpose.', style: style)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              'For administrators and authorised partners.',
              textAlign: TextAlign.right,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Form pieces
// ---------------------------------------------------------------------------

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.enabled,
    this.errorText,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final String? errorText;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.black,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          onSubmitted: onSubmitted,
          style: TextStyle(color: AppColors.black, fontSize: 14),
          cursorColor: AppColors.deepBlue,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: _a(AppColors.secondaryText, 0.6),
              fontSize: 13,
            ),
            filled: true,
            fillColor: enabled ? AppColors.white : _a(_line, 0.12),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            suffixIcon: suffix,
            errorText: errorText,
            errorStyle: const TextStyle(color: _errorText, fontSize: 11),
            border: border(_a(_line, 0.5), 1),
            enabledBorder: border(_a(_line, 0.5), 1),
            disabledBorder: border(_a(_line, 0.3), 1),
            focusedBorder: border(AppColors.deepBlue, 1.6),
            errorBorder: border(_amber, 1.4),
            focusedErrorBorder: border(_amber, 1.8),
          ),
        ),
      ],
    );
  }
}

class _TextLink extends StatelessWidget {
  const _TextLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.deepBlue,
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _a(_amber, 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _a(_amber, 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, size: 18, color: _errorText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: _errorText,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatefulWidget {
  const _PrimaryButton({
    required this.label,
    required this.loadingLabel,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final String loadingLabel;
  final bool loading;
  final VoidCallback onPressed;

  @override
  State<_PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<_PrimaryButton> {
  bool _hovered = false;
  bool _focused = false;

  bool get _active => (_hovered || _focused) && !widget.loading;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      transform: Matrix4.translationValues(0, _active ? -2 : 0, 0),
      decoration: BoxDecoration(
        color: widget.loading
            ? _a(AppColors.deepBlue, 0.75)
            : (_active ? AppColors.commandBlue : AppColors.deepBlue),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _focused ? AppColors.skyBlue : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _a(AppColors.deepBlue, _active ? 0.32 : 0.16),
            blurRadius: _active ? 26 : 14,
            offset: Offset(0, _active ? 12 : 6),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          mouseCursor: widget.loading
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          onTap: widget.loading ? null : widget.onPressed,
          onHover: (v) => setState(() => _hovered = v),
          onFocusChange: (v) => setState(() => _focused = v),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                if (widget.loading) ...[
                  SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Text(
                  widget.loading ? widget.loadingLabel : widget.label,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                if (!widget.loading) ...[
                  const SizedBox(width: 10),
                  AnimatedSlide(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    offset: Offset(_active ? 0.3 : 0, 0),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Narrow-width notice
// ---------------------------------------------------------------------------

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
                  'Please widen your browser window to at least '
                  '${_kMinWidth.toInt()} pixels to sign in.',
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
// Background painters
// ---------------------------------------------------------------------------

/// Static layer (painted once): glacier gradient, dot grid, thin lines.
class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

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
        ..color = _a(const Color(0xFF6CAFD0), 0.16)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );

    final linePaint = Paint()
      ..color = _a(const Color(0xFF7EB8D4), 0.14)
      ..strokeWidth = 1;
    for (double y = 120; y < size.height; y += 220) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Faint decorative network with slow travelling pulses. The pulses loop an
/// integer number of times per 12s clock cycle, so the loop is seamless.
class _NetworkBackdropPainter extends CustomPainter {
  _NetworkBackdropPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;

  static const _nodes = <Offset>[
    Offset(0.07, 0.28),
    Offset(0.19, 0.44),
    Offset(0.12, 0.60),
    Offset(0.27, 0.68),
    Offset(0.05, 0.50),
    Offset(0.93, 0.26),
    Offset(0.81, 0.42),
    Offset(0.89, 0.58),
    Offset(0.74, 0.66),
    Offset(0.95, 0.70),
  ];

  static const _edges = <List<int>>[
    [0, 1],
    [1, 2],
    [2, 3],
    [1, 4],
    [4, 2],
    [5, 6],
    [6, 7],
    [7, 8],
    [7, 9],
    [6, 8],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    Offset pt(int i) =>
        Offset(_nodes[i].dx * size.width, _nodes[i].dy * size.height);

    final linePaint = Paint()
      ..color = _a(_line, 0.3)
      ..strokeWidth = 1;
    for (final e in _edges) {
      canvas.drawLine(pt(e[0]), pt(e[1]), linePaint);
    }

    for (var i = 0; i < _edges.length; i++) {
      final p = (t * 2 + i * 0.173) % 1.0;
      final pos = Offset.lerp(pt(_edges[i][0]), pt(_edges[i][1]), p)!;
      canvas.drawCircle(pos, 4, Paint()..color = _a(_cyan, 0.12));
      canvas.drawCircle(pos, 1.8, Paint()..color = _a(_cyan, 0.7));
    }

    for (var i = 0; i < _nodes.length; i++) {
      final c = pt(i);
      canvas.drawCircle(c, 5, Paint()..color = _a(_line, 0.18));
      canvas.drawCircle(c, 2.6, Paint()..color = _a(_line, 0.7));
      canvas.drawCircle(c, 1.1, Paint()..color = _a(Colors.white, 0.9));
    }
  }

  @override
  bool shouldRepaint(covariant _NetworkBackdropPainter old) =>
      old.clock != clock;
}
